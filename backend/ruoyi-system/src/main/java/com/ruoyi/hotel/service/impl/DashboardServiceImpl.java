package com.ruoyi.hotel.service.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.common.annotation.DataScope;
import com.ruoyi.hotel.domain.Hotel;
import com.ruoyi.hotel.domain.HotelOrder;
import com.ruoyi.hotel.domain.HotelRoom;
import com.ruoyi.hotel.mapper.DashboardMapper;
import com.ruoyi.hotel.service.IDashboardService;
import com.ruoyi.hotel.service.IHotelService;
import com.ruoyi.hotel.service.IOrderService;
import com.ruoyi.hotel.service.IRoomService;

/**
 * 经营数据大屏 服务层实现
 *
 * @author ruoyi
 */
@Service
public class DashboardServiceImpl implements IDashboardService
{
    @Autowired
    private IHotelService hotelService;

    @Autowired
    private IRoomService roomService;

    @Autowired
    private IOrderService orderService;

    @Autowired
    private DashboardMapper dashboardMapper;

    @Override
    public Map<String, Object> stats()
    {
        Map<String, Object> result = new HashMap<String, Object>();
        HotelRoom occupied = new HotelRoom();
        occupied.setRoomStatus("1");
        HotelOrder pending = new HotelOrder();
        pending.setOrderStatus("1");
        result.put("hotelCount", hotelService.selectHotelList(new Hotel()).size());
        result.put("roomCount", roomService.selectRoomList(new HotelRoom()).size());
        result.put("orderCount", orderService.selectOrderList(new HotelOrder()).size());
        result.put("occupiedCount", roomService.selectRoomList(occupied).size());
        result.put("guestCount", orderService.selectGuestList(new HotelOrder()).size());
        result.put("pendingCount", orderService.selectOrderList(pending).size());
        return result;
    }

    @Override
    public Map<String, Object> bigscreen()
    {
        Map<String, Object> result = stats();
        result.put("orderStatusDist", orderStatusDist(new HotelOrder()));
        result.put("roomStatusDist", roomStatusDist(new HotelOrder()));
        result.put("hotelOrderDist", hotelOrderDist(new HotelOrder()));
        result.put("recentOrders", recentOrders(new HotelOrder()));
        return result;
    }

    @Override
    @DataScope(deptAlias = "o")
    public List<Map<String, Object>> orderStatusDist(HotelOrder order)
    {
        return dashboardMapper.selectOrderStatusDist(order);
    }

    @Override
    @DataScope(deptAlias = "r")
    public List<Map<String, Object>> roomStatusDist(HotelOrder order)
    {
        return dashboardMapper.selectRoomStatusDist(order);
    }

    @Override
    @DataScope(deptAlias = "o")
    public List<Map<String, Object>> hotelOrderDist(HotelOrder order)
    {
        return dashboardMapper.selectHotelOrderDist(order);
    }

    @Override
    @DataScope(deptAlias = "o")
    public List<HotelOrder> recentOrders(HotelOrder order)
    {
        return dashboardMapper.selectRecentOrders(order);
    }
}
