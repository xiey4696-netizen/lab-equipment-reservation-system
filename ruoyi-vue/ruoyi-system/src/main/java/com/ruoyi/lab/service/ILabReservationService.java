package com.ruoyi.lab.service;

import java.util.List;
import com.ruoyi.lab.domain.LabReservation;
import com.ruoyi.lab.dto.ReservationApproveDTO;
import com.ruoyi.lab.dto.ReservationSubmitDTO;
import com.ruoyi.lab.dto.ReservationUpdateDTO;
import com.ruoyi.lab.vo.ReservationVO;

/**
 * 设备预约申请 服务层
 *
 * @author 第十组
 */
public interface ILabReservationService
{
    public List<LabReservation> selectReservationList(LabReservation reservation);

    public LabReservation selectReservationById(Long reservationId);

    /**
     * 详情查询并转换为展示 VO（含状态中文文案），同时执行归属校验
     */
    public ReservationVO selectReservationVoById(Long reservationId);

    public int insertReservation(LabReservation reservation);

    /**
     * 学生提交预约（DTO 入参，服务端回填申请人信息）
     */
    public int submitReservation(ReservationSubmitDTO dto);

    public int updateReservation(LabReservation reservation);

    /**
     * 修改待审批预约（DTO 入参）
     */
    public int updateReservation(ReservationUpdateDTO dto);

    /**
     * 预约审批（DTO 入参，事务 + 条件更新）
     */
    public int approveReservation(ReservationApproveDTO dto);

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