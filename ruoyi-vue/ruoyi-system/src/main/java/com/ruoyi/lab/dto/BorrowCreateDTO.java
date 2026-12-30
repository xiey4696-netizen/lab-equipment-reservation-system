package com.ruoyi.lab.dto;

import java.util.Date;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.validation.constraints.NotNull;

/**
 * 办理借出登记请求 DTO
 * <p>
 * 借出业务“凭已通过的预约单领设备”，前端只传 reservationId，
 * 设备、借用人等字段由服务端根据预约单回填，防止借错设备或伪造借用人。
 *
 * @author 第十组
 */
public class BorrowCreateDTO
{
    /** 已通过的预约ID */
    @NotNull(message = "请选择已审批通过的预约单")
    private Long reservationId;

    /** 应归还时间（可空，为空时服务端按预约日 18:00 计算） */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date dueTime;

    public Long getReservationId()
    {
        return reservationId;
    }

    public void setReservationId(Long reservationId)
    {
        this.reservationId = reservationId;
    }

    public Date getDueTime()
    {
        return dueTime;
    }

    public void setDueTime(Date dueTime)
    {
        this.dueTime = dueTime;
    }
}
