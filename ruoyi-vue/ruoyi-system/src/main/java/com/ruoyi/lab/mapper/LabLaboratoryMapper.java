package com.ruoyi.lab.mapper;

import java.util.List;
import com.ruoyi.lab.domain.LabLaboratory;

/**
 * 实验室信息 数据层
 *
 * @author 第十组
 */
public interface LabLaboratoryMapper
{
    public List<LabLaboratory> selectLaboratoryList(LabLaboratory laboratory);

    public LabLaboratory selectLaboratoryById(Long labId);

    public LabLaboratory selectLaboratoryByName(String labName);

    public int insertLaboratory(LabLaboratory laboratory);

    public int updateLaboratory(LabLaboratory laboratory);

    public int deleteLaboratoryById(Long labId);

    public int deleteLaboratoryByIds(Long[] labIds);
}