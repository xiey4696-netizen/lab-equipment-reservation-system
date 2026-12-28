package com.ruoyi.lab.domain;

import java.math.BigDecimal;
import java.util.Date;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 实验室设备台账 lab_equipment
 *
 * @author 第十组
 */
public class LabEquipment extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 设备ID */
    private Long equipmentId;

    /** 资产编号 */
    @Excel(name = "资产编号", width = 18)
    private String assetNo;

    /** 设备名称 */
    @Excel(name = "设备名称", width = 24)
    private String equipmentName;

    /** 设备分类ID */
    private Long categoryId;

    /** 规格型号 */
    @Excel(name = "规格型号", width = 26)
    private String model;

    /** 所属实验室ID */
    private Long labId;

    /** 设备状态（0在库 1已预约 2借出 3维修中 4报废） */
    @Excel(name = "设备状态", width = 12, readConverterExp = "0=在库,1=已预约,2=借出,3=维修中,4=报废")
    private String status;

    /** 采购单价（元） */
    @Excel(name = "采购单价(元)", width = 14, cellType = Excel.ColumnType.NUMERIC)
    private BigDecimal price;

    /** 采购日期 */
    @JsonFormat(pattern = "yyyy-MM-dd")
    @Excel(name = "采购日期", width = 14, dateFormat = "yyyy-MM-dd")
    private Date purchaseDate;

    /** 保管人 */
    @Excel(name = "保管人", width = 12)
    private String keeper;

    /** 删除标志（0代表存在 2代表删除） */
    private String delFlag;

    /** 分类名称（关联显示） */
    @Excel(name = "设备分类", width = 16)
    private String categoryName;

    /** 实验室名称（关联显示） */
    @Excel(name = "所属实验室", width = 22)
    private String labName;

    public Long getEquipmentId()
    {
        return equipmentId;
    }

    public void setEquipmentId(Long equipmentId)
    {
        this.equipmentId = equipmentId;
    }

    @NotBlank(message = "资产编号不能为空")
    @Size(min = 0, max = 40, message = "资产编号不能超过40个字符")
    public String getAssetNo()
    {
        return assetNo;
    }

    public void setAssetNo(String assetNo)
    {
        this.assetNo = assetNo;
    }

    @NotBlank(message = "设备名称不能为空")
    @Size(min = 0, max = 80, message = "设备名称不能超过80个字符")
    public String getEquipmentName()
    {
        return equipmentName;
    }

    public void setEquipmentName(String equipmentName)
    {
        this.equipmentName = equipmentName;
    }

    @NotNull(message = "设备分类不能为空")
    public Long getCategoryId()
    {
        return categoryId;
    }

    public void setCategoryId(Long categoryId)
    {
        this.categoryId = categoryId;
    }

    public String getModel()
    {
        return model;
    }

    public void setModel(String model)
    {
        this.model = model;
    }

    @NotNull(message = "所属实验室不能为空")
    public Long getLabId()
    {
        return labId;
    }

    public void setLabId(Long labId)
    {
        this.labId = labId;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
    }

    public BigDecimal getPrice()
    {
        return price;
    }

    public void setPrice(BigDecimal price)
    {
        this.price = price;
    }

    public Date getPurchaseDate()
    {
        return purchaseDate;
    }

    public void setPurchaseDate(Date purchaseDate)
    {
        this.purchaseDate = purchaseDate;
    }

    public String getKeeper()
    {
        return keeper;
    }

    public void setKeeper(String keeper)
    {
        this.keeper = keeper;
    }

    public String getDelFlag()
    {
        return delFlag;
    }

    public void setDelFlag(String delFlag)
    {
        this.delFlag = delFlag;
    }

    public String getCategoryName()
    {
        return categoryName;
    }

    public void setCategoryName(String categoryName)
    {
        this.categoryName = categoryName;
    }

    public String getLabName()
    {
        return labName;
    }

    public void setLabName(String labName)
    {
        this.labName = labName;
    }
}