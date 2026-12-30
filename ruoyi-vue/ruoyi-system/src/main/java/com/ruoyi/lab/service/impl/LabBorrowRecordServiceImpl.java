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
import com.ruoyi.lab.domain.LabBorrowRecord;
import com.ruoyi.lab.domain.LabEquipment;
import com.ruoyi.lab.domain.LabReservation;
import com.ruoyi.lab.dto.BorrowCreateDTO;
import com.ruoyi.lab.dto.BorrowReturnDTO;
import com.ruoyi.lab.mapper.LabBorrowRecordMapper;
import com.ruoyi.lab.mapper.LabEquipmentMapper;
import com.ruoyi.lab.mapper.LabReservationMapper;
import com.ruoyi.lab.service.ILabBorrowRecordService;
import com.ruoyi.lab.vo.BorrowVO;

/**
 * 设备借用归还 服务层实现
 * <p>
 * 核心业务规则：
 * 1. 仅“已通过”的预约单可办理借出，借出后设备状态变为“借出”，预约为“已通过（使用中）”；
 * 2. 归还验收后设备状态回到“在库”，关联预约自动变为“已完成”；
 * 3. 超过应归还时间仍未归还的记录由定时任务标记为“逾期”。
 *
 * @author 第十组
 */
@Service
public class LabBorrowRecordServiceImpl implements ILabBorrowRecordService
{
    @Autowired
    private LabBorrowRecordMapper borrowMapper;

    @Autowired
    private LabReservationMapper reservationMapper;

    @Autowired
    private LabEquipmentMapper equipmentMapper;

    private boolean isManager()
    {
        return SecurityUtils.isAdmin() || SecurityUtils.hasRole("lab_manager");
    }

    @Override
    public List<LabBorrowRecord> selectBorrowList(LabBorrowRecord record)
    {
        // 查询前先刷新逾期状态，保证列表数据实时准确
        borrowMapper.markOverdue();
        if (!isManager())
        {
            record.setBorrowerId(SecurityUtils.getUserId());
        }
        return borrowMapper.selectBorrowList(record);
    }

    @Override
    public LabBorrowRecord selectBorrowById(Long borrowId)
    {
        LabBorrowRecord record = borrowMapper.selectBorrowById(borrowId);
        if (record != null && !isManager() && !record.getBorrowerId().equals(SecurityUtils.getUserId()))
        {
            throw new ServiceException("无权查看他人的借用信息");
        }
        return record;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int borrowEquipment(LabBorrowRecord record)
    {
        if (record.getReservationId() == null)
        {
            throw new ServiceException("借出失败：请选择已审批通过的预约单");
        }
        LabReservation reservation = reservationMapper.selectReservationById(record.getReservationId());
        if (reservation == null)
        {
            throw new ServiceException("借出失败：预约单不存在");
        }
        if (!"1".equals(reservation.getStatus()))
        {
            throw new ServiceException("借出失败：只有“已通过”状态的预约单才能办理借出");
        }
        LabEquipment equipment = equipmentMapper.selectEquipmentById(reservation.getEquipmentId());
        if (equipment == null)
        {
            throw new ServiceException("借出失败：预约设备不存在或已删除");
        }
        if (!"1".equals(equipment.getStatus()))
        {
            throw new ServiceException("借出失败：设备【" + equipment.getEquipmentName() + "】当前状态为“" + equipmentStatusText(equipment.getStatus()) + "”，无法办理借出");
        }
        if (borrowMapper.countActiveByReservationId(reservation.getReservationId()) > 0)
        {
            throw new ServiceException("借出失败：该预约单已办理借出且尚未归还");
        }
        Date now = new Date();
        if (record.getDueTime() == null)
        {
            Calendar cal = Calendar.getInstance();
            cal.setTime(reservation.getUseDate());
            cal.set(Calendar.HOUR_OF_DAY, 18);
            cal.set(Calendar.MINUTE, 0);
            cal.set(Calendar.SECOND, 0);
            cal.set(Calendar.MILLISECOND, 0);
            if (cal.getTime().before(now))
            {
                cal.add(Calendar.DAY_OF_MONTH, 1);
            }
            record.setDueTime(cal.getTime());
        }
        else if (record.getDueTime().before(now))
        {
            throw new ServiceException("借出失败：应归还时间必须晚于当前时间");
        }
        record.setBorrowNo(generateNo("BR"));
        record.setEquipmentId(reservation.getEquipmentId());
        record.setBorrowerId(reservation.getApplicantId());
        record.setBorrowerName(reservation.getApplicantName());
        record.setBorrowTime(now);
        record.setStatus("0");
        record.setCreateBy(SecurityUtils.getUsername());
        int rows = borrowMapper.insertBorrow(record);
        if (rows > 0)
        {
            // 仅当设备仍为“已预约”时流转为“借出”，若并发导致状态变化则回滚整笔借出
            int eqRows = equipmentMapper.updateEquipmentStatusIfCurrent(reservation.getEquipmentId(), "1", "2");
            if (eqRows == 0)
            {
                throw new ServiceException("借出失败：设备状态已发生变化，请刷新后重试");
            }
        }
        return rows;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int returnEquipment(LabBorrowRecord record)
    {
        LabBorrowRecord old = borrowMapper.selectBorrowById(record.getBorrowId());
        if (old == null)
        {
            throw new ServiceException("归还失败：借用记录不存在");
        }
        if ("1".equals(old.getStatus()))
        {
            throw new ServiceException("归还失败：该借用记录已归还，请勿重复操作");
        }
        LabBorrowRecord update = new LabBorrowRecord();
        update.setBorrowId(old.getBorrowId());
        update.setReturnTime(new Date());
        update.setReturnCheck(StringUtils.isNotEmpty(record.getReturnCheck()) ? record.getReturnCheck() : "外观完好，配件齐全");
        update.setUpdateBy(SecurityUtils.getUsername());
        int rows = borrowMapper.returnBorrow(update);
        if (rows == 0)
        {
            throw new ServiceException("归还失败：该借用记录已归还，请勿重复操作");
        }
        // 设备从“借出”回到“在库”（条件更新，防止并发下误改其他状态）
        int eqRows = equipmentMapper.updateEquipmentStatusIfCurrent(old.getEquipmentId(), "2", "0");
        if (eqRows == 0)
        {
            throw new ServiceException("归还失败：设备当前状态异常（非“借出”），请联系设备管理员处理");
        }
        // 关联预约单变为“已完成”
        if (old.getReservationId() != null)
        {
            reservationMapper.completeReservation(old.getReservationId(), SecurityUtils.getUsername());
        }
        return rows;
    }

    @Override
    public int deleteBorrowByIds(Long[] borrowIds)
    {
        for (Long borrowId : borrowIds)
        {
            LabBorrowRecord old = borrowMapper.selectBorrowById(borrowId);
            if (old != null && !"1".equals(old.getStatus()))
            {
                throw new ServiceException("删除失败：借用单【" + old.getBorrowNo() + "】尚未归还，不能删除");
            }
        }
        return borrowMapper.deleteBorrowByIds(borrowIds);
    }

    @Override
    public int markOverdue()
    {
        return borrowMapper.markOverdue();
    }

    @Override
    public BorrowVO selectBorrowVoById(Long borrowId)
    {
        LabBorrowRecord record = selectBorrowById(borrowId);
        return BorrowVO.from(record);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int borrowEquipment(BorrowCreateDTO dto)
    {
        LabBorrowRecord record = new LabBorrowRecord();
        BeanUtils.copyProperties(dto, record);
        return borrowEquipment(record);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int returnEquipment(BorrowReturnDTO dto)
    {
        LabBorrowRecord record = new LabBorrowRecord();
        BeanUtils.copyProperties(dto, record);
        return returnEquipment(record);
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