package com.ruoyi.hotel.service;

import java.util.List;
import java.util.Map;
import com.ruoyi.hotel.domain.HotelOrder;

/**
 * 经营数据大屏 服务层
 *
 * @author ruoyi
 */
public interface IDashboardService
{
    public Map<String, Object> stats();

    public Map<String, Object> bigscreen();

    public List<Map<String, Object>> orderStatusDist(HotelOrder order);

    public List<Map<String, Object>> roomStatusDist(HotelOrder order);

    public List<Map<String, Object>> hotelOrderDist(HotelOrder order);

    public List<HotelOrder> recentOrders(HotelOrder order);
}
