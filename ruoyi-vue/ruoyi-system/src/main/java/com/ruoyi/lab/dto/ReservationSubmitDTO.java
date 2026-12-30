package com.ruoyi.lab.dto;

import java.util.Date;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.springframework.format.annotation.DateTimeFormat;

/**
 * 学生提交预约申请请求 DTO
 * <p>
 * 只暴露前端提交所需字段，不直接接收持久化实体 LabReservation，
 * 避免前端越权写入 applicantId、status、approverId 等受控字段。
 *
 * @author 第十组
 */
public class ReservationSubmitDTO
{
    /** 预约设备ID */
    @NotNull(message = "请选择预约设备")
    private Long equipmentId;

    /** 预约使用日期（yyyy-MM-dd） */
    @NotNull(message = "请选择使用日期")
    @JsonFormat(pattern = "yyyy-MM-dd")
    @DateTimeFormat(pattern = "yyyy-MM-dd")
    private Date useDate;

    /** 开始时段（HH:mm） */
    @NotBlank(message = "请选择开始时段")
    private String startTime;

    /** 结束时段（HH:mm） */
    @NotBlank(message = "请选择结束时段")
    private String endTime;

    /** 使用事由 */
    @Size(max = 255, message = "使用事由不能超过255个字符")
    private String purpose;

    /** 备注 */
    @Size(max = 500, message = "备注不能超过500个字符")
    private String remark;

    public Long getEquipmentId()
    {
        return equipmentId;
    }

    public void setEquipmentId(Long equipmentId)
    {
        this.equipmentId = equipmentId;
    }

    public Date getUseDate()
    {
        return useDate;
    }

    public void setUseDate(Date useDate)
    {
        this.useDate = useDate;
    }

    public String getStartTime()
    {
        return startTime;
    }

    public void setStartTime(String startTime)
    {
        this.startTime = startTime;
    }

    public String getEndTime()
    {
        return endTime;
    }

    public void setEndTime(String endTime)
    {
        this.endTime = endTime;
    }

    public String getPurpose()
    {
        return purpose;
    }

    public void setPurpose(String purpose)
    {
        this.purpose = purpose;
    }

    public String getRemark()
    {
        return remark;
    }

    public void setRemark(String remark)
    {
        this.remark = remark;
    }
}
