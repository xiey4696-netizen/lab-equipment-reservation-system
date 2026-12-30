package com.ruoyi.lab.vo;

import java.util.ArrayList;
import java.util.List;
import org.springframework.beans.BeanUtils;
import com.ruoyi.lab.domain.LabBorrowRecord;

/**
 * 借用归还信息展示 VO（View Object）
 * <p>
 * 在借用记录实体基础上补充借用状态中文文案。
 *
 * @author 第十组
 */
public class BorrowVO extends LabBorrowRecord
{
    private static final long serialVersionUID = 1L;

    /** 借用状态中文文案 */
    private String statusText;

    /**
     * 实体转 VO（单个）
     */
    public static BorrowVO from(LabBorrowRecord entity)
    {
        if (entity == null)
        {
            return null;
        }
        BorrowVO vo = new BorrowVO();
        BeanUtils.copyProperties(entity, vo);
        vo.setStatusText(borrowStatusText(entity.getStatus()));
        return vo;
    }

    /**
     * 实体列表转 VO 列表
     */
    public static List<BorrowVO> fromList(List<LabBorrowRecord> list)
    {
        List<BorrowVO> result = new ArrayList<>();
        if (list != null)
        {
            for (LabBorrowRecord entity : list)
            {
                result.add(from(entity));
            }
        }
        return result;
    }

    private static String borrowStatusText(String status)
    {
        if ("0".equals(status)) return "借用中";
        if ("1".equals(status)) return "已归还";
        if ("2".equals(status)) return "逾期";
        return "未知";
    }

    public String getStatusText()
    {
        return statusText;
    }

    public void setStatusText(String statusText)
    {
        this.statusText = statusText;
    }
}
