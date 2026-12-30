package com.ruoyi.lab.dto;

import java.util.Date;
import com.fasterxml.jackson.annotation.JsonFormat;
import org.springframework.format.annotation.DateTimeFormat;

/**
 * 预约列表多条件分页查询 DTO
 * <p>
 * 对应任务书“多条件分页查询”要求：预约单号、申请人、设备、状态、使用日期、设备名称。
 * 分页参数 pageNum/pageSize 由 PageHelper 从请求参数中读取，不在本对象内重复定义。
 *
 * @author 第十组
 */
public class ReservationQueryDTO
{
    /** 预约单号（模糊） */
    private String reservationNo;

    /** 申请人姓名（模糊） */
    private String applicantName;

    /** 设备ID */
    private Long equipmentId;

    /** 申请人ID（服务层对学生角色强制覆盖为当前登录用户） */
    private Long applicantId;

    /** 预约状态 */
    private String status;

    /** 使用日期（精确到天） */
    @JsonFormat(pattern = "yyyy-MM-dd")
    @DateTimeFormat(pattern = "yyyy-MM-dd")
    private Date useDate;

    /** 设备名称（模糊，关联设备表） */
    private String equipmentName;

    public String getReservationNo()
    {
        return reservationNo;
    }

    public void setReservationNo(String reservationNo)
    {
        this.reservationNo = reservationNo;
    }

    public String getApplicantName()
    {
        return applicantName;
    }

    public void setApplicantName(String applicantName)
    {
        this.applicantName = applicantName;
    }

    public Long getEquipmentId()
    {
        return equipmentId;
    }

    public void setEquipmentId(Long equipmentId)
    {
        this.equipmentId = equipmentId;
    }

    public Long getApplicantId()
    {
        return applicantId;
    }

    public void setApplicantId(Long applicantId)
    {
        this.applicantId = applicantId;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
    }

    public Date getUseDate()
    {
        return useDate;
    }

    public void setUseDate(Date useDate)
    {
        this.useDate = useDate;
    }

    public String getEquipmentName()
    {
        return equipmentName;
    }

    public void setEquipmentName(String equipmentName)
    {
        this.equipmentName = equipmentName;
    }
}
