package com.ruoyi.lab.service.impl;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import java.util.concurrent.ThreadLocalRandom;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.lab.domain.LabEquipment;
import com.ruoyi.lab.domain.LabRepairRecord;
import com.ruoyi.lab.mapper.LabEquipmentMapper;
import com.ruoyi.lab.mapper.LabRepairRecordMapper;
import com.ruoyi.lab.service.ILabRepairRecordService;

/**
 * 设备维修报修 服务层实现
 * <p>
 * 核心业务规则：
 * 1. 仅“在库”设备可提交报修，提交后设备状态变为“维修中”；
 * 2. 同一设备不允许存在多条未完成的报修单；
 * 3. 维修完成后设备状态恢复为“在库”。
 *
 * @author 第十组
 */
@Service
public class LabRepairRecordServiceImpl implements ILabRepairRecordService
{
    @Autowired
    private LabRepairRecordMapper repairMapper;

    @Autowired
    private LabEquipmentMapper equipmentMapper;

    private boolean isManager()
    {
        return SecurityUtils.isAdmin() || SecurityUtils.hasRole("lab_manager");
    }

    @Override
    public List<LabRepairRecord> selectRepairList(LabRepairRecord record)
    {
        if (!isManager())
        {
            record.setReporterId(SecurityUtils.getUserId());
        }
        return repairMapper.selectRepairList(record);
    }

    @Override
    public LabRepairRecord selectRepairById(Long repairId)
    {
        LabRepairRecord record = repairMapper.selectRepairById(repairId);
        if (record != null && !isManager() && !record.getReporterId().equals(SecurityUtils.getUserId()))
        {
            throw new ServiceException("无权查看他人的报修信息");
        }
        return record;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int insertRepair(LabRepairRecord record)
    {
        LabEquipment equipment = equipmentMapper.selectEquipmentById(record.getEquipmentId());
        if (equipment == null)
        {
            throw new ServiceException("报修失败：所选设备不存在或已删除");
        }
        if (!"0".equals(equipment.getStatus()))
        {
            throw new ServiceException("报修失败：设备【" + equipment.getEquipmentName() + "】当前状态为“" + equipmentStatusText(equipment.getStatus()) + "”，仅“在库”设备可提交报修（借用中请先归还，已预约请先取消预约）");
        }
        if (repairMapper.countUnfinishedByEquipmentId(record.getEquipmentId()) > 0)
        {
            throw new ServiceException("报修失败：该设备已存在未完成的报修单，请勿重复提交");
        }
        record.setRepairNo(generateNo("RP"));
        record.setReporterId(SecurityUtils.getUserId());
        record.setReporterName(SecurityUtils.getLoginUser().getUser().getNickName());
        record.setReportTime(new Date());
        record.setStatus("0");
        record.setCreateBy(SecurityUtils.getUsername());
        int rows = repairMapper.insertRepair(record);
        if (rows > 0)
        {
            // 设备进入“维修中”，不可再被预约（条件更新，防止并发下误改状态）
            int eqRows = equipmentMapper.updateEquipmentStatusIfCurrent(record.getEquipmentId(), "0", "3");
            if (eqRows == 0)
            {
                throw new ServiceException("报修失败：设备状态已发生变化，请刷新后重试");
            }
        }
        return rows;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int handleRepair(LabRepairRecord record)
    {
        LabRepairRecord old = repairMapper.selectRepairById(record.getRepairId());
        if (old == null)
        {
            throw new ServiceException("处理失败：报修单不存在");
        }
        if ("2".equals(old.getStatus()))
        {
            throw new ServiceException("处理失败：该报修单已维修完成，请勿重复处理");
        }
        String target = record.getStatus();
        String operator = StringUtils.isNotEmpty(record.getRepairUser()) ? record.getRepairUser()
                : SecurityUtils.getLoginUser().getUser().getNickName();
        if ("1".equals(target))
        {
            if (!"0".equals(old.getStatus()))
            {
                throw new ServiceException("处理失败：报修单已处于维修中状态");
            }
            int rows = repairMapper.startRepair(old.getRepairId(), operator, SecurityUtils.getUsername());
            if (rows == 0)
            {
                throw new ServiceException("处理失败：报修单状态已发生变化，请刷新后重试");
            }
            return rows;
        }
        if ("2".equals(target))
        {
            if (StringUtils.isEmpty(record.getRepairResult()))
            {
                throw new ServiceException("处理失败：请填写维修结果");
            }
            int rows = repairMapper.finishRepair(old.getRepairId(), operator, record.getRepairResult(),
                    new Date(), SecurityUtils.getUsername());
            if (rows == 0)
            {
                throw new ServiceException("处理失败：报修单状态已发生变化，请刷新后重试");
            }
            // 维修完成，设备从“维修中”回到“在库”
            int eqRows = equipmentMapper.updateEquipmentStatusIfCurrent(old.getEquipmentId(), "3", "0");
            if (eqRows == 0)
            {
                throw new ServiceException("处理失败：设备当前状态异常（非“维修中”），无法恢复为在库");
            }
            return rows;
        }
        throw new ServiceException("处理失败：不支持的报修处理状态");
    }

    @Override
    public int deleteRepairByIds(Long[] repairIds)
    {
        for (Long repairId : repairIds)
        {
            LabRepairRecord old = repairMapper.selectRepairById(repairId);
            if (old != null && !"2".equals(old.getStatus()))
            {
                throw new ServiceException("删除失败：报修单【" + old.getRepairNo() + "】尚未完成维修，不能删除");
            }
        }
        return repairMapper.deleteRepairByIds(repairIds);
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