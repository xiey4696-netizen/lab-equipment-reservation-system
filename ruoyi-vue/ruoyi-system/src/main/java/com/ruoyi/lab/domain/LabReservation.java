package com.ruoyi.lab.domain;

import java.util.Date;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;
import org.springframework.format.annotation.DateTimeFormat;

/**
 * 设备预约申请 lab_reservation
 *
 * @author 第十组
 */
public class LabReservation extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 预约ID */
    private Long reservationId;

    /** 预约单号 */
    @Excel(name = "预约单号", width = 22)
    private String reservationNo;

    /** 设备ID */
    private Long equipmentId;

    /** 申请人用户ID */
    private Long applicantId;

    /** 申请人姓名 */
    @Excel(name = "申请人", width = 12)
    private String applicantName;

    /** 预约使用日期 */
    @JsonFormat(pattern = "yyyy-MM-dd")
    @DateTimeFormat(pattern = "yyyy-MM-dd")
    @Excel(name = "使用日期", width = 14, dateFormat = "yyyy-MM-dd")
    private Date useDate;

    /** 开始时段（HH:mm） */
    @Excel(name = "开始时段", width = 10)
    private String startTime;

    /** 结束时段（HH:mm） */
    @Excel(name = "结束时段", width = 10)
    private String endTime;

    /** 使用事由 */
    @Excel(name = "使用事由", width = 32)
    private String purpose;

    /** 预约状态（0待审批 1已通过 2已驳回 3已取消 4已完成） */
    @Excel(name = "预约状态", width = 12, readConverterExp = "0=待审批,1=已通过,2=已驳回,3=已取消,4=已完成")
    private String status;

    /** 审批人用户ID */
    private Long approverId;

    /** 审批人姓名 */
    @Excel(name = "审批人", width = 12)
    private String approverName;

    /** 审批时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "审批时间", width = 20, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date approveTime;

    /** 驳回原因 */
    @Excel(name = "驳回原因", width = 28)
    private String rejectReason;

    /** 删除标志（0代表存在 2代表删除） */
    private String delFlag;

    /** 设备名称（关联显示） */
    @Excel(name = "设备名称", width = 24)
    private String equipmentName;

    /** 资产编号（关联显示） */
    @Excel(name = "资产编号", width = 18)
    private String assetNo;

    /** 实验室名称（关联显示） */
    @Excel(name = "所属实验室", width = 22)
    private String labName;

    /** 设备当前状态（关联显示） */
    private String equipmentStatus;

    public Long getReservationId()
    {
        return reservationId;
    }

    public void setReservationId(Long reservationId)
    {
        this.reservationId = reservationId;
    }

    public String getReservationNo()
    {
        return reservationNo;
    }

    public void setReservationNo(String reservationNo)
    {
        this.reservationNo = reservationNo;
    }

    @NotNull(message = "请选择预约设备")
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

    public String getApplicantName()
    {
        return applicantName;
    }

    public void setApplicantName(String applicantName)
    {
        this.applicantName = applicantName;
    }

    @NotNull(message = "请选择预约使用日期")
    public Date getUseDate()
    {
        return useDate;
    }

    public void setUseDate(Date useDate)
    {
        this.useDate = useDate;
    }

    @NotBlank(message = "请选择开始时段")
    public String getStartTime()
    {
        return startTime;
    }

    public void setStartTime(String startTime)
    {
        this.startTime = startTime;
    }

    @NotBlank(message = "请选择结束时段")
    public String getEndTime()
    {
        return endTime;
    }

    public void setEndTime(String endTime)
    {
        this.endTime = endTime;
    }

    @NotBlank(message = "请填写使用事由")
    @Size(min = 0, max = 255, message = "使用事由不能超过255个字符")
    public String getPurpose()
    {
        return purpose;
    }

    public void setPurpose(String purpose)
    {
        this.purpose = purpose;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
    }

    public Long getApproverId()
    {
        return approverId;
    }

    public void setApproverId(Long approverId)
    {
        this.approverId = approverId;
    }

    public String getApproverName()
    {
        return approverName;
    }

    public void setApproverName(String approverName)
    {
        this.approverName = approverName;
    }

    public Date getApproveTime()
    {
        return approveTime;
    }

    public void setApproveTime(Date approveTime)
    {
        this.approveTime = approveTime;
    }

    public String getRejectReason()
    {
        return rejectReason;
    }

    public void setRejectReason(String rejectReason)
    {
        this.rejectReason = rejectReason;
    }

    public String getDelFlag()
    {
        return delFlag;
    }

    public void setDelFlag(String delFlag)
    {
        this.delFlag = delFlag;
    }

    public String getEquipmentName()
    {
        return equipmentName;
    }

    public void setEquipmentName(String equipmentName)
    {
        this.equipmentName = equipmentName;
    }

    public String getAssetNo()
    {
        return assetNo;
    }

    public void setAssetNo(String assetNo)
    {
        this.assetNo = assetNo;
    }

    public String getLabName()
    {
        return labName;
    }

    public void setLabName(String labName)
    {
        this.labName = labName;
    }

    public String getEquipmentStatus()
    {
        return equipmentStatus;
    }

    public void setEquipmentStatus(String equipmentStatus)
    {
        this.equipmentStatus = equipmentStatus;
    }
}