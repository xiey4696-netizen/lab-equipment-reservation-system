package com.ruoyi.lab.mapper;

import java.util.List;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.lab.domain.LabEquipment;

/**
 * 设备台账 数据层
 *
 * @author 第十组
 */
public interface LabEquipmentMapper
{
    public List<LabEquipment> selectEquipmentList(LabEquipment equipment);

    public LabEquipment selectEquipmentById(Long equipmentId);

    public LabEquipment selectEquipmentByAssetNo(String assetNo);

    public int insertEquipment(LabEquipment equipment);

    public int updateEquipment(LabEquipment equipment);

    public int updateEquipmentStatus(@Param("equipmentId") Long equipmentId, @Param("status") String status);

    /**
     * 仅当设备当前状态等于 whereStatus 时才更新为 toStatus（CAS 乐观校验，防止并发导致状态错乱）
     */
    public int updateEquipmentStatusIfCurrent(@Param("equipmentId") Long equipmentId, @Param("whereStatus") String whereStatus, @Param("toStatus") String toStatus);

    public int deleteEquipmentById(Long equipmentId);

    public int deleteEquipmentByIds(Long[] equipmentIds);

    public int countEquipmentByCategoryId(Long categoryId);

    public int countEquipmentByLabId(Long labId);
}