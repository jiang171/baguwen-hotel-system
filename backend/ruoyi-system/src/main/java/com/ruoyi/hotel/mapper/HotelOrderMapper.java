package com.ruoyi.hotel.mapper;

import java.util.List;
import com.ruoyi.hotel.domain.HotelOrder;

/**
 * 订单 数据层
 *
 * @author ruoyi
 */
public interface HotelOrderMapper
{
    public HotelOrder selectOrderById(Long orderId);

    public HotelOrder selectOrderByNo(String orderNo);

    public List<HotelOrder> selectOrderList(HotelOrder order);

    public List<HotelOrder> selectGuestList(HotelOrder order);

    public List<HotelOrder> selectMyOrders(HotelOrder order);

    public int insertOrder(HotelOrder order);

    public int updateOrder(HotelOrder order);

    public int deleteOrderById(Long orderId);

    public int deleteOrderByIds(Long[] orderIds);
}
