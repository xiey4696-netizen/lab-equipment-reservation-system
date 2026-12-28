package com.ruoyi.lab.service;

import java.util.List;
import com.ruoyi.lab.domain.LabLaboratory;

/**
 * 实验室信息 服务层
 *
 * @author 第十组
 */
public interface ILabLaboratoryService
{
    public List<LabLaboratory> selectLaboratoryList(LabLaboratory laboratory);

    public LabLaboratory selectLaboratoryById(Long labId);

    public int insertLaboratory(LabLaboratory laboratory);

    public int updateLaboratory(LabLaboratory laboratory);

    public int deleteLaboratoryById(Long labId);

    public int deleteLaboratoryByIds(Long[] labIds);
}