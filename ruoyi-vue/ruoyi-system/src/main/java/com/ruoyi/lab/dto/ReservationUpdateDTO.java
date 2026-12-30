package com.ruoyi.lab.dto;

import jakarta.validation.constraints.NotNull;

/**
 * 修改待审批预约请求 DTO
 * <p>
 * 继承提交 DTO 的可编辑字段，并补充预约单主键。
 *
 * @author 第十组
 */
public class ReservationUpdateDTO extends ReservationSubmitDTO
{
    /** 预约ID */
    @NotNull(message = "预约ID不能为空")
    private Long reservationId;

    public Long getReservationId()
    {
        return reservationId;
    }

    public void setReservationId(Long reservationId)
    {
        this.reservationId = reservationId;
    }
}
