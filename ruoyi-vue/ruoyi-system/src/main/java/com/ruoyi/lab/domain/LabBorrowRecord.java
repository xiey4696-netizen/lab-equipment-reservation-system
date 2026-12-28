package com.ruoyi.lab.domain;

import java.util.Date;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 设备借用归还记录 lab_borrow_record
 *
 * @author 第十组
 */
public class LabBorrowRecord extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 借用记录ID */
    private Long borrowId;

    /** 借用单号 */
    @Excel(name = "借用单号", width = 22)
    private String borrowNo;

    /** 关联预约ID */
    private Long reservationId;

    /** 设备ID */
    private Long equipmentId;

    /** 借用人用户ID */
    private Long borrowerId;

    /** 借用人姓名 */
    @Excel(name = "借用人", width = 12)
    private String borrowerName;

    /** 借出时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "借出时间", width = 20, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date borrowTime;

    /** 应归还时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "应归还时间", width = 20, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date dueTime;

    /** 实际归还时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "实际归还时间", width = 20, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date returnTime;

    /** 归还验收情况 */
    @Excel(name = "归还验收", width = 28)
    private String returnCheck;

    /** 借用状态（0借用中 1已归还 2逾期） */
    @Excel(name = "借用状态", width = 12, readConverterExp = "0=借用中,1=已归还,2=逾期")
    private String status;

    /** 删除标志（0代表存在 2代表删除） */
    private String delFlag;

    /** 设备名称（关联显示） */
    @Excel(name = "设备名称", width = 24)
    private String equipmentName;

    /** 资产编号（关联显示） */
    @Excel(name = "资产编号", width = 18)
    private String assetNo;

    /** 预约单号（关联显示） */
    @Excel(name = "预约单号", width = 22)
    private String reservationNo;

    public Long getBorrowId()
    {
        return borrowId;
    }

    public void setBorrowId(Long borrowId)
    {
        this.borrowId = borrowId;
    }

    public String getBorrowNo()
    {
        return borrowNo;
    }

    public void setBorrowNo(String borrowNo)
    {
        this.borrowNo = borrowNo;
    }

    public Long getReservationId()
    {
        return reservationId;
    }

    public void setReservationId(Long reservationId)
    {
        this.reservationId = reservationId;
    }

    public Long getEquipmentId()
    {
        return equipmentId;
    }

    public void setEquipmentId(Long equipmentId)
    {
        this.equipmentId = equipmentId;
    }

    public Long getBorrowerId()
    {
        return borrowerId;
    }

    public void setBorrowerId(Long borrowerId)
    {
        this.borrowerId = borrowerId;
    }

    public String getBorrowerName()
    {
        return borrowerName;
    }

    public void setBorrowerName(String borrowerName)
    {
        this.borrowerName = borrowerName;
    }

    public Date getBorrowTime()
    {
        return borrowTime;
    }

    public void setBorrowTime(Date borrowTime)
    {
        this.borrowTime = borrowTime;
    }

    public Date getDueTime()
    {
        return dueTime;
    }

    public void setDueTime(Date dueTime)
    {
        this.dueTime = dueTime;
    }

    public Date getReturnTime()
    {
        return returnTime;
    }

    public void setReturnTime(Date returnTime)
    {
        this.returnTime = returnTime;
    }

    public String getReturnCheck()
    {
        return returnCheck;
    }

    public void setReturnCheck(String returnCheck)
    {
        this.returnCheck = returnCheck;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
    }

    public String getDelFlag()
    {
        return delFlag;
    }

    public void setDelFlag(String delFlag)
    {
        this.delFlag = delFlag;
    }

    public String getEquipmentName()
    {
        return equipmentName;
    }

    public void setEquipmentName(String equipmentName)
    {
        this.equipmentName = equipmentName;
    }

    public String getAssetNo()
    {
        return assetNo;
    }

    public void setAssetNo(String assetNo)
    {
        this.assetNo = assetNo;
    }

    public String getReservationNo()
    {
        return reservationNo;
    }

    public void setReservationNo(String reservationNo)
    {
        this.reservationNo = reservationNo;
    }
}