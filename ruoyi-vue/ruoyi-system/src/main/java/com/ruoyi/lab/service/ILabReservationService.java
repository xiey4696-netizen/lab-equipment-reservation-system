package com.ruoyi.lab.service;

import java.util.List;
import com.ruoyi.lab.domain.LabReservation;

/**
 * 设备预约申请 服务层
 *
 * @author 第十组
 */
public interface ILabReservationService
{
    public List<LabReservation> selectReservationList(LabReservation reservation);

    public LabReservation selectReservationById(Long reservationId);

    public int insertReservation(LabReservation reservation);

    public int updateReservation(LabReservation reservation);

    /**
     * 取消预约
     */
    public int cancelReservation(Long reservationId);

    /**
     * 审批预约
     *
     * @param reservationId 预约ID
     * @param approved 是否通过
     * @param rejectReason 驳回原因（驳回时必填）
     * @return 影响行数
     */
    public int approveReservation(Long reservationId, boolean approved, String rejectReason);

    /**
     * 归还后完成预约
     */
    public int completeAfterReturn(Long reservationId);

    public int deleteReservationByIds(Long[] reservationIds);
}