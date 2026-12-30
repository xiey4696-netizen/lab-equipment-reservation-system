package com.ruoyi.web.controller.lab;

import java.util.List;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.BeanUtils;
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
import com.ruoyi.lab.domain.LabReservation;
import com.ruoyi.lab.dto.ReservationApproveDTO;
import com.ruoyi.lab.dto.ReservationQueryDTO;
import com.ruoyi.lab.dto.ReservationSubmitDTO;
import com.ruoyi.lab.dto.ReservationUpdateDTO;
import com.ruoyi.lab.service.ILabReservationService;
import com.ruoyi.lab.vo.ReservationVO;

/**
 * 设备预约申请 / 预约审批 信息操作处理
 * <p>
 * 入参使用 DTO（提交/修改/审批/查询），出参使用 VO（ReservationVO），
 * 持久化实体 LabReservation 仅在 Service/Mapper 层流转。
 *
 * @author 第十组
 */
@RestController
@RequestMapping("/lab/reservation")
public class LabReservationController extends BaseController
{
    @Autowired
    private ILabReservationService reservationService;

    /**
     * 预约列表（预约申请页面与预约审批页面共用，服务层按角色过滤数据范围）
     * 多条件分页查询：ReservationQueryDTO 接收查询条件，PageHelper 物理分页。
     */
    @PreAuthorize("@ss.hasAnyPermi('lab:reservation:list,lab:reservation:audit')")
    @GetMapping("/list")
    public TableDataInfo list(ReservationQueryDTO query)
    {
        startPage();
        LabReservation reservation = new LabReservation();
        BeanUtils.copyProperties(query, reservation);
        List<LabReservation> list = reservationService.selectReservationList(reservation);
        TableDataInfo table = getDataTable(list);
        // 分页 total 来自 PageHelper 的 PageInfo，仅替换 rows 为 VO
        table.setRows(ReservationVO.fromList(list));
        return table;
    }

    @PreAuthorize("@ss.hasAnyPermi('lab:reservation:list,lab:reservation:audit')")
    @GetMapping(value = "/{reservationId}")
    public AjaxResult getInfo(@PathVariable Long reservationId)
    {
        return success(reservationService.selectReservationVoById(reservationId));
    }

    /**
     * 提交预约申请
     */
    @PreAuthorize("@ss.hasPermi('lab:reservation:add')")
    @Log(title = "设备预约", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody ReservationSubmitDTO dto)
    {
        return toAjax(reservationService.submitReservation(dto));
    }

    /**
     * 修改待审批预约
     */
    @PreAuthorize("@ss.hasPermi('lab:reservation:edit')")
    @Log(title = "设备预约", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody ReservationUpdateDTO dto)
    {
        return toAjax(reservationService.updateReservation(dto));
    }

    /**
     * 取消预约（申请人或设备管理员）
     */
    @PreAuthorize("@ss.hasAnyPermi('lab:reservation:cancel,lab:reservation:audit')")
    @Log(title = "设备预约", businessType = BusinessType.UPDATE)
    @PutMapping("/cancel/{reservationId}")
    public AjaxResult cancel(@PathVariable Long reservationId)
    {
        return toAjax(reservationService.cancelReservation(reservationId));
    }

    /**
     * 预约审批：status=1 通过，status=2 驳回（需填写 rejectReason）
     */
    @PreAuthorize("@ss.hasPermi('lab:reservation:approve')")
    @Log(title = "预约审批", businessType = BusinessType.UPDATE)
    @PutMapping("/approve")
    public AjaxResult approve(@Validated @RequestBody ReservationApproveDTO dto)
    {
        return toAjax(reservationService.approveReservation(dto));
    }

    @PreAuthorize("@ss.hasPermi('lab:reservation:remove')")
    @Log(title = "设备预约", businessType = BusinessType.DELETE)
    @DeleteMapping("/{reservationIds}")
    public AjaxResult remove(@PathVariable Long[] reservationIds)
    {
        return toAjax(reservationService.deleteReservationByIds(reservationIds));
    }

    /**
     * 导出预约申请（普通学生仅导出本人数据，管理端导出全部）
     * Excel 导出依赖实体上的 @Excel 注解，因此保留实体查询绑定。
     */
    @PreAuthorize("@ss.hasAnyPermi('lab:reservation:list,lab:reservation:audit')")
    @Log(title = "设备预约", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, LabReservation reservation)
    {
        List<LabReservation> list = reservationService.selectReservationList(reservation);
        ExcelUtil<LabReservation> util = new ExcelUtil<LabReservation>(LabReservation.class);
        util.exportExcel(response, list, "预约申请数据");
    }
}
