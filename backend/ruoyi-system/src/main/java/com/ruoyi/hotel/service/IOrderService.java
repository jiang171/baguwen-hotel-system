package com.ruoyi.hotel.service;

import java.util.List;
import com.ruoyi.hotel.domain.HotelOrder;

/**
 * 订单 服务层
 *
 * @author ruoyi
 */
public interface IOrderService
{
    public HotelOrder selectOrderById(Long orderId);

    public HotelOrder selectOrderByNo(String orderNo);

    public List<HotelOrder> selectOrderList(HotelOrder order);

    public List<HotelOrder> selectGuestList(HotelOrder order);

    public List<HotelOrder> selectMyOrders(HotelOrder order);

    public int insertOrder(HotelOrder order);

    public int updateOrder(HotelOrder order);

    public int deleteOrderByIds(Long[] orderIds);

    /** 确认预约 */
    public int confirmOrder(Long orderId);

    /** 取消预约 */
    public int cancelOrder(Long orderId);

    /** 办理入住 */
    public int checkinOrder(Long orderId);

    /** 办理退房 */
    public int checkoutOrder(Long orderId);

    /** 生成订单号 */
    public String generateOrderNo();
}
