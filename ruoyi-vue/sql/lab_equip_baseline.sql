-- MySQL dump 10.13  Distrib 8.4.0, for Win64 (x86_64)
--
-- Host: localhost    Database: lab_equip
-- ------------------------------------------------------
-- Server version	8.4.0

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `lab_equip`
--

/*!40000 DROP DATABASE IF EXISTS `lab_equip`*/;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `lab_equip` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `lab_equip`;

--
-- Table structure for table `gen_table`
--

DROP TABLE IF EXISTS `gen_table`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gen_table` (
  `table_id` bigint NOT NULL AUTO_INCREMENT COMMENT '编号',
  `table_name` varchar(200) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '表名称',
  `table_comment` varchar(500) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '表描述',
  `sub_table_name` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '关联子表的表名',
  `sub_table_fk_name` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '子表关联的外键名',
  `class_name` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '实体类名称',
  `tpl_category` varchar(200) COLLATE utf8mb4_general_ci DEFAULT 'crud' COMMENT '使用的模板（crud单表操作 tree树表操作）',
  `tpl_web_type` varchar(30) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '前端模板类型（element-ui模版 element-plus模版）',
  `package_name` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '生成包路径',
  `module_name` varchar(30) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '生成模块名',
  `business_name` varchar(30) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '生成业务名',
  `function_name` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '生成功能名',
  `function_author` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '生成功能作者',
  `form_col_num` int DEFAULT '1' COMMENT '表单布局（单列 双列 三列）',
  `gen_type` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '生成代码方式（0zip压缩包 1自定义路径）',
  `gen_path` varchar(200) COLLATE utf8mb4_general_ci DEFAULT '/' COMMENT '生成路径（不填默认项目路径）',
  `options` varchar(1000) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '其它生成选项',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`table_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='代码生成业务表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `gen_table`
--

LOCK TABLES `gen_table` WRITE;
/*!40000 ALTER TABLE `gen_table` DISABLE KEYS */;
/*!40000 ALTER TABLE `gen_table` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `gen_table_column`
--

DROP TABLE IF EXISTS `gen_table_column`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `gen_table_column` (
  `column_id` bigint NOT NULL AUTO_INCREMENT COMMENT '编号',
  `table_id` bigint DEFAULT NULL COMMENT '归属表编号',
  `column_name` varchar(200) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '列名称',
  `column_comment` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '列描述',
  `column_type` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '列类型',
  `java_type` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'JAVA类型',
  `java_field` varchar(200) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'JAVA字段名',
  `is_pk` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否主键（1是）',
  `is_increment` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否自增（1是）',
  `is_required` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否必填（1是）',
  `is_insert` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否为插入字段（1是）',
  `is_edit` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否编辑字段（1是）',
  `is_list` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否列表字段（1是）',
  `is_query` char(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否查询字段（1是）',
  `query_type` varchar(200) COLLATE utf8mb4_general_ci DEFAULT 'EQ' COMMENT '查询方式（等于、不等于、大于、小于、范围）',
  `html_type` varchar(200) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '显示类型（文本框、文本域、下拉框、复选框、单选框、日期控件）',
  `dict_type` varchar(200) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '字典类型',
  `sort` int DEFAULT NULL COMMENT '排序',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`column_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='代码生成业务表字段';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `gen_table_column`
--

LOCK TABLES `gen_table_column` WRITE;
/*!40000 ALTER TABLE `gen_table_column` DISABLE KEYS */;
/*!40000 ALTER TABLE `gen_table_column` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `lab_borrow_record`
--

DROP TABLE IF EXISTS `lab_borrow_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lab_borrow_record` (
  `borrow_id` bigint NOT NULL AUTO_INCREMENT COMMENT '借用记录ID',
  `borrow_no` varchar(32) COLLATE utf8mb4_general_ci NOT NULL COMMENT '借用单号',
  `reservation_id` bigint DEFAULT NULL COMMENT '关联预约ID',
  `equipment_id` bigint NOT NULL COMMENT '设备ID',
  `borrower_id` bigint NOT NULL COMMENT '借用人用户ID',
  `borrower_name` varchar(30) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '借用人姓名',
  `borrow_time` datetime NOT NULL COMMENT '借出时间',
  `due_time` datetime NOT NULL COMMENT '应归还时间',
  `return_time` datetime DEFAULT NULL COMMENT '实际归还时间',
  `return_check` varchar(255) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '归还验收情况',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '借用状态（0借用中 1已归还 2逾期）',
  `del_flag` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`borrow_id`),
  UNIQUE KEY `uk_borrow_no` (`borrow_no`),
  KEY `idx_borrow_equipment` (`equipment_id`),
  KEY `idx_borrow_borrower` (`borrower_id`),
  KEY `idx_borrow_reservation` (`reservation_id`),
  KEY `idx_borrow_status_due` (`status`,`due_time`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='设备借用归还记录表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `lab_borrow_record`
--

LOCK TABLES `lab_borrow_record` WRITE;
/*!40000 ALTER TABLE `lab_borrow_record` DISABLE KEYS */;
INSERT INTO `lab_borrow_record` VALUES (1,'BR202612260001',1,2,100,'李同学','2026-12-26 09:10:00','2026-12-30 18:00:00',NULL,'','0','0','labadmin','2026-12-26 09:10:00','',NULL,''),(2,'BR202612200001',2,3,100,'李同学','2026-12-20 10:00:00','2026-12-27 18:00:00',NULL,'','2','0','labadmin','2026-12-20 10:00:00','',NULL,'已超期未归还，系统自动标记逾期'),(3,'BR202612100001',3,1,100,'李同学','2026-12-10 09:10:00','2026-12-12 18:00:00','2026-12-12 16:30:00','外观完好，配件齐全','1','0','labadmin','2026-12-10 09:10:00','',NULL,''),(4,'BR202612150001',4,12,100,'李同学','2026-12-15 09:05:00','2026-12-17 18:00:00','2026-12-17 17:00:00','外观完好，数据线齐全','1','0','labadmin','2026-12-15 09:05:00','',NULL,''),(5,'BR202612220001',5,6,100,'李同学','2026-12-22 14:05:00','2026-12-23 18:00:00','2026-12-23 17:20:00','完好，已清点配件','1','0','labadmin','2026-12-22 14:05:00','',NULL,''),(6,'BR202612270001',14,18,103,'陈思远','2026-12-27 09:05:00','2026-12-31 18:00:00',NULL,'','0','0','labadmin','2026-12-27 09:05:00','',NULL,''),(7,'BR202612240001',15,21,105,'周子涵','2026-12-24 09:10:00','2026-12-26 18:00:00',NULL,'','2','0','labadmin','2026-12-24 09:10:00','',NULL,'到期未归还，系统自动标记逾期'),(8,'BR202612220002',18,1,104,'赵雨桐','2026-12-22 09:05:00','2026-12-22 18:00:00','2026-12-22 11:50:00','外观完好，配件齐全','1','0','labadmin','2026-12-22 09:05:00','',NULL,''),(9,'BR202612230001',19,4,105,'周子涵','2026-12-23 08:05:00','2026-12-23 18:00:00','2026-12-23 11:55:00','探头、电源线齐全，运行正常','1','0','labadmin','2026-12-23 08:05:00','',NULL,''),(10,'BR202612230002',20,10,103,'陈思远','2026-12-23 14:05:00','2026-12-23 18:00:00','2026-12-23 17:45:00','外观完好，配件齐全','1','0','labadmin','2026-12-23 14:05:00','',NULL,''),(11,'BR202612240002',22,15,105,'周子涵','2026-12-24 08:05:00','2026-12-24 18:00:00','2026-12-24 11:50:00','完好，已清点表笔','1','0','labadmin','2026-12-24 08:05:00','',NULL,''),(12,'BR202612240003',23,6,103,'陈思远','2026-12-24 14:05:00','2026-12-24 18:00:00','2026-12-24 17:35:00','开发板及仿真器齐全，完好','1','0','labadmin','2026-12-24 14:05:00','',NULL,''),(13,'BR202612250001',25,13,103,'陈思远','2026-12-25 09:05:00','2026-12-25 18:00:00','2026-12-25 11:55:00','外观完好，配件齐全','1','0','labadmin','2026-12-25 09:05:00','',NULL,''),(14,'BR202612250002',26,7,105,'周子涵','2026-12-25 14:05:00','2026-12-25 18:00:00','2026-12-25 17:40:00','开发板及仿真器齐全，完好','1','0','labadmin','2026-12-25 14:05:00','',NULL,''),(15,'BR202612250003',27,10,105,'周子涵','2026-12-25 09:05:00','2026-12-25 18:00:00','2026-12-25 11:45:00','外观完好，配件齐全','1','0','labadmin','2026-12-25 09:05:00','',NULL,''),(16,'BR202612260002',28,16,104,'赵雨桐','2026-12-26 09:05:00','2026-12-26 18:00:00','2026-12-26 11:50:00','机身外观完好，电源适配器齐全','1','0','labadmin','2026-12-26 09:05:00','',NULL,''),(17,'BR202612260003',29,1,105,'周子涵','2026-12-26 14:05:00','2026-12-26 18:00:00','2026-12-26 17:50:00','外观完好，配件齐全','1','0','labadmin','2026-12-26 14:05:00','',NULL,''),(18,'BR202612260004',30,12,103,'陈思远','2026-12-26 14:05:00','2026-12-26 18:00:00','2026-12-26 17:40:00','外观完好，数据线齐全','1','0','labadmin','2026-12-26 14:05:00','',NULL,''),(19,'BR202612270002',31,15,103,'陈思远','2026-12-27 08:05:00','2026-12-27 18:00:00','2026-12-27 11:50:00','完好，已清点表笔','1','0','labadmin','2026-12-27 08:05:00','',NULL,''),(20,'BR202612270003',32,9,105,'周子涵','2026-12-27 14:05:00','2026-12-27 18:00:00','2026-12-27 17:35:00','仪器外观完好，防风罩齐全','1','0','labadmin','2026-12-27 14:05:00','',NULL,''),(21,'BR202612220003',33,12,105,'周子涵','2026-12-22 14:05:00','2026-12-22 18:00:00','2026-12-22 17:45:00','外观完好，数据线齐全','1','0','labadmin','2026-12-22 14:05:00','',NULL,''),(22,'BR202612280001',34,6,104,'赵雨桐','2026-12-28 08:05:00','2026-12-28 18:00:00','2026-12-28 11:50:00','开发板及仿真器齐全，完好','1','0','labadmin','2026-12-28 08:05:00','',NULL,'');
/*!40000 ALTER TABLE `lab_borrow_record` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `lab_category`
--

DROP TABLE IF EXISTS `lab_category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lab_category` (
  `category_id` bigint NOT NULL AUTO_INCREMENT COMMENT '设备分类ID',
  `category_name` varchar(50) COLLATE utf8mb4_general_ci NOT NULL COMMENT '分类名称',
  `order_num` int DEFAULT '0' COMMENT '显示顺序',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '状态（0正常 1停用）',
  `del_flag` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`category_id`),
  KEY `idx_category_name` (`category_name`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='实验室设备分类表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `lab_category`
--

LOCK TABLES `lab_category` WRITE;
/*!40000 ALTER TABLE `lab_category` DISABLE KEYS */;
INSERT INTO `lab_category` VALUES (1,'分析仪器',1,'0','0','admin','2026-12-20 09:00:00','',NULL,'光谱、色谱、天平类精密分析设备'),(2,'计算机设备',2,'0','0','admin','2026-12-20 09:00:00','',NULL,'工作站、服务器、笔记本、开发板'),(3,'电子测量仪器',3,'0','0','admin','2026-12-20 09:00:00','',NULL,'示波器、万用表、逻辑分析仪'),(4,'网络设备',4,'0','0','admin','2026-12-20 09:00:00','',NULL,'交换机、路由器、无线控制器'),(5,'办公与多媒体',5,'0','0','admin','2026-12-20 09:00:00','',NULL,'投影仪、打印机等公共设备');
/*!40000 ALTER TABLE `lab_category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `lab_equipment`
--

DROP TABLE IF EXISTS `lab_equipment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lab_equipment` (
  `equipment_id` bigint NOT NULL AUTO_INCREMENT COMMENT '设备ID',
  `asset_no` varchar(40) COLLATE utf8mb4_general_ci NOT NULL COMMENT '资产编号',
  `equipment_name` varchar(80) COLLATE utf8mb4_general_ci NOT NULL COMMENT '设备名称',
  `category_id` bigint NOT NULL COMMENT '设备分类ID',
  `model` varchar(80) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '规格型号',
  `lab_id` bigint NOT NULL COMMENT '所属实验室ID',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '设备状态（0在库 1已预约 2借出 3维修中 4报废）',
  `price` decimal(10,2) DEFAULT '0.00' COMMENT '采购单价（元）',
  `purchase_date` date DEFAULT NULL COMMENT '采购日期',
  `keeper` varchar(30) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '保管人',
  `del_flag` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`equipment_id`),
  UNIQUE KEY `uk_asset_no` (`asset_no`),
  KEY `idx_equipment_category` (`category_id`),
  KEY `idx_equipment_lab` (`lab_id`),
  KEY `idx_equipment_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='实验室设备台账表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `lab_equipment`
--

LOCK TABLES `lab_equipment` WRITE;
/*!40000 ALTER TABLE `lab_equipment` DISABLE KEYS */;
INSERT INTO `lab_equipment` VALUES (1,'EQ-2026-0001','高性能图形工作站',2,'Dell Precision 7960',1,'0',26800.00,'2025-09-01','王老师','0','admin','2026-12-20 09:10:00','',NULL,'用于深度学习与三维渲染实验'),(2,'EQ-2026-0002','高性能图形工作站',2,'Dell Precision 7960',1,'2',26800.00,'2025-09-01','王老师','0','admin','2026-12-20 09:10:00','',NULL,'用于深度学习与三维渲染实验'),(3,'EQ-2026-0003','24口千兆交换机',4,'H3C S5130S-28S',3,'2',3200.00,'2024-03-15','刘老师','0','admin','2026-12-20 09:10:00','',NULL,'支持 VLAN 与端口镜像'),(4,'EQ-2026-0004','数字示波器',3,'Tektronix TBS1102C',4,'0',6800.00,'2024-06-20','陈老师','0','admin','2026-12-20 09:10:00','',NULL,'双通道 100MHz'),(5,'EQ-2026-0005','数字示波器',3,'Tektronix TBS1102C',4,'1',6800.00,'2024-06-20','陈老师','0','admin','2026-12-20 09:10:00','',NULL,'双通道 100MHz'),(6,'EQ-2026-0006','STM32 开发板',2,'正点原子探索者 STM32F407',2,'0',498.00,'2025-02-28','王老师','0','admin','2026-12-20 09:10:00','',NULL,'配套仿真器与教材'),(7,'EQ-2026-0007','STM32 开发板',2,'正点原子探索者 STM32F407',2,'0',498.00,'2025-02-28','王老师','0','admin','2026-12-20 09:10:00','',NULL,'配套仿真器与教材'),(8,'EQ-2026-0008','频谱分析仪',1,'Rigol DSA815',4,'3',15800.00,'2023-11-10','陈老师','0','admin','2026-12-20 09:10:00','',NULL,'9kHz-1.5GHz'),(9,'EQ-2026-0009','电子分析天平',1,'Sartorius BSA224S',4,'0',8600.00,'2024-01-08','陈老师','0','admin','2026-12-20 09:10:00','',NULL,'精度 0.1mg'),(10,'EQ-2026-0010','机架式服务器',4,'Dell PowerEdge R750',3,'0',42000.00,'2025-05-20','刘老师','0','admin','2026-12-20 09:10:00','',NULL,'虚拟化实验平台'),(11,'EQ-2026-0011','工程投影仪',5,'Epson CB-2155W',1,'3',9800.00,'2023-08-18','王老师','0','admin','2026-12-20 09:10:00','',NULL,'吊装于实验室前墙'),(12,'EQ-2026-0012','逻辑分析仪',3,'Saleae Logic Pro 16',2,'0',4200.00,'2025-04-12','王老师','0','admin','2026-12-20 09:10:00','',NULL,'16 通道'),(13,'EQ-2026-0013','企业级路由器',4,'Huawei AR6140',3,'0',7600.00,'2024-09-01','刘老师','0','admin','2026-12-20 09:10:00','',NULL,'支持 BGP/OSPF 实验'),(14,'EQ-2026-0014','激光打印机',5,'HP M405dn',1,'4',2600.00,'2019-10-01','王老师','0','admin','2026-12-20 09:10:00','',NULL,'已超过使用年限，待报废'),(15,'EQ-2026-0015','数字万用表',3,'Fluke 17B+',4,'0',620.00,'2025-03-10','陈老师','0','admin','2026-12-20 09:10:00','',NULL,'基础测量工具'),(16,'EQ-2026-0016','移动图形工作站',2,'ThinkPad P16v',1,'0',17500.00,'2025-08-25','王老师','0','admin','2026-12-20 09:10:00','',NULL,'演示与答辩用机'),(17,'EQ-2026-0017','GPU 计算服务器',2,'浪潮 NF5468M6（8×A100）',5,'1',168000.00,'2025-06-15','王老师','0','admin','2026-12-20 09:10:00','',NULL,'深度学习训练集群节点'),(18,'EQ-2026-0018','VR 一体机',2,'Pico 4 Enterprise',5,'2',4999.00,'2025-09-10','王老师','0','admin','2026-12-20 09:10:00','',NULL,'虚拟仿真实验设备，含手柄套装'),(19,'EQ-2026-0019','高精度数字示波器',3,'Rigol MSO5074',4,'1',12800.00,'2025-04-08','陈老师','0','admin','2026-12-20 09:10:00','',NULL,'四通道 500MHz，带逻辑分析选件'),(20,'EQ-2026-0020','函数信号发生器',3,'普源 DG1022Z',4,'0',1850.00,'2025-04-08','陈老师','0','admin','2026-12-20 09:10:00','',NULL,'双通道 25MHz'),(21,'EQ-2026-0021','万兆核心交换机',4,'H3C S6520X-30QC',3,'2',12600.00,'2024-12-01','刘老师','0','admin','2026-12-20 09:10:00','',NULL,'支持 10G 上行与堆叠'),(22,'EQ-2026-0022','无线控制器',4,'Huawei AC6605',3,'0',6800.00,'2024-09-01','刘老师','0','admin','2026-12-20 09:10:00','',NULL,'管理实验室 AP 组网'),(23,'EQ-2026-0023','嵌入式实验箱',2,'华清远见 FS4412',2,'3',2600.00,'2024-02-20','王老师','0','admin','2026-12-20 09:10:00','',NULL,'配套 Cortex-A9 核心板'),(24,'EQ-2026-0024','紫外可见分光光度计',1,'岛津 UV-2600i',4,'0',32000.00,'2023-05-12','陈老师','0','admin','2026-12-20 09:10:00','',NULL,'波长范围 190-900nm'),(25,'EQ-2026-0025','高性能计算节点',2,'华为 TaiShan 200',5,'4',56000.00,'2018-06-01','王老师','0','admin','2026-12-20 09:10:00','',NULL,'已过保修期且维修成本过高，已报废'),(26,'EQ-2026-0026','激光投影仪',5,'Epson CB-2265U',5,'0',11200.00,'2025-10-01','王老师','0','admin','2026-12-20 09:10:00','',NULL,'超短焦，支持无线投屏'),(27,'EQ-2026-0027','物联网综合实验箱',2,'新大陆 NLE-ISE200',6,'0',4300.00,'2025-03-18','郭老师','0','admin','2026-12-20 09:10:00','',NULL,'含 ZigBee/蓝牙/LoRa 模块'),(28,'EQ-2026-0028','数字示波器',3,'Tektronix TBS1102C',6,'0',6800.00,'2024-06-20','郭老师','0','admin','2026-12-20 09:10:00','',NULL,'双通道 100MHz'),(29,'EQ-2026-0029','3D 打印机',5,'创想三维 CR-5 Pro',6,'0',3800.00,'2025-07-02','郭老师','0','admin','2026-12-20 09:10:00','',NULL,'用于创客实验外壳制作'),(30,'EQ-2026-0030','智能家居实训沙盘',2,'海尔智慧家居套件',6,'0',9600.00,'2025-08-15','郭老师','0','admin','2026-12-20 09:10:00','',NULL,'含智能门锁、灯光与安防联动模块');
/*!40000 ALTER TABLE `lab_equipment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `lab_laboratory`
--

DROP TABLE IF EXISTS `lab_laboratory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lab_laboratory` (
  `lab_id` bigint NOT NULL AUTO_INCREMENT COMMENT '实验室ID',
  `lab_name` varchar(60) COLLATE utf8mb4_general_ci NOT NULL COMMENT '实验室名称',
  `building` varchar(30) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '所在楼宇',
  `room_no` varchar(20) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '房间号',
  `manager` varchar(30) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '实验室负责人',
  `phone` varchar(20) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '联系电话',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '状态（0开放 1停用）',
  `del_flag` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`lab_id`),
  KEY `idx_lab_name` (`lab_name`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='实验室信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `lab_laboratory`
--

LOCK TABLES `lab_laboratory` WRITE;
/*!40000 ALTER TABLE `lab_laboratory` DISABLE KEYS */;
INSERT INTO `lab_laboratory` VALUES (1,'计算机基础实验室','实训楼A座','A-301','王老师','0373-3691001','0','0','admin','2026-12-20 09:05:00','',NULL,'承担程序设计、图形图像类实验'),(2,'嵌入式系统实验室','实训楼A座','A-305','王老师','0373-3691002','0','0','admin','2026-12-20 09:05:00','',NULL,'承担单片机、嵌入式系统实验'),(3,'网络工程实验室','实训楼B座','B-201','刘老师','0373-3691003','0','0','admin','2026-12-20 09:05:00','',NULL,'承担计算机网络、组网类实验'),(4,'电子技术实验室','实训楼B座','B-105','陈老师','0373-3691004','0','0','admin','2026-12-20 09:05:00','',NULL,'承担模拟电路、数字电路实验'),(5,'人工智能实验室','实训楼A座','A-402','王老师','0373-3691005','0','0','admin','2026-12-20 09:05:00','',NULL,'承担机器学习、计算机视觉与虚拟仿真实验'),(6,'物联网技术实验室','实训楼C座','C-208','郭老师','0373-3691006','0','0','admin','2026-12-20 09:05:00','',NULL,'承担传感器、无线传感网与智能家居实验');
/*!40000 ALTER TABLE `lab_laboratory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `lab_repair_record`
--

DROP TABLE IF EXISTS `lab_repair_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lab_repair_record` (
  `repair_id` bigint NOT NULL AUTO_INCREMENT COMMENT '报修ID',
  `repair_no` varchar(32) COLLATE utf8mb4_general_ci NOT NULL COMMENT '报修单号',
  `equipment_id` bigint NOT NULL COMMENT '设备ID',
  `reporter_id` bigint NOT NULL COMMENT '报修人用户ID',
  `reporter_name` varchar(30) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '报修人姓名',
  `fault_desc` varchar(500) COLLATE utf8mb4_general_ci NOT NULL COMMENT '故障描述',
  `report_time` datetime NOT NULL COMMENT '报修时间',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '报修状态（0待处理 1维修中 2已完成）',
  `repair_user` varchar(30) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '维修人',
  `repair_result` varchar(500) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '维修结果',
  `finish_time` datetime DEFAULT NULL COMMENT '完成时间',
  `del_flag` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`repair_id`),
  UNIQUE KEY `uk_repair_no` (`repair_no`),
  KEY `idx_repair_equipment` (`equipment_id`),
  KEY `idx_repair_equipment_status` (`equipment_id`,`status`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='设备维修报修记录表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `lab_repair_record`
--

LOCK TABLES `lab_repair_record` WRITE;
/*!40000 ALTER TABLE `lab_repair_record` DISABLE KEYS */;
INSERT INTO `lab_repair_record` VALUES (1,'RP202612240001',8,101,'王老师','开机后屏幕无显示，风扇运转正常，疑似主板或显示模块故障','2026-12-24 10:15:00','1','外修-张工','',NULL,'0','labadmin','2026-12-24 10:15:00','',NULL,'已联系厂家送修'),(2,'RP202612270001',11,101,'王老师','投影画面偏色并伴有雪花点，怀疑 HDMI 线缆或光机老化','2026-12-27 09:30:00','0','','',NULL,'0','labadmin','2026-12-27 09:30:00','',NULL,''),(3,'RP202612050001',4,100,'李同学','通道2探头接触不良，波形抖动明显','2026-12-05 14:00:00','2','校内维修-李工','更换通道2 BNC 接口并校准，测试正常','2026-12-07 16:00:00','0','student01','2026-12-05 14:00:00','',NULL,''),(4,'RP202611200001',16,101,'王老师','电池无法充电，拔掉电源后立即关机','2026-11-20 11:20:00','2','外修-赵工','更换电池模组并检测充电电路，恢复正常','2026-11-25 15:30:00','0','labadmin','2026-11-20 11:20:00','',NULL,''),(5,'RP202612270002',23,101,'王老师','实验箱上电无反应，电源指示灯不亮，疑似电源模块损坏','2026-12-27 14:20:00','1','外修-孙工','',NULL,'0','labadmin','2026-12-27 14:20:00','',NULL,''),(6,'RP202612120001',16,104,'赵雨桐','触控板偶发失灵，光标漂移','2026-12-12 10:10:00','2','校内维修-李工','重新安装触控板排线并更新驱动，测试正常','2026-12-13 15:20:00','0','student04','2026-12-12 10:10:00','',NULL,''),(7,'RP202612180001',10,105,'周子涵','服务器 BMC 管理口无法登录','2026-12-18 09:40:00','2','外修-张工','重置 BMC 固件并重新配置管理地址','2026-12-19 11:10:00','0','labadmin','2026-12-18 09:40:00','',NULL,''),(8,'RP202612220001',9,103,'陈思远','天平显示屏数值跳动，无法稳定归零','2026-12-22 15:10:00','2','校内维修-李工','清洁传感器并重新校准，误差符合要求','2026-12-23 10:30:00','0','student03','2026-12-22 15:15:00','',NULL,''),(9,'RP202612260001',12,104,'赵雨桐','通道 8 采集数据异常','2026-12-26 15:30:00','2','校内维修-李工','重新焊接排针并更换采集排线','2026-12-27 10:00:00','0','student04','2026-12-26 15:35:00','',NULL,'');
/*!40000 ALTER TABLE `lab_repair_record` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `lab_reservation`
--

DROP TABLE IF EXISTS `lab_reservation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lab_reservation` (
  `reservation_id` bigint NOT NULL AUTO_INCREMENT COMMENT '预约ID',
  `reservation_no` varchar(32) COLLATE utf8mb4_general_ci NOT NULL COMMENT '预约单号',
  `equipment_id` bigint NOT NULL COMMENT '设备ID',
  `applicant_id` bigint NOT NULL COMMENT '申请人用户ID',
  `applicant_name` varchar(30) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '申请人姓名',
  `use_date` date NOT NULL COMMENT '预约使用日期',
  `start_time` varchar(5) COLLATE utf8mb4_general_ci NOT NULL COMMENT '开始时段（HH:mm）',
  `end_time` varchar(5) COLLATE utf8mb4_general_ci NOT NULL COMMENT '结束时段（HH:mm）',
  `purpose` varchar(255) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '使用事由',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '预约状态（0待审批 1已通过 2已驳回 3已取消 4已完成）',
  `approver_id` bigint DEFAULT NULL COMMENT '审批人用户ID',
  `approver_name` varchar(30) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '审批人姓名',
  `approve_time` datetime DEFAULT NULL COMMENT '审批时间',
  `reject_reason` varchar(255) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '驳回原因',
  `del_flag` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`reservation_id`),
  UNIQUE KEY `uk_reservation_no` (`reservation_no`),
  KEY `idx_reservation_equipment` (`equipment_id`),
  KEY `idx_reservation_applicant` (`applicant_id`),
  KEY `idx_reservation_date` (`use_date`),
  KEY `idx_reservation_conflict` (`equipment_id`,`use_date`,`status`),
  KEY `idx_reservation_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='设备预约申请表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `lab_reservation`
--

LOCK TABLES `lab_reservation` WRITE;
/*!40000 ALTER TABLE `lab_reservation` DISABLE KEYS */;
INSERT INTO `lab_reservation` VALUES (1,'RS202612260001',2,100,'李同学','2026-12-26','09:00','18:00','毕业设计图形渲染测试','1',101,'王老师','2026-12-25 15:20:00','','0','student01','2026-12-25 10:05:00','',NULL,''),(2,'RS202612190001',3,100,'李同学','2026-12-20','09:00','18:00','网络工程课程设计组网实验','1',101,'王老师','2026-12-19 17:00:00','','0','student01','2026-12-19 14:30:00','',NULL,''),(3,'RS202612090001',1,100,'李同学','2026-12-10','09:00','18:00','机器学习模型训练','4',101,'王老师','2026-12-09 16:00:00','','0','student01','2026-12-09 09:20:00','',NULL,''),(4,'RS202612140001',12,100,'李同学','2026-12-15','09:00','18:00','嵌入式总线协议分析实验','4',101,'王老师','2026-12-14 11:00:00','','0','student01','2026-12-14 08:40:00','',NULL,''),(5,'RS202612210001',6,100,'李同学','2026-12-22','14:00','18:00','STM32 课程设计调试','4',101,'王老师','2026-12-21 16:10:00','','0','student01','2026-12-21 09:00:00','',NULL,''),(6,'RS202612280001',5,100,'李同学','2026-12-29','08:00','12:00','电子测量实验示波器使用','1',101,'王老师','2026-12-28 10:30:00','','0','student01','2026-12-27 20:15:00','',NULL,''),(7,'RS202612280002',4,100,'李同学','2026-12-30','14:00','18:00','信号与系统实验波形测量','0',NULL,'',NULL,'','0','student01','2026-12-28 08:50:00','',NULL,''),(8,'RS202612280003',9,100,'李同学','2026-12-31','08:00','12:00','材料称量实验','0',NULL,'',NULL,'','0','student01','2026-12-28 09:10:00','',NULL,''),(9,'RS202612270001',8,100,'李同学','2026-12-28','09:00','12:00','射频信号测试','2',101,'王老师','2026-12-27 15:40:00','设备维修中，暂不可借出','0','student01','2026-12-27 10:20:00','',NULL,''),(10,'RS202612270002',13,100,'李同学','2026-12-28','14:00','18:00','路由配置实验','3',NULL,'',NULL,'','0','student01','2026-12-27 11:05:00','',NULL,''),(11,'RS202612240001',10,100,'李同学','2026-12-29','09:00','12:00','服务器虚拟化集群部署测试','2',101,'王老师','2026-12-24 16:00:00','该时段设备管理员已安排集中实训，请改约下午','0','student01','2026-12-24 09:30:00','',NULL,''),(12,'RS202612280004',7,102,'张同学','2026-12-30','08:00','12:00','嵌入式系统课程实验','0',NULL,'',NULL,'','0','student02','2026-12-28 09:20:00','',NULL,''),(13,'RS202612280005',15,102,'张同学','2026-12-29','14:00','18:00','电路参数测量实验','0',NULL,'',NULL,'','0','student02','2026-12-28 09:25:00','',NULL,''),(14,'RS202612260002',18,103,'陈思远','2026-12-27','09:00','18:00','虚拟仿真实验课程设计','1',101,'王老师','2026-12-26 15:20:00','','0','student03','2026-12-26 10:05:00','',NULL,''),(15,'RS202612230001',21,105,'周子涵','2026-12-24','09:00','18:00','核心网络割接实训','1',106,'刘老师','2026-12-23 16:00:00','','0','student05','2026-12-23 09:30:00','',NULL,''),(16,'RS202612270003',17,104,'赵雨桐','2026-12-30','09:00','18:00','深度学习模型训练','1',106,'刘老师','2026-12-27 17:30:00','','0','student04','2026-12-27 15:20:00','',NULL,''),(17,'RS202612280006',19,103,'陈思远','2026-12-31','08:00','12:00','高速信号完整性测试','1',101,'王老师','2026-12-28 09:15:00','','0','student03','2026-12-28 08:30:00','',NULL,''),(18,'RS202612210002',1,104,'赵雨桐','2026-12-22','09:00','12:00','图像识别课程实验','4',101,'王老师','2026-12-21 17:00:00','','0','student04','2026-12-21 14:00:00','',NULL,''),(19,'RS202612220001',4,105,'周子涵','2026-12-23','08:00','12:00','模拟电路实验波形观测','4',101,'王老师','2026-12-22 10:30:00','','0','student05','2026-12-22 09:00:00','',NULL,''),(20,'RS202612220002',10,103,'陈思远','2026-12-23','14:00','18:00','云计算课程实验环境搭建','4',106,'刘老师','2026-12-22 15:20:00','','0','student03','2026-12-22 11:10:00','',NULL,''),(21,'RS202612220003',12,104,'赵雨桐','2026-12-23','14:00','18:00','I2C 总线协议分析','2',101,'王老师','2026-12-22 16:30:00','该时段设备已安排集中实验，请改约其他时段','0','student04','2026-12-22 15:00:00','',NULL,''),(22,'RS202612230002',15,105,'周子涵','2026-12-24','08:00','12:00','电路参数测量','4',101,'王老师','2026-12-23 17:10:00','','0','student05','2026-12-23 10:00:00','',NULL,''),(23,'RS202612230003',6,103,'陈思远','2026-12-24','14:00','18:00','STM32 串口通信实验','4',101,'王老师','2026-12-23 17:20:00','','0','student03','2026-12-23 10:25:00','',NULL,''),(24,'RS202612230004',9,104,'赵雨桐','2026-12-24','14:00','18:00','样品称量实验','3',NULL,'',NULL,'','0','student04','2026-12-23 11:30:00','',NULL,''),(25,'RS202612240002',13,103,'陈思远','2026-12-25','09:00','12:00','OSPF 路由协议实验','4',106,'刘老师','2026-12-24 16:40:00','','0','student03','2026-12-24 09:10:00','',NULL,''),(26,'RS202612240003',7,105,'周子涵','2026-12-25','14:00','18:00','STM32 定时器实验','4',101,'王老师','2026-12-24 17:10:00','','0','student05','2026-12-24 10:30:00','',NULL,''),(27,'RS202612240004',10,105,'周子涵','2026-12-25','09:00','12:00','Docker 容器实验','4',106,'刘老师','2026-12-24 17:30:00','','0','student05','2026-12-24 11:00:00','',NULL,''),(28,'RS202612250001',16,104,'赵雨桐','2026-12-26','09:00','12:00','毕业设计答辩演练','4',101,'王老师','2026-12-25 11:00:00','','0','student04','2026-12-25 08:40:00','',NULL,''),(29,'RS202612250002',1,105,'周子涵','2026-12-26','14:00','18:00','三维建模渲染','4',101,'王老师','2026-12-25 11:20:00','','0','student05','2026-12-25 09:15:00','',NULL,''),(30,'RS202612250003',12,103,'陈思远','2026-12-26','14:00','18:00','SPI 总线协议分析','4',101,'王老师','2026-12-25 14:30:00','','0','student03','2026-12-25 10:40:00','',NULL,''),(31,'RS202612260003',15,103,'陈思远','2026-12-27','08:00','12:00','传感器电路测试','4',101,'王老师','2026-12-26 16:10:00','','0','student03','2026-12-26 09:00:00','',NULL,''),(32,'RS202612260004',9,105,'周子涵','2026-12-27','14:00','18:00','化学试剂称量','4',101,'王老师','2026-12-26 16:20:00','','0','student05','2026-12-26 09:20:00','',NULL,''),(33,'RS202612210003',12,105,'周子涵','2026-12-22','14:00','18:00','UART 波形采集','4',101,'王老师','2026-12-21 17:10:00','','0','student05','2026-12-21 15:00:00','',NULL,''),(34,'RS202612270004',6,104,'赵雨桐','2026-12-28','08:00','12:00','嵌入式中断实验','4',101,'王老师','2026-12-27 16:30:00','','0','student04','2026-12-27 09:40:00','',NULL,''),(35,'RS202612280007',10,105,'周子涵','2026-12-28','14:00','18:00','服务器集群压力测试','0',NULL,'',NULL,'','0','student05','2026-12-28 09:40:00','',NULL,''),(36,'RS202612280008',16,103,'陈思远','2026-12-28','14:00','18:00','移动图形工作站性能对比测试','0',NULL,'',NULL,'','0','student03','2026-12-28 09:45:00','',NULL,''),(37,'RS202612280009',1,103,'陈思远','2026-12-29','09:00','12:00','毕业设计模型训练','0',NULL,'',NULL,'','0','student03','2026-12-28 10:05:00','',NULL,''),(38,'RS202612280010',27,104,'赵雨桐','2026-12-30','14:00','18:00','物联网感知层实验','0',NULL,'',NULL,'','0','student04','2026-12-28 10:15:00','',NULL,''),(39,'RS202612280011',20,105,'周子涵','2026-12-31','14:00','18:00','信号调制实验','0',NULL,'',NULL,'','0','student05','2026-12-28 10:20:00','',NULL,''),(40,'RS202612280012',29,103,'陈思远','2026-12-31','09:00','12:00','创客项目外壳打印','0',NULL,'',NULL,'','0','student03','2026-12-28 10:35:00','',NULL,''),(41,'RS202612270005',26,103,'陈思远','2026-12-29','14:00','18:00','小组项目答辩预演','2',101,'王老师','2026-12-27 16:50:00','投影仪已借给学院活动使用，请改约其他时间','0','student03','2026-12-27 14:10:00','',NULL,''),(42,'RS202612260005',22,104,'赵雨桐','2026-12-30','09:00','12:00','无线网络组网实验','3',NULL,'',NULL,'','0','student04','2026-12-26 10:30:00','',NULL,''),(43,'RS202612280013',24,104,'赵雨桐','2027-01-02','09:00','12:00','水质样品吸光度测试','0',NULL,'',NULL,'','0','student04','2026-12-28 10:40:00','',NULL,''),(44,'RS202612280014',30,105,'周子涵','2027-01-03','14:00','18:00','智能家居联动实验','0',NULL,'',NULL,'','0','student05','2026-12-28 10:45:00','',NULL,'');
/*!40000 ALTER TABLE `lab_reservation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qrtz_blob_triggers`
--

DROP TABLE IF EXISTS `qrtz_blob_triggers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qrtz_blob_triggers` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `blob_data` blob COMMENT '存放持久化Trigger对象',
  PRIMARY KEY (`sched_name`,`trigger_name`,`trigger_group`),
  CONSTRAINT `qrtz_blob_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `qrtz_triggers` (`sched_name`, `trigger_name`, `trigger_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Blob类型的触发器表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qrtz_blob_triggers`
--

LOCK TABLES `qrtz_blob_triggers` WRITE;
/*!40000 ALTER TABLE `qrtz_blob_triggers` DISABLE KEYS */;
/*!40000 ALTER TABLE `qrtz_blob_triggers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qrtz_calendars`
--

DROP TABLE IF EXISTS `qrtz_calendars`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qrtz_calendars` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `calendar_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT '日历名称',
  `calendar` blob NOT NULL COMMENT '存放持久化calendar对象',
  PRIMARY KEY (`sched_name`,`calendar_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='日历信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qrtz_calendars`
--

LOCK TABLES `qrtz_calendars` WRITE;
/*!40000 ALTER TABLE `qrtz_calendars` DISABLE KEYS */;
/*!40000 ALTER TABLE `qrtz_calendars` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qrtz_cron_triggers`
--

DROP TABLE IF EXISTS `qrtz_cron_triggers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qrtz_cron_triggers` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `cron_expression` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'cron表达式',
  `time_zone_id` varchar(80) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '时区',
  PRIMARY KEY (`sched_name`,`trigger_name`,`trigger_group`),
  CONSTRAINT `qrtz_cron_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `qrtz_triggers` (`sched_name`, `trigger_name`, `trigger_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Cron类型的触发器表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qrtz_cron_triggers`
--

LOCK TABLES `qrtz_cron_triggers` WRITE;
/*!40000 ALTER TABLE `qrtz_cron_triggers` DISABLE KEYS */;
/*!40000 ALTER TABLE `qrtz_cron_triggers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qrtz_fired_triggers`
--

DROP TABLE IF EXISTS `qrtz_fired_triggers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qrtz_fired_triggers` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `entry_id` varchar(95) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度器实例id',
  `trigger_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `instance_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度器实例名',
  `fired_time` bigint NOT NULL COMMENT '触发的时间',
  `sched_time` bigint NOT NULL COMMENT '定时器制定的时间',
  `priority` int NOT NULL COMMENT '优先级',
  `state` varchar(16) COLLATE utf8mb4_general_ci NOT NULL COMMENT '状态',
  `job_name` varchar(200) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '任务名称',
  `job_group` varchar(200) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '任务组名',
  `is_nonconcurrent` varchar(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否并发',
  `requests_recovery` varchar(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '是否接受恢复执行',
  PRIMARY KEY (`sched_name`,`entry_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='已触发的触发器表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qrtz_fired_triggers`
--

LOCK TABLES `qrtz_fired_triggers` WRITE;
/*!40000 ALTER TABLE `qrtz_fired_triggers` DISABLE KEYS */;
/*!40000 ALTER TABLE `qrtz_fired_triggers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qrtz_job_details`
--

DROP TABLE IF EXISTS `qrtz_job_details`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qrtz_job_details` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `job_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT '任务名称',
  `job_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT '任务组名',
  `description` varchar(250) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '相关介绍',
  `job_class_name` varchar(250) COLLATE utf8mb4_general_ci NOT NULL COMMENT '执行任务类名称',
  `is_durable` varchar(1) COLLATE utf8mb4_general_ci NOT NULL COMMENT '是否持久化',
  `is_nonconcurrent` varchar(1) COLLATE utf8mb4_general_ci NOT NULL COMMENT '是否并发',
  `is_update_data` varchar(1) COLLATE utf8mb4_general_ci NOT NULL COMMENT '是否更新数据',
  `requests_recovery` varchar(1) COLLATE utf8mb4_general_ci NOT NULL COMMENT '是否接受恢复执行',
  `job_data` blob COMMENT '存放持久化job对象',
  PRIMARY KEY (`sched_name`,`job_name`,`job_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='任务详细信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qrtz_job_details`
--

LOCK TABLES `qrtz_job_details` WRITE;
/*!40000 ALTER TABLE `qrtz_job_details` DISABLE KEYS */;
/*!40000 ALTER TABLE `qrtz_job_details` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qrtz_locks`
--

DROP TABLE IF EXISTS `qrtz_locks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qrtz_locks` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `lock_name` varchar(40) COLLATE utf8mb4_general_ci NOT NULL COMMENT '悲观锁名称',
  PRIMARY KEY (`sched_name`,`lock_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='存储的悲观锁信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qrtz_locks`
--

LOCK TABLES `qrtz_locks` WRITE;
/*!40000 ALTER TABLE `qrtz_locks` DISABLE KEYS */;
/*!40000 ALTER TABLE `qrtz_locks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qrtz_paused_trigger_grps`
--

DROP TABLE IF EXISTS `qrtz_paused_trigger_grps`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qrtz_paused_trigger_grps` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `trigger_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  PRIMARY KEY (`sched_name`,`trigger_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='暂停的触发器表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qrtz_paused_trigger_grps`
--

LOCK TABLES `qrtz_paused_trigger_grps` WRITE;
/*!40000 ALTER TABLE `qrtz_paused_trigger_grps` DISABLE KEYS */;
/*!40000 ALTER TABLE `qrtz_paused_trigger_grps` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qrtz_scheduler_state`
--

DROP TABLE IF EXISTS `qrtz_scheduler_state`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qrtz_scheduler_state` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `instance_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT '实例名称',
  `last_checkin_time` bigint NOT NULL COMMENT '上次检查时间',
  `checkin_interval` bigint NOT NULL COMMENT '检查间隔时间',
  PRIMARY KEY (`sched_name`,`instance_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='调度器状态表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qrtz_scheduler_state`
--

LOCK TABLES `qrtz_scheduler_state` WRITE;
/*!40000 ALTER TABLE `qrtz_scheduler_state` DISABLE KEYS */;
/*!40000 ALTER TABLE `qrtz_scheduler_state` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qrtz_simple_triggers`
--

DROP TABLE IF EXISTS `qrtz_simple_triggers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qrtz_simple_triggers` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `repeat_count` bigint NOT NULL COMMENT '重复的次数统计',
  `repeat_interval` bigint NOT NULL COMMENT '重复的间隔时间',
  `times_triggered` bigint NOT NULL COMMENT '已经触发的次数',
  PRIMARY KEY (`sched_name`,`trigger_name`,`trigger_group`),
  CONSTRAINT `qrtz_simple_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `qrtz_triggers` (`sched_name`, `trigger_name`, `trigger_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='简单触发器的信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qrtz_simple_triggers`
--

LOCK TABLES `qrtz_simple_triggers` WRITE;
/*!40000 ALTER TABLE `qrtz_simple_triggers` DISABLE KEYS */;
/*!40000 ALTER TABLE `qrtz_simple_triggers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qrtz_simprop_triggers`
--

DROP TABLE IF EXISTS `qrtz_simprop_triggers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qrtz_simprop_triggers` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_name的外键',
  `trigger_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_triggers表trigger_group的外键',
  `str_prop_1` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'String类型的trigger的第一个参数',
  `str_prop_2` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'String类型的trigger的第二个参数',
  `str_prop_3` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'String类型的trigger的第三个参数',
  `int_prop_1` int DEFAULT NULL COMMENT 'int类型的trigger的第一个参数',
  `int_prop_2` int DEFAULT NULL COMMENT 'int类型的trigger的第二个参数',
  `long_prop_1` bigint DEFAULT NULL COMMENT 'long类型的trigger的第一个参数',
  `long_prop_2` bigint DEFAULT NULL COMMENT 'long类型的trigger的第二个参数',
  `dec_prop_1` decimal(13,4) DEFAULT NULL COMMENT 'decimal类型的trigger的第一个参数',
  `dec_prop_2` decimal(13,4) DEFAULT NULL COMMENT 'decimal类型的trigger的第二个参数',
  `bool_prop_1` varchar(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'Boolean类型的trigger的第一个参数',
  `bool_prop_2` varchar(1) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT 'Boolean类型的trigger的第二个参数',
  PRIMARY KEY (`sched_name`,`trigger_name`,`trigger_group`),
  CONSTRAINT `qrtz_simprop_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `trigger_name`, `trigger_group`) REFERENCES `qrtz_triggers` (`sched_name`, `trigger_name`, `trigger_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='同步机制的行锁表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qrtz_simprop_triggers`
--

LOCK TABLES `qrtz_simprop_triggers` WRITE;
/*!40000 ALTER TABLE `qrtz_simprop_triggers` DISABLE KEYS */;
/*!40000 ALTER TABLE `qrtz_simprop_triggers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qrtz_triggers`
--

DROP TABLE IF EXISTS `qrtz_triggers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `qrtz_triggers` (
  `sched_name` varchar(120) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调度名称',
  `trigger_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT '触发器的名字',
  `trigger_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT '触发器所属组的名字',
  `job_name` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_job_details表job_name的外键',
  `job_group` varchar(200) COLLATE utf8mb4_general_ci NOT NULL COMMENT 'qrtz_job_details表job_group的外键',
  `description` varchar(250) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '相关介绍',
  `next_fire_time` bigint DEFAULT NULL COMMENT '上一次触发时间（毫秒）',
  `prev_fire_time` bigint DEFAULT NULL COMMENT '下一次触发时间（默认为-1表示不触发）',
  `priority` int DEFAULT NULL COMMENT '优先级',
  `trigger_state` varchar(16) COLLATE utf8mb4_general_ci NOT NULL COMMENT '触发器状态',
  `trigger_type` varchar(8) COLLATE utf8mb4_general_ci NOT NULL COMMENT '触发器的类型',
  `start_time` bigint NOT NULL COMMENT '开始时间',
  `end_time` bigint DEFAULT NULL COMMENT '结束时间',
  `calendar_name` varchar(200) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '日程表名称',
  `misfire_instr` smallint DEFAULT NULL COMMENT '补偿执行的策略',
  `job_data` blob COMMENT '存放持久化job对象',
  PRIMARY KEY (`sched_name`,`trigger_name`,`trigger_group`),
  KEY `sched_name` (`sched_name`,`job_name`,`job_group`),
  CONSTRAINT `qrtz_triggers_ibfk_1` FOREIGN KEY (`sched_name`, `job_name`, `job_group`) REFERENCES `qrtz_job_details` (`sched_name`, `job_name`, `job_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='触发器详细信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qrtz_triggers`
--

LOCK TABLES `qrtz_triggers` WRITE;
/*!40000 ALTER TABLE `qrtz_triggers` DISABLE KEYS */;
/*!40000 ALTER TABLE `qrtz_triggers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_config`
--

DROP TABLE IF EXISTS `sys_config`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_config` (
  `config_id` int NOT NULL AUTO_INCREMENT COMMENT '参数主键',
  `config_name` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '参数名称',
  `config_key` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '参数键名',
  `config_value` varchar(500) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '参数键值',
  `config_type` char(1) COLLATE utf8mb4_general_ci DEFAULT 'N' COMMENT '系统内置（Y是 N否）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`config_id`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='参数配置表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_config`
--

LOCK TABLES `sys_config` WRITE;
/*!40000 ALTER TABLE `sys_config` DISABLE KEYS */;
INSERT INTO `sys_config` VALUES (1,'主框架页-默认皮肤样式名称','sys.index.skinName','skin-blue','Y','admin','2026-12-28 12:19:28','',NULL,'蓝色 skin-blue、绿色 skin-green、紫色 skin-purple、红色 skin-red、黄色 skin-yellow'),(2,'用户管理-账号初始密码','sys.user.initPassword','123456','Y','admin','2026-12-28 12:19:28','',NULL,'初始化密码 123456'),(3,'主框架页-侧边栏主题','sys.index.sideTheme','theme-dark','Y','admin','2026-12-28 12:19:28','',NULL,'深色主题theme-dark，浅色主题theme-light'),(4,'账号自助-验证码开关','sys.account.captchaEnabled','false','Y','admin','2026-12-28 12:19:28','',NULL,'是否开启验证码功能（true开启，false关闭）'),(5,'账号自助-是否开启用户注册功能','sys.account.registerUser','true','Y','admin','2026-12-28 12:19:28','',NULL,'是否开启注册用户功能（true开启，false关闭）'),(6,'用户登录-黑名单列表','sys.login.blackIPList','','Y','admin','2026-12-28 12:19:28','',NULL,'设置登录IP黑名单限制，多个匹配项以;分隔，支持匹配（*通配、网段）'),(7,'用户管理-初始密码修改策略','sys.account.initPasswordModify','1','Y','admin','2026-12-28 12:19:28','',NULL,'0：初始密码修改策略关闭，没有任何提示，1：提醒用户，如果未修改初始密码，则在登录时就会提醒修改密码对话框'),(8,'用户管理-账号密码更新周期','sys.account.passwordValidateDays','0','Y','admin','2026-12-28 12:19:28','',NULL,'密码更新周期（填写数字，数据初始化值为0不限制，若修改必须为大于0小于365的正整数），如果超过这个周期登录系统时，则在登录时就会提醒修改密码对话框'),(9,'用户管理-密码字符范围','sys.account.chrtype','0','Y','admin','2026-12-28 12:19:28','',NULL,'默认任意字符范围，0任意（密码可以输入任意字符），1数字（密码只能为0-9数字），2英文字母（密码只能为a-z和A-Z字母），3字母和数字（密码必须包含字母，数字）,4字母数字和特殊字符（目前支持的特殊字符包括：~!@#$%^&*()-=_+）');
/*!40000 ALTER TABLE `sys_config` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_dept`
--

DROP TABLE IF EXISTS `sys_dept`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_dept` (
  `dept_id` bigint NOT NULL AUTO_INCREMENT COMMENT '部门id',
  `parent_id` bigint DEFAULT '0' COMMENT '父部门id',
  `ancestors` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '祖级列表',
  `dept_name` varchar(30) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '部门名称',
  `order_num` int DEFAULT '0' COMMENT '显示顺序',
  `leader` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '负责人',
  `phone` varchar(11) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '联系电话',
  `email` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '邮箱',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '部门状态（0正常 1停用）',
  `del_flag` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`dept_id`)
) ENGINE=InnoDB AUTO_INCREMENT=200 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='部门表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_dept`
--

LOCK TABLES `sys_dept` WRITE;
/*!40000 ALTER TABLE `sys_dept` DISABLE KEYS */;
INSERT INTO `sys_dept` VALUES (100,0,'0','若依科技',0,'若依','15888888888','ry@qq.com','0','0','admin','2026-12-28 12:19:27','',NULL),(101,100,'0,100','深圳总公司',1,'若依','15888888888','ry@qq.com','0','0','admin','2026-12-28 12:19:27','',NULL),(102,100,'0,100','长沙分公司',2,'若依','15888888888','ry@qq.com','0','0','admin','2026-12-28 12:19:27','',NULL),(103,101,'0,100,101','研发部门',1,'若依','15888888888','ry@qq.com','0','0','admin','2026-12-28 12:19:27','',NULL),(104,101,'0,100,101','市场部门',2,'若依','15888888888','ry@qq.com','0','0','admin','2026-12-28 12:19:27','',NULL),(105,101,'0,100,101','测试部门',3,'若依','15888888888','ry@qq.com','0','0','admin','2026-12-28 12:19:27','',NULL),(106,101,'0,100,101','财务部门',4,'若依','15888888888','ry@qq.com','0','0','admin','2026-12-28 12:19:27','',NULL),(107,101,'0,100,101','运维部门',5,'若依','15888888888','ry@qq.com','0','0','admin','2026-12-28 12:19:27','',NULL),(108,102,'0,100,102','市场部门',1,'若依','15888888888','ry@qq.com','0','0','admin','2026-12-28 12:19:27','',NULL),(109,102,'0,100,102','财务部门',2,'若依','15888888888','ry@qq.com','0','0','admin','2026-12-28 12:19:27','',NULL);
/*!40000 ALTER TABLE `sys_dept` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_dict_data`
--

DROP TABLE IF EXISTS `sys_dict_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_dict_data` (
  `dict_code` bigint NOT NULL AUTO_INCREMENT COMMENT '字典编码',
  `dict_sort` int DEFAULT '0' COMMENT '字典排序',
  `dict_label` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '字典标签',
  `dict_value` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '字典键值',
  `dict_type` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '字典类型',
  `css_class` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '样式属性（其他样式扩展）',
  `list_class` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '表格回显样式',
  `is_default` char(1) COLLATE utf8mb4_general_ci DEFAULT 'N' COMMENT '是否默认（Y是 N否）',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '状态（0正常 1停用）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`dict_code`),
  UNIQUE KEY `uk_dict_type_value` (`dict_type`,`dict_value`)
) ENGINE=InnoDB AUTO_INCREMENT=1042 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='字典数据表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_dict_data`
--

LOCK TABLES `sys_dict_data` WRITE;
/*!40000 ALTER TABLE `sys_dict_data` DISABLE KEYS */;
INSERT INTO `sys_dict_data` VALUES (1,1,'男','0','sys_user_sex','','','Y','0','admin','2026-12-28 12:19:28','',NULL,'性别男'),(2,2,'女','1','sys_user_sex','','','N','0','admin','2026-12-28 12:19:28','',NULL,'性别女'),(3,3,'未知','2','sys_user_sex','','','N','0','admin','2026-12-28 12:19:28','',NULL,'性别未知'),(4,1,'显示','0','sys_show_hide','','primary','Y','0','admin','2026-12-28 12:19:28','',NULL,'显示菜单'),(5,2,'隐藏','1','sys_show_hide','','danger','N','0','admin','2026-12-28 12:19:28','',NULL,'隐藏菜单'),(6,1,'正常','0','sys_normal_disable','','primary','Y','0','admin','2026-12-28 12:19:28','',NULL,'正常状态'),(7,2,'停用','1','sys_normal_disable','','danger','N','0','admin','2026-12-28 12:19:28','',NULL,'停用状态'),(8,1,'正常','0','sys_job_status','','primary','Y','0','admin','2026-12-28 12:19:28','',NULL,'正常状态'),(9,2,'暂停','1','sys_job_status','','danger','N','0','admin','2026-12-28 12:19:28','',NULL,'停用状态'),(10,1,'默认','DEFAULT','sys_job_group','','','Y','0','admin','2026-12-28 12:19:28','',NULL,'默认分组'),(11,2,'系统','SYSTEM','sys_job_group','','','N','0','admin','2026-12-28 12:19:28','',NULL,'系统分组'),(12,1,'是','Y','sys_yes_no','','primary','Y','0','admin','2026-12-28 12:19:28','',NULL,'系统默认是'),(13,2,'否','N','sys_yes_no','','danger','N','0','admin','2026-12-28 12:19:28','',NULL,'系统默认否'),(14,1,'通知','1','sys_notice_type','','warning','Y','0','admin','2026-12-28 12:19:28','',NULL,'通知'),(15,2,'公告','2','sys_notice_type','','success','N','0','admin','2026-12-28 12:19:28','',NULL,'公告'),(16,1,'正常','0','sys_notice_status','','primary','Y','0','admin','2026-12-28 12:19:28','',NULL,'正常状态'),(17,2,'关闭','1','sys_notice_status','','danger','N','0','admin','2026-12-28 12:19:28','',NULL,'关闭状态'),(18,99,'其他','0','sys_oper_type','','info','N','0','admin','2026-12-28 12:19:28','',NULL,'其他操作'),(19,1,'新增','1','sys_oper_type','','info','N','0','admin','2026-12-28 12:19:28','',NULL,'新增操作'),(20,2,'修改','2','sys_oper_type','','info','N','0','admin','2026-12-28 12:19:28','',NULL,'修改操作'),(21,3,'删除','3','sys_oper_type','','danger','N','0','admin','2026-12-28 12:19:28','',NULL,'删除操作'),(22,4,'授权','4','sys_oper_type','','primary','N','0','admin','2026-12-28 12:19:28','',NULL,'授权操作'),(23,5,'导出','5','sys_oper_type','','warning','N','0','admin','2026-12-28 12:19:28','',NULL,'导出操作'),(24,6,'导入','6','sys_oper_type','','warning','N','0','admin','2026-12-28 12:19:28','',NULL,'导入操作'),(25,7,'强退','7','sys_oper_type','','danger','N','0','admin','2026-12-28 12:19:28','',NULL,'强退操作'),(26,8,'生成代码','8','sys_oper_type','','warning','N','0','admin','2026-12-28 12:19:28','',NULL,'生成操作'),(27,9,'清空数据','9','sys_oper_type','','danger','N','0','admin','2026-12-28 12:19:28','',NULL,'清空操作'),(28,1,'成功','0','sys_common_status','','primary','N','0','admin','2026-12-28 12:19:28','',NULL,'正常状态'),(29,2,'失败','1','sys_common_status','','danger','N','0','admin','2026-12-28 12:19:28','',NULL,'停用状态'),(1000,1,'在库','0','lab_equipment_status','','success','Y','0','admin','2026-12-28 12:19:32','',NULL,'设备在库可预约'),(1001,2,'已预约','1','lab_equipment_status','','warning','N','0','admin','2026-12-28 12:19:32','',NULL,'已被预约尚未借出'),(1002,3,'借出','2','lab_equipment_status','','primary','N','0','admin','2026-12-28 12:19:32','',NULL,'已借出未归还'),(1003,4,'维修中','3','lab_equipment_status','','info','N','0','admin','2026-12-28 12:19:32','',NULL,'正在维修不可借出'),(1004,5,'报废','4','lab_equipment_status','','danger','N','0','admin','2026-12-28 12:19:32','',NULL,'已报废不可借出'),(1010,1,'待审批','0','lab_reservation_status','','warning','Y','0','admin','2026-12-28 12:19:32','',NULL,''),(1011,2,'已通过','1','lab_reservation_status','','success','N','0','admin','2026-12-28 12:19:32','',NULL,''),(1012,3,'已驳回','2','lab_reservation_status','','danger','N','0','admin','2026-12-28 12:19:32','',NULL,''),(1013,4,'已取消','3','lab_reservation_status','','info','N','0','admin','2026-12-28 12:19:32','',NULL,''),(1014,5,'已完成','4','lab_reservation_status','','primary','N','0','admin','2026-12-28 12:19:32','',NULL,'归还后自动完成'),(1020,1,'借用中','0','lab_borrow_status','','warning','Y','0','admin','2026-12-28 12:19:32','',NULL,''),(1021,2,'已归还','1','lab_borrow_status','','success','N','0','admin','2026-12-28 12:19:32','',NULL,''),(1022,3,'逾期','2','lab_borrow_status','','danger','N','0','admin','2026-12-28 12:19:32','',NULL,'到期未还，由定时任务自动标记'),(1030,1,'待处理','0','lab_repair_status','','warning','Y','0','admin','2026-12-28 12:19:32','',NULL,''),(1031,2,'维修中','1','lab_repair_status','','primary','N','0','admin','2026-12-28 12:19:32','',NULL,''),(1032,3,'已完成','2','lab_repair_status','','success','N','0','admin','2026-12-28 12:19:32','',NULL,''),(1040,1,'开放','0','lab_lab_status','','success','Y','0','admin','2026-12-28 12:19:32','',NULL,''),(1041,2,'停用','1','lab_lab_status','','danger','N','0','admin','2026-12-28 12:19:32','',NULL,'');
/*!40000 ALTER TABLE `sys_dict_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_dict_type`
--

DROP TABLE IF EXISTS `sys_dict_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_dict_type` (
  `dict_id` bigint NOT NULL AUTO_INCREMENT COMMENT '字典主键',
  `dict_name` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '字典名称',
  `dict_type` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '字典类型',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '状态（0正常 1停用）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`dict_id`),
  UNIQUE KEY `dict_type` (`dict_type`)
) ENGINE=InnoDB AUTO_INCREMENT=105 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='字典类型表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_dict_type`
--

LOCK TABLES `sys_dict_type` WRITE;
/*!40000 ALTER TABLE `sys_dict_type` DISABLE KEYS */;
INSERT INTO `sys_dict_type` VALUES (1,'用户性别','sys_user_sex','0','admin','2026-12-28 12:19:28','',NULL,'用户性别列表'),(2,'菜单状态','sys_show_hide','0','admin','2026-12-28 12:19:28','',NULL,'菜单状态列表'),(3,'系统开关','sys_normal_disable','0','admin','2026-12-28 12:19:28','',NULL,'系统开关列表'),(4,'任务状态','sys_job_status','0','admin','2026-12-28 12:19:28','',NULL,'任务状态列表'),(5,'任务分组','sys_job_group','0','admin','2026-12-28 12:19:28','',NULL,'任务分组列表'),(6,'系统是否','sys_yes_no','0','admin','2026-12-28 12:19:28','',NULL,'系统是否列表'),(7,'通知类型','sys_notice_type','0','admin','2026-12-28 12:19:28','',NULL,'通知类型列表'),(8,'通知状态','sys_notice_status','0','admin','2026-12-28 12:19:28','',NULL,'通知状态列表'),(9,'操作类型','sys_oper_type','0','admin','2026-12-28 12:19:28','',NULL,'操作类型列表'),(10,'系统状态','sys_common_status','0','admin','2026-12-28 12:19:28','',NULL,'登录状态列表'),(100,'设备状态','lab_equipment_status','0','admin','2026-12-28 12:19:32','',NULL,'实验室设备台账状态'),(101,'预约状态','lab_reservation_status','0','admin','2026-12-28 12:19:32','',NULL,'设备预约申请状态'),(102,'借用状态','lab_borrow_status','0','admin','2026-12-28 12:19:32','',NULL,'设备借用归还状态'),(103,'报修状态','lab_repair_status','0','admin','2026-12-28 12:19:32','',NULL,'设备维修报修状态'),(104,'实验室状态','lab_lab_status','0','admin','2026-12-28 12:19:32','',NULL,'实验室开放状态');
/*!40000 ALTER TABLE `sys_dict_type` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_job`
--

DROP TABLE IF EXISTS `sys_job`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_job` (
  `job_id` bigint NOT NULL AUTO_INCREMENT COMMENT '任务ID',
  `job_name` varchar(64) COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '任务名称',
  `job_group` varchar(64) COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'DEFAULT' COMMENT '任务组名',
  `invoke_target` varchar(500) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调用目标字符串',
  `cron_expression` varchar(255) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT 'cron执行表达式',
  `misfire_policy` varchar(20) COLLATE utf8mb4_general_ci DEFAULT '3' COMMENT '计划执行错误策略（1立即执行 2执行一次 3放弃执行）',
  `concurrent` char(1) COLLATE utf8mb4_general_ci DEFAULT '1' COMMENT '是否并发执行（0允许 1禁止）',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '状态（0正常 1暂停）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '备注信息',
  PRIMARY KEY (`job_id`,`job_name`,`job_group`)
) ENGINE=InnoDB AUTO_INCREMENT=101 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='定时任务调度表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_job`
--

LOCK TABLES `sys_job` WRITE;
/*!40000 ALTER TABLE `sys_job` DISABLE KEYS */;
INSERT INTO `sys_job` VALUES (1,'系统默认（无参）','DEFAULT','ryTask.ryNoParams','0/10 * * * * ?','3','1','1','admin','2026-12-28 12:19:28','',NULL,''),(2,'系统默认（有参）','DEFAULT','ryTask.ryParams(\'ry\')','0/15 * * * * ?','3','1','1','admin','2026-12-28 12:19:28','',NULL,''),(3,'系统默认（多参）','DEFAULT','ryTask.ryMultipleParams(\'ry\', true, 2000L, 316.50D, 100)','0/20 * * * * ?','3','1','1','admin','2026-12-28 12:19:28','',NULL,''),(100,'实验室设备借用逾期扫描','DEFAULT','labOverdueTask.markOverdue()','0 */5 * * * ?','1','1','0','admin','2026-12-28 12:19:32','',NULL,'每5分钟扫描一次到期未归还的借用记录并标记为逾期');
/*!40000 ALTER TABLE `sys_job` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_job_log`
--

DROP TABLE IF EXISTS `sys_job_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_job_log` (
  `job_log_id` bigint NOT NULL AUTO_INCREMENT COMMENT '任务日志ID',
  `job_name` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '任务名称',
  `job_group` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '任务组名',
  `invoke_target` varchar(500) COLLATE utf8mb4_general_ci NOT NULL COMMENT '调用目标字符串',
  `job_message` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '日志信息',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '执行状态（0正常 1失败）',
  `exception_info` varchar(2000) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '异常信息',
  `start_time` datetime DEFAULT NULL COMMENT '执行开始时间',
  `end_time` datetime DEFAULT NULL COMMENT '执行结束时间',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  PRIMARY KEY (`job_log_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='定时任务调度日志表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_job_log`
--

LOCK TABLES `sys_job_log` WRITE;
/*!40000 ALTER TABLE `sys_job_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `sys_job_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_logininfor`
--

DROP TABLE IF EXISTS `sys_logininfor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_logininfor` (
  `info_id` bigint NOT NULL AUTO_INCREMENT COMMENT '访问ID',
  `user_name` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '用户账号',
  `ipaddr` varchar(128) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '登录IP地址',
  `login_location` varchar(255) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '登录地点',
  `browser` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '浏览器类型',
  `os` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '操作系统',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '登录状态（0成功 1失败）',
  `msg` varchar(255) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '提示消息',
  `login_time` datetime DEFAULT NULL COMMENT '访问时间',
  PRIMARY KEY (`info_id`),
  KEY `idx_sys_logininfor_s` (`status`),
  KEY `idx_sys_logininfor_lt` (`login_time`)
) ENGINE=InnoDB AUTO_INCREMENT=9040 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='系统访问记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_logininfor`
--

LOCK TABLES `sys_logininfor` WRITE;
/*!40000 ALTER TABLE `sys_logininfor` DISABLE KEYS */;
INSERT INTO `sys_logininfor` VALUES (9001,'admin','10.12.36.10','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-22 08:12:05'),(9002,'labadmin','10.12.36.21','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-22 08:20:41'),(9003,'student01','10.12.36.101','河南省新乡市','Edge 131','Windows 11','0','登录成功','2026-12-22 08:31:18'),(9004,'student05','10.12.36.118','河南省新乡市','Chrome 131','Windows 10','0','登录成功','2026-12-22 08:42:09'),(9005,'student04','10.12.36.112','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-22 08:50:33'),(9006,'student03','10.12.36.109','河南省新乡市','Edge 131','Windows 10','0','登录成功','2026-12-22 10:51:02'),(9007,'labadmin','10.12.36.21','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-23 08:15:27'),(9008,'student05','10.12.36.118','河南省新乡市','Chrome 131','Windows 10','0','登录成功','2026-12-23 08:22:50'),(9009,'student03','10.12.36.109','河南省新乡市','Edge 131','Windows 10','0','登录成功','2026-12-23 09:05:12'),(9010,'student04','10.12.36.112','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-23 09:08:44'),(9011,'teacher01','10.12.36.25','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-23 15:30:16'),(9012,'student04','10.12.36.112','河南省新乡市','Chrome 131','Windows 11','1','密码错误','2026-12-23 15:52:03'),(9013,'student04','10.12.36.112','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-23 15:52:29'),(9014,'labadmin','10.12.36.21','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-24 08:18:05'),(9015,'student03','10.12.36.109','河南省新乡市','Edge 131','Windows 10','0','登录成功','2026-12-24 08:40:22'),(9016,'student05','10.12.36.118','河南省新乡市','Chrome 131','Windows 10','0','登录成功','2026-12-24 09:12:37'),(9017,'student01','10.12.36.101','河南省新乡市','Edge 131','Windows 11','0','登录成功','2026-12-24 09:28:14'),(9018,'student01','10.12.36.101','河南省新乡市','Edge 131','Windows 11','0','登录成功','2026-12-25 08:35:40'),(9019,'student05','10.12.36.118','河南省新乡市','Chrome 131','Windows 10','0','登录成功','2026-12-25 08:48:19'),(9020,'student03','10.12.36.109','河南省新乡市','Edge 131','Windows 10','0','登录成功','2026-12-25 09:02:55'),(9021,'labadmin','10.12.36.21','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-26 08:20:30'),(9022,'student03','10.12.36.109','河南省新乡市','Edge 131','Windows 10','0','登录成功','2026-12-26 09:55:21'),(9023,'student05','10.12.36.118','河南省新乡市','Chrome 131','Windows 10','0','登录成功','2026-12-26 10:12:08'),(9024,'student01','10.12.36.101','河南省新乡市','Edge 131','Windows 11','0','登录成功','2026-12-26 10:30:47'),(9025,'student04','10.12.36.112','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-26 15:10:33'),(9026,'labadmin','10.12.36.21','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-27 08:25:16'),(9027,'student01','10.12.36.101','河南省新乡市','Edge 131','Windows 11','0','登录成功','2026-12-27 10:15:02'),(9028,'student05','10.12.36.118','河南省新乡市','Chrome 131','Windows 10','0','登录成功','2026-12-27 11:42:18'),(9029,'student03','10.12.36.109','河南省新乡市','Edge 131','Windows 10','0','登录成功','2026-12-27 14:05:41'),(9030,'teacher01','10.12.36.25','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-27 15:40:09'),(9031,'student04','10.12.36.112','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-28 08:32:10'),(9032,'student05','10.12.36.118','河南省新乡市','Chrome 131','Windows 10','0','登录成功','2026-12-28 08:40:26'),(9033,'student01','10.12.36.101','河南省新乡市','Edge 131','Windows 11','0','登录成功','2026-12-28 08:45:51'),(9034,'labadmin','10.12.36.21','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-28 08:50:12'),(9035,'student03','10.12.36.109','河南省新乡市','Edge 131','Windows 10','0','登录成功','2026-12-28 08:55:48'),(9036,'teacher01','10.12.36.25','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-28 09:01:33'),(9037,'student02','10.12.36.105','河南省新乡市','Edge 131','Windows 11','0','登录成功','2026-12-28 09:18:07'),(9038,'admin','10.12.36.10','河南省新乡市','Chrome 131','Windows 11','0','登录成功','2026-12-28 09:30:22'),(9039,'student02','10.12.36.105','河南省新乡市','Edge 131','Windows 11','1','用户不存在/密码错误','2026-12-28 09:42:11');
/*!40000 ALTER TABLE `sys_logininfor` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_menu`
--

DROP TABLE IF EXISTS `sys_menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_menu` (
  `menu_id` bigint NOT NULL AUTO_INCREMENT COMMENT '菜单ID',
  `menu_name` varchar(50) COLLATE utf8mb4_general_ci NOT NULL COMMENT '菜单名称',
  `parent_id` bigint DEFAULT '0' COMMENT '父菜单ID',
  `order_num` int DEFAULT '0' COMMENT '显示顺序',
  `path` varchar(200) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '路由地址',
  `component` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '组件路径',
  `query` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '路由参数',
  `route_name` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '路由名称',
  `is_frame` int DEFAULT '1' COMMENT '是否为外链（0是 1否）',
  `is_cache` int DEFAULT '0' COMMENT '是否缓存（0缓存 1不缓存）',
  `menu_type` char(1) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '菜单类型（M目录 C菜单 F按钮）',
  `visible` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '菜单状态（0显示 1隐藏）',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '菜单状态（0正常 1停用）',
  `perms` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '权限标识',
  `icon` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '#' COMMENT '菜单图标',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '备注',
  PRIMARY KEY (`menu_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2081 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='菜单权限表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_menu`
--

LOCK TABLES `sys_menu` WRITE;
/*!40000 ALTER TABLE `sys_menu` DISABLE KEYS */;
INSERT INTO `sys_menu` VALUES (1,'系统管理',0,1,'system',NULL,'','',1,0,'M','0','0','','system','admin','2026-12-28 12:19:27','',NULL,'系统管理目录'),(2,'系统监控',0,2,'monitor',NULL,'','',1,0,'M','0','0','','monitor','admin','2026-12-28 12:19:27','',NULL,'系统监控目录'),(3,'系统工具',0,3,'tool',NULL,'','',1,0,'M','0','0','','tool','admin','2026-12-28 12:19:27','',NULL,'系统工具目录'),(4,'若依官网',0,4,'http://ruoyi.vip',NULL,'','',0,0,'M','0','0','','guide','admin','2026-12-28 12:19:27','',NULL,'若依官网地址'),(100,'用户管理',1,1,'user','system/user/index','','',1,0,'C','0','0','system:user:list','user','admin','2026-12-28 12:19:27','',NULL,'用户管理菜单'),(101,'角色管理',1,2,'role','system/role/index','','',1,0,'C','0','0','system:role:list','peoples','admin','2026-12-28 12:19:27','',NULL,'角色管理菜单'),(102,'菜单管理',1,3,'menu','system/menu/index','','',1,0,'C','0','0','system:menu:list','tree-table','admin','2026-12-28 12:19:27','',NULL,'菜单管理菜单'),(103,'部门管理',1,4,'dept','system/dept/index','','',1,0,'C','0','0','system:dept:list','tree','admin','2026-12-28 12:19:27','',NULL,'部门管理菜单'),(104,'岗位管理',1,5,'post','system/post/index','','',1,0,'C','0','0','system:post:list','post','admin','2026-12-28 12:19:27','',NULL,'岗位管理菜单'),(105,'字典管理',1,6,'dict','system/dict/index','','',1,0,'C','0','0','system:dict:list','dict','admin','2026-12-28 12:19:27','',NULL,'字典管理菜单'),(106,'参数设置',1,7,'config','system/config/index','','',1,0,'C','0','0','system:config:list','edit','admin','2026-12-28 12:19:27','',NULL,'参数设置菜单'),(107,'通知公告',1,8,'notice','system/notice/index','','',1,0,'C','0','0','system:notice:list','message','admin','2026-12-28 12:19:27','',NULL,'通知公告菜单'),(108,'日志管理',1,9,'log','','','',1,0,'M','0','0','','log','admin','2026-12-28 12:19:27','',NULL,'日志管理菜单'),(109,'在线用户',2,1,'online','monitor/online/index','','',1,0,'C','0','0','monitor:online:list','online','admin','2026-12-28 12:19:27','',NULL,'在线用户菜单'),(110,'定时任务',2,2,'job','monitor/job/index','','',1,0,'C','0','0','monitor:job:list','job','admin','2026-12-28 12:19:27','',NULL,'定时任务菜单'),(111,'数据监控',2,3,'druid','monitor/druid/index','','',1,0,'C','0','0','monitor:druid:list','druid','admin','2026-12-28 12:19:27','',NULL,'数据监控菜单'),(112,'服务监控',2,4,'server','monitor/server/index','','',1,0,'C','0','0','monitor:server:list','server','admin','2026-12-28 12:19:27','',NULL,'服务监控菜单'),(113,'缓存监控',2,5,'cache','monitor/cache/index','','',1,0,'C','0','0','monitor:cache:list','redis','admin','2026-12-28 12:19:27','',NULL,'缓存监控菜单'),(114,'缓存列表',2,6,'cacheList','monitor/cache/list','','',1,0,'C','0','0','monitor:cache:list','redis-list','admin','2026-12-28 12:19:27','',NULL,'缓存列表菜单'),(115,'表单构建',3,1,'build','tool/build/index','','',1,0,'C','0','0','tool:build:list','build','admin','2026-12-28 12:19:27','',NULL,'表单构建菜单'),(116,'代码生成',3,2,'gen','tool/gen/index','','',1,0,'C','0','0','tool:gen:list','code','admin','2026-12-28 12:19:27','',NULL,'代码生成菜单'),(117,'系统接口',3,3,'swagger','tool/swagger/index','','',1,0,'C','0','0','tool:swagger:list','swagger','admin','2026-12-28 12:19:27','',NULL,'系统接口菜单'),(500,'操作日志',108,1,'operlog','monitor/operlog/index','','',1,0,'C','0','0','monitor:operlog:list','form','admin','2026-12-28 12:19:27','',NULL,'操作日志菜单'),(501,'登录日志',108,2,'logininfor','monitor/logininfor/index','','',1,0,'C','0','0','monitor:logininfor:list','logininfor','admin','2026-12-28 12:19:27','',NULL,'登录日志菜单'),(1000,'用户查询',100,1,'','','','',1,0,'F','0','0','system:user:query','#','admin','2026-12-28 12:19:27','',NULL,''),(1001,'用户新增',100,2,'','','','',1,0,'F','0','0','system:user:add','#','admin','2026-12-28 12:19:27','',NULL,''),(1002,'用户修改',100,3,'','','','',1,0,'F','0','0','system:user:edit','#','admin','2026-12-28 12:19:27','',NULL,''),(1003,'用户删除',100,4,'','','','',1,0,'F','0','0','system:user:remove','#','admin','2026-12-28 12:19:27','',NULL,''),(1004,'用户导出',100,5,'','','','',1,0,'F','0','0','system:user:export','#','admin','2026-12-28 12:19:27','',NULL,''),(1005,'用户导入',100,6,'','','','',1,0,'F','0','0','system:user:import','#','admin','2026-12-28 12:19:27','',NULL,''),(1006,'重置密码',100,7,'','','','',1,0,'F','0','0','system:user:resetPwd','#','admin','2026-12-28 12:19:27','',NULL,''),(1007,'角色查询',101,1,'','','','',1,0,'F','0','0','system:role:query','#','admin','2026-12-28 12:19:27','',NULL,''),(1008,'角色新增',101,2,'','','','',1,0,'F','0','0','system:role:add','#','admin','2026-12-28 12:19:27','',NULL,''),(1009,'角色修改',101,3,'','','','',1,0,'F','0','0','system:role:edit','#','admin','2026-12-28 12:19:27','',NULL,''),(1010,'角色删除',101,4,'','','','',1,0,'F','0','0','system:role:remove','#','admin','2026-12-28 12:19:27','',NULL,''),(1011,'角色导出',101,5,'','','','',1,0,'F','0','0','system:role:export','#','admin','2026-12-28 12:19:27','',NULL,''),(1012,'菜单查询',102,1,'','','','',1,0,'F','0','0','system:menu:query','#','admin','2026-12-28 12:19:27','',NULL,''),(1013,'菜单新增',102,2,'','','','',1,0,'F','0','0','system:menu:add','#','admin','2026-12-28 12:19:27','',NULL,''),(1014,'菜单修改',102,3,'','','','',1,0,'F','0','0','system:menu:edit','#','admin','2026-12-28 12:19:27','',NULL,''),(1015,'菜单删除',102,4,'','','','',1,0,'F','0','0','system:menu:remove','#','admin','2026-12-28 12:19:27','',NULL,''),(1016,'部门查询',103,1,'','','','',1,0,'F','0','0','system:dept:query','#','admin','2026-12-28 12:19:27','',NULL,''),(1017,'部门新增',103,2,'','','','',1,0,'F','0','0','system:dept:add','#','admin','2026-12-28 12:19:27','',NULL,''),(1018,'部门修改',103,3,'','','','',1,0,'F','0','0','system:dept:edit','#','admin','2026-12-28 12:19:27','',NULL,''),(1019,'部门删除',103,4,'','','','',1,0,'F','0','0','system:dept:remove','#','admin','2026-12-28 12:19:27','',NULL,''),(1020,'岗位查询',104,1,'','','','',1,0,'F','0','0','system:post:query','#','admin','2026-12-28 12:19:27','',NULL,''),(1021,'岗位新增',104,2,'','','','',1,0,'F','0','0','system:post:add','#','admin','2026-12-28 12:19:27','',NULL,''),(1022,'岗位修改',104,3,'','','','',1,0,'F','0','0','system:post:edit','#','admin','2026-12-28 12:19:27','',NULL,''),(1023,'岗位删除',104,4,'','','','',1,0,'F','0','0','system:post:remove','#','admin','2026-12-28 12:19:27','',NULL,''),(1024,'岗位导出',104,5,'','','','',1,0,'F','0','0','system:post:export','#','admin','2026-12-28 12:19:27','',NULL,''),(1025,'字典查询',105,1,'#','','','',1,0,'F','0','0','system:dict:query','#','admin','2026-12-28 12:19:27','',NULL,''),(1026,'字典新增',105,2,'#','','','',1,0,'F','0','0','system:dict:add','#','admin','2026-12-28 12:19:27','',NULL,''),(1027,'字典修改',105,3,'#','','','',1,0,'F','0','0','system:dict:edit','#','admin','2026-12-28 12:19:27','',NULL,''),(1028,'字典删除',105,4,'#','','','',1,0,'F','0','0','system:dict:remove','#','admin','2026-12-28 12:19:27','',NULL,''),(1029,'字典导出',105,5,'#','','','',1,0,'F','0','0','system:dict:export','#','admin','2026-12-28 12:19:27','',NULL,''),(1030,'参数查询',106,1,'#','','','',1,0,'F','0','0','system:config:query','#','admin','2026-12-28 12:19:27','',NULL,''),(1031,'参数新增',106,2,'#','','','',1,0,'F','0','0','system:config:add','#','admin','2026-12-28 12:19:27','',NULL,''),(1032,'参数修改',106,3,'#','','','',1,0,'F','0','0','system:config:edit','#','admin','2026-12-28 12:19:27','',NULL,''),(1033,'参数删除',106,4,'#','','','',1,0,'F','0','0','system:config:remove','#','admin','2026-12-28 12:19:27','',NULL,''),(1034,'参数导出',106,5,'#','','','',1,0,'F','0','0','system:config:export','#','admin','2026-12-28 12:19:27','',NULL,''),(1035,'公告查询',107,1,'#','','','',1,0,'F','0','0','system:notice:query','#','admin','2026-12-28 12:19:27','',NULL,''),(1036,'公告新增',107,2,'#','','','',1,0,'F','0','0','system:notice:add','#','admin','2026-12-28 12:19:27','',NULL,''),(1037,'公告修改',107,3,'#','','','',1,0,'F','0','0','system:notice:edit','#','admin','2026-12-28 12:19:27','',NULL,''),(1038,'公告删除',107,4,'#','','','',1,0,'F','0','0','system:notice:remove','#','admin','2026-12-28 12:19:27','',NULL,''),(1039,'操作查询',500,1,'#','','','',1,0,'F','0','0','monitor:operlog:query','#','admin','2026-12-28 12:19:27','',NULL,''),(1040,'操作删除',500,2,'#','','','',1,0,'F','0','0','monitor:operlog:remove','#','admin','2026-12-28 12:19:27','',NULL,''),(1041,'日志导出',500,3,'#','','','',1,0,'F','0','0','monitor:operlog:export','#','admin','2026-12-28 12:19:27','',NULL,''),(1042,'登录查询',501,1,'#','','','',1,0,'F','0','0','monitor:logininfor:query','#','admin','2026-12-28 12:19:27','',NULL,''),(1043,'登录删除',501,2,'#','','','',1,0,'F','0','0','monitor:logininfor:remove','#','admin','2026-12-28 12:19:27','',NULL,''),(1044,'日志导出',501,3,'#','','','',1,0,'F','0','0','monitor:logininfor:export','#','admin','2026-12-28 12:19:27','',NULL,''),(1045,'账户解锁',501,4,'#','','','',1,0,'F','0','0','monitor:logininfor:unlock','#','admin','2026-12-28 12:19:27','',NULL,''),(1046,'在线查询',109,1,'#','','','',1,0,'F','0','0','monitor:online:query','#','admin','2026-12-28 12:19:27','',NULL,''),(1047,'批量强退',109,2,'#','','','',1,0,'F','0','0','monitor:online:batchLogout','#','admin','2026-12-28 12:19:27','',NULL,''),(1048,'单条强退',109,3,'#','','','',1,0,'F','0','0','monitor:online:forceLogout','#','admin','2026-12-28 12:19:27','',NULL,''),(1049,'任务查询',110,1,'#','','','',1,0,'F','0','0','monitor:job:query','#','admin','2026-12-28 12:19:27','',NULL,''),(1050,'任务新增',110,2,'#','','','',1,0,'F','0','0','monitor:job:add','#','admin','2026-12-28 12:19:27','',NULL,''),(1051,'任务修改',110,3,'#','','','',1,0,'F','0','0','monitor:job:edit','#','admin','2026-12-28 12:19:27','',NULL,''),(1052,'任务删除',110,4,'#','','','',1,0,'F','0','0','monitor:job:remove','#','admin','2026-12-28 12:19:27','',NULL,''),(1053,'状态修改',110,5,'#','','','',1,0,'F','0','0','monitor:job:changeStatus','#','admin','2026-12-28 12:19:27','',NULL,''),(1054,'任务导出',110,6,'#','','','',1,0,'F','0','0','monitor:job:export','#','admin','2026-12-28 12:19:27','',NULL,''),(1055,'生成查询',116,1,'#','','','',1,0,'F','0','0','tool:gen:query','#','admin','2026-12-28 12:19:27','',NULL,''),(1056,'生成修改',116,2,'#','','','',1,0,'F','0','0','tool:gen:edit','#','admin','2026-12-28 12:19:27','',NULL,''),(1057,'生成删除',116,3,'#','','','',1,0,'F','0','0','tool:gen:remove','#','admin','2026-12-28 12:19:27','',NULL,''),(1058,'导入代码',116,4,'#','','','',1,0,'F','0','0','tool:gen:import','#','admin','2026-12-28 12:19:27','',NULL,''),(1059,'预览代码',116,5,'#','','','',1,0,'F','0','0','tool:gen:preview','#','admin','2026-12-28 12:19:27','',NULL,''),(1060,'生成代码',116,6,'#','','','',1,0,'F','0','0','tool:gen:code','#','admin','2026-12-28 12:19:27','',NULL,''),(2000,'实验室管理',0,0,'lab',NULL,'','',1,0,'M','0','0','','build','admin','2026-12-28 12:19:32','',NULL,'实验室设备预约与借用业务目录'),(2010,'设备分类',2000,1,'category','lab/category/index','','',1,0,'C','0','0','lab:category:list','tree','admin','2026-12-28 12:19:32','',NULL,'设备分类管理'),(2011,'分类查询',2010,1,'',NULL,'','',1,0,'F','0','0','lab:category:query','#','admin','2026-12-28 12:19:32','',NULL,''),(2012,'分类新增',2010,2,'',NULL,'','',1,0,'F','0','0','lab:category:add','#','admin','2026-12-28 12:19:32','',NULL,''),(2013,'分类修改',2010,3,'',NULL,'','',1,0,'F','0','0','lab:category:edit','#','admin','2026-12-28 12:19:32','',NULL,''),(2014,'分类删除',2010,4,'',NULL,'','',1,0,'F','0','0','lab:category:remove','#','admin','2026-12-28 12:19:32','',NULL,''),(2020,'实验室信息',2000,2,'laboratory','lab/laboratory/index','','',1,0,'C','0','0','lab:laboratory:list','build','admin','2026-12-28 12:19:32','',NULL,'实验室信息管理'),(2021,'实验室查询',2020,1,'',NULL,'','',1,0,'F','0','0','lab:laboratory:query','#','admin','2026-12-28 12:19:32','',NULL,''),(2022,'实验室新增',2020,2,'',NULL,'','',1,0,'F','0','0','lab:laboratory:add','#','admin','2026-12-28 12:19:32','',NULL,''),(2023,'实验室修改',2020,3,'',NULL,'','',1,0,'F','0','0','lab:laboratory:edit','#','admin','2026-12-28 12:19:32','',NULL,''),(2024,'实验室删除',2020,4,'',NULL,'','',1,0,'F','0','0','lab:laboratory:remove','#','admin','2026-12-28 12:19:32','',NULL,''),(2030,'设备台账',2000,3,'equipment','lab/equipment/index','','',1,0,'C','0','0','lab:equipment:list','list','admin','2026-12-28 12:19:32','',NULL,'设备台账管理'),(2031,'设备查询',2030,1,'',NULL,'','',1,0,'F','0','0','lab:equipment:query','#','admin','2026-12-28 12:19:32','',NULL,''),(2032,'设备新增',2030,2,'',NULL,'','',1,0,'F','0','0','lab:equipment:add','#','admin','2026-12-28 12:19:32','',NULL,''),(2033,'设备修改',2030,3,'',NULL,'','',1,0,'F','0','0','lab:equipment:edit','#','admin','2026-12-28 12:19:32','',NULL,''),(2034,'设备删除',2030,4,'',NULL,'','',1,0,'F','0','0','lab:equipment:remove','#','admin','2026-12-28 12:19:32','',NULL,''),(2040,'预约申请',2000,4,'reservation','lab/reservation/index','','',1,0,'C','0','0','lab:reservation:list','date','admin','2026-12-28 12:19:32','',NULL,'设备预约申请'),(2041,'预约查询',2040,1,'',NULL,'','',1,0,'F','0','0','lab:reservation:query','#','admin','2026-12-28 12:19:32','',NULL,''),(2042,'预约新增',2040,2,'',NULL,'','',1,0,'F','0','0','lab:reservation:add','#','admin','2026-12-28 12:19:32','',NULL,''),(2043,'预约修改',2040,3,'',NULL,'','',1,0,'F','0','0','lab:reservation:edit','#','admin','2026-12-28 12:19:32','',NULL,''),(2044,'预约删除',2040,4,'',NULL,'','',1,0,'F','0','0','lab:reservation:remove','#','admin','2026-12-28 12:19:32','',NULL,''),(2045,'取消预约',2040,5,'',NULL,'','',1,0,'F','0','0','lab:reservation:cancel','#','admin','2026-12-28 12:19:32','',NULL,''),(2050,'预约审批',2000,5,'audit','lab/reservation/audit/index','','',1,0,'C','0','0','lab:reservation:audit','checkbox','admin','2026-12-28 12:19:32','',NULL,'设备预约审批'),(2051,'审批操作',2050,1,'',NULL,'','',1,0,'F','0','0','lab:reservation:approve','#','admin','2026-12-28 12:19:32','',NULL,'审批通过或驳回'),(2060,'借用归还',2000,6,'borrow','lab/borrow/index','','',1,0,'C','0','0','lab:borrow:list','form','admin','2026-12-28 12:19:32','',NULL,'设备借出与归还登记'),(2061,'借用查询',2060,1,'',NULL,'','',1,0,'F','0','0','lab:borrow:query','#','admin','2026-12-28 12:19:32','',NULL,''),(2062,'借出登记',2060,2,'',NULL,'','',1,0,'F','0','0','lab:borrow:add','#','admin','2026-12-28 12:19:32','',NULL,''),(2063,'归还验收',2060,3,'',NULL,'','',1,0,'F','0','0','lab:borrow:return','#','admin','2026-12-28 12:19:32','',NULL,''),(2064,'借用删除',2060,4,'',NULL,'','',1,0,'F','0','0','lab:borrow:remove','#','admin','2026-12-28 12:19:32','',NULL,''),(2070,'维修报修',2000,7,'repair','lab/repair/index','','',1,0,'C','0','0','lab:repair:list','tool','admin','2026-12-28 12:19:32','',NULL,'设备维修报修'),(2071,'报修查询',2070,1,'',NULL,'','',1,0,'F','0','0','lab:repair:query','#','admin','2026-12-28 12:19:32','',NULL,''),(2072,'报修新增',2070,2,'',NULL,'','',1,0,'F','0','0','lab:repair:add','#','admin','2026-12-28 12:19:32','',NULL,''),(2073,'报修处理',2070,3,'',NULL,'','',1,0,'F','0','0','lab:repair:handle','#','admin','2026-12-28 12:19:32','',NULL,''),(2074,'报修删除',2070,4,'',NULL,'','',1,0,'F','0','0','lab:repair:remove','#','admin','2026-12-28 12:19:32','',NULL,''),(2080,'统计看板',2000,8,'dashboard','lab/dashboard/index','','',1,0,'C','0','0','lab:dashboard:view','chart','admin','2026-12-28 12:19:32','',NULL,'实验室设备运行统计看板');
/*!40000 ALTER TABLE `sys_menu` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_notice`
--

DROP TABLE IF EXISTS `sys_notice`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_notice` (
  `notice_id` int NOT NULL AUTO_INCREMENT COMMENT '公告ID',
  `notice_title` varchar(50) COLLATE utf8mb4_general_ci NOT NULL COMMENT '公告标题',
  `notice_type` char(1) COLLATE utf8mb4_general_ci NOT NULL COMMENT '公告类型（1通知 2公告）',
  `notice_content` longblob COMMENT '公告内容',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '公告状态（0正常 1关闭）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`notice_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='通知公告表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_notice`
--

LOCK TABLES `sys_notice` WRITE;
/*!40000 ALTER TABLE `sys_notice` DISABLE KEYS */;
INSERT INTO `sys_notice` VALUES (1,'温馨提醒：2018-07-01 若依新版本发布啦','2',_binary '新版本内容','0','admin','2026-12-28 12:19:28','',NULL,'管理员'),(2,'维护通知：2018-07-01 若依系统凌晨维护','1',_binary '维护内容','0','admin','2026-12-28 12:19:28','',NULL,'管理员'),(3,'若依开源框架介绍','1',_binary '<p><span style=\"color: rgb(230, 0, 0);\">项目介绍</span></p><p><font color=\"#333333\">RuoYi开源项目是为企业用户定制的后台脚手架框架，为企业打造的一站式解决方案，降低企业开发成本，提升开发效率。主要包括用户管理、角色管理、部门管理、菜单管理、参数管理、字典管理、</font><span style=\"color: rgb(51, 51, 51);\">岗位管理</span><span style=\"color: rgb(51, 51, 51);\">、定时任务</span><span style=\"color: rgb(51, 51, 51);\">、</span><span style=\"color: rgb(51, 51, 51);\">服务监控、登录日志、操作日志、代码生成等功能。其中，还支持多数据源、数据权限、国际化、Redis缓存、Docker部署、滑动验证码、第三方认证登录、分布式事务、</span><font color=\"#333333\">分布式文件存储</font><span style=\"color: rgb(51, 51, 51);\">、分库分表处理等技术特点。</span></p><p><img src=\"https://foruda.gitee.com/images/1773931848342439032/a4d22313_1815095.png\" style=\"width: 64px;\"><br></p><p><span style=\"color: rgb(230, 0, 0);\">官网及演示</span></p><p><span style=\"color: rgb(51, 51, 51);\">若依官网地址：&nbsp;</span><a href=\"http://ruoyi.vip\" target=\"_blank\">http://ruoyi.vip</a><a href=\"http://ruoyi.vip\" target=\"_blank\"></a></p><p><span style=\"color: rgb(51, 51, 51);\">若依文档地址：&nbsp;</span><a href=\"http://doc.ruoyi.vip\" target=\"_blank\">http://doc.ruoyi.vip</a><br></p><p><span style=\"color: rgb(51, 51, 51);\">演示地址【不分离版】：&nbsp;</span><a href=\"http://demo.ruoyi.vip\" target=\"_blank\">http://demo.ruoyi.vip</a></p><p><span style=\"color: rgb(51, 51, 51);\">演示地址【分离版本】：&nbsp;</span><a href=\"http://vue.ruoyi.vip\" target=\"_blank\">http://vue.ruoyi.vip</a></p><p><span style=\"color: rgb(51, 51, 51);\">演示地址【微服务版】：&nbsp;</span><a href=\"http://cloud.ruoyi.vip\" target=\"_blank\">http://cloud.ruoyi.vip</a></p><p><span style=\"color: rgb(51, 51, 51);\">演示地址【移动端版】：&nbsp;</span><a href=\"http://h5.ruoyi.vip\" target=\"_blank\">http://h5.ruoyi.vip</a></p><p><br style=\"color: rgb(48, 49, 51); font-family: &quot;Helvetica Neue&quot;, Helvetica, Arial, sans-serif; font-size: 12px;\"></p>','0','admin','2026-12-28 12:19:28','',NULL,'管理员');
/*!40000 ALTER TABLE `sys_notice` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_notice_read`
--

DROP TABLE IF EXISTS `sys_notice_read`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_notice_read` (
  `read_id` bigint NOT NULL AUTO_INCREMENT COMMENT '已读主键',
  `notice_id` int NOT NULL COMMENT '公告id',
  `user_id` bigint NOT NULL COMMENT '用户id',
  `read_time` datetime NOT NULL COMMENT '阅读时间',
  PRIMARY KEY (`read_id`),
  UNIQUE KEY `uk_user_notice` (`user_id`,`notice_id`) COMMENT '同一用户同一公告只记录一次'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='公告已读记录表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_notice_read`
--

LOCK TABLES `sys_notice_read` WRITE;
/*!40000 ALTER TABLE `sys_notice_read` DISABLE KEYS */;
/*!40000 ALTER TABLE `sys_notice_read` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_oper_log`
--

DROP TABLE IF EXISTS `sys_oper_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_oper_log` (
  `oper_id` bigint NOT NULL AUTO_INCREMENT COMMENT '日志主键',
  `title` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '模块标题',
  `business_type` int DEFAULT '0' COMMENT '业务类型（0其它 1新增 2修改 3删除）',
  `method` varchar(200) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '方法名称',
  `request_method` varchar(10) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '请求方式',
  `operator_type` int DEFAULT '0' COMMENT '操作类别（0其它 1后台用户 2手机端用户）',
  `oper_name` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '操作人员',
  `dept_name` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '部门名称',
  `oper_url` varchar(255) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '请求URL',
  `oper_ip` varchar(128) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '主机地址',
  `oper_location` varchar(255) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '操作地点',
  `oper_param` varchar(2000) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '请求参数',
  `json_result` varchar(2000) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '返回参数',
  `status` int DEFAULT '0' COMMENT '操作状态（0正常 1异常）',
  `error_msg` varchar(2000) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '错误消息',
  `oper_time` datetime DEFAULT NULL COMMENT '操作时间',
  `cost_time` bigint DEFAULT '0' COMMENT '消耗时间',
  PRIMARY KEY (`oper_id`),
  KEY `idx_sys_oper_log_bt` (`business_type`),
  KEY `idx_sys_oper_log_s` (`status`),
  KEY `idx_sys_oper_log_ot` (`oper_time`)
) ENGINE=InnoDB AUTO_INCREMENT=9042 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='操作日志记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_oper_log`
--

LOCK TABLES `sys_oper_log` WRITE;
/*!40000 ALTER TABLE `sys_oper_log` DISABLE KEYS */;
INSERT INTO `sys_oper_log` VALUES (9001,'设备分类',1,'com.ruoyi.web.controller.lab.LabCategoryController.add()','POST',1,'admin','研发部门','/lab/category','10.12.36.21','河南省新乡市','{\"categoryName\":\"人工智能设备\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-21 09:12:30',42),(9002,'实验室信息',1,'com.ruoyi.web.controller.lab.LabLaboratoryController.add()','POST',1,'admin','研发部门','/lab/laboratory','10.12.36.21','河南省新乡市','{\"labName\":\"人工智能实验室\",\"building\":\"实训楼A座\",\"roomNo\":\"A-402\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-21 09:20:18',38),(9003,'设备台账',1,'com.ruoyi.web.controller.lab.LabEquipmentController.add()','POST',1,'admin','研发部门','/lab/equipment','10.12.36.21','河南省新乡市','{\"assetNo\":\"EQ-2026-0017\",\"equipmentName\":\"GPU 计算服务器\",\"labId\":5}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-21 09:35:44',57),(9004,'设备预约',1,'com.ruoyi.web.controller.lab.LabReservationController.add()','POST',1,'student04','研发部门','/lab/reservation','10.12.36.21','河南省新乡市','{\"equipmentId\":1,\"useDate\":\"2026-12-22\",\"startTime\":\"09:00\",\"endTime\":\"12:00\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-21 14:00:05',36),(9005,'设备预约',1,'com.ruoyi.web.controller.lab.LabReservationController.add()','POST',1,'student05','研发部门','/lab/reservation','10.12.36.21','河南省新乡市','{\"equipmentId\":12,\"useDate\":\"2026-12-22\",\"startTime\":\"14:00\",\"endTime\":\"18:00\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-21 15:00:12',31),(9006,'预约审批',2,'com.ruoyi.web.controller.lab.LabReservationController.approve()','PUT',1,'labadmin','研发部门','/lab/reservation/approve','10.12.36.21','河南省新乡市','{\"reservationId\":18,\"status\":\"1\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-21 17:00:09',48),(9007,'预约审批',2,'com.ruoyi.web.controller.lab.LabReservationController.approve()','PUT',1,'labadmin','研发部门','/lab/reservation/approve','10.12.36.21','河南省新乡市','{\"reservationId\":33,\"status\":\"1\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-21 17:10:15',40),(9008,'设备分类',3,'com.ruoyi.web.controller.lab.LabCategoryController.remove()','DELETE',1,'admin','研发部门','/lab/category/999','10.12.36.21','河南省新乡市','','{\"code\":500,\"msg\":\"操作失败：该分类下存在设备，无法删除\"}',1,'操作失败：该分类下存在设备，无法删除','2026-12-22 08:15:02',22),(9009,'设备预约',1,'com.ruoyi.web.controller.lab.LabReservationController.add()','POST',1,'student05','研发部门','/lab/reservation','10.12.36.21','河南省新乡市','{\"equipmentId\":4,\"useDate\":\"2026-12-23\",\"startTime\":\"08:00\",\"endTime\":\"12:00\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-22 09:00:07',29),(9010,'设备预约',1,'com.ruoyi.web.controller.lab.LabReservationController.add()','POST',1,'student03','研发部门','/lab/reservation','10.12.36.21','河南省新乡市','{\"equipmentId\":10,\"useDate\":\"2026-12-23\",\"startTime\":\"14:00\",\"endTime\":\"18:00\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-22 11:10:21',33),(9011,'预约审批',2,'com.ruoyi.web.controller.lab.LabReservationController.approve()','PUT',1,'labadmin','研发部门','/lab/reservation/approve','10.12.36.21','河南省新乡市','{\"reservationId\":19,\"status\":\"1\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-22 10:30:11',44),(9012,'预约审批',2,'com.ruoyi.web.controller.lab.LabReservationController.approve()','PUT',1,'teacher01','研发部门','/lab/reservation/approve','10.12.36.21','河南省新乡市','{\"reservationId\":20,\"status\":\"1\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-22 15:20:36',51),(9013,'预约审批',2,'com.ruoyi.web.controller.lab.LabReservationController.approve()','PUT',1,'labadmin','研发部门','/lab/reservation/approve','10.12.36.21','河南省新乡市','{\"reservationId\":21,\"status\":\"2\",\"rejectReason\":\"该时段设备已安排集中实验，请改约其他时段\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-22 16:30:05',39),(9014,'设备借用',1,'com.ruoyi.web.controller.lab.LabBorrowController.borrow()','POST',1,'labadmin','研发部门','/lab/borrow','10.12.36.21','河南省新乡市','{\"reservationId\":18,\"returnCheck\":\"\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-22 09:05:12',63),(9015,'设备归还',2,'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()','PUT',1,'labadmin','研发部门','/lab/borrow/return','10.12.36.21','河南省新乡市','{\"borrowId\":8,\"returnCheck\":\"外观完好，配件齐全\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-22 11:50:08',58),(9016,'设备归还',2,'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()','PUT',1,'labadmin','研发部门','/lab/borrow/return','10.12.36.21','河南省新乡市','{\"borrowId\":21,\"returnCheck\":\"外观完好，数据线齐全\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-22 17:45:20',55),(9017,'设备借用',1,'com.ruoyi.web.controller.lab.LabBorrowController.borrow()','POST',1,'labadmin','研发部门','/lab/borrow','10.12.36.21','河南省新乡市','{\"reservationId\":19,\"returnCheck\":\"\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-23 08:05:06',61),(9018,'设备归还',2,'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()','PUT',1,'labadmin','研发部门','/lab/borrow/return','10.12.36.21','河南省新乡市','{\"borrowId\":9,\"returnCheck\":\"探头、电源线齐全，运行正常\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-23 11:55:14',52),(9019,'设备借用',1,'com.ruoyi.web.controller.lab.LabBorrowController.borrow()','POST',1,'labadmin','研发部门','/lab/borrow','10.12.36.21','河南省新乡市','{\"reservationId\":20,\"returnCheck\":\"\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-23 14:05:03',60),(9020,'设备归还',2,'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()','PUT',1,'labadmin','研发部门','/lab/borrow/return','10.12.36.21','河南省新乡市','{\"borrowId\":10,\"returnCheck\":\"外观完好，配件齐全\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-23 17:45:11',56),(9021,'预约审批',2,'com.ruoyi.web.controller.lab.LabReservationController.approve()','PUT',1,'teacher01','研发部门','/lab/reservation/approve','10.12.36.21','河南省新乡市','{\"reservationId\":15,\"status\":\"1\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-23 16:00:08',46),(9022,'设备借用',1,'com.ruoyi.web.controller.lab.LabBorrowController.borrow()','POST',1,'labadmin','研发部门','/lab/borrow','10.12.36.21','河南省新乡市','{\"reservationId\":15,\"returnCheck\":\"\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-24 09:10:04',66),(9023,'设备借用',1,'com.ruoyi.web.controller.lab.LabBorrowController.borrow()','POST',1,'labadmin','研发部门','/lab/borrow','10.12.36.21','河南省新乡市','{\"reservationId\":22,\"returnCheck\":\"\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-24 08:05:20',59),(9024,'设备归还',2,'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()','PUT',1,'labadmin','研发部门','/lab/borrow/return','10.12.36.21','河南省新乡市','{\"borrowId\":11,\"returnCheck\":\"完好，已清点表笔\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-24 11:50:33',50),(9025,'设备归还',2,'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()','PUT',1,'labadmin','研发部门','/lab/borrow/return','10.12.36.21','河南省新乡市','{\"borrowId\":12,\"returnCheck\":\"开发板及仿真器齐全，完好\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-24 17:35:11',54),(9026,'设备预约',2,'com.ruoyi.web.controller.lab.LabReservationController.cancel()','PUT',1,'student04','研发部门','/lab/reservation/cancel/24','10.12.36.21','河南省新乡市','','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-23 16:20:45',27),(9027,'设备借用',1,'com.ruoyi.web.controller.lab.LabBorrowController.borrow()','POST',1,'labadmin','研发部门','/lab/borrow','10.12.36.21','河南省新乡市','{\"reservationId\":25,\"returnCheck\":\"\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-25 09:05:02',64),(9028,'设备归还',2,'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()','PUT',1,'labadmin','研发部门','/lab/borrow/return','10.12.36.21','河南省新乡市','{\"borrowId\":13,\"returnCheck\":\"外观完好，配件齐全\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-25 11:55:09',49),(9029,'设备借用',1,'com.ruoyi.web.controller.lab.LabBorrowController.borrow()','POST',1,'labadmin','研发部门','/lab/borrow','10.12.36.21','河南省新乡市','{\"reservationId\":14,\"returnCheck\":\"\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-27 09:05:19',62),(9030,'设备报修',1,'com.ruoyi.web.controller.lab.LabRepairController.add()','POST',1,'labadmin','研发部门','/lab/repair','10.12.36.21','河南省新乡市','{\"equipmentId\":23,\"faultDesc\":\"实验箱上电无反应，电源指示灯不亮\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-27 14:20:10',45),(9031,'设备报修',2,'com.ruoyi.web.controller.lab.LabRepairController.handle()','PUT',1,'labadmin','研发部门','/lab/repair/handle','10.12.36.21','河南省新乡市','{\"repairId\":5,\"status\":\"1\",\"repairUser\":\"外修-孙工\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-27 16:05:38',41),(9032,'预约审批',2,'com.ruoyi.web.controller.lab.LabReservationController.approve()','PUT',1,'labadmin','研发部门','/lab/reservation/approve','10.12.36.21','河南省新乡市','{\"reservationId\":14,\"status\":\"1\"}','{\"code\":500,\"msg\":\"审批失败：该预约已处理，请勿重复审批\"}',1,'审批失败：该预约已处理，请勿重复审批','2026-12-27 16:22:17',19),(9033,'设备借用',1,'com.ruoyi.web.controller.lab.LabBorrowController.borrow()','POST',1,'labadmin','研发部门','/lab/borrow','10.12.36.21','河南省新乡市','{\"reservationId\":28}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-26 09:05:14',61),(9034,'设备归还',2,'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()','PUT',1,'labadmin','研发部门','/lab/borrow/return','10.12.36.21','河南省新乡市','{\"borrowId\":16,\"returnCheck\":\"机身外观完好，电源适配器齐全\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-26 11:50:22',53),(9035,'预约审批',2,'com.ruoyi.web.controller.lab.LabReservationController.approve()','PUT',1,'teacher01','研发部门','/lab/reservation/approve','10.12.36.21','河南省新乡市','{\"reservationId\":16,\"status\":\"1\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-27 17:30:04',47),(9036,'设备台账',2,'com.ruoyi.web.controller.lab.LabEquipmentController.edit()','PUT',1,'admin','研发部门','/lab/equipment','10.12.36.21','河南省新乡市','{\"equipmentId\":17,\"keeper\":\"王老师\",\"model\":\"浪潮 NF5468M6（8×A100）\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-27 18:02:26',43),(9037,'预约审批',2,'com.ruoyi.web.controller.lab.LabReservationController.approve()','PUT',1,'labadmin','研发部门','/lab/reservation/approve','10.12.36.21','河南省新乡市','{\"reservationId\":17,\"status\":\"1\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-28 09:15:21',45),(9038,'设备借用',1,'com.ruoyi.web.controller.lab.LabBorrowController.borrow()','POST',1,'labadmin','研发部门','/lab/borrow','10.12.36.21','河南省新乡市','{\"reservationId\":34}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-28 08:05:17',60),(9039,'设备归还',2,'com.ruoyi.web.controller.lab.LabBorrowController.returnEquipment()','PUT',1,'labadmin','研发部门','/lab/borrow/return','10.12.36.21','河南省新乡市','{\"borrowId\":22,\"returnCheck\":\"开发板及仿真器齐全，完好\"}','{\"code\":200,\"msg\":\"操作成功\"}',0,'','2026-12-28 11:50:26',52),(9040,'设备台账',5,'com.ruoyi.web.controller.lab.LabEquipmentController.export()','POST',1,'labadmin','研发部门','/lab/equipment/export','10.12.36.21','河南省新乡市','{\"labId\":5}','{\"code\":200}',0,'','2026-12-28 09:52:41',128),(9041,'设备台账',5,'com.ruoyi.web.controller.lab.LabReservationController.export()','POST',1,'teacher01','研发部门','/lab/reservation/export','10.12.36.21','河南省新乡市','{\"status\":\"0\"}','{\"code\":200}',0,'','2026-12-28 09:58:03',96);
/*!40000 ALTER TABLE `sys_oper_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_post`
--

DROP TABLE IF EXISTS `sys_post`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_post` (
  `post_id` bigint NOT NULL AUTO_INCREMENT COMMENT '岗位ID',
  `post_code` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '岗位编码',
  `post_name` varchar(50) COLLATE utf8mb4_general_ci NOT NULL COMMENT '岗位名称',
  `post_sort` int NOT NULL COMMENT '显示顺序',
  `status` char(1) COLLATE utf8mb4_general_ci NOT NULL COMMENT '状态（0正常 1停用）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`post_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='岗位信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_post`
--

LOCK TABLES `sys_post` WRITE;
/*!40000 ALTER TABLE `sys_post` DISABLE KEYS */;
INSERT INTO `sys_post` VALUES (1,'ceo','董事长',1,'0','admin','2026-12-28 12:19:27','',NULL,''),(2,'se','项目经理',2,'0','admin','2026-12-28 12:19:27','',NULL,''),(3,'hr','人力资源',3,'0','admin','2026-12-28 12:19:27','',NULL,''),(4,'user','普通员工',4,'0','admin','2026-12-28 12:19:27','',NULL,'');
/*!40000 ALTER TABLE `sys_post` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_role`
--

DROP TABLE IF EXISTS `sys_role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_role` (
  `role_id` bigint NOT NULL AUTO_INCREMENT COMMENT '角色ID',
  `role_name` varchar(30) COLLATE utf8mb4_general_ci NOT NULL COMMENT '角色名称',
  `role_key` varchar(100) COLLATE utf8mb4_general_ci NOT NULL COMMENT '角色权限字符串',
  `role_sort` int NOT NULL COMMENT '显示顺序',
  `data_scope` char(1) COLLATE utf8mb4_general_ci DEFAULT '1' COMMENT '数据范围（1：全部数据权限 2：自定数据权限 3：本部门数据权限 4：本部门及以下数据权限 5：仅本人数据权限）',
  `menu_check_strictly` tinyint(1) DEFAULT '1' COMMENT '菜单树选择项是否关联显示',
  `dept_check_strictly` tinyint(1) DEFAULT '1' COMMENT '部门树选择项是否关联显示',
  `status` char(1) COLLATE utf8mb4_general_ci NOT NULL COMMENT '角色状态（0正常 1停用）',
  `del_flag` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`role_id`)
) ENGINE=InnoDB AUTO_INCREMENT=103 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='角色信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_role`
--

LOCK TABLES `sys_role` WRITE;
/*!40000 ALTER TABLE `sys_role` DISABLE KEYS */;
INSERT INTO `sys_role` VALUES (1,'超级管理员','admin',1,'1',1,1,'0','0','admin','2026-12-28 12:19:27','',NULL,'超级管理员'),(2,'普通角色','common',2,'2',1,1,'0','0','admin','2026-12-28 12:19:27','',NULL,'普通角色'),(101,'设备管理员','lab_manager',3,'1',1,1,'0','0','admin','2026-12-28 12:19:32','',NULL,'实验室设备管理员：管理分类、实验室、设备台账、预约审批、借还、报修、报废与数据导出'),(102,'学生','student',4,'5',1,1,'0','0','admin','2026-12-28 12:19:32','',NULL,'学生：浏览设备、提交预约、查看本人预约与借用、提交报修、导出本人数据');
/*!40000 ALTER TABLE `sys_role` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_role_dept`
--

DROP TABLE IF EXISTS `sys_role_dept`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_role_dept` (
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `dept_id` bigint NOT NULL COMMENT '部门ID',
  PRIMARY KEY (`role_id`,`dept_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='角色和部门关联表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_role_dept`
--

LOCK TABLES `sys_role_dept` WRITE;
/*!40000 ALTER TABLE `sys_role_dept` DISABLE KEYS */;
INSERT INTO `sys_role_dept` VALUES (2,100),(2,101),(2,105);
/*!40000 ALTER TABLE `sys_role_dept` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_role_menu`
--

DROP TABLE IF EXISTS `sys_role_menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_role_menu` (
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `menu_id` bigint NOT NULL COMMENT '菜单ID',
  PRIMARY KEY (`role_id`,`menu_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='角色和菜单关联表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_role_menu`
--

LOCK TABLES `sys_role_menu` WRITE;
/*!40000 ALTER TABLE `sys_role_menu` DISABLE KEYS */;
INSERT INTO `sys_role_menu` VALUES (2,1),(2,2),(2,3),(2,4),(2,100),(2,101),(2,102),(2,103),(2,104),(2,105),(2,106),(2,107),(2,108),(2,109),(2,110),(2,111),(2,112),(2,113),(2,114),(2,115),(2,116),(2,117),(2,500),(2,501),(2,1000),(2,1001),(2,1002),(2,1003),(2,1004),(2,1005),(2,1006),(2,1007),(2,1008),(2,1009),(2,1010),(2,1011),(2,1012),(2,1013),(2,1014),(2,1015),(2,1016),(2,1017),(2,1018),(2,1019),(2,1020),(2,1021),(2,1022),(2,1023),(2,1024),(2,1025),(2,1026),(2,1027),(2,1028),(2,1029),(2,1030),(2,1031),(2,1032),(2,1033),(2,1034),(2,1035),(2,1036),(2,1037),(2,1038),(2,1039),(2,1040),(2,1041),(2,1042),(2,1043),(2,1044),(2,1045),(2,1046),(2,1047),(2,1048),(2,1049),(2,1050),(2,1051),(2,1052),(2,1053),(2,1054),(2,1055),(2,1056),(2,1057),(2,1058),(2,1059),(2,1060),(101,2000),(101,2010),(101,2011),(101,2012),(101,2013),(101,2014),(101,2020),(101,2021),(101,2022),(101,2023),(101,2024),(101,2030),(101,2031),(101,2032),(101,2033),(101,2034),(101,2040),(101,2041),(101,2042),(101,2043),(101,2044),(101,2045),(101,2050),(101,2051),(101,2060),(101,2061),(101,2062),(101,2063),(101,2064),(101,2070),(101,2071),(101,2072),(101,2073),(101,2074),(101,2080),(102,2000),(102,2010),(102,2011),(102,2020),(102,2021),(102,2030),(102,2031),(102,2040),(102,2041),(102,2042),(102,2045),(102,2060),(102,2061),(102,2070),(102,2071),(102,2072),(102,2080);
/*!40000 ALTER TABLE `sys_role_menu` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_user`
--

DROP TABLE IF EXISTS `sys_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_user` (
  `user_id` bigint NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `dept_id` bigint DEFAULT NULL COMMENT '部门ID',
  `user_name` varchar(30) COLLATE utf8mb4_general_ci NOT NULL COMMENT '用户账号',
  `nick_name` varchar(30) COLLATE utf8mb4_general_ci NOT NULL COMMENT '用户昵称',
  `user_type` varchar(2) COLLATE utf8mb4_general_ci DEFAULT '00' COMMENT '用户类型（00系统用户）',
  `email` varchar(50) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '用户邮箱',
  `phonenumber` varchar(11) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '手机号码',
  `sex` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '用户性别（0男 1女 2未知）',
  `avatar` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '头像地址',
  `password` varchar(100) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '密码',
  `status` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '账号状态（0正常 1停用）',
  `del_flag` char(1) COLLATE utf8mb4_general_ci DEFAULT '0' COMMENT '删除标志（0代表存在 2代表删除）',
  `login_ip` varchar(128) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '最后登录IP',
  `login_date` datetime DEFAULT NULL COMMENT '最后登录时间',
  `pwd_update_date` datetime DEFAULT NULL COMMENT '密码最后更新时间',
  `create_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '' COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=107 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='用户信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_user`
--

LOCK TABLES `sys_user` WRITE;
/*!40000 ALTER TABLE `sys_user` DISABLE KEYS */;
INSERT INTO `sys_user` VALUES (1,103,'admin','若依','00','ry@163.com','15888888888','1','','$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2','0','0','127.0.0.1','2026-12-28 12:19:27','2026-12-28 12:19:27','admin','2026-12-28 12:19:27','',NULL,'管理员'),(2,105,'ry','若依','00','ry@qq.com','15666666666','1','','$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2','0','0','127.0.0.1','2026-12-28 12:19:27','2026-12-28 12:19:27','admin','2026-12-28 12:19:27','',NULL,'测试员'),(100,103,'student01','李同学','00','student01@example.com','13800000001','0','','$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2','0','0','',NULL,'2026-12-28 12:19:27','admin','2026-12-28 12:19:32','',NULL,'学生角色演示账号（密码同 admin）'),(101,103,'labadmin','王老师','00','labadmin@example.com','13800000002','0','','$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2','0','0','',NULL,'2026-12-28 12:19:27','admin','2026-12-28 12:19:32','',NULL,'设备管理员演示账号（密码同 admin）'),(102,103,'student02','张同学','00','student02@example.com','13800000003','1','','$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2','0','0','',NULL,'2026-12-28 12:19:27','admin','2026-12-28 12:19:32','',NULL,'学生角色演示账号2（密码同 admin）'),(103,103,'student03','陈思远','00','student03@example.com','13800000004','0','','$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2','0','0','',NULL,'2026-12-28 12:19:27','admin','2026-12-28 12:19:32','',NULL,'学生角色演示账号3（软件工程242班）'),(104,103,'student04','赵雨桐','00','student04@example.com','13800000005','1','','$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2','0','0','',NULL,'2026-12-28 12:19:27','admin','2026-12-28 12:19:32','',NULL,'学生角色演示账号4（软件工程242班）'),(105,103,'student05','周子涵','00','student05@example.com','13800000006','0','','$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2','0','0','',NULL,'2026-12-28 12:19:27','admin','2026-12-28 12:19:32','',NULL,'学生角色演示账号5（软件工程242班）'),(106,103,'teacher01','刘老师','00','teacher01@example.com','13800000007','0','','$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2','0','0','',NULL,'2026-12-28 12:19:27','admin','2026-12-28 12:19:32','',NULL,'设备管理员演示账号2（网络工程实验室负责人）');
/*!40000 ALTER TABLE `sys_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_user_post`
--

DROP TABLE IF EXISTS `sys_user_post`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_user_post` (
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `post_id` bigint NOT NULL COMMENT '岗位ID',
  PRIMARY KEY (`user_id`,`post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='用户与岗位关联表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_user_post`
--

LOCK TABLES `sys_user_post` WRITE;
/*!40000 ALTER TABLE `sys_user_post` DISABLE KEYS */;
INSERT INTO `sys_user_post` VALUES (1,1),(2,2);
/*!40000 ALTER TABLE `sys_user_post` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_user_role`
--

DROP TABLE IF EXISTS `sys_user_role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_user_role` (
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `role_id` bigint NOT NULL COMMENT '角色ID',
  PRIMARY KEY (`user_id`,`role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='用户和角色关联表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_user_role`
--

LOCK TABLES `sys_user_role` WRITE;
/*!40000 ALTER TABLE `sys_user_role` DISABLE KEYS */;
INSERT INTO `sys_user_role` VALUES (1,1),(2,2),(100,102),(101,101),(102,102),(103,102),(104,102),(105,102),(106,101);
/*!40000 ALTER TABLE `sys_user_role` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-28 12:19:34
