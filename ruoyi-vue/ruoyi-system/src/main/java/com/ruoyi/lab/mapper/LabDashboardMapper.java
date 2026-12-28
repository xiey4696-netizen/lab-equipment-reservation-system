package com.ruoyi.lab.mapper;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;

/**
 * 统计看板 数据层
 *
 * @author 第十组
 */
public interface LabDashboardMapper
{
    public int countEquipmentTotal();

    public int countEquipmentByStatus(String status);

    public int countReservationByStatus(String status);

    public int countBorrowByStatus(String status);

    public int countRepairByStatus(String status);

    /** 在册在用设备资产总值（不含报废设备） */
    public BigDecimal sumEquipmentPrice();

    /** 实验室总数 */
    public int countLaboratoryTotal();

    /** 设备分类总数 */
    public int countCategoryTotal();

    /** 统计某申请人指定状态的预约数量（学生端“我的预约”看板） */
    public int countReservationByStatusAndApplicant(@Param("status") String status, @Param("applicantId") Long applicantId);

    /** 统计某借用人指定状态的借用数量（学生端“我的借用”看板） */
    public int countBorrowByStatusAndBorrower(@Param("status") String status, @Param("borrowerId") Long borrowerId);

    /** 最新待审批预约列表（管理端待办） */
    public List<Map<String, Object>> selectPendingReservationList(@Param("limit") int limit);

    /** 逾期未还借用列表（管理端待办） */
    public List<Map<String, Object>> selectOverdueBorrowList(@Param("limit") int limit);

    /** 当前用户最近的预约记录（学生端看板） */
    public List<Map<String, Object>> selectMyRecentReservations(@Param("applicantId") Long applicantId, @Param("limit") int limit);

    /** 各分类设备数量：name=分类名称, value=数量 */
    public List<Map<String, Object>> selectCategoryStat();

    /** 各实验室设备数量：name=实验室名称, value=数量 */
    public List<Map<String, Object>> selectLabStat();

    /** 近 7 天预约趋势：label=日期, value=预约数 */
    public List<Map<String, Object>> selectReservationTrend();

    /** 借用状态分布：name=状态值, value=数量 */
    public List<Map<String, Object>> selectBorrowStatusStat();

    /** 报修状态分布：name=状态值, value=数量 */
    public List<Map<String, Object>> selectRepairStatusStat();
}