package com.ruoyi.lab.service;

import java.util.List;
import com.ruoyi.lab.domain.LabEquipment;

/**
 * 设备台账 服务层
 *
 * @author 第十组
 */
public interface ILabEquipmentService
{
    public List<LabEquipment> selectEquipmentList(LabEquipment equipment);

    public LabEquipment selectEquipmentById(Long equipmentId);

    public int insertEquipment(LabEquipment equipment);

    public int updateEquipment(LabEquipment equipment);

    public int updateEquipmentStatus(Long equipmentId, String status);

    /**
     * 设备报废登记：仅“在库”设备可办理报废，报废后状态置为“报废(4)”
     */
    public int scrapEquipment(Long equipmentId);

    public int deleteEquipmentByIds(Long[] equipmentIds);
}