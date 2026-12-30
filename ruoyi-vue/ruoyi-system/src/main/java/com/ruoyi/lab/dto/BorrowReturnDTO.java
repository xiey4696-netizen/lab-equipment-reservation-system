package com.ruoyi.lab.dto;

import jakarta.validation.constraints.NotNull;

/**
 * 归还验收请求 DTO
 *
 * @author 第十组
 */
public class BorrowReturnDTO
{
    /** 借用记录ID */
    @NotNull(message = "借用记录ID不能为空")
    private Long borrowId;

    /** 归还验收情况（可空，为空时使用默认验收结论） */
    private String returnCheck;

    public Long getBorrowId()
    {
        return borrowId;
    }

    public void setBorrowId(Long borrowId)
    {
        this.borrowId = borrowId;
    }

    public String getReturnCheck()
    {
        return returnCheck;
    }

    public void setReturnCheck(String returnCheck)
    {
        this.returnCheck = returnCheck;
    }
}
