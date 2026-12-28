package com.ruoyi.web.controller.lab;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.core.page.TableDataInfo;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.lab.domain.LabCategory;
import com.ruoyi.lab.service.ILabCategoryService;

/**
 * 实验室设备分类 信息操作处理
 *
 * @author 第十组
 */
@RestController
@RequestMapping("/lab/category")
public class LabCategoryController extends BaseController
{
    @Autowired
    private ILabCategoryService categoryService;

    /**
     * 获取设备分类列表
     */
    @PreAuthorize("@ss.hasPermi('lab:category:list')")
    @GetMapping("/list")
    public TableDataInfo list(LabCategory category)
    {
        startPage();
        List<LabCategory> list = categoryService.selectCategoryList(category);
        return getDataTable(list);
    }

    /**
     * 获取设备分类详细信息
     */
    @PreAuthorize("@ss.hasPermi('lab:category:query')")
    @GetMapping(value = "/{categoryId}")
    public AjaxResult getInfo(@PathVariable Long categoryId)
    {
        return success(categoryService.selectCategoryById(categoryId));
    }

    /**
     * 新增设备分类
     */
    @PreAuthorize("@ss.hasPermi('lab:category:add')")
    @Log(title = "设备分类", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody LabCategory category)
    {
        category.setCreateBy(getUsername());
        return toAjax(categoryService.insertCategory(category));
    }

    /**
     * 修改设备分类
     */
    @PreAuthorize("@ss.hasPermi('lab:category:edit')")
    @Log(title = "设备分类", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody LabCategory category)
    {
        category.setUpdateBy(getUsername());
        return toAjax(categoryService.updateCategory(category));
    }

    /**
     * 删除设备分类
     */
    @PreAuthorize("@ss.hasPermi('lab:category:remove')")
    @Log(title = "设备分类", businessType = BusinessType.DELETE)
    @DeleteMapping("/{categoryIds}")
    public AjaxResult remove(@PathVariable Long[] categoryIds)
    {
        return toAjax(categoryService.deleteCategoryByIds(categoryIds));
    }
}