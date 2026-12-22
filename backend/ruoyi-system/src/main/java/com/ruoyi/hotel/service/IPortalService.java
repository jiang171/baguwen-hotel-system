package com.ruoyi.hotel.service;

import java.util.List;
import com.ruoyi.hotel.domain.Hotel;
import com.ruoyi.hotel.domain.HotelCustomer;
import com.ruoyi.hotel.domain.HotelOrder;
import com.ruoyi.hotel.domain.HotelRoom;
import com.ruoyi.hotel.domain.HotelRoomType;

/**
 * 前台官网/小程序 服务层
 *
 * @author ruoyi
 */
public interface IPortalService
{
    /** 门户: 营业中的酒店列表 */
    public List<Hotel> portalHotelList(Hotel hotel);

    /** 门户: 酒店详情 */
    public Hotel portalHotelDetail(Long hotelId);

    /** 门户: 酒店房型 */
    public List<HotelRoomType> portalRoomTypes(Long hotelId);

    /** 门户: 酒店可订房间 */
    public List<HotelRoom> portalRooms(Long hotelId, Long roomTypeId);

    /** 门户: 提交预约 */
    public HotelOrder reserve(HotelOrder order, String source);

    /** 门户: 小程序自助入住 */
    public HotelOrder portalCheckin(HotelOrder order);

    /** 门户: 我的订单 */
    public List<HotelOrder> myOrders(HotelOrder order);

    /** 门户: 取消订单 */
    public int cancelOrder(String orderNo, String phone);

    /** 门户: 对已有订单办理入住 */
    public HotelOrder checkinByOrder(String orderNo, String phone);

    /** 门户: 注册 */
    public int register(HotelCustomer customer);

    /** 门户: 登录 */
    public HotelCustomer login(String phone, String password);
}
