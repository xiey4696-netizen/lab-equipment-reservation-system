package com.ruoyi.lab.domain;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 实验室信息 lab_laboratory
 *
 * @author 第十组
 */
public class LabLaboratory extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 实验室ID */
    private Long labId;

    /** 实验室名称 */
    private String labName;

    /** 所在楼宇 */
    private String building;

    /** 房间号 */
    private String roomNo;

    /** 实验室负责人 */
    private String manager;

    /** 联系电话 */
    private String phone;

    /** 状态（0开放 1停用） */
    private String status;

    /** 删除标志（0代表存在 2代表删除） */
    private String delFlag;

    /** 该实验室下的设备数量（关联统计） */
    private Integer equipmentCount;

    public Long getLabId()
    {
        return labId;
    }

    public void setLabId(Long labId)
    {
        this.labId = labId;
    }

    @NotBlank(message = "实验室名称不能为空")
    @Size(min = 0, max = 60, message = "实验室名称不能超过60个字符")
    public String getLabName()
    {
        return labName;
    }

    public void setLabName(String labName)
    {
        this.labName = labName;
    }

    public String getBuilding()
    {
        return building;
    }

    public void setBuilding(String building)
    {
        this.building = building;
    }

    public String getRoomNo()
    {
        return roomNo;
    }

    public void setRoomNo(String roomNo)
    {
        this.roomNo = roomNo;
    }

    public String getManager()
    {
        return manager;
    }

    public void setManager(String manager)
    {
        this.manager = manager;
    }

    public String getPhone()
    {
        return phone;
    }

    public void setPhone(String phone)
    {
        this.phone = phone;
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

    public Integer getEquipmentCount()
    {
        return equipmentCount;
    }

    public void setEquipmentCount(Integer equipmentCount)
    {
        this.equipmentCount = equipmentCount;
    }
}