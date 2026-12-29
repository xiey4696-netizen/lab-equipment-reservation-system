-- =====================================================================
-- 实验室设备预约与借用管理系统 —— 业务表 / 字典 / 菜单 / 角色 / 演示数据
-- 实训小组：第十组（朱孟溪、谢昱阳、郭子豪、司李昂、胡伟涛、胡秉瀚）
-- 说明：本脚本在已导入 RuoYi-Vue 3.9.3 基础表（ry_20261117.sql、quartz.sql）之后执行
-- =====================================================================

-- ---------------------------------------------------------------------
-- 一、业务表
-- ---------------------------------------------------------------------
drop table if exists lab_category;
create table lab_category (
  category_id    bigint(20)   not null auto_increment comment '设备分类ID',
  category_name  varchar(50)  not null                comment '分类名称',
  order_num      int(4)       default 0               comment '显示顺序',
  status         char(1)      default '0'             comment '状态（0正常 1停用）',
  del_flag       char(1)      default '0'             comment '删除标志（0代表存在 2代表删除）',
  create_by      varchar(64)  default ''              comment '创建者',
  create_time    datetime                             comment '创建时间',
  update_by      varchar(64)  default ''              comment '更新者',
  update_time    datetime                             comment '更新时间',
  remark         varchar(500) default null            comment '备注',
  primary key (category_id),
  key idx_category_name (category_name)
) engine=innodb auto_increment=100 comment = '实验室设备分类表';

drop table if exists lab_laboratory;
create table lab_laboratory (
  lab_id         bigint(20)   not null auto_increment comment '实验室ID',
  lab_name       varchar(60)  not null                comment '实验室名称',
  building       varchar(30)  default ''              comment '所在楼宇',
  room_no        varchar(20)  default ''              comment '房间号',
  manager        varchar(30)  default ''              comment '实验室负责人',
  phone          varchar(20)  default ''              comment '联系电话',
  status         char(1)      default '0'             comment '状态（0开放 1停用）',
  del_flag       char(1)      default '0'             comment '删除标志（0代表存在 2代表删除）',
  create_by      varchar(64)  default ''              comment '创建者',
  create_time    datetime                             comment '创建时间',
  update_by      varchar(64)  default ''              comment '更新者',
  update_time    datetime                             comment '更新时间',
  remark         varchar(500) default null            comment '备注',
  primary key (lab_id),
  key idx_lab_name (lab_name)
) engine=innodb auto_increment=100 comment = '实验室信息表';

drop table if exists lab_equipment;
create table lab_equipment (
  equipment_id   bigint(20)   not null auto_increment comment '设备ID',
  asset_no       varchar(40)  not null                comment '资产编号',
  equipment_name varchar(80)  not null                comment '设备名称',
  category_id    bigint(20)   not null                comment '设备分类ID',
  model          varchar(80)  default ''              comment '规格型号',
  lab_id         bigint(20)   not null                comment '所属实验室ID',
  status         char(1)      default '0'             comment '设备状态（0在库 1已预约 2借出 3维修中 4报废）',
  price          decimal(10,2) default 0.00           comment '采购单价（元）',
  purchase_date  date         default null            comment '采购日期',
  keeper         varchar(30)  default ''              comment '保管人',
  del_flag       char(1)      default '0'             comment '删除标志（0代表存在 2代表删除）',
  create_by      varchar(64)  default ''              comment '创建者',
  create_time    datetime                             comment '创建时间',
  update_by      varchar(64)  default ''              comment '更新者',
  update_time    datetime                             comment '更新时间',
  remark         varchar(500) default null            comment '备注',
  primary key (equipment_id),
  unique key uk_asset_no (asset_no),
  key idx_equipment_category (category_id),
  key idx_equipment_lab (lab_id),
  key idx_equipment_status (status)
) engine=innodb auto_increment=100 comment = '实验室设备台账表';

drop table if exists lab_reservation;
create table lab_reservation (
  reservation_id bigint(20)   not null auto_increment comment '预约ID',
  reservation_no varchar(32)  not null                comment '预约单号',
  equipment_id   bigint(20)   not null                comment '设备ID',
  applicant_id   bigint(20)   not null                comment '申请人用户ID',
  applicant_name varchar(30)  default ''              comment '申请人姓名',
  use_date       date         not null                comment '预约使用日期',
  start_time     varchar(5)   not null                comment '开始时段（HH:mm）',
  end_time       varchar(5)   not null                comment '结束时段（HH:mm）',
  purpose        varchar(255) default ''              comment '使用事由',
  status         char(1)      default '0'             comment '预约状态（0待审批 1已通过 2已驳回 3已取消 4已完成）',
  approver_id    bigint(20)   default null            comment '审批人用户ID',
  approver_name  varchar(30)  default ''              comment '审批人姓名',
  approve_time   datetime     default null            comment '审批时间',
  reject_reason  varchar(255) default ''              comment '驳回原因',
  del_flag       char(1)      default '0'             comment '删除标志（0代表存在 2代表删除）',
  create_by      varchar(64)  default ''              comment '创建者',
  create_time    datetime                             comment '创建时间',
  update_by      varchar(64)  default ''              comment '更新者',
  update_time    datetime                             comment '更新时间',
  remark         varchar(500) default null            comment '备注',
  primary key (reservation_id),
  unique key uk_reservation_no (reservation_no),
  key idx_reservation_equipment (equipment_id),
  key idx_reservation_applicant (applicant_id),
  key idx_reservation_date (use_date),
  key idx_reservation_conflict (equipment_id, use_date, status),
  key idx_reservation_status (status)
) engine=innodb auto_increment=100 comment = '设备预约申请表';

drop table if exists lab_borrow_record;
create table lab_borrow_record (
  borrow_id      bigint(20)   not null auto_increment comment '借用记录ID',
  borrow_no      varchar(32)  not null                comment '借用单号',
  reservation_id bigint(20)   default null            comment '关联预约ID',
  equipment_id   bigint(20)   not null                comment '设备ID',
  borrower_id    bigint(20)   not null                comment '借用人用户ID',
  borrower_name  varchar(30)  default ''              comment '借用人姓名',
  borrow_time    datetime     not null                comment '借出时间',
  due_time       datetime     not null                comment '应归还时间',
  return_time    datetime     default null            comment '实际归还时间',
  return_check   varchar(255) default ''              comment '归还验收情况',
  status         char(1)      default '0'             comment '借用状态（0借用中 1已归还 2逾期）',
  del_flag       char(1)      default '0'             comment '删除标志（0代表存在 2代表删除）',
  create_by      varchar(64)  default ''              comment '创建者',
  create_time    datetime                             comment '创建时间',
  update_by      varchar(64)  default ''              comment '更新者',
  update_time    datetime                             comment '更新时间',
  remark         varchar(500) default null            comment '备注',
  primary key (borrow_id),
  unique key uk_borrow_no (borrow_no),
  key idx_borrow_equipment (equipment_id),
  key idx_borrow_borrower (borrower_id),
  key idx_borrow_reservation (reservation_id),
  key idx_borrow_status_due (status, due_time)
) engine=innodb auto_increment=100 comment = '设备借用归还记录表';

drop table if exists lab_repair_record;
create table lab_repair_record (
  repair_id      bigint(20)   not null auto_increment comment '报修ID',
  repair_no      varchar(32)  not null                comment '报修单号',
  equipment_id   bigint(20)   not null                comment '设备ID',
  reporter_id    bigint(20)   not null                comment '报修人用户ID',
  reporter_name  varchar(30)  default ''              comment '报修人姓名',
  fault_desc     varchar(500) not null                comment '故障描述',
  report_time    datetime     not null                comment '报修时间',
  status         char(1)      default '0'             comment '报修状态（0待处理 1维修中 2已完成）',
  repair_user    varchar(30)  default ''              comment '维修人',
  repair_result  varchar(500) default ''              comment '维修结果',
  finish_time    datetime     default null            comment '完成时间',
  del_flag       char(1)      default '0'             comment '删除标志（0代表存在 2代表删除）',
  create_by      varchar(64)  default ''              comment '创建者',
  create_time    datetime                             comment '创建时间',
  update_by      varchar(64)  default ''              comment '更新者',
  update_time    datetime                             comment '更新时间',
  remark         varchar(500) default null            comment '备注',
  primary key (repair_id),
  unique key uk_repair_no (repair_no),
  key idx_repair_equipment (equipment_id),
  key idx_repair_equipment_status (equipment_id, status)
) engine=innodb auto_increment=100 comment = '设备维修报修记录表';

-- ---------------------------------------------------------------------
-- 二、业务演示数据（时间基准：2026-12-28；覆盖 6 间实验室 / 5 类设备 / 30 台设备 / 7 个演示账号 / 44 条预约 / 22 条借用 / 9 条报修）
-- ---------------------------------------------------------------------
insert into lab_category (category_id, category_name, order_num, status, del_flag, create_by, create_time, remark) values
(1, '分析仪器', 1, '0', '0', 'admin', '2026-12-20 09:00:00', '光谱、色谱、天平类精密分析设备'),
(2, '计算机设备', 2, '0', '0', 'admin', '2026-12-20 09:00:00', '工作站、服务器、笔记本、开发板'),
(3, '电子测量仪器', 3, '0', '0', 'admin', '2026-12-20 09:00:00', '示波器、万用表、逻辑分析仪'),
(4, '网络设备', 4, '0', '0', 'admin', '2026-12-20 09:00:00', '交换机、路由器、无线控制器'),
(5, '办公与多媒体', 5, '0', '0', 'admin', '2026-12-20 09:00:00', '投影仪、打印机等公共设备');

insert into lab_laboratory (lab_id, lab_name, building, room_no, manager, phone, status, del_flag, create_by, create_time, remark) values
(1, '计算机基础实验室', '实训楼A座', 'A-301', '王老师', '0373-3691001', '0', '0', 'admin', '2026-12-20 09:05:00', '承担程序设计、图形图像类实验'),
(2, '嵌入式系统实验室', '实训楼A座', 'A-305', '王老师', '0373-3691002', '0', '0', 'admin', '2026-12-20 09:05:00', '承担单片机、嵌入式系统实验'),
(3, '网络工程实验室', '实训楼B座', 'B-201', '刘老师', '0373-3691003', '0', '0', 'admin', '2026-12-20 09:05:00', '承担计算机网络、组网类实验'),
(4, '电子技术实验室', '实训楼B座', 'B-105', '陈老师', '0373-3691004', '0', '0', 'admin', '2026-12-20 09:05:00', '承担模拟电路、数字电路实验'),
(5, '人工智能实验室', '实训楼A座', 'A-402', '王老师', '0373-3691005', '0', '0', 'admin', '2026-12-20 09:05:00', '承担机器学习、计算机视觉与虚拟仿真实验'),
(6, '物联网技术实验室', '实训楼C座', 'C-208', '郭老师', '0373-3691006', '0', '0', 'admin', '2026-12-20 09:05:00', '承担传感器、无线传感网与智能家居实验');

insert into lab_equipment (equipment_id, asset_no, equipment_name, category_id, model, lab_id, status, price, purchase_date, keeper, del_flag, create_by, create_time, remark) values
(1, 'EQ-2026-0001', '高性能图形工作站', 2, 'Dell Precision 7960', 1, '0', 26800.0, '2025-09-01', '王老师', '0', 'admin', '2026-12-20 09:10:00', '用于深度学习与三维渲染实验'),
(2, 'EQ-2026-0002', '高性能图形工作站', 2, 'Dell Precision 7960', 1, '2', 26800.0, '2025-09-01', '王老师', '0', 'admin', '2026-12-20 09:10:00', '用于深度学习与三维渲染实验'),
(3, 'EQ-2026-0003', '24口千兆交换机', 4, 'H3C S5130S-28S', 3, '2', 3200.0, '2024-03-15', '刘老师', '0', 'admin', '2026-12-20 09:10:00', '支持 VLAN 与端口镜像'),
(4, 'EQ-2026-0004', '数字示波器', 3, 'Tektronix TBS1102C', 4, '0', 6800.0, '2024-06-20', '陈老师', '0', 'admin', '2026-12-20 09:10:00', '双通道 100MHz'),
(5, 'EQ-2026-0005', '数字示波器', 3, 'Tektronix TBS1102C', 4, '1', 6800.0, '2024-06-20', '陈老师', '0', 'admin', '2026-12-20 09:10:00', '双通道 100MHz'),
(6, 'EQ-2026-0006', 'STM32 开发板', 2, '正点原子探索者 STM32F407', 2, '0', 498.0, '2025-02-28', '王老师', '0', 'admin', '2026-12-20 09:10:00', '配套仿真器与教材'),
(7, 'EQ-2026-0007', 'STM32 开发板', 2, '正点原子探索者 STM32F407', 2, '0', 498.0, '2025-02-28', '王老师', '0', 'admin', '2026-12-20 09:10:00', '配套仿真器与教材'),
(8, 'EQ-2026-0008', '频谱分析仪', 1, 'Rigol DSA815', 4, '3', 15800.0, '2023-11-10', '陈老师', '0', 'admin', '2026-12-20 09:10:00', '9kHz-1.5GHz'),
(9, 'EQ-2026-0009', '电子分析天平', 1, 'Sartorius BSA224S', 4, '0', 8600.0, '2024-01-08', '陈老师', '0', 'admin', '2026-12-20 09:10:00', '精度 0.1mg'),
(10, 'EQ-2026-0010', '机架式服务器', 4, 'Dell PowerEdge R750', 3, '0', 42000.0, '2025-05-20', '刘老师', '0', 'admin', '2026-12-20 09:10:00', '虚拟化实验平台'),
(11, 'EQ-2026-0011', '工程投影仪', 5, 'Epson CB-2155W', 1, '3', 9800.0, '2023-08-18', '王老师', '0', 'admin', '2026-12-20 09:10:00', '吊装于实验室前墙'),
(12, 'EQ-2026-0012', '逻辑分析仪', 3, 'Saleae Logic Pro 16', 2, '0', 4200.0, '2025-04-12', '王老师', '0', 'admin', '2026-12-20 09:10:00', '16 通道'),
(13, 'EQ-2026-0013', '企业级路由器', 4, 'Huawei AR6140', 3, '0', 7600.0, '2024-09-01', '刘老师', '0', 'admin', '2026-12-20 09:10:00', '支持 BGP/OSPF 实验'),
(14, 'EQ-2026-0014', '激光打印机', 5, 'HP M405dn', 1, '4', 2600.0, '2019-10-01', '王老师', '0', 'admin', '2026-12-20 09:10:00', '已超过使用年限，待报废'),
(15, 'EQ-2026-0015', '数字万用表', 3, 'Fluke 17B+', 4, '0', 620.0, '2025-03-10', '陈老师', '0', 'admin', '2026-12-20 09:10:00', '基础测量工具'),
(16, 'EQ-2026-0016', '移动图形工作站', 2, 'ThinkPad P16v', 1, '0', 17500.0, '2025-08-25', '王老师', '0', 'admin', '2026-12-20 09:10:00', '演示与答辩用机'),
(17, 'EQ-2026-0017', 'GPU 计算服务器', 2, '浪潮 NF5468M6（8×A100）', 5, '1', 168000.0, '2025-06-15', '王老师', '0', 'admin', '2026-12-20 09:10:00', '深度学习训练集群节点'),
(18, 'EQ-2026-0018', 'VR 一体机', 2, 'Pico 4 Enterprise', 5, '2', 4999.0, '2025-09-10', '王老师', '0', 'admin', '2026-12-20 09:10:00', '虚拟仿真实验设备，含手柄套装'),
(19, 'EQ-2026-0019', '高精度数字示波器', 3, 'Rigol MSO5074', 4, '1', 12800.0, '2025-04-08', '陈老师', '0', 'admin', '2026-12-20 09:10:00', '四通道 500MHz，带逻辑分析选件'),
(20, 'EQ-2026-0020', '函数信号发生器', 3, '普源 DG1022Z', 4, '0', 1850.0, '2025-04-08', '陈老师', '0', 'admin', '2026-12-20 09:10:00', '双通道 25MHz'),
(21, 'EQ-2026-0021', '万兆核心交换机', 4, 'H3C S6520X-30QC', 3, '2', 12600.0, '2024-12-01', '刘老师', '0', 'admin', '2026-12-20 09:10:00', '支持 10G 上行与堆叠'),
(22, 'EQ-2026-0022', '无线控制器', 4, 'Huawei AC6605', 3, '0', 6800.0, '2024-09-01', '刘老师', '0', 'admin', '2026-12-20 09:10:00', '管理实验室 AP 组网'),
(23, 'EQ-2026-0023', '嵌入式实验箱', 2, '华清远见 FS4412', 2, '3', 2600.0, '2024-02-20', '王老师', '0', 'admin', '2026-12-20 09:10:00', '配套 Cortex-A9 核心板'),
(24, 'EQ-2026-0024', '紫外可见分光光度计', 1, '岛津 UV-2600i', 4, '0', 32000.0, '2023-05-12', '陈老师', '0', 'admin', '2026-12-20 09:10:00', '波长范围 190-900nm'),
(25, 'EQ-2026-0025', '高性能计算节点', 2, '华为 TaiShan 200', 5, '4', 56000.0, '2018-06-01', '王老师', '0', 'admin', '2026-12-20 09:10:00', '已过保修期且维修成本过高，已报废'),
(26, 'EQ-2026-0026', '激光投影仪', 5, 'Epson CB-2265U', 5, '0', 11200.0, '2025-10-01', '王老师', '0', 'admin', '2026-12-20 09:10:00', '超短焦，支持无线投屏'),
(27, 'EQ-2026-0027', '物联网综合实验箱', 2, '新大陆 NLE-ISE200', 6, '0', 4300.0, '2025-03-18', '郭老师', '0', 'admin', '2026-12-20 09:10:00', '含 ZigBee/蓝牙/LoRa 模块'),
(28, 'EQ-2026-0028', '数字示波器', 3, 'Tektronix TBS1102C', 6, '0', 6800.0, '2024-06-20', '郭老师', '0', 'admin', '2026-12-20 09:10:00', '双通道 100MHz'),
(29, 'EQ-2026-0029', '3D 打印机', 5, '创想三维 CR-5 Pro', 6, '0', 3800.0, '2025-07-02', '郭老师', '0', 'admin', '2026-12-20 09:10:00', '用于创客实验外壳制作'),
(30, 'EQ-2026-0030', '智能家居实训沙盘', 2, '海尔智慧家居套件', 6, '0', 9600.0, '2025-08-15', '郭老师', '0', 'admin', '2026-12-20 09:10:00', '含智能门锁、灯光与安防联动模块');

insert into lab_reservation (reservation_id, reservation_no, equipment_id, applicant_id, applicant_name, use_date, start_time, end_time, purpose, status, approver_id, approver_name, approve_time, reject_reason, del_flag, create_by, create_time, remark) values
(1, 'RS202612260001', 2, 100, '李同学', '2026-12-26', '09:00', '18:00', '毕业设计图形渲染测试', '1', 101, '王老师', '2026-12-25 15:20:00', '', '0', 'student01', '2026-12-25 10:05:00', ''),
(2, 'RS202612190001', 3, 100, '李同学', '2026-12-20', '09:00', '18:00', '网络工程课程设计组网实验', '1', 101, '王老师', '2026-12-19 17:00:00', '', '0', 'student01', '2026-12-19 14:30:00', ''),
(3, 'RS202612090001', 1, 100, '李同学', '2026-12-10', '09:00', '18:00', '机器学习模型训练', '4', 101, '王老师', '2026-12-09 16:00:00', '', '0', 'student01', '2026-12-09 09:20:00', ''),
(4, 'RS202612140001', 12, 100, '李同学', '2026-12-15', '09:00', '18:00', '嵌入式总线协议分析实验', '4', 101, '王老师', '2026-12-14 11:00:00', '', '0', 'student01', '2026-12-14 08:40:00', ''),
(5, 'RS202612210001', 6, 100, '李同学', '2026-12-22', '14:00', '18:00', 'STM32 课程设计调试', '4', 101, '王老师', '2026-12-21 16:10:00', '', '0', 'student01', '2026-12-21 09:00:00', ''),
(6, 'RS202612280001', 5, 100, '李同学', '2026-12-29', '08:00', '12:00', '电子测量实验示波器使用', '1', 101, '王老师', '2026-12-28 10:30:00', '', '0', 'student01', '2026-12-27 20:15:00', ''),
(7, 'RS202612280002', 4, 100, '李同学', '2026-12-30', '14:00', '18:00', '信号与系统实验波形测量', '0', null, '', null, '', '0', 'student01', '2026-12-28 08:50:00', ''),
(8, 'RS202612280003', 9, 100, '李同学', '2026-12-31', '08:00', '12:00', '材料称量实验', '0', null, '', null, '', '0', 'student01', '2026-12-28 09:10:00', ''),
(9, 'RS202612270001', 8, 100, '李同学', '2026-12-28', '09:00', '12:00', '射频信号测试', '2', 101, '王老师', '2026-12-27 15:40:00', '设备维修中，暂不可借出', '0', 'student01', '2026-12-27 10:20:00', ''),
(10, 'RS202612270002', 13, 100, '李同学', '2026-12-28', '14:00', '18:00', '路由配置实验', '3', null, '', null, '', '0', 'student01', '2026-12-27 11:05:00', ''),
(11, 'RS202612240001', 10, 100, '李同学', '2026-12-29', '09:00', '12:00', '服务器虚拟化集群部署测试', '2', 101, '王老师', '2026-12-24 16:00:00', '该时段设备管理员已安排集中实训，请改约下午', '0', 'student01', '2026-12-24 09:30:00', ''),
(12, 'RS202612280004', 7, 102, '张同学', '2026-12-30', '08:00', '12:00', '嵌入式系统课程实验', '0', null, '', null, '', '0', 'student02', '2026-12-28 09:20:00', ''),
(13, 'RS202612280005', 15, 102, '张同学', '2026-12-29', '14:00', '18:00', '电路参数测量实验', '0', null, '', null, '', '0', 'student02', '2026-12-28 09:25:00', ''),
(14, 'RS202612260002', 18, 103, '陈思远', '2026-12-27', '09:00', '18:00', '虚拟仿真实验课程设计', '1', 101, '王老师', '2026-12-26 15:20:00', '', '0', 'student03', '2026-12-26 10:05:00', ''),
(15, 'RS202612230001', 21, 105, '周子涵', '2026-12-24', '09:00', '18:00', '核心网络割接实训', '1', 106, '刘老师', '2026-12-23 16:00:00', '', '0', 'student05', '2026-12-23 09:30:00', ''),
(16, 'RS202612270003', 17, 104, '赵雨桐', '2026-12-30', '09:00', '18:00', '深度学习模型训练', '1', 106, '刘老师', '2026-12-27 17:30:00', '', '0', 'student04', '2026-12-27 15:20:00', ''),
(17, 'RS202612280006', 19, 103, '陈思远', '2026-12-31', '08:00', '12:00', '高速信号完整性测试', '1', 101, '王老师', '2026-12-28 09:15:00', '', '0', 'student03', '2026-12-28 08:30:00', ''),
(18, 'RS202612210002', 1, 104, '赵雨桐', '2026-12-22', '09:00', '12:00', '图像识别课程实验', '4', 101, '王老师', '2026-12-21 17:00:00', '', '0', 'student04', '2026-12-21 14:00:00', ''),
(19, 'RS202612220001', 4, 105, '周子涵', '2026-12-23', '08:00', '12:00', '模拟电路实验波形观测', '4', 101, '王老师', '2026-12-22 10:30:00', '', '0', 'student05', '2026-12-22 09:00:00', ''),
(20, 'RS202612220002', 10, 103, '陈思远', '2026-12-23', '14:00', '18:00', '云计算课程实验环境搭建', '4', 106, '刘老师', '2026-12-22 15:20:00', '', '0', 'student03', '2026-12-22 11:10:00', ''),
(21, 'RS202612220003', 12, 104, '赵雨桐', '2026-12-23', '14:00', '18:00', 'I2C 总线协议分析', '2', 101, '王老师', '2026-12-22 16:30:00', '该时段设备已安排集中实验，请改约其他时段', '0', 'student04', '2026-12-22 15:00:00', ''),
(22, 'RS202612230002', 15, 105, '周子涵', '2026-12-24', '08:00', '12:00', '电路参数测量', '4', 101, '王老师', '2026-12-23 17:10:00', '', '0', 'student05', '2026-12-23 10:00:00', ''),
(23, 'RS202612230003', 6, 103, '陈思远', '2026-12-24', '14:00', '18:00', 'STM32 串口通信实验', '4', 101, '王老师', '2026-12-23 17:20:00', '', '0', 'student03', '2026-12-23 10:25:00', ''),
(24, 'RS202612230004', 9, 104, '赵雨桐', '2026-12-24', '14:00', '18:00', '样品称量实验', '3', null, '', null, '', '0', 'student04', '2026-12-23 11:30:00', ''),
(25, 'RS202612240002', 13, 103, '陈思远', '2026-12-25', '09:00', '12:00', 'OSPF 路由协议实验', '4', 106, '刘老师', '2026-12-24 16:40:00', '', '0', 'student03', '2026-12-24 09:10:00', ''),
(26, 'RS202612240003', 7, 105, '周子涵', '2026-12-25', '14:00', '18:00', 'STM32 定时器实验', '4', 101, '王老师', '2026-12-24 17:10:00', '', '0', 'student05', '2026-12-24 10:30:00', ''),
(27, 'RS202612240004', 10, 105, '周子涵', '2026-12-25', '09:00', '12:00', 'Docker 容器实验', '4', 106, '刘老师', '2026-12-24 17:30:00', '', '0', 'student05', '2026-12-24 11:00:00', ''),
(28, 'RS202612250001', 16, 104, '赵雨桐', '2026-12-26', '09:00', '12:00', '毕业设计答辩演练', '4', 101, '王老师', '2026-12-25 11:00:00', '', '0', 'student04', '2026-12-25 08:40:00', ''),
(29, 'RS202612250002', 1, 105, '周子涵', '2026-12-26', '14:00', '18:00', '三维建模渲染', '4', 101, '王老师', '2026-12-25 11:20:00', '', '0', 'student05', '2026-12-25 09:15:00', ''),
(30, 'RS202612250003', 12, 103, '陈思远', '2026-12-26', '14:00', '18:00', 'SPI 总线协议分析', '4', 101, '王老师', '2026-12-25 14:30:00', '', '0', 'student03', '2026-12-25 10:40:00', ''),
(31, 'RS202612260003', 15, 103, '陈思远', '2026-12-27', '08:00', '12:00', '传感器电路测试', '4', 101, '王老师', '2026-12-26 16:10:00', '', '0', 'student03', '2026-12-26 09:00:00', ''),
(32, 'RS202612260004', 9, 105, '周子涵', '2026-12-27', '14:00', '18:00', '化学试剂称量', '4', 101, '王老师', '2026-12-26 16:20:00', '', '0', 'student05', '2026-12-26 09:20:00', ''),
(33, 'RS202612210003', 12, 105, '周子涵', '2026-12-22', '14:00', '18:00', 'UART 波形采集', '4', 101, '王老师', '2026-12-21 17:10:00', '', '0', 'student05', '2026-12-21 15:00:00', ''),
(34, 'RS202612270004', 6, 104, '赵雨桐', '2026-12-28', '08:00', '12:00', '嵌入式中断实验', '4', 101, '王老师', '2026-12-27 16:30:00', '', '0', 'student04', '2026-12-27 09:40:00', ''),
(35, 'RS202612280007', 10, 105, '周子涵', '2026-12-28', '14:00', '18:00', '服务器集群压力测试', '0', null, '', null, '', '0', 'student05', '2026-12-28 09:40:00', ''),
(36, 'RS202612280008', 16, 103, '陈思远', '2026-12-28', '14:00', '18:00', '移动图形工作站性能对比测试', '0', null, '', null, '', '0', 'student03', '2026-12-28 09:45:00', ''),
(37, 'RS202612280009', 1, 103, '陈思远', '2026-12-29', '09:00', '12:00', '毕业设计模型训练', '0', null, '', null, '', '0', 'student03', '2026-12-28 10:05:00', ''),
(38, 'RS202612280010', 27, 104, '赵雨桐', '2026-12-30', '14:00', '18:00', '物联网感知层实验', '0', null, '', null, '', '0', 'student04', '2026-12-28 10:15:00', ''),
(39, 'RS202612280011', 20, 105, '周子涵', '2026-12-31', '14:00', '18:00', '信号调制实验', '0', null, '', null, '', '0', 'student05', '2026-12-28 10:20:00', ''),
(40, 'RS202612280012', 29, 103, '陈思远', '2026-12-31', '09:00', '12:00', '创客项目外壳打印', '0', null, '', null, '', '0', 'student03', '2026-12-28 10:35:00', ''),
(41, 'RS202612270005', 26, 103, '陈思远', '2026-12-29', '14:00', '18:00', '小组项目答辩预演', '2', 101, '王老师', '2026-12-27 16:50:00', '投影仪已借给学院活动使用，请改约其他时间', '0', 'student03', '2026-12-27 14:10:00', ''),
(42, 'RS202612260005', 22, 104, '赵雨桐', '2026-12-30', '09:00', '12:00', '无线网络组网实验', '3', null, '', null, '', '0', 'student04', '2026-12-26 10:30:00', ''),
(43, 'RS202612280013', 24, 104, '赵雨桐', '2027-01-02', '09:00', '12:00', '水质样品吸光度测试', '0', null, '', null, '', '0', 'student04', '2026-12-28 10:40:00', ''),
(44, 'RS202612280014', 30, 105, '周子涵', '2027-01-03', '14:00', '18:00', '智能家居联动实验', '0', null, '', null, '', '0', 'student05', '2026-12-28 10:45:00', '');

insert into lab_borrow_record (borrow_id, borrow_no, reservation_id, equipment_id, borrower_id, borrower_name, borrow_time, due_time, return_time, return_check, status, del_flag, create_by, create_time, remark) values
(1, 'BR202612260001', 1, 2, 100, '李同学', '2026-12-26 09:10:00', '2026-12-30 18:00:00', null, '', '0', '0', 'labadmin', '2026-12-26 09:10:00', ''),
(2, 'BR202612200001', 2, 3, 100, '李同学', '2026-12-20 10:00:00', '2026-12-27 18:00:00', null, '', '2', '0', 'labadmin', '2026-12-20 10:00:00', '已超期未归还，系统自动标记逾期'),
(3, 'BR202612100001', 3, 1, 100, '李同学', '2026-12-10 09:10:00', '2026-12-12 18:00:00', '2026-12-12 16:30:00', '外观完好，配件齐全', '1', '0', 'labadmin', '2026-12-10 09:10:00', ''),
(4, 'BR202612150001', 4, 12, 100, '李同学', '2026-12-15 09:05:00', '2026-12-17 18:00:00', '2026-12-17 17:00:00', '外观完好，数据线齐全', '1', '0', 'labadmin', '2026-12-15 09:05:00', ''),
(5, 'BR202612220001', 5, 6, 100, '李同学', '2026-12-22 14:05:00', '2026-12-23 18:00:00', '2026-12-23 17:20:00', '完好，已清点配件', '1', '0', 'labadmin', '2026-12-22 14:05:00', ''),
(6, 'BR202612270001', 14, 18, 103, '陈思远', '2026-12-27 09:05:00', '2026-12-31 18:00:00', null, '', '0', '0', 'labadmin', '2026-12-27 09:05:00', ''),
(7, 'BR202612240001', 15, 21, 105, '周子涵', '2026-12-24 09:10:00', '2026-12-26 18:00:00', null, '', '2', '0', 'labadmin', '2026-12-24 09:10:00', '到期未归还，系统自动标记逾期'),
(8, 'BR202612220002', 18, 1, 104, '赵雨桐', '2026-12-22 09:05:00', '2026-12-22 18:00:00', '2026-12-22 11:50:00', '外观完好，配件齐全', '1', '0', 'labadmin', '2026-12-22 09:05:00', ''),
(9, 'BR202612230001', 19, 4, 105, '周子涵', '2026-12-23 08:05:00', '2026-12-23 18:00:00', '2026-12-23 11:55:00', '探头、电源线齐全，运行正常', '1', '0', 'labadmin', '2026-12-23 08:05:00', ''),
(10, 'BR202612230002', 20, 10, 103, '陈思远', '2026-12-23 14:05:00', '2026-12-23 18:00:00', '2026-12-23 17:45:00', '外观完好，配件齐全', '1', '0', 'labadmin', '2026-12-23 14:05:00', ''),
(11, 'BR202612240002', 22, 15, 105, '周子涵', '2026-12-24 08:05:00', '2026-12-24 18:00:00', '2026-12-24 11:50:00', '完好，已清点表笔', '1', '0', 'labadmin', '2026-12-24 08:05:00', ''),
(12, 'BR202612240003', 23, 6, 103, '陈思远', '2026-12-24 14:05:00', '2026-12-24 18:00:00', '2026-12-24 17:35:00', '开发板及仿真器齐全，完好', '1', '0', 'labadmin', '2026-12-24 14:05:00', ''),
(13, 'BR202612250001', 25, 13, 103, '陈思远', '2026-12-25 09:05:00', '2026-12-25 18:00:00', '2026-12-25 11:55:00', '外观完好，配件齐全', '1', '0', 'labadmin', '2026-12-25 09:05:00', ''),
(14, 'BR202612250002', 26, 7, 105, '周子涵', '2026-12-25 14:05:00', '2026-12-25 18:00:00', '2026-12-25 17:40:00', '开发板及仿真器齐全，完好', '1', '0', 'labadmin', '2026-12-25 14:05:00', ''),
(15, 'BR202612250003', 27, 10, 105, '周子涵', '2026-12-25 09:05:00', '2026-12-25 18:00:00', '2026-12-25 11:45:00', '外观完好，配件齐全', '1', '0', 'labadmin', '2026-12-25 09:05:00', ''),
(16, 'BR202612260002', 28, 16, 104, '赵雨桐', '2026-12-26 09:05:00', '2026-12-26 18:00:00', '2026-12-26 11:50:00', '机身外观完好，电源适配器齐全', '1', '0', 'labadmin', '2026-12-26 09:05:00', ''),
(17, 'BR202612260003', 29, 1, 105, '周子涵', '2026-12-26 14:05:00', '2026-12-26 18:00:00', '2026-12-26 17:50:00', '外观完好，配件齐全', '1', '0', 'labadmin', '2026-12-26 14:05:00', ''),
(18, 'BR202612260004', 30, 12, 103, '陈思远', '2026-12-26 14:05:00', '2026-12-26 18:00:00', '2026-12-26 17:40:00', '外观完好，数据线齐全', '1', '0', 'labadmin', '2026-12-26 14:05:00', ''),
(19, 'BR202612270002', 31, 15, 103, '陈思远', '2026-12-27 08:05:00', '2026-12-27 18:00:00', '2026-12-27 11:50:00', '完好，已清点表笔', '1', '0', 'labadmin', '2026-12-27 08:05:00', ''),
(20, 'BR202612270003', 32, 9, 105, '周子涵', '2026-12-27 14:05:00', '2026-12-27 18:00:00', '2026-12-27 17:35:00', '仪器外观完好，防风罩齐全', '1', '0', 'labadmin', '2026-12-27 14:05:00', ''),
(21, 'BR202612220003', 33, 12, 105, '周子涵', '2026-12-22 14:05:00', '2026-12-22 18:00:00', '2026-12-22 17:45:00', '外观完好，数据线齐全', '1', '0', 'labadmin', '2026-12-22 14:05:00', ''),
(22, 'BR202612280001', 34, 6, 104, '赵雨桐', '2026-12-28 08:05:00', '2026-12-28 18:00:00', '2026-12-28 11:50:00', '开发板及仿真器齐全，完好', '1', '0', 'labadmin', '2026-12-28 08:05:00', '');

insert into lab_repair_record (repair_id, repair_no, equipment_id, reporter_id, reporter_name, fault_desc, report_time, status, repair_user, repair_result, finish_time, del_flag, create_by, create_time, remark) values
(1, 'RP202612240001', 8, 101, '王老师', '开机后屏幕无显示，风扇运转正常，疑似主板或显示模块故障', '2026-12-24 10:15:00', '1', '外修-张工', '', null, '0', 'labadmin', '2026-12-24 10:15:00', '已联系厂家送修'),
(2, 'RP202612270001', 11, 101, '王老师', '投影画面偏色并伴有雪花点，怀疑 HDMI 线缆或光机老化', '2026-12-27 09:30:00', '0', '', '', null, '0', 'labadmin', '2026-12-27 09:30:00', ''),
(3, 'RP202612050001', 4, 100, '李同学', '通道2探头接触不良，波形抖动明显', '2026-12-05 14:00:00', '2', '校内维修-李工', '更换通道2 BNC 接口并校准，测试正常', '2026-12-07 16:00:00', '0', 'student01', '2026-12-05 14:00:00', ''),
(4, 'RP202611200001', 16, 101, '王老师', '电池无法充电，拔掉电源后立即关机', '2026-11-20 11:20:00', '2', '外修-赵工', '更换电池模组并检测充电电路，恢复正常', '2026-11-25 15:30:00', '0', 'labadmin', '2026-11-20 11:20:00', ''),
(5, 'RP202612270002', 23, 101, '王老师', '实验箱上电无反应，电源指示灯不亮，疑似电源模块损坏', '2026-12-27 14:20:00', '1', '外修-孙工', '', null, '0', 'labadmin', '2026-12-27 14:20:00', ''),
(6, 'RP202612120001', 16, 104, '赵雨桐', '触控板偶发失灵，光标漂移', '2026-12-12 10:10:00', '2', '校内维修-李工', '重新安装触控板排线并更新驱动，测试正常', '2026-12-13 15:20:00', '0', 'student04', '2026-12-12 10:10:00', ''),
(7, 'RP202612180001', 10, 105, '周子涵', '服务器 BMC 管理口无法登录', '2026-12-18 09:40:00', '2', '外修-张工', '重置 BMC 固件并重新配置管理地址', '2026-12-19 11:10:00', '0', 'labadmin', '2026-12-18 09:40:00', ''),
(8, 'RP202612220001', 9, 103, '陈思远', '天平显示屏数值跳动，无法稳定归零', '2026-12-22 15:10:00', '2', '校内维修-李工', '清洁传感器并重新校准，误差符合要求', '2026-12-23 10:30:00', '0', 'student03', '2026-12-22 15:15:00', ''),
(9, 'RP202612260001', 12, 104, '赵雨桐', '通道 8 采集数据异常', '2026-12-26 15:30:00', '2', '校内维修-李工', '重新焊接排针并更换采集排线', '2026-12-27 10:00:00', '0', 'student04', '2026-12-26 15:35:00', '');

-- ---------------------------------------------------------------------
-- 三、数据字典
-- ---------------------------------------------------------------------
delete from sys_dict_data where dict_type in ('lab_equipment_status','lab_reservation_status','lab_borrow_status','lab_repair_status','lab_lab_status');
delete from sys_dict_type where dict_type in ('lab_equipment_status','lab_reservation_status','lab_borrow_status','lab_repair_status','lab_lab_status');

insert into sys_dict_type (dict_id, dict_name, dict_type, status, create_by, create_time, remark) values
(100, '设备状态', 'lab_equipment_status', '0', 'admin', sysdate(), '实验室设备台账状态'),
(101, '预约状态', 'lab_reservation_status', '0', 'admin', sysdate(), '设备预约申请状态'),
(102, '借用状态', 'lab_borrow_status', '0', 'admin', sysdate(), '设备借用归还状态'),
(103, '报修状态', 'lab_repair_status', '0', 'admin', sysdate(), '设备维修报修状态'),
(104, '实验室状态', 'lab_lab_status', '0', 'admin', sysdate(), '实验室开放状态');

insert into sys_dict_data (dict_code, dict_sort, dict_label, dict_value, dict_type, css_class, list_class, is_default, status, create_by, create_time, remark) values
(1000, 1, '在库',   '0', 'lab_equipment_status', '', 'success', 'Y', '0', 'admin', sysdate(), '设备在库可预约'),
(1001, 2, '已预约', '1', 'lab_equipment_status', '', 'warning', 'N', '0', 'admin', sysdate(), '已被预约尚未借出'),
(1002, 3, '借出',   '2', 'lab_equipment_status', '', 'primary', 'N', '0', 'admin', sysdate(), '已借出未归还'),
(1003, 4, '维修中', '3', 'lab_equipment_status', '', 'info',    'N', '0', 'admin', sysdate(), '正在维修不可借出'),
(1004, 5, '报废',   '4', 'lab_equipment_status', '', 'danger',  'N', '0', 'admin', sysdate(), '已报废不可借出'),
(1010, 1, '待审批', '0', 'lab_reservation_status', '', 'warning', 'Y', '0', 'admin', sysdate(), ''),
(1011, 2, '已通过', '1', 'lab_reservation_status', '', 'success', 'N', '0', 'admin', sysdate(), ''),
(1012, 3, '已驳回', '2', 'lab_reservation_status', '', 'danger',  'N', '0', 'admin', sysdate(), ''),
(1013, 4, '已取消', '3', 'lab_reservation_status', '', 'info',    'N', '0', 'admin', sysdate(), ''),
(1014, 5, '已完成', '4', 'lab_reservation_status', '', 'primary', 'N', '0', 'admin', sysdate(), '归还后自动完成'),
(1020, 1, '借用中', '0', 'lab_borrow_status', '', 'warning', 'Y', '0', 'admin', sysdate(), ''),
(1021, 2, '已归还', '1', 'lab_borrow_status', '', 'success', 'N', '0', 'admin', sysdate(), ''),
(1022, 3, '逾期',   '2', 'lab_borrow_status', '', 'danger',  'N', '0', 'admin', sysdate(), '到期未还，由定时任务自动标记'),
(1030, 1, '待处理', '0', 'lab_repair_status', '', 'warning', 'Y', '0', 'admin', sysdate(), ''),
(1031, 2, '维修中', '1', 'lab_repair_status', '', 'primary', 'N', '0', 'admin', sysdate(), ''),
(1032, 3, '已完成', '2', 'lab_repair_status', '', 'success', 'N', '0', 'admin', sysdate(), ''),
(1040, 1, '开放', '0', 'lab_lab_status', '', 'success', 'Y', '0', 'admin', sysdate(), ''),
(1041, 2, '停用', '1', 'lab_lab_status', '', 'danger', 'N', '0', 'admin', sysdate(), '');

-- ---------------------------------------------------------------------
-- 四、菜单与按钮权限
-- ---------------------------------------------------------------------
delete from sys_role_menu where menu_id between 2000 and 2099;
delete from sys_menu where menu_id between 2000 and 2099;

insert into sys_menu (menu_id, menu_name, parent_id, order_num, path, component, query, route_name, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, remark) values
(2000, '实验室管理', 0, 0, 'lab', null, '', '', 1, 0, 'M', '0', '0', '', 'build', 'admin', sysdate(), '实验室设备预约与借用业务目录'),
(2010, '设备分类', 2000, 1, 'category', 'lab/category/index', '', '', 1, 0, 'C', '0', '0', 'lab:category:list', 'tree', 'admin', sysdate(), '设备分类管理'),
(2011, '分类查询', 2010, 1, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:category:query', '#', 'admin', sysdate(), ''),
(2012, '分类新增', 2010, 2, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:category:add', '#', 'admin', sysdate(), ''),
(2013, '分类修改', 2010, 3, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:category:edit', '#', 'admin', sysdate(), ''),
(2014, '分类删除', 2010, 4, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:category:remove', '#', 'admin', sysdate(), ''),
(2020, '实验室信息', 2000, 2, 'laboratory', 'lab/laboratory/index', '', '', 1, 0, 'C', '0', '0', 'lab:laboratory:list', 'build', 'admin', sysdate(), '实验室信息管理'),
(2021, '实验室查询', 2020, 1, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:laboratory:query', '#', 'admin', sysdate(), ''),
(2022, '实验室新增', 2020, 2, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:laboratory:add', '#', 'admin', sysdate(), ''),
(2023, '实验室修改', 2020, 3, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:laboratory:edit', '#', 'admin', sysdate(), ''),
(2024, '实验室删除', 2020, 4, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:laboratory:remove', '#', 'admin', sysdate(), ''),
(2030, '设备台账', 2000, 3, 'equipment', 'lab/equipment/index', '', '', 1, 0, 'C', '0', '0', 'lab:equipment:list', 'list', 'admin', sysdate(), '设备台账管理'),
(2031, '设备查询', 2030, 1, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:equipment:query', '#', 'admin', sysdate(), ''),
(2032, '设备新增', 2030, 2, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:equipment:add', '#', 'admin', sysdate(), ''),
(2033, '设备修改', 2030, 3, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:equipment:edit', '#', 'admin', sysdate(), ''),
(2034, '设备删除', 2030, 4, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:equipment:remove', '#', 'admin', sysdate(), ''),
(2040, '预约申请', 2000, 4, 'reservation', 'lab/reservation/index', '', '', 1, 0, 'C', '0', '0', 'lab:reservation:list', 'date', 'admin', sysdate(), '设备预约申请'),
(2041, '预约查询', 2040, 1, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:reservation:query', '#', 'admin', sysdate(), ''),
(2042, '预约新增', 2040, 2, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:reservation:add', '#', 'admin', sysdate(), ''),
(2043, '预约修改', 2040, 3, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:reservation:edit', '#', 'admin', sysdate(), ''),
(2044, '预约删除', 2040, 4, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:reservation:remove', '#', 'admin', sysdate(), ''),
(2045, '取消预约', 2040, 5, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:reservation:cancel', '#', 'admin', sysdate(), ''),
(2050, '预约审批', 2000, 5, 'audit', 'lab/reservation/audit/index', '', '', 1, 0, 'C', '0', '0', 'lab:reservation:audit', 'checkbox', 'admin', sysdate(), '设备预约审批'),
(2051, '审批操作', 2050, 1, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:reservation:approve', '#', 'admin', sysdate(), '审批通过或驳回'),
(2060, '借用归还', 2000, 6, 'borrow', 'lab/borrow/index', '', '', 1, 0, 'C', '0', '0', 'lab:borrow:list', 'form', 'admin', sysdate(), '设备借出与归还登记'),
(2061, '借用查询', 2060, 1, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:borrow:query', '#', 'admin', sysdate(), ''),
(2062, '借出登记', 2060, 2, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:borrow:add', '#', 'admin', sysdate(), ''),
(2063, '归还验收', 2060, 3, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:borrow:return', '#', 'admin', sysdate(), ''),
(2064, '借用删除', 2060, 4, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:borrow:remove', '#', 'admin', sysdate(), ''),
(2070, '维修报修', 2000, 7, 'repair', 'lab/repair/index', '', '', 1, 0, 'C', '0', '0', 'lab:repair:list', 'tool', 'admin', sysdate(), '设备维修报修'),
(2071, '报修查询', 2070, 1, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:repair:query', '#', 'admin', sysdate(), ''),
(2072, '报修新增', 2070, 2, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:repair:add', '#', 'admin', sysdate(), ''),
(2073, '报修处理', 2070, 3, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:repair:handle', '#', 'admin', sysdate(), ''),
(2074, '报修删除', 2070, 4, '', null, '', '', 1, 0, 'F', '0', '0', 'lab:repair:remove', '#', 'admin', sysdate(), ''),
(2080, '统计看板', 2000, 8, 'dashboard', 'lab/dashboard/index', '', '', 1, 0, 'C', '0', '0', 'lab:dashboard:view', 'chart', 'admin', sysdate(), '实验室设备运行统计看板');

-- ---------------------------------------------------------------------
-- 五、角色与演示账号
-- ---------------------------------------------------------------------
delete from sys_user_role where user_id in (100, 101, 102, 103, 104, 105, 106);
delete from sys_role_menu where role_id in (101, 102);
delete from sys_role where role_id in (101, 102);
delete from sys_user where user_id in (100, 101, 102, 103, 104, 105, 106);

insert into sys_role (role_id, role_name, role_key, role_sort, data_scope, menu_check_strictly, dept_check_strictly, status, del_flag, create_by, create_time, remark) values
(101, '设备管理员', 'lab_manager', 3, '1', 1, 1, '0', '0', 'admin', sysdate(), '实验室设备管理员：管理分类、实验室、设备台账、预约审批、借还、报修、报废与数据导出'),
(102, '学生', 'student', 4, '5', 1, 1, '0', '0', 'admin', sysdate(), '学生：浏览设备、提交预约、查看本人预约与借用、提交报修、导出本人数据');

-- 演示账号：student01~student05（学生）、labadmin / teacher01（设备管理员），密码均为 admin123（密码哈希复用 admin 账号）
insert into sys_user (user_id, dept_id, user_name, nick_name, user_type, email, phonenumber, sex, avatar, password, status, del_flag, pwd_update_date, create_by, create_time, remark)
select 100, 103, 'student01', '李同学', '00', 'student01@example.com', '13800000001', '0', '', password, '0', '0', pwd_update_date, 'admin', sysdate(), '学生角色演示账号（密码同 admin）'
from sys_user where user_id = 1;
insert into sys_user (user_id, dept_id, user_name, nick_name, user_type, email, phonenumber, sex, avatar, password, status, del_flag, pwd_update_date, create_by, create_time, remark)
select 101, 103, 'labadmin', '王老师', '00', 'labadmin@example.com', '13800000002', '0', '', password, '0', '0', pwd_update_date, 'admin', sysdate(), '设备管理员演示账号（密码同 admin）'
from sys_user where user_id = 1;
insert into sys_user (user_id, dept_id, user_name, nick_name, user_type, email, phonenumber, sex, avatar, password, status, del_flag, pwd_update_date, create_by, create_time, remark)
select 102, 103, 'student02', '张同学', '00', 'student02@example.com', '13800000003', '1', '', password, '0', '0', pwd_update_date, 'admin', sysdate(), '学生角色演示账号2（密码同 admin）'
from sys_user where user_id = 1;
insert into sys_user (user_id, dept_id, user_name, nick_name, user_type, email, phonenumber, sex, avatar, password, status, del_flag, pwd_update_date, create_by, create_time, remark)
select 103, 103, 'student03', '陈思远', '00', 'student03@example.com', '13800000004', '0', '', password, '0', '0', pwd_update_date, 'admin', sysdate(), '学生角色演示账号3（软件工程242班）'
from sys_user where user_id = 1;
insert into sys_user (user_id, dept_id, user_name, nick_name, user_type, email, phonenumber, sex, avatar, password, status, del_flag, pwd_update_date, create_by, create_time, remark)
select 104, 103, 'student04', '赵雨桐', '00', 'student04@example.com', '13800000005', '1', '', password, '0', '0', pwd_update_date, 'admin', sysdate(), '学生角色演示账号4（软件工程242班）'
from sys_user where user_id = 1;
insert into sys_user (user_id, dept_id, user_name, nick_name, user_type, email, phonenumber, sex, avatar, password, status, del_flag, pwd_update_date, create_by, create_time, remark)
select 105, 103, 'student05', '周子涵', '00', 'student05@example.com', '13800000006', '0', '', password, '0', '0', pwd_update_date, 'admin', sysdate(), '学生角色演示账号5（软件工程242班）'
from sys_user where user_id = 1;
insert into sys_user (user_id, dept_id, user_name, nick_name, user_type, email, phonenumber, sex, avatar, password, status, del_flag, pwd_update_date, create_by, create_time, remark)
select 106, 103, 'teacher01', '刘老师', '00', 'teacher01@example.com', '13800000007', '0', '', password, '0', '0', pwd_update_date, 'admin', sysdate(), '设备管理员演示账号2（网络工程实验室负责人）'
from sys_user where user_id = 1;

insert into sys_user_role (user_id, role_id) values
(100, 102), (101, 101), (102, 102), (103, 102), (104, 102), (105, 102), (106, 101);

-- 设备管理员：拥有实验室管理目录下全部菜单和按钮
insert into sys_role_menu (role_id, menu_id)
select 101, menu_id from sys_menu where menu_id between 2000 and 2099;

-- 定时任务：借用逾期扫描（调用 ruoyi-quartz 模块 com.ruoyi.quartz.task.LabOverdueTask）
delete from sys_job where job_id = 100;
insert into sys_job (job_id, job_name, job_group, invoke_target, cron_expression, misfire_policy, concurrent, status, create_by, create_time, remark) values
(100, '实验室设备借用逾期扫描', 'DEFAULT', 'labOverdueTask.markOverdue()', '0 */5 * * * ?', '1', '1', '0', 'admin', sysdate(), '每5分钟扫描一次到期未归还的借用记录并标记为逾期');

-- 学生：设备分类/实验室信息（只读）、设备台账（只读）、预约申请（查/增/取消）、借用归还（只读）、维修报修（查/报修）、统计看板
insert into sys_role_menu (role_id, menu_id) values
(102, 2000),
(102, 2010), (102, 2011),
(102, 2020), (102, 2021),
(102, 2030), (102, 2031),
(102, 2040), (102, 2041), (102, 2042), (102, 2045),
(102, 2060), (102, 2061),
(102, 2070), (102, 2071), (102, 2072),
(102, 2080);

-- ---------------------------------------------------------------------
-- 六、真实感用户行为记录：登录日志（sys_logininfor）与操作日志（sys_oper_log）
-- 说明：id 区间 9001~9999 为演示日志，重复导入前先清理该区间，不影响系统运行时产生的真实日志
-- ---------------------------------------------------------------------
delete from sys_logininfor where info_id between 9000 and 9999;
delete from sys_oper_log where oper_id between 9000 and 9999;

insert into sys_logininfor (info_id, user_name, ipaddr, login_location, browser, os, status, msg, login_time) values
(9001, 'admin', '10.12.36.10', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-22 08:12:05'),
(9002, 'labadmin', '10.12.36.21', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-22 08:20:41'),
(9003, 'student01', '10.12.36.101', '河南省新乡市', 'Edge 131', 'Windows 11', '0', '登录成功', '2026-12-22 08:31:18'),
(9004, 'student05', '10.12.36.118', '河南省新乡市', 'Chrome 131', 'Windows 10', '0', '登录成功', '2026-12-22 08:42:09'),
(9005, 'student04', '10.12.36.112', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-22 08:50:33'),
(9006, 'student03', '10.12.36.109', '河南省新乡市', 'Edge 131', 'Windows 10', '0', '登录成功', '2026-12-22 10:51:02'),
(9007, 'labadmin', '10.12.36.21', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-23 08:15:27'),
(9008, 'student05', '10.12.36.118', '河南省新乡市', 'Chrome 131', 'Windows 10', '0', '登录成功', '2026-12-23 08:22:50'),
(9009, 'student03', '10.12.36.109', '河南省新乡市', 'Edge 131', 'Windows 10', '0', '登录成功', '2026-12-23 09:05:12'),
(9010, 'student04', '10.12.36.112', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-23 09:08:44'),
(9011, 'teacher01', '10.12.36.25', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-23 15:30:16'),
(9012, 'student04', '10.12.36.112', '河南省新乡市', 'Chrome 131', 'Windows 11', '1', '密码错误', '2026-12-23 15:52:03'),
(9013, 'student04', '10.12.36.112', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-23 15:52:29'),
(9014, 'labadmin', '10.12.36.21', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-24 08:18:05'),
(9015, 'student03', '10.12.36.109', '河南省新乡市', 'Edge 131', 'Windows 10', '0', '登录成功', '2026-12-24 08:40:22'),
(9016, 'student05', '10.12.36.118', '河南省新乡市', 'Chrome 131', 'Windows 10', '0', '登录成功', '2026-12-24 09:12:37'),
(9017, 'student01', '10.12.36.101', '河南省新乡市', 'Edge 131', 'Windows 11', '0', '登录成功', '2026-12-24 09:28:14'),
(9018, 'student01', '10.12.36.101', '河南省新乡市', 'Edge 131', 'Windows 11', '0', '登录成功', '2026-12-25 08:35:40'),
(9019, 'student05', '10.12.36.118', '河南省新乡市', 'Chrome 131', 'Windows 10', '0', '登录成功', '2026-12-25 08:48:19'),
(9020, 'student03', '10.12.36.109', '河南省新乡市', 'Edge 131', 'Windows 10', '0', '登录成功', '2026-12-25 09:02:55'),
(9021, 'labadmin', '10.12.36.21', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-26 08:20:30'),
(9022, 'student03', '10.12.36.109', '河南省新乡市', 'Edge 131', 'Windows 10', '0', '登录成功', '2026-12-26 09:55:21'),
(9023, 'student05', '10.12.36.118', '河南省新乡市', 'Chrome 131', 'Windows 10', '0', '登录成功', '2026-12-26 10:12:08'),
(9024, 'student01', '10.12.36.101', '河南省新乡市', 'Edge 131', 'Windows 11', '0', '登录成功', '2026-12-26 10:30:47'),
(9025, 'student04', '10.12.36.112', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-26 15:10:33'),
(9026, 'labadmin', '10.12.36.21', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-27 08:25:16'),
(9027, 'student01', '10.12.36.101', '河南省新乡市', 'Edge 131', 'Windows 11', '0', '登录成功', '2026-12-27 10:15:02'),
(9028, 'student05', '10.12.36.118', '河南省新乡市', 'Chrome 131', 'Windows 10', '0', '登录成功', '2026-12-27 11:42:18'),
(9029, 'student03', '10.12.36.109', '河南省新乡市', 'Edge 131', 'Windows 10', '0', '登录成功', '2026-12-27 14:05:41'),
(9030, 'teacher01', '10.12.36.25', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-27 15:40:09'),
(9031, 'student04', '10.12.36.112', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-28 08:32:10'),
(9032, 'student05', '10.12.36.118', '河南省新乡市', 'Chrome 131', 'Windows 10', '0', '登录成功', '2026-12-28 08:40:26'),
(9033, 'student01', '10.12.36.101', '河南省新乡市', 'Edge 131', 'Windows 11', '0', '登录成功', '2026-12-28 08:45:51'),
(9034, 'labadmin', '10.12.36.21', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-28 08:50:12'),
(9035, 'student03', '10.12.36.109', '河南省新乡市', 'Edge 131', 'Windows 10', '0', '登录成功', '2026-12-28 08:55:48'),
(9036, 'teacher01', '10.12.36.25', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-28 09:01:33'),
(9037, 'student02', '10.12.36.105', '河南省新乡市', 'Edge 131', 'Windows 11', '0', '登录成功', '2026-12-28 09:18:07'),
(9038, 'admin', '10.12.36.10', '河南省新乡市', 'Chrome 131', 'Windows 11', '0', '登录成功', '2026-12-28 09:30:22'),
(9039, 'student02', '10.12.36.105', '河南省新乡市', 'Edge 131', 'Windows 11', '1', '用户不存在/密码错误', '2026-12-28 09:42:11');

insert into sys_oper_log (oper_id, title, business_type, method, request_method, operator_type, oper_name, dept_name, oper_url, oper_ip, oper_location, oper_param, json_result, status, error_msg, oper_time, cost_time) values
(9001, '设备分类', 1, 'com.ruoyi.web.controller.lab.LabCategoryController.add()', 'POST', 1, 'admin', '研发部门', '/lab/category', '10.12.36.21', '河南省新乡市', '{"categoryName":"人工智能设备"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-21 09:12:30', 42),
(9002, '实验室信息', 1, 'com.ruoyi.web.controller.lab.LabLaboratoryController.add()', 'POST', 1, 'admin', '研发部门', '/lab/laboratory', '10.12.36.21', '河南省新乡市', '{"labName":"人工智能实验室","building":"实训楼A座","roomNo":"A-402"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-21 09:20:18', 38),
(9003, '设备台账', 1, 'com.ruoyi.web.controller.lab.LabEquipmentController.add()', 'POST', 1, 'admin', '研发部门', '/lab/equipment', '10.12.36.21', '河南省新乡市', '{"assetNo":"EQ-2026-0017","equipmentName":"GPU 计算服务器","labId":5}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-21 09:35:44', 57),
(9004, '设备预约', 1, 'com.ruoyi.web.controller.lab.LabReservationController.add()', 'POST', 1, 'student04', '研发部门', '/lab/reservation', '10.12.36.21', '河南省新乡市', '{"equipmentId":1,"useDate":"2026-12-22","startTime":"09:00","endTime":"12:00"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-21 14:00:05', 36),
(9005, '设备预约', 1, 'com.ruoyi.web.controller.lab.LabReservationController.add()', 'POST', 1, 'student05', '研发部门', '/lab/reservation', '10.12.36.21', '河南省新乡市', '{"equipmentId":12,"useDate":"2026-12-22","startTime":"14:00","endTime":"18:00"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-21 15:00:12', 31),
(9006, '预约审批', 2, 'com.ruoyi.web.controller.lab.LabReservationController.approve()', 'PUT', 1, 'labadmin', '研发部门', '/lab/reservation/approve', '10.12.36.21', '河南省新乡市', '{"reservationId":18,"status":"1"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-21 17:00:09', 48),
(9007, '预约审批', 2, 'com.ruoyi.web.controller.lab.LabReservationController.approve()', 'PUT', 1, 'labadmin', '研发部门', '/lab/reservation/approve', '10.12.36.21', '河南省新乡市', '{"reservationId":33,"status":"1"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-21 17:10:15', 40),
(9008, '设备分类', 3, 'com.ruoyi.web.controller.lab.LabCategoryController.remove()', 'DELETE', 1, 'admin', '研发部门', '/lab/category/999', '10.12.36.21', '河南省新乡市', '', '{"code":500,"msg":"操作失败：该分类下存在设备，无法删除"}', 1, '操作失败：该分类下存在设备，无法删除', '2026-12-22 08:15:02', 22),
(9009, '设备预约', 1, 'com.ruoyi.web.controller.lab.LabReservationController.add()', 'POST', 1, 'student05', '研发部门', '/lab/reservation', '10.12.36.21', '河南省新乡市', '{"equipmentId":4,"useDate":"2026-12-23","startTime":"08:00","endTime":"12:00"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-22 09:00:07', 29),
(9010, '设备预约', 1, 'com.ruoyi.web.controller.lab.LabReservationController.add()', 'POST', 1, 'student03', '研发部门', '/lab/reservation', '10.12.36.21', '河南省新乡市', '{"equipmentId":10,"useDate":"2026-12-23","startTime":"14:00","endTime":"18:00"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-22 11:10:21', 33),
(9011, '预约审批', 2, 'com.ruoyi.web.controller.lab.LabReservationController.approve()', 'PUT', 1, 'labadmin', '研发部门', '/lab/reservation/approve', '10.12.36.21', '河南省新乡市', '{"reservationId":19,"status":"1"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-22 10:30:11', 44),
(9012, '预约审批', 2, 'com.ruoyi.web.controller.lab.LabReservationController.approve()', 'PUT', 1, 'teacher01', '研发部门', '/lab/reservation/approve', '10.12.36.21', '河南省新乡市', '{"reservationId":20,"status":"1"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-22 15:20:36', 51),
(9013, '预约审批', 2, 'com.ruoyi.web.controller.lab.LabReservationController.approve()', 'PUT', 1, 'labadmin', '研发部门', '/lab/reservation/approve', '10.12.36.21', '河南省新乡市', '{"reservationId":21,"status":"2","rejectReason":"该时段设备已安排集中实验，请改约其他时段"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-22 16:30:05', 39),
(9014, '设备借用', 1, 'com.ruoyi.web.controller.lab.LabBorrowController.borrow()', 'POST', 1, 'labadmin', '研发部门', '/lab/borrow', '10.12.36.21', '河南省新乡市', '{"reservationId":18,"returnCheck":""}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-22 09:05:12', 63),
(9015, '设备归还', 2, 'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()', 'PUT', 1, 'labadmin', '研发部门', '/lab/borrow/return', '10.12.36.21', '河南省新乡市', '{"borrowId":8,"returnCheck":"外观完好，配件齐全"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-22 11:50:08', 58),
(9016, '设备归还', 2, 'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()', 'PUT', 1, 'labadmin', '研发部门', '/lab/borrow/return', '10.12.36.21', '河南省新乡市', '{"borrowId":21,"returnCheck":"外观完好，数据线齐全"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-22 17:45:20', 55),
(9017, '设备借用', 1, 'com.ruoyi.web.controller.lab.LabBorrowController.borrow()', 'POST', 1, 'labadmin', '研发部门', '/lab/borrow', '10.12.36.21', '河南省新乡市', '{"reservationId":19,"returnCheck":""}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-23 08:05:06', 61),
(9018, '设备归还', 2, 'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()', 'PUT', 1, 'labadmin', '研发部门', '/lab/borrow/return', '10.12.36.21', '河南省新乡市', '{"borrowId":9,"returnCheck":"探头、电源线齐全，运行正常"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-23 11:55:14', 52),
(9019, '设备借用', 1, 'com.ruoyi.web.controller.lab.LabBorrowController.borrow()', 'POST', 1, 'labadmin', '研发部门', '/lab/borrow', '10.12.36.21', '河南省新乡市', '{"reservationId":20,"returnCheck":""}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-23 14:05:03', 60),
(9020, '设备归还', 2, 'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()', 'PUT', 1, 'labadmin', '研发部门', '/lab/borrow/return', '10.12.36.21', '河南省新乡市', '{"borrowId":10,"returnCheck":"外观完好，配件齐全"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-23 17:45:11', 56),
(9021, '预约审批', 2, 'com.ruoyi.web.controller.lab.LabReservationController.approve()', 'PUT', 1, 'teacher01', '研发部门', '/lab/reservation/approve', '10.12.36.21', '河南省新乡市', '{"reservationId":15,"status":"1"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-23 16:00:08', 46),
(9022, '设备借用', 1, 'com.ruoyi.web.controller.lab.LabBorrowController.borrow()', 'POST', 1, 'labadmin', '研发部门', '/lab/borrow', '10.12.36.21', '河南省新乡市', '{"reservationId":15,"returnCheck":""}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-24 09:10:04', 66),
(9023, '设备借用', 1, 'com.ruoyi.web.controller.lab.LabBorrowController.borrow()', 'POST', 1, 'labadmin', '研发部门', '/lab/borrow', '10.12.36.21', '河南省新乡市', '{"reservationId":22,"returnCheck":""}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-24 08:05:20', 59),
(9024, '设备归还', 2, 'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()', 'PUT', 1, 'labadmin', '研发部门', '/lab/borrow/return', '10.12.36.21', '河南省新乡市', '{"borrowId":11,"returnCheck":"完好，已清点表笔"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-24 11:50:33', 50),
(9025, '设备归还', 2, 'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()', 'PUT', 1, 'labadmin', '研发部门', '/lab/borrow/return', '10.12.36.21', '河南省新乡市', '{"borrowId":12,"returnCheck":"开发板及仿真器齐全，完好"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-24 17:35:11', 54),
(9026, '设备预约', 2, 'com.ruoyi.web.controller.lab.LabReservationController.cancel()', 'PUT', 1, 'student04', '研发部门', '/lab/reservation/cancel/24', '10.12.36.21', '河南省新乡市', '', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-23 16:20:45', 27),
(9027, '设备借用', 1, 'com.ruoyi.web.controller.lab.LabBorrowController.borrow()', 'POST', 1, 'labadmin', '研发部门', '/lab/borrow', '10.12.36.21', '河南省新乡市', '{"reservationId":25,"returnCheck":""}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-25 09:05:02', 64),
(9028, '设备归还', 2, 'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()', 'PUT', 1, 'labadmin', '研发部门', '/lab/borrow/return', '10.12.36.21', '河南省新乡市', '{"borrowId":13,"returnCheck":"外观完好，配件齐全"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-25 11:55:09', 49),
(9029, '设备借用', 1, 'com.ruoyi.web.controller.lab.LabBorrowController.borrow()', 'POST', 1, 'labadmin', '研发部门', '/lab/borrow', '10.12.36.21', '河南省新乡市', '{"reservationId":14,"returnCheck":""}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-27 09:05:19', 62),
(9030, '设备报修', 1, 'com.ruoyi.web.controller.lab.LabRepairController.add()', 'POST', 1, 'labadmin', '研发部门', '/lab/repair', '10.12.36.21', '河南省新乡市', '{"equipmentId":23,"faultDesc":"实验箱上电无反应，电源指示灯不亮"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-27 14:20:10', 45),
(9031, '设备报修', 2, 'com.ruoyi.web.controller.lab.LabRepairController.handle()', 'PUT', 1, 'labadmin', '研发部门', '/lab/repair/handle', '10.12.36.21', '河南省新乡市', '{"repairId":5,"status":"1","repairUser":"外修-孙工"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-27 16:05:38', 41),
(9032, '预约审批', 2, 'com.ruoyi.web.controller.lab.LabReservationController.approve()', 'PUT', 1, 'labadmin', '研发部门', '/lab/reservation/approve', '10.12.36.21', '河南省新乡市', '{"reservationId":14,"status":"1"}', '{"code":500,"msg":"审批失败：该预约已处理，请勿重复审批"}', 1, '审批失败：该预约已处理，请勿重复审批', '2026-12-27 16:22:17', 19),
(9033, '设备借用', 1, 'com.ruoyi.web.controller.lab.LabBorrowController.borrow()', 'POST', 1, 'labadmin', '研发部门', '/lab/borrow', '10.12.36.21', '河南省新乡市', '{"reservationId":28}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-26 09:05:14', 61),
(9034, '设备归还', 2, 'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()', 'PUT', 1, 'labadmin', '研发部门', '/lab/borrow/return', '10.12.36.21', '河南省新乡市', '{"borrowId":16,"returnCheck":"机身外观完好，电源适配器齐全"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-26 11:50:22', 53),
(9035, '预约审批', 2, 'com.ruoyi.web.controller.lab.LabReservationController.approve()', 'PUT', 1, 'teacher01', '研发部门', '/lab/reservation/approve', '10.12.36.21', '河南省新乡市', '{"reservationId":16,"status":"1"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-27 17:30:04', 47),
(9036, '设备台账', 2, 'com.ruoyi.web.controller.lab.LabEquipmentController.edit()', 'PUT', 1, 'admin', '研发部门', '/lab/equipment', '10.12.36.21', '河南省新乡市', '{"equipmentId":17,"keeper":"王老师","model":"浪潮 NF5468M6（8×A100）"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-27 18:02:26', 43),
(9037, '预约审批', 2, 'com.ruoyi.web.controller.lab.LabReservationController.approve()', 'PUT', 1, 'labadmin', '研发部门', '/lab/reservation/approve', '10.12.36.21', '河南省新乡市', '{"reservationId":17,"status":"1"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-28 09:15:21', 45),
(9038, '设备借用', 1, 'com.ruoyi.web.controller.lab.LabBorrowController.borrow()', 'POST', 1, 'labadmin', '研发部门', '/lab/borrow', '10.12.36.21', '河南省新乡市', '{"reservationId":34}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-28 08:05:17', 60),
(9039, '设备归还', 2, 'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()', 'PUT', 1, 'labadmin', '研发部门', '/lab/borrow/return', '10.12.36.21', '河南省新乡市', '{"borrowId":22,"returnCheck":"开发板及仿真器齐全，完好"}', '{"code":200,"msg":"操作成功"}', 0, '', '2026-12-28 11:50:26', 52),
(9040, '设备台账', 5, 'com.ruoyi.web.controller.lab.LabEquipmentController.export()', 'POST', 1, 'labadmin', '研发部门', '/lab/equipment/export', '10.12.36.21', '河南省新乡市', '{"labId":5}', '{"code":200}', 0, '', '2026-12-28 09:52:41', 128),
(9041, '设备台账', 5, 'com.ruoyi.web.controller.lab.LabReservationController.export()', 'POST', 1, 'teacher01', '研发部门', '/lab/reservation/export', '10.12.36.21', '河南省新乡市', '{"status":"0"}', '{"code":200}', 0, '', '2026-12-28 09:58:03', 96);

-- ---------------------------------------------------------------------
-- 七、演示环境配置：关闭登录验证码，开放账号自助注册（正式环境请按安全要求调整）
-- ---------------------------------------------------------------------
update sys_config set config_value = 'false' where config_key = 'sys.account.captchaEnabled';
update sys_config set config_value = 'true' where config_key = 'sys.account.registerUser';
