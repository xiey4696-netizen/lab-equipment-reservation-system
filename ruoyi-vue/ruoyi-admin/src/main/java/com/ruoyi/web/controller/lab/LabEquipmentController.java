package com.ruoyi.web.controller.lab;

import java.util.List;
import jakarta.servlet.http.HttpServletResponse;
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
import com.ruoyi.common.utils.poi.ExcelUtil;
import com.ruoyi.lab.domain.LabEquipment;
import com.ruoyi.lab.service.ILabEquipmentService;

/**
 * 实验室设备台账 信息操作处理
 *
 * @author 第十组
 */
@RestController
@RequestMapping("/lab/equipment")
public class LabEquipmentController extends BaseController
{
    @Autowired
    private ILabEquipmentService equipmentService;

    @PreAuthorize("@ss.hasPermi('lab:equipment:list')")
    @GetMapping("/list")
    public TableDataInfo list(LabEquipment equipment)
    {
        startPage();
        List<LabEquipment> list = equipmentService.selectEquipmentList(equipment);
        return getDataTable(list);
    }

    @PreAuthorize("@ss.hasPermi('lab:equipment:query')")
    @GetMapping(value = "/{equipmentId}")
    public AjaxResult getInfo(@PathVariable Long equipmentId)
    {
        return success(equipmentService.selectEquipmentById(equipmentId));
    }

    @PreAuthorize("@ss.hasPermi('lab:equipment:add')")
    @Log(title = "设备台账", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody LabEquipment equipment)
    {
        equipment.setCreateBy(getUsername());
        return toAjax(equipmentService.insertEquipment(equipment));
    }

    @PreAuthorize("@ss.hasPermi('lab:equipment:edit')")
    @Log(title = "设备台账", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody LabEquipment equipment)
    {
        equipment.setUpdateBy(getUsername());
        return toAjax(equipmentService.updateEquipment(equipment));
    }

    @PreAuthorize("@ss.hasPermi('lab:equipment:remove')")
    @Log(title = "设备台账", businessType = BusinessType.DELETE)
    @DeleteMapping("/{equipmentIds}")
    public AjaxResult remove(@PathVariable Long[] equipmentIds)
    {
        return toAjax(equipmentService.deleteEquipmentByIds(equipmentIds));
    }

    /**
     * 设备报废登记：仅“在库”设备可报废
     */
    @PreAuthorize("@ss.hasPermi('lab:equipment:edit')")
    @Log(title = "设备报废", businessType = BusinessType.UPDATE)
    @PutMapping("/scrap/{equipmentId}")
    public AjaxResult scrap(@PathVariable Long equipmentId)
    {
        return toAjax(equipmentService.scrapEquipment(equipmentId));
    }

    /**
     * 导出设备台账
     */
    @PreAuthorize("@ss.hasPermi('lab:equipment:list')")
    @Log(title = "设备台账", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, LabEquipment equipment)
    {
        List<LabEquipment> list = equipmentService.selectEquipmentList(equipment);
        ExcelUtil<LabEquipment> util = new ExcelUtil<LabEquipment>(LabEquipment.class);
        util.exportExcel(response, list, "设备台账数据");
    }
}