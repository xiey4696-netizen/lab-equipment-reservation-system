package com.ruoyi.lab.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.lab.domain.LabCategory;
import com.ruoyi.lab.mapper.LabCategoryMapper;
import com.ruoyi.lab.mapper.LabEquipmentMapper;
import com.ruoyi.lab.service.ILabCategoryService;

/**
 * 设备分类 服务层实现
 *
 * @author 第十组
 */
@Service
public class LabCategoryServiceImpl implements ILabCategoryService
{
    @Autowired
    private LabCategoryMapper categoryMapper;

    @Autowired
    private LabEquipmentMapper equipmentMapper;

    @Override
    public List<LabCategory> selectCategoryList(LabCategory category)
    {
        return categoryMapper.selectCategoryList(category);
    }

    @Override
    public LabCategory selectCategoryById(Long categoryId)
    {
        return categoryMapper.selectCategoryById(categoryId);
    }

    @Override
    public int insertCategory(LabCategory category)
    {
        LabCategory exist = categoryMapper.selectCategoryByName(category.getCategoryName());
        if (exist != null)
        {
            throw new ServiceException("新增失败：分类名称【" + category.getCategoryName() + "】已存在");
        }
        return categoryMapper.insertCategory(category);
    }

    @Override
    public int updateCategory(LabCategory category)
    {
        LabCategory exist = categoryMapper.selectCategoryByName(category.getCategoryName());
        if (exist != null && !exist.getCategoryId().equals(category.getCategoryId()))
        {
            throw new ServiceException("修改失败：分类名称【" + category.getCategoryName() + "】已存在");
        }
        return categoryMapper.updateCategory(category);
    }

    @Override
    public int deleteCategoryById(Long categoryId)
    {
        int count = equipmentMapper.countEquipmentByCategoryId(categoryId);
        if (count > 0)
        {
            throw new ServiceException("删除失败：该分类下仍有 " + count + " 台设备，请先调整设备分类");
        }
        return categoryMapper.deleteCategoryById(categoryId);
    }

    @Override
    public int deleteCategoryByIds(Long[] categoryIds)
    {
        for (Long categoryId : categoryIds)
        {
            LabCategory category = categoryMapper.selectCategoryById(categoryId);
            if (category != null)
            {
                int count = equipmentMapper.countEquipmentByCategoryId(categoryId);
                if (count > 0)
                {
                    throw new ServiceException("删除失败：分类【" + category.getCategoryName() + "】下仍有 " + count + " 台设备");
                }
            }
        }
        return categoryMapper.deleteCategoryByIds(categoryIds);
    }
}