package com.ruoyi.lab.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

/**
 * 预约审批请求 DTO
 * <p>
 * status：1=通过，2=驳回；驳回时 rejectReason 必填（由 Service 层校验）。
 *
 * @author 第十组
 */
public class ReservationApproveDTO
{
    /** 预约ID */
    @NotNull(message = "预约ID不能为空")
    private Long reservationId;

    /** 审批结果：1 通过 / 2 驳回 */
    @NotBlank(message = "审批结果不能为空")
    private String status;

    /** 驳回原因（驳回时必填） */
    private String rejectReason;

    public Long getReservationId()
    {
        return reservationId;
    }

    public void setReservationId(Long reservationId)
    {
        this.reservationId = reservationId;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
    }

    public String getRejectReason()
    {
        return rejectReason;
    }

    public void setRejectReason(String rejectReason)
    {
        this.rejectReason = rejectReason;
    }
}
