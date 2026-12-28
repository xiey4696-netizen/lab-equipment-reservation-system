package com.ruoyi.lab.service.impl;

import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.lab.mapper.LabBorrowRecordMapper;
import com.ruoyi.lab.mapper.LabDashboardMapper;
import com.ruoyi.lab.service.ILabDashboardService;

/**
 * 统计看板 服务层实现
 *
 * @author 第十组
 */
@Service
public class LabDashboardServiceImpl implements ILabDashboardService
{
    @Autowired
    private LabDashboardMapper dashboardMapper;

    @Autowired
    private LabBorrowRecordMapper borrowMapper;

    private boolean isManager()
    {
        return SecurityUtils.isAdmin() || SecurityUtils.hasRole("lab_manager");
    }

    @Override
    public Map<String, Object> getDashboardData()
    {
        // 查询看板前先刷新逾期状态，保证“逾期未还”等指标实时准确
        borrowMapper.markOverdue();

        Map<String, Object> data = new LinkedHashMap<String, Object>();
        // 设备总览
        data.put("totalEquipment", dashboardMapper.countEquipmentTotal());
        data.put("inStockCount", dashboardMapper.countEquipmentByStatus("0"));
        data.put("reservedCount", dashboardMapper.countEquipmentByStatus("1"));
        data.put("borrowedCount", dashboardMapper.countEquipmentByStatus("2"));
        data.put("repairingCount", dashboardMapper.countEquipmentByStatus("3"));
        data.put("scrappedCount", dashboardMapper.countEquipmentByStatus("4"));
        // 资产与基础档案
        data.put("activeAssetValue", dashboardMapper.sumEquipmentPrice());
        data.put("categoryCount", dashboardMapper.countCategoryTotal());
        data.put("labCount", dashboardMapper.countLaboratoryTotal());
        // 预约 / 借用 / 报修待办
        data.put("pendingReservationCount", dashboardMapper.countReservationByStatus("0"));
        data.put("approvedReservationCount", dashboardMapper.countReservationByStatus("1"));
        data.put("completedReservationCount", dashboardMapper.countReservationByStatus("4"));
        data.put("borrowingCount", dashboardMapper.countBorrowByStatus("0"));
        data.put("returnedCount", dashboardMapper.countBorrowByStatus("1"));
        data.put("overdueCount", dashboardMapper.countBorrowByStatus("2"));
        data.put("pendingRepairCount", dashboardMapper.countRepairByStatus("0"));
        data.put("repairingTaskCount", dashboardMapper.countRepairByStatus("1"));
        data.put("finishedRepairCount", dashboardMapper.countRepairByStatus("2"));

        // 当前登录人视角：管理端返回待办清单，学生端返回“我的预约/借用”摘要
        boolean manager = isManager();
        Long userId = SecurityUtils.getUserId();
        data.put("isManager", manager);
        Map<String, Object> mySummary = new LinkedHashMap<String, Object>();
        mySummary.put("pendingReservationCount", dashboardMapper.countReservationByStatusAndApplicant("0", userId));
        mySummary.put("approvedReservationCount", dashboardMapper.countReservationByStatusAndApplicant("1", userId));
        mySummary.put("completedReservationCount", dashboardMapper.countReservationByStatusAndApplicant("4", userId));
        mySummary.put("borrowingCount", dashboardMapper.countBorrowByStatusAndBorrower("0", userId));
        mySummary.put("overdueCount", dashboardMapper.countBorrowByStatusAndBorrower("2", userId));
        data.put("mySummary", mySummary);
        data.put("myRecentReservations", dashboardMapper.selectMyRecentReservations(userId, 5));
        if (manager)
        {
            data.put("pendingReservationList", dashboardMapper.selectPendingReservationList(5));
            data.put("overdueBorrowList", dashboardMapper.selectOverdueBorrowList(5));
        }
        else
        {
            data.put("pendingReservationList", Collections.emptyList());
            data.put("overdueBorrowList", Collections.emptyList());
        }

        // 图表数据
        data.put("categoryStat", dashboardMapper.selectCategoryStat());
        data.put("labStat", dashboardMapper.selectLabStat());
        data.put("reservationTrend", dashboardMapper.selectReservationTrend());
        data.put("borrowStatusStat", dashboardMapper.selectBorrowStatusStat());
        data.put("repairStatusStat", dashboardMapper.selectRepairStatusStat());

        // 设备状态分布（仅返回数量大于 0 的状态）
        List<Map<String, Object>> equipmentStatusStat = new ArrayList<Map<String, Object>>();
        addStatusItem(equipmentStatusStat, "0", dashboardMapper.countEquipmentByStatus("0"));
        addStatusItem(equipmentStatusStat, "1", dashboardMapper.countEquipmentByStatus("1"));
        addStatusItem(equipmentStatusStat, "2", dashboardMapper.countEquipmentByStatus("2"));
        addStatusItem(equipmentStatusStat, "3", dashboardMapper.countEquipmentByStatus("3"));
        addStatusItem(equipmentStatusStat, "4", dashboardMapper.countEquipmentByStatus("4"));
        data.put("equipmentStatusStat", equipmentStatusStat);
        return data;
    }

    private void addStatusItem(List<Map<String, Object>> list, String status, int count)
    {
        if (count > 0)
        {
            Map<String, Object> item = new LinkedHashMap<String, Object>();
            item.put("name", status);
            item.put("value", count);
            list.add(item);
        }
    }
}