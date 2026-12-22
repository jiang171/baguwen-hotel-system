package com.ruoyi.hotel.domain;

import java.math.BigDecimal;
import java.util.Date;
import com.fasterxml.jackson.annotation.JsonFormat;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 订单对象 hotel_order (预约/开房/退房/租客统一生命周期)
 *
 * @author ruoyi
 */
public class HotelOrder extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 订单ID */
    private Long orderId;

    /** 订单号 */
    @Excel(name = "订单号")
    private String orderNo;

    /** 所属酒店(部门ID) */
    @Excel(name = "所属酒店ID")
    private Long deptId;

    /** 所属酒店名称 */
    @Excel(name = "所属酒店")
    private String hotelName;

    /** 所属酒店ID(门户下单用) */
    private Long hotelId;

    /** 房间ID */
    private Long roomId;

    /** 房间号 */
    @Excel(name = "房间号")
    private String roomNo;

    /** 房间类型ID */
    private Long roomTypeId;

    /** 房间类型名称 */
    @Excel(name = "房间类型")
    private String typeName;

    /** 所属楼层 */
    @Excel(name = "所属楼层")
    private String floor;

    /** 床型 */
    @Excel(name = "床型")
    private String bedType;

    /** 订单状态(0待确认 1已预订 2已入住 3已退房 4已取消) */
    @Excel(name = "订单状态", readConverterExp = "0=待确认,1=已预订,2=已入住,3=已退房,4=已取消")
    private String orderStatus;

    /** 登记人/预约人/租客姓名 */
    @Excel(name = "姓名")
    private String guestName;

    /** 联系电话 */
    @Excel(name = "联系电话")
    private String phone;

    /** 身份证号 */
    @Excel(name = "身份证号")
    private String idCard;

    /** 早餐份数 */
    @Excel(name = "早餐份数")
    private Long breakfastCount;

    /** 入住时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "入住时间", width = 30, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date checkInTime;

    /** 退房时间 */
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    @Excel(name = "退房时间", width = 30, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date checkOutTime;

    /** 押金(元) */
    @Excel(name = "押金(元)")
    private BigDecimal deposit;

    /** 每晚房价(元) */
    @Excel(name = "每晚房价")
    private BigDecimal roomPrice;

    /** 间数 */
    @Excel(name = "间数")
    private Long roomCount;

    /** 入住人数 */
    @Excel(name = "入住人数")
    private Long guestCount;

    /** 订单总价(元) */
    @Excel(name = "订单总价")
    private BigDecimal totalAmount;

    /** 预计到店时间 */
    @Excel(name = "预计到店")
    private String arrivalTime;

    /** 房间状态快照 */
    @Excel(name = "房间状态")
    private String roomStatus;

    /** 清洁状态快照 */
    @Excel(name = "清洁状态")
    private String cleanStatus;

    /** 租赁类型(0日租 1月租 2年租) */
    @Excel(name = "租赁类型", readConverterExp = "0=日租,1=月租,2=年租")
    private String rentType;

    /** 租期天数 */
    @Excel(name = "租期天数")
    private Long rentDays;

    /** 订单来源(1后台 2官网 3小程序) */
    @Excel(name = "订单来源", readConverterExp = "1=后台,2=官网,3=小程序")
    private String source;

    /** 客户ID(小程序用户) */
    private Long customerId;

    /** 搜索用: 订单状态集合(逗号分隔) */
    private String statuses;

    public void setOrderId(Long orderId)
    {
        this.orderId = orderId;
    }

    public Long getOrderId()
    {
        return orderId;
    }

    public void setOrderNo(String orderNo)
    {
        this.orderNo = orderNo;
    }

    public String getOrderNo()
    {
        return orderNo;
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

    public void setHotelId(Long hotelId)
    {
        this.hotelId = hotelId;
    }

    public Long getHotelId()
    {
        return hotelId;
    }

    public void setRoomId(Long roomId)
    {
        this.roomId = roomId;
    }

    public Long getRoomId()
    {
        return roomId;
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

    public void setFloor(String floor)
    {
        this.floor = floor;
    }

    public String getFloor()
    {
        return floor;
    }

    public void setBedType(String bedType)
    {
        this.bedType = bedType;
    }

    public String getBedType()
    {
        return bedType;
    }

    public void setOrderStatus(String orderStatus)
    {
        this.orderStatus = orderStatus;
    }

    public String getOrderStatus()
    {
        return orderStatus;
    }

    public void setGuestName(String guestName)
    {
        this.guestName = guestName;
    }

    public String getGuestName()
    {
        return guestName;
    }

    public void setPhone(String phone)
    {
        this.phone = phone;
    }

    public String getPhone()
    {
        return phone;
    }

    public void setIdCard(String idCard)
    {
        this.idCard = idCard;
    }

    public String getIdCard()
    {
        return idCard;
    }

    public void setBreakfastCount(Long breakfastCount)
    {
        this.breakfastCount = breakfastCount;
    }

    public Long getBreakfastCount()
    {
        return breakfastCount;
    }

    public void setCheckInTime(Date checkInTime)
    {
        this.checkInTime = checkInTime;
    }

    public Date getCheckInTime()
    {
        return checkInTime;
    }

    public void setCheckOutTime(Date checkOutTime)
    {
        this.checkOutTime = checkOutTime;
    }

    public Date getCheckOutTime()
    {
        return checkOutTime;
    }

    public void setDeposit(BigDecimal deposit)
    {
        this.deposit = deposit;
    }

    public BigDecimal getDeposit()
    {
        return deposit;
    }

    public void setRoomPrice(BigDecimal roomPrice)
    {
        this.roomPrice = roomPrice;
    }

    public BigDecimal getRoomPrice()
    {
        return roomPrice;
    }

    public void setRoomCount(Long roomCount)
    {
        this.roomCount = roomCount;
    }

    public Long getRoomCount()
    {
        return roomCount;
    }

    public void setGuestCount(Long guestCount)
    {
        this.guestCount = guestCount;
    }

    public Long getGuestCount()
    {
        return guestCount;
    }

    public void setTotalAmount(BigDecimal totalAmount)
    {
        this.totalAmount = totalAmount;
    }

    public BigDecimal getTotalAmount()
    {
        return totalAmount;
    }

    public void setArrivalTime(String arrivalTime)
    {
        this.arrivalTime = arrivalTime;
    }

    public String getArrivalTime()
    {
        return arrivalTime;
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

    public void setRentType(String rentType)
    {
        this.rentType = rentType;
    }

    public String getRentType()
    {
        return rentType;
    }

    public void setRentDays(Long rentDays)
    {
        this.rentDays = rentDays;
    }

    public Long getRentDays()
    {
        return rentDays;
    }

    public void setSource(String source)
    {
        this.source = source;
    }

    public String getSource()
    {
        return source;
    }

    public void setCustomerId(Long customerId)
    {
        this.customerId = customerId;
    }

    public Long getCustomerId()
    {
        return customerId;
    }

    public String getStatuses()
    {
        return statuses;
    }

    public void setStatuses(String statuses)
    {
        this.statuses = statuses;
    }

    @Override
    public String toString() {
        return new ToStringBuilder(this,ToStringStyle.MULTI_LINE_STYLE)
            .append("orderId", getOrderId())
            .append("orderNo", getOrderNo())
            .append("deptId", getDeptId())
            .append("roomId", getRoomId())
            .append("roomTypeId", getRoomTypeId())
            .append("orderStatus", getOrderStatus())
            .append("guestName", getGuestName())
            .append("phone", getPhone())
            .append("idCard", getIdCard())
            .append("checkInTime", getCheckInTime())
            .append("checkOutTime", getCheckOutTime())
            .append("deposit", getDeposit())
            .append("roomPrice", getRoomPrice())
            .append("roomCount", getRoomCount())
            .append("guestCount", getGuestCount())
            .append("totalAmount", getTotalAmount())
            .append("arrivalTime", getArrivalTime())
            .append("rentType", getRentType())
            .append("rentDays", getRentDays())
            .append("source", getSource())
            .append("remark", getRemark())
            .toString();
    }
}
