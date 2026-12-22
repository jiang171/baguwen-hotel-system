package com.ruoyi.hotel.domain;

import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 房间对象 hotel_room
 *
 * @author ruoyi
 */
public class HotelRoom extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 房间ID */
    private Long roomId;

    /** 所属酒店(部门ID) */
    @Excel(name = "所属酒店ID")
    private Long deptId;

    /** 所属酒店名称 */
    @Excel(name = "所属酒店")
    private String hotelName;

    /** 房间号 */
    @Excel(name = "房间号")
    private String roomNo;

    /** 房间类型ID */
    @Excel(name = "房间类型ID")
    private Long roomTypeId;

    /** 房间类型名称 */
    @Excel(name = "房间类型")
    private String typeName;

    /** 床型 */
    @Excel(name = "床型")
    private String bedType;

    /** 可住人数 */
    @Excel(name = "可住人数")
    private Long capacity;

    /** 房间面积 */
    @Excel(name = "房间面积")
    private String area;

    /** 所属楼层 */
    @Excel(name = "所属楼层")
    private String floor;

    /** 房间状态(0空闲 1已入住 2已预订 3维修) */
    @Excel(name = "房间状态", readConverterExp = "0=空闲,1=已入住,2=已预订,3=维修")
    private String roomStatus;

    /** 清洁状态(0已清洁 1待清洁 2清洁中) */
    @Excel(name = "清洁状态", readConverterExp = "0=已清洁,1=待清洁,2=清洁中")
    private String cleanStatus;

    public void setRoomId(Long roomId)
    {
        this.roomId = roomId;
    }

    public Long getRoomId()
    {
        return roomId;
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

    public void setRoomNo(String roomNo)
    {
        this.roomNo = roomNo;
    }

    public String getRoomNo()
    {
        return roomNo;
    }

    public void setRoomTypeId(Long roomTypeId)
    {
        this.roomTypeId = roomTypeId;
    }

    public Long getRoomTypeId()
    {
        return roomTypeId;
    }

    public void setTypeName(String typeName)
    {
        this.typeName = typeName;
    }

    public String getTypeName()
    {
        return typeName;
    }

    public void setBedType(String bedType)
    {
        this.bedType = bedType;
    }

    public String getBedType()
    {
        return bedType;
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

    public void setFloor(String floor)
    {
        this.floor = floor;
    }

    public String getFloor()
    {
        return floor;
    }

    public void setRoomStatus(String roomStatus)
    {
        this.roomStatus = roomStatus;
    }

    public String getRoomStatus()
    {
        return roomStatus;
    }

    public void setCleanStatus(String cleanStatus)
    {
        this.cleanStatus = cleanStatus;
    }

    public String getCleanStatus()
    {
        return cleanStatus;
    }

    @Override
    public String toString() {
        return new ToStringBuilder(this,ToStringStyle.MULTI_LINE_STYLE)
            .append("roomId", getRoomId())
            .append("deptId", getDeptId())
            .append("roomNo", getRoomNo())
            .append("roomTypeId", getRoomTypeId())
            .append("bedType", getBedType())
            .append("capacity", getCapacity())
            .append("area", getArea())
            .append("floor", getFloor())
            .append("roomStatus", getRoomStatus())
            .append("cleanStatus", getCleanStatus())
            .append("remark", getRemark())
            .toString();
    }
}
