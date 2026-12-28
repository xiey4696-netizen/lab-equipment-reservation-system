package com.ruoyi.lab.mapper;

import java.util.Date;
import java.util.List;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.lab.domain.LabRepairRecord;

/**
 * 设备维修报修记录 数据层
 *
 * @author 第十组
 */
public interface LabRepairRecordMapper
{
    public List<LabRepairRecord> selectRepairList(LabRepairRecord record);

    public LabRepairRecord selectRepairById(Long repairId);

    public int insertRepair(LabRepairRecord record);

    public int updateRepair(LabRepairRecord record);

    /**
     * 开始维修：仅“待处理(0)”状态可流转为“维修中(1)”
     */
    public int startRepair(@Param("repairId") Long repairId, @Param("repairUser") String repairUser, @Param("updateBy") String updateBy);

    /**
     * 完成维修：仅“待处理(0)/维修中(1)”状态可流转为“已完成(2)”
     */
    public int finishRepair(@Param("repairId") Long repairId, @Param("repairUser") String repairUser,
            @Param("repairResult") String repairResult, @Param("finishTime") Date finishTime, @Param("updateBy") String updateBy);

    public int deleteRepairById(Long repairId);

    public int deleteRepairByIds(Long[] repairIds);

    /**
     * 统计某设备未完成（待处理/维修中）的报修单数量
     */
    public int countUnfinishedByEquipmentId(Long equipmentId);
}