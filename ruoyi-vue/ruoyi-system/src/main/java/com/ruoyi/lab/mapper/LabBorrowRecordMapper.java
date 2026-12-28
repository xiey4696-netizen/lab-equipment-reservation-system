package com.ruoyi.lab.mapper;

import java.util.List;
import com.ruoyi.lab.domain.LabBorrowRecord;

/**
 * 设备借用归还记录 数据层
 *
 * @author 第十组
 */
public interface LabBorrowRecordMapper
{
    public List<LabBorrowRecord> selectBorrowList(LabBorrowRecord record);

    public LabBorrowRecord selectBorrowById(Long borrowId);

    public int insertBorrow(LabBorrowRecord record);

    public int returnBorrow(LabBorrowRecord record);

    public int deleteBorrowById(Long borrowId);

    public int deleteBorrowByIds(Long[] borrowIds);

    /**
     * 将已超过应归还时间且仍处于借用中的记录标记为逾期
     */
    public int markOverdue();

    /**
     * 统计某预约单下未归还（借用中/逾期）的记录数
     */
    public int countActiveByReservationId(Long reservationId);
}