package com.ruoyi.hotel.mapper;

import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.hotel.domain.HotelOrder;

/**
 * 经营数据大屏 数据层
 *
 * @author ruoyi
 */
public interface DashboardMapper
{
    /** 订单状态分布 */
    public List<Map<String, Object>> selectOrderStatusDist(HotelOrder order);

    /** 房间状态分布 */
    public List<Map<String, Object>> selectRoomStatusDist(HotelOrder order);

    /** 各酒店订单分布 */
    public List<Map<String, Object>> selectHotelOrderDist(HotelOrder order);

    /** 最近订单 */
    public List<HotelOrder> selectRecentOrders(HotelOrder order);
}
