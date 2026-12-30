# 04 API 接口设计

> 基础地址：`http://127.0.0.1:8080`；前端开发代理：`http://127.0.0.1:5173`

## 一、接口规范

1. **风格**：RESTful，业务接口统一前缀 `/lab`；GET 查询、POST 新增、PUT 修改、DELETE 删除（支持逗号分隔批量 ID）。
2. **统一响应体 AjaxResult**：`{ "code": 200, "msg": "操作成功", "data": ... }`；业务异常（ServiceException）返回 code=500 与中文提示；未认证返回 code=401；无权限返回 code=403。
3. **分页响应 TableDataInfo**：`{ "total": 30, "rows": [...], "code": 200, "msg": "查询成功" }`；分页参数 `pageNum`、`pageSize`，排序参数 `orderByColumn`、`isAsc`。
4. **鉴权**：`POST /login` 提交 `{username, password}` 获取 token（演示环境 captchaEnabled=false）；后续请求头携带 `Authorization: Bearer <token>`。
5. **权限控制**：Controller 层使用 `@PreAuthorize("@ss.hasPermi('lab:xxx:yyy')")`；预约列表、取消使用 `@ss.hasAnyPermi` 兼容学生与管理员。
6. **参数校验**：`@Validated @RequestBody` + JSR-380 注解；校验失败由全局异常处理器返回提示信息。

## 二、登录与通用接口（若依提供）

| 方法 | 路径 | 说明 |
|---|---|---|
| POST | /login | 登录，返回 token |
| GET | /getInfo | 获取当前用户信息、角色、权限 |
| GET | /getRouters | 获取当前用户动态路由菜单 |
| GET | /captchaImage | 获取验证码（关闭后可不用） |
| GET | /getDicts/{dictType} | 获取字典数据（前端 useDict 使用） |

## 三、业务接口清单

### 3.1 设备分类 `/lab/category`
| 方法 | 路径 | 说明 | 权限 |
|---|---|---|---|
| GET | /lab/category/list | 分页查询分类 | lab:category:list |
| GET | /lab/category/{categoryId} | 分类详情 | lab:category:query |
| POST | /lab/category | 新增分类 | lab:category:add |
| PUT | /lab/category | 修改分类 | lab:category:edit |
| DELETE | /lab/category/{categoryIds} | 批量删除（有设备时禁用） | lab:category:remove |

> 列表返回 `equipmentCount`（该分类下设备数量），前端以“设备数量”列展示；有设备时删除按钮禁用，后端同样校验。

### 3.2 实验室信息 `/lab/laboratory`
| 方法 | 路径 | 说明 | 权限 |
|---|---|---|---|
| GET | /lab/laboratory/list | 分页查询（含 equipmentCount） | lab:laboratory:list |
| GET | /lab/laboratory/{labId} | 详情 | lab:laboratory:query |
| POST | /lab/laboratory | 新增（名称唯一，重名提示“实验室名称【x】已存在”） | lab:laboratory:add |
| PUT | /lab/laboratory | 修改（排除自身重名校验） | lab:laboratory:edit |
| DELETE | /lab/laboratory/{labIds} | 批量删除（有设备时禁用） | lab:laboratory:remove |

### 3.3 设备台账 `/lab/equipment`
| 方法 | 路径 | 说明 | 权限 |
|---|---|---|---|
| GET | /lab/equipment/list | 分页查询（支持 equipmentName/assetNo/categoryId/labId/status 筛选） | lab:equipment:list |
| GET | /lab/equipment/{equipmentId} | 详情 | lab:equipment:query |
| POST | /lab/equipment | 新增（资产编号含历史归档查重；服务端强制 status=0 在库） | lab:equipment:add |
| PUT | /lab/equipment | 修改（不可修改 status，状态只能由业务流程驱动） | lab:equipment:edit |
| PUT | /lab/equipment/scrap/{equipmentId} | 设备报废（仅“在库”可报废，条件更新为报废(4)） | lab:equipment:edit |
| POST | /lab/equipment/export | 导出设备台账 Excel | lab:equipment:export |
| DELETE | /lab/equipment/{equipmentIds} | 删除（已预约/借出/维修中禁止） | lab:equipment:remove |

### 3.4 预约申请 `/lab/reservation`
| 方法 | 路径 | 说明 | 权限 |
|---|---|---|---|
| GET | /lab/reservation/list | 分页查询（学生仅本人） | lab:reservation:list 或 lab:reservation:audit |
| GET | /lab/reservation/{reservationId} | 详情（越权拦截） | lab:reservation:query |
| POST | /lab/reservation | 提交预约 | lab:reservation:add |
| PUT | /lab/reservation | 修改待审批预约 | lab:reservation:edit |
| PUT | /lab/reservation/cancel/{reservationId} | 取消预约（已借出且设备未归还时禁止取消） | lab:reservation:cancel 或 lab:reservation:audit |
| PUT | /lab/reservation/approve | 审批（通过/驳回，条件更新防重复审批） | lab:reservation:approve |
| POST | /lab/reservation/export | 导出预约记录 Excel（学生仅导出本人） | lab:reservation:list 或 lab:reservation:audit |
| DELETE | /lab/reservation/{reservationIds} | 删除 | lab:reservation:remove |

### 3.5 借用归还 `/lab/borrow`
| 方法 | 路径 | 说明 | 权限 |
|---|---|---|---|
| GET | /lab/borrow/list | 分页查询（先刷新逾期；学生仅本人） | lab:borrow:list |
| GET | /lab/borrow/{borrowId} | 详情（非管理员仅本人，越权提示“无权查看他人的借用信息”） | lab:borrow:query |
| POST | /lab/borrow | 办理借出（reservationId 必填，事务 + 条件更新） | lab:borrow:add |
| PUT | /lab/borrow/return | 归还验收（事务 + 条件更新） | lab:borrow:return |
| POST | /lab/borrow/export | 导出借用记录 Excel | lab:borrow:export |
| DELETE | /lab/borrow/{borrowIds} | 删除（仅已归还） | lab:borrow:remove |

### 3.6 维修报修 `/lab/repair`
| 方法 | 路径 | 说明 | 权限 |
|---|---|---|---|
| GET | /lab/repair/list | 分页查询（学生仅本人） | lab:repair:list |
| GET | /lab/repair/{repairId} | 详情（非管理员仅本人，越权提示“无权查看他人的报修信息”） | lab:repair:query |
| POST | /lab/repair | 提交报修（仅限在库设备） | lab:repair:add |
| PUT | /lab/repair/handle | 处理报修（status=1 开始/2 完成，条件更新防重复处理） | lab:repair:handle |
| POST | /lab/repair/export | 导出报修记录 Excel | lab:repair:export |
| DELETE | /lab/repair/{repairIds} | 删除（仅已完成） | lab:repair:remove |

### 3.7 统计看板 `/lab/dashboard`
| 方法 | 路径 | 说明 | 权限 |
|---|---|---|---|
| GET | /lab/dashboard/data | 返回 15 个计数指标 + 6 组图表数据 + 扩展字段：activeAssetValue（在册资产总值）、categoryCount、labCount、isManager、mySummary、myRecentReservations、pendingReservationList（最新 5 条待审批，含 assetNo/labName）、overdueBorrowList（逾期未还清单） | lab:dashboard:view |

## 四、典型请求/响应示例

### 4.1 提交预约
```
POST /lab/reservation
Authorization: Bearer <token>
Content-Type: application/json

{
  "equipmentId": 1,
  "useDate": "2026-12-30",
  "startTime": "08:00",
  "endTime": "10:00",
  "purpose": "单片机课程实验"
}

→ { "code": 200, "msg": "操作成功" }
→ { "code": 500, "msg": "预约失败：该设备在所选日期和时段已被预约，请更换时段" }
```

### 4.2 审批预约
```
PUT /lab/reservation/approve
{ "reservationId": 7, "status": "1", "rejectReason": "" }
→ { "code": 200, "msg": "操作成功" }

PUT /lab/reservation/approve
{ "reservationId": 8, "status": "2", "rejectReason": "设备当天有课程安排" }
→ { "code": 200, "msg": "操作成功" }
（驳回不填原因 → { "code": 500, "msg": "驳回失败：请填写驳回原因" }）
```

### 4.3 办理借出
```
POST /lab/borrow
{ "reservationId": 1, "dueTime": "2026-12-30 18:00:00" }
→ { "code": 200, "msg": "操作成功" }
（dueTime 可省略，默认预约日当天 18:00，已过则顺延一天）
```

### 4.4 归还验收
```
PUT /lab/borrow/return
{ "borrowId": 1, "returnCheck": "外观完好，配件齐全" }
→ 借用状态=1 已归还，设备状态=0 在库，预约状态=4 已完成
```

### 4.5 处理报修
```
PUT /lab/repair/handle
{ "repairId": 2, "status": "1", "repairUser": "校内维修-张工" }
PUT /lab/repair/handle
{ "repairId": 2, "status": "2", "repairResult": "更换保险丝，通电测试正常" }
```

### 4.6 统计看板
```
GET /lab/dashboard/data
→ { "code": 200, "msg": "操作成功", "data": {
    "totalEquipment": 16, "inStockCount": 10, "reservedCount": 1, "borrowedCount": 2,
    "repairingCount": 2, "scrappedCount": 1,
    "pendingReservationCount": 4, "approvedReservationCount": 3, "completedReservationCount": 3,
    "borrowingCount": 1, "returnedCount": 3, "overdueCount": 1,
    "pendingRepairCount": 1, "repairingTaskCount": 1, "finishedRepairCount": 2,
    "categoryStat": [...], "labStat": [...], "reservationTrend": [...],
    "borrowStatusStat": [...], "repairStatusStat": [...], "equipmentStatusStat": [...]
  } }
```

## 五、错误码约定

| code | 含义 | 典型场景 |
|---|---|---|
| 200 | 成功 | 正常返回 |
| 401 | 未认证 | 未携带 token / token 失效，提示「认证失败，无法访问系统资源」 |
| 403 | 无权限 | 已登录但无该按钮权限 |
| 500 | 业务校验失败或系统异常 | 时段冲突、状态不允许、重复操作、必填校验等，msg 为具体中文提示 |

## 六、权限标识汇总

- 设备分类：`lab:category:list/query/add/edit/remove`
- 实验室：`lab:laboratory:list/query/add/edit/remove`
- 设备台账：`lab:equipment:list/query/add/edit/remove`
- 预约：`lab:reservation:list/query/add/edit/cancel/audit/approve/remove`
- 借用：`lab:borrow:list/query/add/return/remove`
- 报修：`lab:repair:list/query/add/handle/remove`
- 看板：`lab:dashboard:view`

## 七、自动化测试

接口测试脚本：`GitHub仓库/scripts/api_test.py`（Python 3，urllib）；执行结果：`交付材料/03_测试/api_test_results.json`。共 **77 条**接口用例（TC-01~TC-77），覆盖登录鉴权、权限控制、数据权限、设备分类、实验室信息、设备台账、预约申请、预约审批、借用归还、维修报修、统计看板、数据字典、定时任务、数据隔离加固、状态机加固、设备报废、数据导出 17 个方面，全部通过（77/77）。

前端与生产化验证脚本：
- `GitHub仓库/scripts/ui_smoke.py`：开发环境交互冒烟 22 项全部通过，结果见 `交付材料/03_测试/ui_smoke_result.json`；
- `GitHub仓库/scripts/ui_screenshots.py`：生成 13 张运行截图，控制台 0 报错；
- `GitHub仓库/scripts/prod_smoke.py`：Nginx 生产同构环境（127.0.0.1:8088）9 项检查全部通过，结果见 `交付材料/03_测试/prod_smoke_result.json`。

测试用例合计：接口 77 条 + 浏览器功能与生产演练 16 条 = **93 条**，全部通过；缺陷清单共 17 项（严重 7、一般 7、轻微 3），全部修复关闭。详见《第十组_测试报告.docx》。

## 八、安全加固与生产配置要点

1. **状态机原子性**：审批、取消、借出、归还、报修新增与处理、设备报废均使用 `@Transactional(rollbackFor = Exception.class)`；设备状态流转统一使用 `updateEquipmentStatusIfCurrent(equipmentId, whereStatus, toStatus)` 条件更新并校验影响行数，防止并发覆盖与重复处理。
2. **越权防护**：列表查询按当前用户过滤；详情查询对非管理员校验记录归属，借用/报修详情越权时拒绝访问。
3. **输入边界**：设备编辑接口 SQL 不更新 `status`，新增设备强制在库；资产编号查重包含逻辑删除的历史归档设备；实验室名称唯一校验；分类与实验室删除前校验名下设备。
4. **生产安全**：`application.yml` 中 `server.address=127.0.0.1` 仅本机监听，Druid 监控与 springdoc 关闭，JWT 密钥与数据库口令通过环境变量注入，Token 有效期缩短为 60 分钟；Nginx 拒绝隐藏文件与 `.sql/.bak/.log/.env` 等敏感后缀，开启 gzip_static 与静态资源长缓存、`index.html` 不缓存。
5. **部署文件**：`GitHub仓库/deploy/` 下提供 `config/application.yml`、`config/logback.xml`、`nginx/lab-equip.conf`、`nginx/nginx.local.conf`、`systemd/lab-equip.service`、`scripts/deploy_all.sh`、`scripts/backup_db.sh`、`scripts/make_release.ps1`、`docker/`、`阿里云ECS部署手册.md`。
