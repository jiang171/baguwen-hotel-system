package com.ruoyi.hotel.domain;

import java.math.BigDecimal;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 房间类型对象 hotel_room_type
 *
 * @author ruoyi
 */
public class HotelRoomType extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 房间类型ID */
    private Long roomTypeId;

    /** 所属酒店(部门ID) */
    @Excel(name = "所属酒店ID")
    private Long deptId;

    /** 所属酒店名称 */
    @Excel(name = "所属酒店")
    private String hotelName;

    /** 房间类型 */
    @Excel(name = "房间类型")
    private String typeName;

    /** 类型编号 */
    @Excel(name = "类型编号")
    private String typeCode;

    /** 房型简称 */
    @Excel(name = "房型简称")
    private String shortName;

    /** 房型图片 */
    @Excel(name = "房型图片")
    private String image;

    /** 可住人数 */
    @Excel(name = "可住人数")
    private Long capacity;

    /** 房间面积 */
    @Excel(name = "房间面积")
    private String area;

    /** 所属楼层 */
    @Excel(name = "所属楼层")
    private String floors;

    /** 每晚价格(元) */
    @Excel(name = "每晚价格")
    private BigDecimal price;

    /** 早餐(0无早 1单早 2双早) */
    @Excel(name = "早餐", readConverterExp = "0=无早,1=单早,2=双早")
    private String breakfastType;

    /** 取消政策 */
    @Excel(name = "取消政策")
    private String cancelPolicy;

    /** 房型标签 */
    @Excel(name = "房型标签")
    private String tags;

    public void setRoomTypeId(Long roomTypeId)
    {
        this.roomTypeId = roomTypeId;
    }

    public Long getRoomTypeId()
    {
        return roomTypeId;
    }

    public void setDeptId(Long deptId)
    {
        this.deptId = deptId;
    }

    public Long getDeptId()
    {
        return deptId;
    }

    public void setHotelName(String hotelName)
    {
        this.hotelName = hotelName;
    }

    public String getHotelName()
    {
        return hotelName;
    }

    public void setTypeName(String typeName)
    {
        this.typeName = typeName;
    }

    public String getTypeName()
    {
        return typeName;
    }

    public void setTypeCode(String typeCode)
    {
        this.typeCode = typeCode;
    }

    public String getTypeCode()
    {
        return typeCode;
    }

    public void setShortName(String shortName)
    {
        this.shortName = shortName;
    }

    public String getShortName()
    {
        return shortName;
    }

    public void setImage(String image)
    {
        this.image = image;
    }

    public String getImage()
    {
        return image;
    }

    public void setCapacity(Long capacity)
    {
        this.capacity = capacity;
    }

    public Long getCapacity()
    {
        return capacity;
    }

    public void setArea(String area)
    {
        this.area = area;
    }

    public String getArea()
    {
        return area;
    }

    public void setFloors(String floors)
    {
        this.floors = floors;
    }

    public String getFloors()
    {
        return floors;
    }

    public void setPrice(BigDecimal price)
    {
        this.price = price;
    }

    public BigDecimal getPrice()
    {
        return price;
    }

    public void setBreakfastType(String breakfastType)
    {
        this.breakfastType = breakfastType;
    }

    public String getBreakfastType()
    {
        return breakfastType;
    }

    public void setCancelPolicy(String cancelPolicy)
    {
        this.cancelPolicy = cancelPolicy;
    }

    public String getCancelPolicy()
    {
        return cancelPolicy;
    }

    public void setTags(String tags)
    {
        this.tags = tags;
    }

    public String getTags()
    {
        return tags;
    }

    @Override
    public String toString() {
        return new ToStringBuilder(this,ToStringStyle.MULTI_LINE_STYLE)
            .append("roomTypeId", getRoomTypeId())
            .append("deptId", getDeptId())
            .append("typeName", getTypeName())
            .append("typeCode", getTypeCode())
            .append("shortName", getShortName())
            .append("capacity", getCapacity())
            .append("area", getArea())
            .append("floors", getFloors())
            .append("price", getPrice())
            .append("breakfastType", getBreakfastType())
            .append("cancelPolicy", getCancelPolicy())
            .append("tags", getTags())
            .append("remark", getRemark())
            .toString();
    }
}
