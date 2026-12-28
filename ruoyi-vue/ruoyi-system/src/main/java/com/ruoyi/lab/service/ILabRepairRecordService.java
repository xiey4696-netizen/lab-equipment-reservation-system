package com.ruoyi.lab.service;

import java.util.List;
import com.ruoyi.lab.domain.LabRepairRecord;

/**
 * 设备维修报修 服务层
 *
 * @author 第十组
 */
public interface ILabRepairRecordService
{
    public List<LabRepairRecord> selectRepairList(LabRepairRecord record);

    public LabRepairRecord selectRepairById(Long repairId);

    /**
     * 提交报修：设备状态置为“维修中”
     */
    public int insertRepair(LabRepairRecord record);

    /**
     * 处理报修：开始维修或完成维修
     */
    public int handleRepair(LabRepairRecord record);

    public int deleteRepairByIds(Long[] repairIds);
}