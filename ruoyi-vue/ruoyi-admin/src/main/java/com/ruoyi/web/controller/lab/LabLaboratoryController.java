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
import com.ruoyi.lab.domain.LabLaboratory;
import com.ruoyi.lab.service.ILabLaboratoryService;

/**
 * 实验室信息 信息操作处理
 *
 * @author 第十组
 */
@RestController
@RequestMapping("/lab/laboratory")
public class LabLaboratoryController extends BaseController
{
    @Autowired
    private ILabLaboratoryService laboratoryService;

    @PreAuthorize("@ss.hasPermi('lab:laboratory:list')")
    @GetMapping("/list")
    public TableDataInfo list(LabLaboratory laboratory)
    {
        startPage();
        List<LabLaboratory> list = laboratoryService.selectLaboratoryList(laboratory);
        return getDataTable(list);
    }

    @PreAuthorize("@ss.hasPermi('lab:laboratory:query')")
    @GetMapping(value = "/{labId}")
    public AjaxResult getInfo(@PathVariable Long labId)
    {
        return success(laboratoryService.selectLaboratoryById(labId));
    }

    @PreAuthorize("@ss.hasPermi('lab:laboratory:add')")
    @Log(title = "实验室信息", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody LabLaboratory laboratory)
    {
        laboratory.setCreateBy(getUsername());
        return toAjax(laboratoryService.insertLaboratory(laboratory));
    }

    @PreAuthorize("@ss.hasPermi('lab:laboratory:edit')")
    @Log(title = "实验室信息", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody LabLaboratory laboratory)
    {
        laboratory.setUpdateBy(getUsername());
        return toAjax(laboratoryService.updateLaboratory(laboratory));
    }

    @PreAuthorize("@ss.hasPermi('lab:laboratory:remove')")
    @Log(title = "实验室信息", businessType = BusinessType.DELETE)
    @DeleteMapping("/{labIds}")
    public AjaxResult remove(@PathVariable Long[] labIds)
    {
        return toAjax(laboratoryService.deleteLaboratoryByIds(labIds));
    }
}