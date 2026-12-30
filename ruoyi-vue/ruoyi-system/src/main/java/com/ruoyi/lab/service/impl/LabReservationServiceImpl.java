package com.ruoyi.lab.service.impl;

import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.List;
import java.util.concurrent.ThreadLocalRandom;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.lab.domain.LabEquipment;
import com.ruoyi.lab.domain.LabReservation;
import com.ruoyi.lab.dto.ReservationApproveDTO;
import com.ruoyi.lab.dto.ReservationSubmitDTO;
import com.ruoyi.lab.dto.ReservationUpdateDTO;
import com.ruoyi.lab.mapper.LabBorrowRecordMapper;
import com.ruoyi.lab.mapper.LabEquipmentMapper;
import com.ruoyi.lab.mapper.LabReservationMapper;
import com.ruoyi.lab.service.ILabReservationService;
import com.ruoyi.lab.vo.ReservationVO;

/**
 * 设备预约申请 服务层实现
 * <p>
 * 核心业务规则：
 * 1. 仅“在库”设备可提交预约，且同一设备同一日期时段不可重复预约；
 * 2. 审批通过后设备状态变为“已预约”，驳回/取消后释放；
 * 3. 学生只能查看本人预约，设备管理员/超级管理员可查看全部并审批。
 *
 * @author 第十组
 */
@Service
public class LabReservationServiceImpl implements ILabReservationService
{
    @Autowired
    private LabReservationMapper reservationMapper;

    @Autowired
    private LabEquipmentMapper equipmentMapper;

    @Autowired
    private LabBorrowRecordMapper borrowRecordMapper;

    private boolean isManager()
    {
        return SecurityUtils.isAdmin() || SecurityUtils.hasRole("lab_manager");
    }

    @Override
    public List<LabReservation> selectReservationList(LabReservation reservation)
    {
        if (!isManager())
        {
            reservation.setApplicantId(SecurityUtils.getUserId());
        }
        return reservationMapper.selectReservationList(reservation);
    }

    @Override
    public LabReservation selectReservationById(Long reservationId)
    {
        LabReservation reservation = reservationMapper.selectReservationById(reservationId);
        if (reservation != null && !isManager() && !reservation.getApplicantId().equals(SecurityUtils.getUserId()))
        {
            throw new ServiceException("无权查看他人的预约信息");
        }
        return reservation;
    }

    @Override
    public int insertReservation(LabReservation reservation)
    {
        validateTime(reservation.getStartTime(), reservation.getEndTime());
        LabEquipment equipment = equipmentMapper.selectEquipmentById(reservation.getEquipmentId());
        if (equipment == null)
        {
            throw new ServiceException("预约失败：所选设备不存在或已删除");
        }
        if (!"0".equals(equipment.getStatus()))
        {
            throw new ServiceException("预约失败：设备【" + equipment.getEquipmentName() + "】当前状态为“" + equipmentStatusText(equipment.getStatus()) + "”，暂不可预约");
        }
        if (isBeforeToday(reservation.getUseDate()))
        {
            throw new ServiceException("预约失败：预约使用日期不能早于今天");
        }
        int conflict = reservationMapper.countConflict(reservation.getEquipmentId(), reservation.getUseDate(),
                reservation.getStartTime(), reservation.getEndTime(), null);
        if (conflict > 0)
        {
            throw new ServiceException("预约失败：该设备在所选日期和时段已被预约，请更换时段");
        }
        reservation.setReservationNo(generateNo("RS"));
        reservation.setApplicantId(SecurityUtils.getUserId());
        reservation.setApplicantName(SecurityUtils.getLoginUser().getUser().getNickName());
        reservation.setStatus("0");
        reservation.setCreateBy(SecurityUtils.getUsername());
        return reservationMapper.insertReservation(reservation);
    }

    @Override
    public int updateReservation(LabReservation reservation)
    {
        LabReservation old = reservationMapper.selectReservationById(reservation.getReservationId());
        if (old == null)
        {
            throw new ServiceException("修改失败：预约单不存在");
        }
        if (!isManager() && !old.getApplicantId().equals(SecurityUtils.getUserId()))
        {
            throw new ServiceException("修改失败：无权修改他人的预约");
        }
        if (!"0".equals(old.getStatus()))
        {
            throw new ServiceException("修改失败：只有“待审批”状态的预约可以修改");
        }
        validateTime(reservation.getStartTime(), reservation.getEndTime());
        if (isBeforeToday(reservation.getUseDate()))
        {
            throw new ServiceException("修改失败：预约使用日期不能早于今天");
        }
        LabEquipment equipment = equipmentMapper.selectEquipmentById(reservation.getEquipmentId());
        if (equipment == null)
        {
            throw new ServiceException("修改失败：所选设备不存在或已删除");
        }
        if (!"0".equals(equipment.getStatus()))
        {
            throw new ServiceException("修改失败：设备【" + equipment.getEquipmentName() + "】当前状态为“" + equipmentStatusText(equipment.getStatus()) + "”，暂不可预约");
        }
        int conflict = reservationMapper.countConflict(reservation.getEquipmentId(), reservation.getUseDate(),
                reservation.getStartTime(), reservation.getEndTime(), reservation.getReservationId());
        if (conflict > 0)
        {
            throw new ServiceException("修改失败：该设备在所选日期和时段已被预约，请更换时段");
        }
        reservation.setUpdateBy(SecurityUtils.getUsername());
        return reservationMapper.updateReservation(reservation);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int cancelReservation(Long reservationId)
    {
        LabReservation old = reservationMapper.selectReservationById(reservationId);
        if (old == null)
        {
            throw new ServiceException("取消失败：预约单不存在");
        }
        if (!isManager() && !old.getApplicantId().equals(SecurityUtils.getUserId()))
        {
            throw new ServiceException("取消失败：无权取消他人的预约");
        }
        if (!"0".equals(old.getStatus()) && !"1".equals(old.getStatus()))
        {
            throw new ServiceException("取消失败：只有“待审批”或“已通过”的预约可以取消");
        }
        if (borrowRecordMapper.countActiveByReservationId(reservationId) > 0)
        {
            throw new ServiceException("取消失败：该预约已办理借出且设备尚未归还，请先归还设备");
        }
        int rows = reservationMapper.cancelReservation(reservationId, SecurityUtils.getUsername());
        if (rows == 0)
        {
            throw new ServiceException("取消失败：预约状态已发生变化，请刷新后重试");
        }
        if ("1".equals(old.getStatus()))
        {
            // 已通过的预约被取消，释放设备为“在库”（仅当设备仍为“已预约”时释放，避免误改其他状态）
            equipmentMapper.updateEquipmentStatusIfCurrent(old.getEquipmentId(), "1", "0");
        }
        return rows;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int approveReservation(Long reservationId, boolean approved, String rejectReason)
    {
        LabReservation old = reservationMapper.selectReservationById(reservationId);
        if (old == null)
        {
            throw new ServiceException("审批失败：预约单不存在");
        }
        if (!"0".equals(old.getStatus()))
        {
            throw new ServiceException("审批失败：该预约已处理，请勿重复审批");
        }
        LabReservation update = new LabReservation();
        update.setReservationId(reservationId);
        update.setApproverId(SecurityUtils.getUserId());
        update.setApproverName(SecurityUtils.getLoginUser().getUser().getNickName());
        update.setUpdateBy(SecurityUtils.getUsername());
        if (approved)
        {
            LabEquipment equipment = equipmentMapper.selectEquipmentById(old.getEquipmentId());
            if (equipment == null)
            {
                throw new ServiceException("审批失败：预约的设备不存在或已删除");
            }
            if (!"0".equals(equipment.getStatus()))
            {
                throw new ServiceException("审批失败：设备【" + equipment.getEquipmentName() + "】当前状态为“" + equipmentStatusText(equipment.getStatus()) + "”，无法通过该预约");
            }
            int conflict = reservationMapper.countConflict(old.getEquipmentId(), old.getUseDate(),
                    old.getStartTime(), old.getEndTime(), reservationId);
            if (conflict > 0)
            {
                throw new ServiceException("审批失败：该设备在同一日期时段已存在其他有效预约，请驳回后由申请人改约");
            }
            update.setStatus("1");
            update.setRejectReason("");
            int rows = reservationMapper.approveReservation(update);
            if (rows == 0)
            {
                throw new ServiceException("审批失败：该预约已处理，请勿重复审批");
            }
            // 仅当设备仍为“在库”时锁定为“已预约”，失败则整体回滚
            int eqRows = equipmentMapper.updateEquipmentStatusIfCurrent(old.getEquipmentId(), "0", "1");
            if (eqRows == 0)
            {
                throw new ServiceException("审批失败：设备状态已发生变化，请刷新后重试");
            }
            return rows;
        }
        if (StringUtils.isEmpty(rejectReason))
        {
            throw new ServiceException("驳回失败：请填写驳回原因");
        }
        update.setStatus("2");
        update.setRejectReason(rejectReason);
        int rows = reservationMapper.approveReservation(update);
        if (rows == 0)
        {
            throw new ServiceException("审批失败：该预约已处理，请勿重复审批");
        }
        return rows;
    }

    @Override
    public int completeAfterReturn(Long reservationId)
    {
        return reservationMapper.completeReservation(reservationId, SecurityUtils.getUsername());
    }

    @Override
    public int deleteReservationByIds(Long[] reservationIds)
    {
        for (Long reservationId : reservationIds)
        {
            LabReservation old = reservationMapper.selectReservationById(reservationId);
            if (old == null)
            {
                continue;
            }
            if (!isManager() && !old.getApplicantId().equals(SecurityUtils.getUserId()))
            {
                throw new ServiceException("删除失败：无权删除他人的预约");
            }
            if ("1".equals(old.getStatus()))
            {
                throw new ServiceException("删除失败：预约单【" + old.getReservationNo() + "】已通过审批，请先取消预约");
            }
        }
        return reservationMapper.deleteReservationByIds(reservationIds);
    }

    @Override
    public ReservationVO selectReservationVoById(Long reservationId)
    {
        LabReservation reservation = selectReservationById(reservationId);
        return ReservationVO.from(reservation);
    }

    @Override
    public int submitReservation(ReservationSubmitDTO dto)
    {
        LabReservation reservation = new LabReservation();
        BeanUtils.copyProperties(dto, reservation);
        return insertReservation(reservation);
    }

    @Override
    public int updateReservation(ReservationUpdateDTO dto)
    {
        LabReservation reservation = new LabReservation();
        BeanUtils.copyProperties(dto, reservation);
        return updateReservation(reservation);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int approveReservation(ReservationApproveDTO dto)
    {
        // 事务边界由本 DTO 入口方法开启，内部复用带条件更新的实体审批逻辑
        boolean approved = "1".equals(dto.getStatus());
        return approveReservation(dto.getReservationId(), approved, dto.getRejectReason());
    }

    private void validateTime(String startTime, String endTime)
    {
        String pattern = "^([01]\\d|2[0-3]):[0-5]\\d$";
        if (StringUtils.isEmpty(startTime) || StringUtils.isEmpty(endTime)
                || !startTime.matches(pattern) || !endTime.matches(pattern))
        {
            throw new ServiceException("预约时段格式不正确，应为 HH:mm");
        }
        if (startTime.compareTo(endTime) >= 0)
        {
            throw new ServiceException("预约失败：结束时间必须晚于开始时间");
        }
        if (startTime.compareTo("08:00") < 0 || endTime.compareTo("22:00") > 0)
        {
            throw new ServiceException("预约失败：实验室开放时段为 08:00 - 22:00");
        }
    }

    private boolean isBeforeToday(Date useDate)
    {
        if (useDate == null)
        {
            return true;
        }
        Calendar today = Calendar.getInstance();
        today.set(Calendar.HOUR_OF_DAY, 0);
        today.set(Calendar.MINUTE, 0);
        today.set(Calendar.SECOND, 0);
        today.set(Calendar.MILLISECOND, 0);
        return useDate.before(today.getTime());
    }

    private String generateNo(String prefix)
    {
        String time = new SimpleDateFormat("yyyyMMddHHmmss").format(new Date());
        return prefix + time + ThreadLocalRandom.current().nextInt(100, 1000);
    }

    private String equipmentStatusText(String status)
    {
        if ("0".equals(status)) return "在库";
        if ("1".equals(status)) return "已预约";
        if ("2".equals(status)) return "借出";
        if ("3".equals(status)) return "维修中";
        if ("4".equals(status)) return "报废";
        return "未知";
    }
}