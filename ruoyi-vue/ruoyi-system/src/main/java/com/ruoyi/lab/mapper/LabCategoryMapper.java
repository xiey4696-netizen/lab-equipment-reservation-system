package com.ruoyi.lab.mapper;

import java.util.List;
import com.ruoyi.lab.domain.LabCategory;

/**
 * 设备分类 数据层
 *
 * @author 第十组
 */
public interface LabCategoryMapper
{
    public List<LabCategory> selectCategoryList(LabCategory category);

    public LabCategory selectCategoryById(Long categoryId);

    public LabCategory selectCategoryByName(String categoryName);

    public int insertCategory(LabCategory category);

    public int updateCategory(LabCategory category);

    public int deleteCategoryById(Long categoryId);

    public int deleteCategoryByIds(Long[] categoryIds);
}