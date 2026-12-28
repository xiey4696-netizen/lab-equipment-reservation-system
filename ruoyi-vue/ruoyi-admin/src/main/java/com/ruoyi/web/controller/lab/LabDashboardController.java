package com.ruoyi.web.controller.lab;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.lab.service.ILabDashboardService;

/**
 * 实验室设备统计看板
 *
 * @author 第十组
 */
@RestController
@RequestMapping("/lab/dashboard")
public class LabDashboardController extends BaseController
{
    @Autowired
    private ILabDashboardService dashboardService;

    /**
     * 获取看板汇总数据（设备总览、待办数量、各维度图表数据）
     */
    @PreAuthorize("@ss.hasPermi('lab:dashboard:view')")
    @GetMapping("/data")
    public AjaxResult data()
    {
        return success(dashboardService.getDashboardData());
    }
}