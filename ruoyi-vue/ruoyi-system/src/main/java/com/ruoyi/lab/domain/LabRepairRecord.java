package com.ruoyi.lab.domain;

import java.util.Date;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 设备维修报修记录 lab_repair_record
 *
 * @author 第十组
 */
public class LabRepairRecord extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 报修ID */
    private Long repairId;

    /** 报修单号 */
    @Excel(name = "报修单号", width = 22)
    private String repairNo;

    /** 设备ID */
    private Long equipmentId;

    /** 报修人用户ID */
    private Long reporterId;

    /** 报修人姓名 */
    @Excel(name = "报修人", width = 12)
    private String reporterName;

    /** 故障描述 */
    @Excel(name = "故障描述", width = 40)
    private String faultDesc;

    /** 报修时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "报修时间", width = 20, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date reportTime;

    /** 报修状态（0待处理 1维修中 2已完成） */
    @Excel(name = "报修状态", width = 12, readConverterExp = "0=待处理,1=维修中,2=已完成")
    private String status;

    /** 维修人 */
    @Excel(name = "维修人", width = 16)
    private String repairUser;

    /** 维修结果 */
    @Excel(name = "维修结果", width = 34)
    private String repairResult;

    /** 完成时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "完成时间", width = 20, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date finishTime;

    /** 删除标志（0代表存在 2代表删除） */
    private String delFlag;

    /** 设备名称（关联显示） */
    @Excel(name = "设备名称", width = 24)
    private String equipmentName;

    /** 资产编号（关联显示） */
    @Excel(name = "资产编号", width = 18)
    private String assetNo;

    public Long getRepairId()
    {
        return repairId;
    }

    public void setRepairId(Long repairId)
    {
        this.repairId = repairId;
    }

    public String getRepairNo()
    {
        return repairNo;
    }

    public void setRepairNo(String repairNo)
    {
        this.repairNo = repairNo;
    }

    @NotNull(message = "请选择报修设备")
    public Long getEquipmentId()
    {
        return equipmentId;
    }

    public void setEquipmentId(Long equipmentId)
    {
        this.equipmentId = equipmentId;
    }

    public Long getReporterId()
    {
        return reporterId;
    }

    public void setReporterId(Long reporterId)
    {
        this.reporterId = reporterId;
    }

    public String getReporterName()
    {
        return reporterName;
    }

    public void setReporterName(String reporterName)
    {
        this.reporterName = reporterName;
    }

    @NotBlank(message = "故障描述不能为空")
    @Size(min = 0, max = 500, message = "故障描述不能超过500个字符")
    public String getFaultDesc()
    {
        return faultDesc;
    }

    public void setFaultDesc(String faultDesc)
    {
        this.faultDesc = faultDesc;
    }

    public Date getReportTime()
    {
        return reportTime;
    }

    public void setReportTime(Date reportTime)
    {
        this.reportTime = reportTime;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
    }

    public String getRepairUser()
    {
        return repairUser;
    }

    public void setRepairUser(String repairUser)
    {
        this.repairUser = repairUser;
    }

    public String getRepairResult()
    {
        return repairResult;
    }

    public void setRepairResult(String repairResult)
    {
        this.repairResult = repairResult;
    }

    public Date getFinishTime()
    {
        return finishTime;
    }

    public void setFinishTime(Date finishTime)
    {
        this.finishTime = finishTime;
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
}