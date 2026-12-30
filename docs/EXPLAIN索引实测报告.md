# 关键查询索引优化与 EXPLAIN 实测报告

> 数据库：MySQL 8.4.0（本地演示库 `lab_equip`，utf8mb4）
> 实测时间：2026-12-30
> 实测人：第十组（谢昱阳）
> 配套材料：`群聊核对_20261230/EXPLAIN实测结果.txt`（原始输出）、PPT 第 24 页

## 1. 优化目标

任务书要求“关键查询字段建立索引，并在课程设计报告中给出加索引前后的 EXPLAIN 对比”。
系统中最高频、且直接影响业务正确性的查询有两类：

1. **预约时段冲突校验** `countConflict`：提交预约与管理员审批时都要执行，
   条件为“同一设备 + 同一使用日期 + 有效状态（待审批/已通过）+ 时间段重叠”；
2. **逾期借用扫描** `markOverdue`：Quartz 每 5 分钟执行一次，
   条件为“借用中（status='0'）且应还时间 due_time 早于当前时间”。

## 2. 已建立的关键索引

| 表 | 索引名 | 字段 | 服务的查询 |
|---|---|---|---|
| lab_reservation | `uk_reservation_no` | reservation_no（唯一） | 预约单号唯一、按单号查询 |
| lab_reservation | `idx_reservation_equipment` | equipment_id | 按设备查预约 |
| lab_reservation | `idx_reservation_applicant` | applicant_id | 学生查本人预约 |
| lab_reservation | `idx_reservation_date` | use_date | 按日期查预约 |
| lab_reservation | **`idx_reservation_conflict`** | **(equipment_id, use_date, status)** | 冲突校验复合索引（最左前缀覆盖设备+日期，status 过滤） |
| lab_reservation | `idx_reservation_status` | status | 按审批状态筛选 |
| lab_borrow_record | `uk_borrow_no` | borrow_no（唯一） | 借用单号唯一 |
| lab_borrow_record | `idx_borrow_equipment` | equipment_id | 按设备查借用 |
| lab_borrow_record | `idx_borrow_borrower` | borrower_id | 学生查本人借用 |
| lab_borrow_record | `idx_borrow_reservation` | reservation_id | 按预约单反查借用 |
| lab_borrow_record | **`idx_borrow_status_due`** | **(status, due_time)** | 逾期扫描复合索引（等值状态 + 范围时间） |

索引随 `scripts/sql/schema.sql` 与 `ruoyi-vue/sql/lab_equip_business.sql` 一起初始化。

## 3. 实测一：预约冲突查询

### 3.1 测试 SQL

```sql
SELECT count(*) FROM lab_reservation
WHERE del_flag = '0'
  AND equipment_id = 1
  AND use_date = DATE('2026-12-30')
  AND status IN ('0','1')
  AND start_time < '10:00'
  AND end_time   > '08:00';
-- 实际结果：conflict_count = 0
```

### 3.2 三种执行计划对比（真实 EXPLAIN）

| 场景 | type | key | key_len | rows | Extra |
|---|---|---|---|---|---|
| 默认优化器（可选用交集索引） | `index_merge` | `idx_reservation_equipment,idx_reservation_date` | 8,3 | 1 | `Using intersect(idx_reservation_equipment,idx_reservation_date); Using where` |
| `IGNORE INDEX` 模拟“无索引” | **`ALL`** | `NULL` | NULL | **44** | `Using where`（全表扫描） |
| `USE INDEX(idx_reservation_conflict)` 强制复合索引 | `range` | `idx_reservation_conflict` | 16 | 2 | `Using index condition; Using where` |

`EXPLAIN ANALYZE`（走索引）实际执行：

```
-> Aggregate: count(0)  (actual time=0.259..0.26 rows=1 loops=1)
    -> Filter: (...)  (actual time=0.257..0.257 rows=0 loops=1)
        -> Intersect rows sorted by row ID
            -> Index range scan using idx_reservation_equipment  (rows=4)
            -> Index range scan using idx_reservation_date       (rows=4)
```

实际耗时约 **0.259 ms**。

### 3.3 结论

- 无索引时为 `type=ALL` 全表扫描，优化器预估扫描 **44 行**（当前演示库预约总量）；
- 有索引时为 `index_merge` 索引交集或 `range` 复合索引扫描，预估扫描 **1～2 行**；
- 复合索引 `idx_reservation_conflict(equipment_id, use_date, status)` 与冲突查询的
  等值条件 + 状态过滤顺序匹配，`key_len=16` 表明设备 ID（bigint 8 字节）与日期
  （date 3 字节 + NULL 位图等）被使用，`Using index condition` 表示索引条件下推。

## 4. 实测二：逾期借用扫描

### 4.1 测试 SQL

```sql
SELECT * FROM lab_borrow_record
WHERE del_flag = '0'
  AND status = '0'
  AND due_time < NOW();
```

### 4.2 执行计划对比（真实 EXPLAIN）

| 场景 | type | key | rows | Extra |
|---|---|---|---|---|
| 正常（有 `idx_borrow_status_due`） | `range` | `idx_borrow_status_due` | 1 | `Using index condition; Using where` |
| `IGNORE INDEX` 模拟“无索引” | **`ALL`** | `NULL` | **22** | `Using where`（全表扫描） |

`EXPLAIN ANALYZE` 实际执行：

```
-> Filter: (lab_borrow_record.del_flag = '0')  (actual time=0.0137..0.0137 rows=0 loops=1)
    -> Index range scan using idx_borrow_status_due
       over (status = '0' AND due_time < <cache>(now()))
       with index condition  (actual time=0.0131..0.0131 rows=0 loops=1)
```

实际耗时约 **0.0137 ms**。

## 5. 如实说明（答辩口径）

1. 当前为**课程设计演示库**，数据量较小（30 台设备、44 条预约、22 条借用、9 条报修），
   因此绝对耗时都在亚毫秒级，**不能夸大“加速多少倍”**；
2. 本次实测能证明的是**执行计划类型与扫描行数的本质变化**：
   全表扫描 `ALL`（44/22 行）→ 索引范围/交集扫描 `range/index_merge`（1～2 行）；
3. 随着设备、预约与借用数据量增长（如每学期数万条记录），全表扫描的 I/O 与
   锁竞争会线性放大，索引的收益将显著体现；
4. 索引并非越多越好：索引会增加写入（INSERT/UPDATE/DELETE）维护成本与存储空间，
   本系统只为高频查询、且条件选择性较好的字段建立索引（单号唯一索引、
   外键关联字段、冲突/逾期复合索引），避免无意义索引。

## 6. 复现方法

```sql
-- 1. 查看索引
SHOW INDEX FROM lab_reservation;
SHOW INDEX FROM lab_borrow_record;

-- 2. 加索引前后对比（在测试库执行；IGNORE INDEX 仅用于模拟无索引，不删除真实索引）
EXPLAIN SELECT count(*) FROM lab_reservation
WHERE del_flag='0' AND equipment_id=1 AND use_date=DATE('2026-12-30')
  AND status IN ('0','1') AND start_time<'10:00' AND end_time>'08:00';

EXPLAIN SELECT count(*) FROM lab_reservation
IGNORE INDEX (idx_reservation_equipment,idx_reservation_date,idx_reservation_conflict,idx_reservation_status)
WHERE del_flag='0' AND equipment_id=1 AND use_date=DATE('2026-12-30')
  AND status IN ('0','1') AND start_time<'10:00' AND end_time>'08:00';

EXPLAIN SELECT * FROM lab_borrow_record
WHERE del_flag='0' AND status='0' AND due_time<NOW();

EXPLAIN SELECT * FROM lab_borrow_record
IGNORE INDEX (idx_borrow_status_due)
WHERE del_flag='0' AND status='0' AND due_time<NOW();

-- 3. 实际执行耗时（MySQL 8.0.18+ 支持 EXPLAIN ANALYZE）
EXPLAIN ANALYZE SELECT count(*) FROM lab_reservation
WHERE del_flag='0' AND equipment_id=1 AND use_date=DATE('2026-12-30')
  AND status IN ('0','1') AND start_time<'10:00' AND end_time>'08:00';
```
