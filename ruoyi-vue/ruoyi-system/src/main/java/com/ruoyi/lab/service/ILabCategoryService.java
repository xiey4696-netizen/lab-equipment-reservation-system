package com.ruoyi.lab.service;

import java.util.List;
import com.ruoyi.lab.domain.LabCategory;

/**
 * 设备分类 服务层
 *
 * @author 第十组
 */
public interface ILabCategoryService
{
    public List<LabCategory> selectCategoryList(LabCategory category);

    public LabCategory selectCategoryById(Long categoryId);

    public int insertCategory(LabCategory category);

    public int updateCategory(LabCategory category);

    public int deleteCategoryById(Long categoryId);

    public int deleteCategoryByIds(Long[] categoryIds);
}