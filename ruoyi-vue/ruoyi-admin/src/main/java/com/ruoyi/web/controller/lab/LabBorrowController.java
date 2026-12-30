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
import com.ruoyi.lab.domain.LabBorrowRecord;
import com.ruoyi.lab.dto.BorrowCreateDTO;
import com.ruoyi.lab.dto.BorrowReturnDTO;
import com.ruoyi.lab.service.ILabBorrowRecordService;
import com.ruoyi.lab.vo.BorrowVO;

/**
 * 设备借用归还 信息操作处理
 * <p>
 * 借出/归还入参使用 DTO，列表与详情出参使用 BorrowVO。
 *
 * @author 第十组
 */
@RestController
@RequestMapping("/lab/borrow")
public class LabBorrowController extends BaseController
{
    @Autowired
    private ILabBorrowRecordService borrowRecordService;

    @PreAuthorize("@ss.hasPermi('lab:borrow:list')")
    @GetMapping("/list")
    public TableDataInfo list(LabBorrowRecord record)
    {
        startPage();
        List<LabBorrowRecord> list = borrowRecordService.selectBorrowList(record);
        TableDataInfo table = getDataTable(list);
        table.setRows(BorrowVO.fromList(list));
        return table;
    }

    @PreAuthorize("@ss.hasPermi('lab:borrow:query')")
    @GetMapping(value = "/{borrowId}")
    public AjaxResult getInfo(@PathVariable Long borrowId)
    {
        return success(borrowRecordService.selectBorrowVoById(borrowId));
    }

    /**
     * 借出登记：根据已通过的预约单登记借出（DTO 只接收预约单ID与应还时间）
     */
    @PreAuthorize("@ss.hasPermi('lab:borrow:add')")
    @Log(title = "设备借出", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody BorrowCreateDTO dto)
    {
        return toAjax(borrowRecordService.borrowEquipment(dto));
    }

    /**
     * 归还验收：登记归还时间与验收情况
     */
    @PreAuthorize("@ss.hasPermi('lab:borrow:return')")
    @Log(title = "设备归还", businessType = BusinessType.UPDATE)
    @PutMapping("/return")
    public AjaxResult returnEquipment(@Validated @RequestBody BorrowReturnDTO dto)
    {
        return toAjax(borrowRecordService.returnEquipment(dto));
    }

    @PreAuthorize("@ss.hasPermi('lab:borrow:remove')")
    @Log(title = "设备借用", businessType = BusinessType.DELETE)
    @DeleteMapping("/{borrowIds}")
    public AjaxResult remove(@PathVariable Long[] borrowIds)
    {
        return toAjax(borrowRecordService.deleteBorrowByIds(borrowIds));
    }

    /**
     * 导出借用归还记录（普通学生仅导出本人数据）
     */
    @PreAuthorize("@ss.hasPermi('lab:borrow:list')")
    @Log(title = "设备借用", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, LabBorrowRecord record)
    {
        List<LabBorrowRecord> list = borrowRecordService.selectBorrowList(record);
        ExcelUtil<LabBorrowRecord> util = new ExcelUtil<LabBorrowRecord>(LabBorrowRecord.class);
        util.exportExcel(response, list, "借用归还数据");
    }
}
