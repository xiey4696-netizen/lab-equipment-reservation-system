package com.ruoyi.lab.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.lab.domain.LabEquipment;
import com.ruoyi.lab.mapper.LabCategoryMapper;
import com.ruoyi.lab.mapper.LabEquipmentMapper;
import com.ruoyi.lab.mapper.LabLaboratoryMapper;
import com.ruoyi.lab.service.ILabEquipmentService;

/**
 * 设备台账 服务层实现
 *
 * @author 第十组
 */
@Service
public class LabEquipmentServiceImpl implements ILabEquipmentService
{
    @Autowired
    private LabEquipmentMapper equipmentMapper;

    @Autowired
    private LabCategoryMapper categoryMapper;

    @Autowired
    private LabLaboratoryMapper laboratoryMapper;

    @Override
    public List<LabEquipment> selectEquipmentList(LabEquipment equipment)
    {
        return equipmentMapper.selectEquipmentList(equipment);
    }

    @Override
    public LabEquipment selectEquipmentById(Long equipmentId)
    {
        return equipmentMapper.selectEquipmentById(equipmentId);
    }

    @Override
    public int insertEquipment(LabEquipment equipment)
    {
        checkCategoryAndLab(equipment);
        LabEquipment exist = equipmentMapper.selectEquipmentByAssetNo(equipment.getAssetNo());
        if (exist != null)
        {
            throw new ServiceException("新增失败：资产编号【" + equipment.getAssetNo() + "】已存在（含历史归档设备）");
        }
        // 新入库设备一律从“在库”开始，设备状态由业务流程驱动，不接受前端直接指定
        equipment.setStatus("0");
        return equipmentMapper.insertEquipment(equipment);
    }

    @Override
    public int updateEquipment(LabEquipment equipment)
    {
        checkCategoryAndLab(equipment);
        LabEquipment old = equipmentMapper.selectEquipmentById(equipment.getEquipmentId());
        if (old == null)
        {
            throw new ServiceException("修改失败：设备不存在");
        }
        LabEquipment exist = equipmentMapper.selectEquipmentByAssetNo(equipment.getAssetNo());
        if (exist != null && !exist.getEquipmentId().equals(equipment.getEquipmentId()))
        {
            throw new ServiceException("修改失败：资产编号【" + equipment.getAssetNo() + "】已被其他设备使用");
        }
        return equipmentMapper.updateEquipment(equipment);
    }

    @Override
    public int updateEquipmentStatus(Long equipmentId, String status)
    {
        return equipmentMapper.updateEquipmentStatus(equipmentId, status);
    }

    @Override
    public int scrapEquipment(Long equipmentId)
    {
        LabEquipment old = equipmentMapper.selectEquipmentById(equipmentId);
        if (old == null)
        {
            throw new ServiceException("报废失败：设备不存在或已删除");
        }
        if ("4".equals(old.getStatus()))
        {
            throw new ServiceException("报废失败：设备【" + old.getEquipmentName() + "】已处于报废状态，请勿重复操作");
        }
        if (!"0".equals(old.getStatus()))
        {
            throw new ServiceException("报废失败：仅“在库”设备可办理报废，设备【" + old.getEquipmentName() + "】当前状态为“" + equipmentStatusText(old.getStatus()) + "”");
        }
        int rows = equipmentMapper.updateEquipmentStatusIfCurrent(equipmentId, "0", "4");
        if (rows == 0)
        {
            throw new ServiceException("报废失败：设备状态已发生变化，请刷新后重试");
        }
        return rows;
    }

    private String equipmentStatusText(String status)
    {
        if ("0".equals(status)) return "在库";
        if ("1".equals(status)) return "已预约";
        if ("2".equals(status)) return "借出";
        if ("3".equals(status)) return "维修中";
        if ("4".equals(status)) return "报废";
        return "未知";
    }

    @Override
    public int deleteEquipmentByIds(Long[] equipmentIds)
    {
        for (Long equipmentId : equipmentIds)
        {
            LabEquipment equipment = equipmentMapper.selectEquipmentById(equipmentId);
            if (equipment == null)
            {
                continue;
            }
            String status = equipment.getStatus();
            if ("1".equals(status))
            {
                throw new ServiceException("删除失败：设备【" + equipment.getEquipmentName() + "】已被预约，请先取消对应预约");
            }
            if ("2".equals(status))
            {
                throw new ServiceException("删除失败：设备【" + equipment.getEquipmentName() + "】正在借出中，不允许删除");
            }
            if ("3".equals(status))
            {
                throw new ServiceException("删除失败：设备【" + equipment.getEquipmentName() + "】维修中，不允许删除");
            }
        }
        return equipmentMapper.deleteEquipmentByIds(equipmentIds);
    }

    private void checkCategoryAndLab(LabEquipment equipment)
    {
        if (equipment.getCategoryId() != null && categoryMapper.selectCategoryById(equipment.getCategoryId()) == null)
        {
            throw new ServiceException("所选设备分类不存在或已停用");
        }
        if (equipment.getLabId() != null && laboratoryMapper.selectLaboratoryById(equipment.getLabId()) == null)
        {
            throw new ServiceException("所选实验室不存在或已停用");
        }
    }
}