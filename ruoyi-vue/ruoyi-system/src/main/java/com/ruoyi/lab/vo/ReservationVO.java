package com.ruoyi.lab.vo;

import java.util.ArrayList;
import java.util.List;
import org.springframework.beans.BeanUtils;
import com.ruoyi.lab.domain.LabReservation;

/**
 * 预约信息展示 VO（View Object）
 * <p>
 * 在预约实体基础上补充状态中文文案，前端无需维护字典翻译即可直接展示；
 * 列表/详情接口统一返回本对象，避免持久化实体直接暴露给前端。
 *
 * @author 第十组
 */
public class ReservationVO extends LabReservation
{
    private static final long serialVersionUID = 1L;

    /** 预约状态中文文案 */
    private String statusText;

    /** 关联设备状态中文文案 */
    private String equipmentStatusText;

    /**
     * 实体转 VO（单个）
     */
    public static ReservationVO from(LabReservation entity)
    {
        if (entity == null)
        {
            return null;
        }
        ReservationVO vo = new ReservationVO();
        BeanUtils.copyProperties(entity, vo);
        vo.setStatusText(reservationStatusText(entity.getStatus()));
        vo.setEquipmentStatusText(equipmentStatusText(entity.getEquipmentStatus()));
        return vo;
    }

    /**
     * 实体列表转 VO 列表（保留分页 Page 信息由 Controller 处理）
     */
    public static List<ReservationVO> fromList(List<LabReservation> list)
    {
        List<ReservationVO> result = new ArrayList<>();
        if (list != null)
        {
            for (LabReservation entity : list)
            {
                result.add(from(entity));
            }
        }
        return result;
    }

    private static String reservationStatusText(String status)
    {
        if ("0".equals(status)) return "待审批";
        if ("1".equals(status)) return "已通过";
        if ("2".equals(status)) return "已驳回";
        if ("3".equals(status)) return "已取消";
        if ("4".equals(status)) return "已完成";
        return "未知";
    }

    private static String equipmentStatusText(String status)
    {
        if ("0".equals(status)) return "在库";
        if ("1".equals(status)) return "已预约";
        if ("2".equals(status)) return "借出";
        if ("3".equals(status)) return "维修中";
        if ("4".equals(status)) return "报废";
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

    public String getEquipmentStatusText()
    {
        return equipmentStatusText;
    }

    public void setEquipmentStatusText(String equipmentStatusText)
    {
        this.equipmentStatusText = equipmentStatusText;
    }
}
