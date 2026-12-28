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
import com.ruoyi.lab.domain.LabRepairRecord;
import com.ruoyi.lab.service.ILabRepairRecordService;

/**
 * 设备维修报修 信息操作处理
 *
 * @author 第十组
 */
@RestController
@RequestMapping("/lab/repair")
public class LabRepairController extends BaseController
{
    @Autowired
    private ILabRepairRecordService repairRecordService;

    @PreAuthorize("@ss.hasPermi('lab:repair:list')")
    @GetMapping("/list")
    public TableDataInfo list(LabRepairRecord record)
    {
        startPage();
        List<LabRepairRecord> list = repairRecordService.selectRepairList(record);
        return getDataTable(list);
    }

    @PreAuthorize("@ss.hasPermi('lab:repair:query')")
    @GetMapping(value = "/{repairId}")
    public AjaxResult getInfo(@PathVariable Long repairId)
    {
        return success(repairRecordService.selectRepairById(repairId));
    }

    /**
     * 提交报修
     */
    @PreAuthorize("@ss.hasPermi('lab:repair:add')")
    @Log(title = "设备报修", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody LabRepairRecord record)
    {
        return toAjax(repairRecordService.insertRepair(record));
    }

    /**
     * 处理报修：status=1 开始维修，status=2 维修完成（需填写 repairResult）
     */
    @PreAuthorize("@ss.hasPermi('lab:repair:handle')")
    @Log(title = "设备报修", businessType = BusinessType.UPDATE)
    @PutMapping("/handle")
    public AjaxResult handle(@RequestBody LabRepairRecord record)
    {
        return toAjax(repairRecordService.handleRepair(record));
    }

    @PreAuthorize("@ss.hasPermi('lab:repair:remove')")
    @Log(title = "设备报修", businessType = BusinessType.DELETE)
    @DeleteMapping("/{repairIds}")
    public AjaxResult remove(@PathVariable Long[] repairIds)
    {
        return toAjax(repairRecordService.deleteRepairByIds(repairIds));
    }

    /**
     * 导出维修报修记录（普通学生仅导出本人数据）
     */
    @PreAuthorize("@ss.hasPermi('lab:repair:list')")
    @Log(title = "设备报修", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, LabRepairRecord record)
    {
        List<LabRepairRecord> list = repairRecordService.selectRepairList(record);
        ExcelUtil<LabRepairRecord> util = new ExcelUtil<LabRepairRecord>(LabRepairRecord.class);
        util.exportExcel(response, list, "维修报修数据");
    }
}