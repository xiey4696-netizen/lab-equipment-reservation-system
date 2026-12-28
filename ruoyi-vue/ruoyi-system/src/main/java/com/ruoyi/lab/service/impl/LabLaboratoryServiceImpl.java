package com.ruoyi.lab.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.lab.domain.LabLaboratory;
import com.ruoyi.lab.mapper.LabEquipmentMapper;
import com.ruoyi.lab.mapper.LabLaboratoryMapper;
import com.ruoyi.lab.service.ILabLaboratoryService;

/**
 * 实验室信息 服务层实现
 *
 * @author 第十组
 */
@Service
public class LabLaboratoryServiceImpl implements ILabLaboratoryService
{
    @Autowired
    private LabLaboratoryMapper laboratoryMapper;

    @Autowired
    private LabEquipmentMapper equipmentMapper;

    @Override
    public List<LabLaboratory> selectLaboratoryList(LabLaboratory laboratory)
    {
        return laboratoryMapper.selectLaboratoryList(laboratory);
    }

    @Override
    public LabLaboratory selectLaboratoryById(Long labId)
    {
        return laboratoryMapper.selectLaboratoryById(labId);
    }

    @Override
    public int insertLaboratory(LabLaboratory laboratory)
    {
        LabLaboratory exist = laboratoryMapper.selectLaboratoryByName(laboratory.getLabName());
        if (exist != null)
        {
            throw new ServiceException("新增失败：实验室名称【" + laboratory.getLabName() + "】已存在");
        }
        return laboratoryMapper.insertLaboratory(laboratory);
    }

    @Override
    public int updateLaboratory(LabLaboratory laboratory)
    {
        LabLaboratory exist = laboratoryMapper.selectLaboratoryByName(laboratory.getLabName());
        if (exist != null && !exist.getLabId().equals(laboratory.getLabId()))
        {
            throw new ServiceException("修改失败：实验室名称【" + laboratory.getLabName() + "】已存在");
        }
        return laboratoryMapper.updateLaboratory(laboratory);
    }

    @Override
    public int deleteLaboratoryById(Long labId)
    {
        int count = equipmentMapper.countEquipmentByLabId(labId);
        if (count > 0)
        {
            throw new ServiceException("删除失败：该实验室下仍有 " + count + " 台设备，请先调整设备所属实验室");
        }
        return laboratoryMapper.deleteLaboratoryById(labId);
    }

    @Override
    public int deleteLaboratoryByIds(Long[] labIds)
    {
        for (Long labId : labIds)
        {
            LabLaboratory lab = laboratoryMapper.selectLaboratoryById(labId);
            if (lab != null)
            {
                int count = equipmentMapper.countEquipmentByLabId(labId);
                if (count > 0)
                {
                    throw new ServiceException("删除失败：实验室【" + lab.getLabName() + "】下仍有 " + count + " 台设备");
                }
            }
        }
        return laboratoryMapper.deleteLaboratoryByIds(labIds);
    }
}