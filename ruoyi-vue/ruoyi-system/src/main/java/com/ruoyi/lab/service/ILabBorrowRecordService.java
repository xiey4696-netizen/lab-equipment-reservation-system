package com.ruoyi.lab.service;

import java.util.List;
import com.ruoyi.lab.domain.LabBorrowRecord;

/**
 * 设备借用归还 服务层
 *
 * @author 第十组
 */
public interface ILabBorrowRecordService
{
    public List<LabBorrowRecord> selectBorrowList(LabBorrowRecord record);

    public LabBorrowRecord selectBorrowById(Long borrowId);

    /**
     * 根据已通过的预约单办理借出登记
     */
    public int borrowEquipment(LabBorrowRecord record);

    /**
     * 归还验收
     */
    public int returnEquipment(LabBorrowRecord record);

    public int deleteBorrowByIds(Long[] borrowIds);

    /**
     * 将到期未还的记录标记为逾期（定时任务调用）
     */
    public int markOverdue();
}