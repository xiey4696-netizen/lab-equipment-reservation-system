package com.ruoyi.lab.mapper;

import java.util.Date;
import java.util.List;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.lab.domain.LabReservation;

/**
 * 设备预约申请 数据层
 *
 * @author 第十组
 */
public interface LabReservationMapper
{
    public List<LabReservation> selectReservationList(LabReservation reservation);

    public LabReservation selectReservationById(Long reservationId);

    public int insertReservation(LabReservation reservation);

    public int updateReservation(LabReservation reservation);

    public int approveReservation(LabReservation reservation);

    public int cancelReservation(@Param("reservationId") Long reservationId, @Param("updateBy") String updateBy);

    public int completeReservation(@Param("reservationId") Long reservationId, @Param("updateBy") String updateBy);

    public int deleteReservationById(Long reservationId);

    public int deleteReservationByIds(Long[] reservationIds);

    /**
     * 统计与指定设备、日期、时段冲突的预约数量（待审批、已通过视为占用）
     */
    public int countConflict(@Param("equipmentId") Long equipmentId, @Param("useDate") Date useDate,
            @Param("startTime") String startTime, @Param("endTime") String endTime, @Param("excludeId") Long excludeId);
}