package com.ruoyi.lab.service;

import java.util.Map;

/**
 * 统计看板 服务层
 *
 * @author 第十组
 */
public interface ILabDashboardService
{
    /**
     * 汇总设备、预约、借用、报修各维度统计数据
     */
    public Map<String, Object> getDashboardData();
}