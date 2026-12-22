package com.ruoyi.hotel.service.impl;

import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.common.annotation.DataScope;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.hotel.domain.HotelOrder;
import com.ruoyi.hotel.domain.HotelRoom;
import com.ruoyi.hotel.mapper.HotelOrderMapper;
import com.ruoyi.hotel.mapper.HotelRoomMapper;
import com.ruoyi.hotel.service.IOrderService;import com.ruoyi.hotel.utils.DataScopeUtil;


/**
 * 订单 服务层实现
 *
 * @author ruoyi
 */
@Service
public class OrderServiceImpl implements IOrderService
{
    @Autowired
    private HotelOrderMapper orderMapper;

    @Autowired
    private HotelRoomMapper roomMapper;
    @Autowired
    private DataScopeUtil dataScopeUtil;


    @Override
    public HotelOrder selectOrderById(Long orderId)
    {
        HotelOrder order = orderMapper.selectOrderById(orderId);
        if (order != null)
        {
            dataScopeUtil.checkDept(order.getDeptId());
        }
        return order;
    }

    @Override
    public HotelOrder selectOrderByNo(String orderNo)
    {
        return orderMapper.selectOrderByNo(orderNo);
    }

    /**
     * 订单列表 (数据权限过滤)
     */
    @Override
    @DataScope(deptAlias = "o")
    public List<HotelOrder> selectOrderList(HotelOrder order)
    {
        return orderMapper.selectOrderList(order);
    }

    /**
     * 租客列表 (数据权限过滤)
     */
    @Override
    @DataScope(deptAlias = "o")
    public List<HotelOrder> selectGuestList(HotelOrder order)
    {
        return orderMapper.selectGuestList(order);
    }

    @Override
    public List<HotelOrder> selectMyOrders(HotelOrder order)
    {
        return orderMapper.selectMyOrders(order);
    }

    @Override
    public int insertOrder(HotelOrder order)
    {
        if (order.getOrderNo() == null || order.getOrderNo().isEmpty())
        {
            order.setOrderNo(generateOrderNo());
        }
        if (order.getOrderStatus() == null)
        {
            order.setOrderStatus("0");
        }
        if (order.getBreakfastCount() == null)
        {
            order.setBreakfastCount(0L);
        }
        if (order.getDeposit() == null)
        {
            order.setDeposit(new BigDecimal("0"));
        }
        // 办理入住/租客时同步房间状态
        syncRoomOnCreate(order);
        // 自动计算租期天数
        calcRentDays(order);
        order.setCreateBy(currentUsername());
        return orderMapper.insertOrder(order);
    }

    @Override
    public int updateOrder(HotelOrder order)
    {
        // 更新时重新同步房间状态
        syncRoomOnCreate(order);
        calcRentDays(order);
        order.setUpdateBy(currentUsername());
        return orderMapper.updateOrder(order);
    }

    @Override
    public int deleteOrderByIds(Long[] orderIds)
    {
        return orderMapper.deleteOrderByIds(orderIds);
    }

    @Override
    public int confirmOrder(Long orderId)
    {
        HotelOrder order = orderMapper.selectOrderById(orderId);
        if (order == null)
        {
            throw new ServiceException("订单不存在");
        }
        if (!"0".equals(order.getOrderStatus()))
        {
            throw new ServiceException("仅待确认状态的预约可以确认");
        }
        HotelOrder update = new HotelOrder();
        update.setOrderId(orderId);
        update.setOrderStatus("1");
        // 房间置为已预订
        if (order.getRoomId() != null)
        {
            HotelRoom room = roomMapper.selectRoomById(order.getRoomId());
            if (room != null && "0".equals(room.getRoomStatus()))
            {
                room.setRoomStatus("2");
                roomMapper.updateRoom(room);
            }
        }
        update.setUpdateBy(currentUsername());
        return orderMapper.updateOrder(update);
    }

    @Override
    public int cancelOrder(Long orderId)
    {
        HotelOrder order = orderMapper.selectOrderById(orderId);
        if (order == null)
        {
            throw new ServiceException("订单不存在");
        }
        if (!"0".equals(order.getOrderStatus()) && !"1".equals(order.getOrderStatus()))
        {
            throw new ServiceException("仅待确认/已预订状态的预约可以取消");
        }
        HotelOrder update = new HotelOrder();
        update.setOrderId(orderId);
        update.setOrderStatus("4");
        // 释放房间
        releaseRoom(order);
        update.setUpdateBy(currentUsername());
        return orderMapper.updateOrder(update);
    }

    @Override
    public int checkinOrder(Long orderId)
    {
        HotelOrder order = orderMapper.selectOrderById(orderId);
        if (order == null)
        {
            throw new ServiceException("订单不存在");
        }
        if ("2".equals(order.getOrderStatus()))
        {
            throw new ServiceException("该订单已办理入住");
        }
        if ("3".equals(order.getOrderStatus()) || "4".equals(order.getOrderStatus()))
        {
            throw new ServiceException("该订单状态不允许办理入住");
        }
        HotelOrder update = new HotelOrder();
        update.setOrderId(orderId);
        update.setOrderStatus("2");
        if (order.getCheckInTime() == null)
        {
            update.setCheckInTime(new Date());
        }
        // 房间置为已入住
        if (order.getRoomId() != null)
        {
            HotelRoom room = roomMapper.selectRoomById(order.getRoomId());
            if (room != null)
            {
                room.setRoomStatus("1");
                roomMapper.updateRoom(room);
                update.setRoomStatus("已入住");
                update.setCleanStatus(cleanStatusText(room.getCleanStatus()));
            }
        }
        fillRentDays(update, order);
        update.setUpdateBy(currentUsername());
        return orderMapper.updateOrder(update);
    }

    @Override
    public int checkoutOrder(Long orderId)
    {
        HotelOrder order = orderMapper.selectOrderById(orderId);
        if (order == null)
        {
            throw new ServiceException("订单不存在");
        }
        if (!"2".equals(order.getOrderStatus()))
        {
            throw new ServiceException("仅已入住的订单可以退房");
        }
        HotelOrder update = new HotelOrder();
        update.setOrderId(orderId);
        update.setOrderStatus("3");
        // 退房时间 = 后台实际办理退房的时间
        update.setCheckOutTime(new Date());
        // 房间置为空闲、待清洁
        if (order.getRoomId() != null)
        {
            HotelRoom room = roomMapper.selectRoomById(order.getRoomId());
            if (room != null)
            {
                room.setRoomStatus("0");
                room.setCleanStatus("1");
                roomMapper.updateRoom(room);
                update.setRoomStatus("空闲");
                update.setCleanStatus("待清洁");
            }
        }
        fillRentDays(update, order);
        update.setUpdateBy(currentUsername());
        return orderMapper.updateOrder(update);
    }

    @Override
    public String generateOrderNo()
    {
        SimpleDateFormat sdf = new SimpleDateFormat("yyyyMMdd");
        List<HotelOrder> todayOrders = orderMapper.selectOrderList(new HotelOrder());
        int seq = todayOrders.size() + 1;
        return "ORD-" + sdf.format(new Date()) + "-" + String.format("%03d", seq);
    }

    /**
     * 创建/更新订单时同步房间状态 (入住状态2 -> 房间已入住; 取消/退房释放房间)
     */
    private void syncRoomOnCreate(HotelOrder order)
    {
        if (order.getRoomId() == null)
        {
            return;
        }
        HotelRoom room = roomMapper.selectRoomById(order.getRoomId());
        if (room == null)
        {
            throw new ServiceException("所选房间不存在");
        }
        order.setDeptId(room.getDeptId());
        if ("2".equals(order.getOrderStatus()) || "3".equals(order.getOrderStatus()))
        {
            order.setRoomStatus("已入住");
            order.setCleanStatus(cleanStatusText(room.getCleanStatus()));
            if ("2".equals(order.getOrderStatus()) && "0".equals(room.getRoomStatus()))
            {
                room.setRoomStatus("1");
                roomMapper.updateRoom(room);
            }
        }
        else if ("4".equals(order.getOrderStatus()))
        {
            releaseRoom(order);
        }
    }

    private void releaseRoom(HotelOrder order)
    {
        if (order.getRoomId() == null)
        {
            return;
        }
        HotelRoom room = roomMapper.selectRoomById(order.getRoomId());
        if (room != null && !"0".equals(room.getRoomStatus()))
        {
            room.setRoomStatus("0");
            roomMapper.updateRoom(room);
        }
    }

    private void calcRentDays(HotelOrder order)
    {
        if (order.getCheckInTime() != null && order.getCheckOutTime() != null && order.getRentDays() == null)
        {
            // 按自然日计算住宿天数(退房日期-入住日期), 至少 1 天
            java.time.LocalDate inDay = order.getCheckInTime().toInstant().atZone(java.time.ZoneId.systemDefault()).toLocalDate();
            java.time.LocalDate outDay = order.getCheckOutTime().toInstant().atZone(java.time.ZoneId.systemDefault()).toLocalDate();
            long days = java.time.temporal.ChronoUnit.DAYS.between(inDay, outDay);
            order.setRentDays(days > 0 ? days : 1L);
        }
    }

    /**
     * 办理入住/退房时, 用原订单的入住退房时间计算租期天数
     */
    private void fillRentDays(HotelOrder update, HotelOrder origin)
    {
        if (update.getCheckInTime() == null)
        {
            update.setCheckInTime(origin.getCheckInTime());
        }
        if (update.getCheckOutTime() == null)
        {
            update.setCheckOutTime(origin.getCheckOutTime());
        }
        calcRentDays(update);
    }

    private String cleanStatusText(String code)
    {
        if ("0".equals(code)) return "已清洁";
        if ("1".equals(code)) return "待清洁";
        if ("2".equals(code)) return "清洁中";
        return "已清洁";
    }

    /**
     * 获取当前登录用户名 (匿名访问时返回 system)
     */
    private String currentUsername()
    {
        try
        {
            return SecurityUtils.getUsername();
        }
        catch (Exception e)
        {
            return "system";
        }
    }
}
