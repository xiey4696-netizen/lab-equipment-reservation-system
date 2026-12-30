package com.ruoyi.lab.service;

import java.util.List;
import com.ruoyi.lab.domain.LabBorrowRecord;
import com.ruoyi.lab.dto.BorrowCreateDTO;
import com.ruoyi.lab.dto.BorrowReturnDTO;
import com.ruoyi.lab.vo.BorrowVO;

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
     * 借用详情展示 VO（含状态中文文案），同时执行归属校验
     */
    public BorrowVO selectBorrowVoById(Long borrowId);

    /**
     * 根据已通过的预约单办理借出登记
     */
    public int borrowEquipment(LabBorrowRecord record);

    /**
     * 借出登记（DTO 入参，服务端依据预约单回填设备与借用人）
     */
    public int borrowEquipment(BorrowCreateDTO dto);

    /**
     * 归还验收
     */
    public int returnEquipment(LabBorrowRecord record);

    /**
     * 归还验收（DTO 入参）
     */
    public int returnEquipment(BorrowReturnDTO dto);

    public int deleteBorrowByIds(Long[] borrowIds);

    /**
     * 将到期未还的记录标记为逾期（定时任务调用）
     */
    public int markOverdue();
}