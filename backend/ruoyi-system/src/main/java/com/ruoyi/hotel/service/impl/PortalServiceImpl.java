package com.ruoyi.hotel.service.impl;

import java.math.BigDecimal;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.hotel.domain.Hotel;
import com.ruoyi.hotel.domain.HotelCustomer;
import com.ruoyi.hotel.domain.HotelOrder;
import com.ruoyi.hotel.domain.HotelRoom;
import com.ruoyi.hotel.domain.HotelRoomType;
import com.ruoyi.hotel.mapper.HotelCustomerMapper;
import com.ruoyi.hotel.mapper.HotelMapper;
import com.ruoyi.hotel.mapper.HotelOrderMapper;
import com.ruoyi.hotel.mapper.HotelRoomMapper;
import com.ruoyi.hotel.mapper.HotelRoomTypeMapper;
import com.ruoyi.hotel.service.IOrderService;
import com.ruoyi.hotel.service.IPortalService;
import com.ruoyi.hotel.service.IRoomTypeService;

/**
 * 前台官网/小程序 服务层实现
 *
 * @author ruoyi
 */
@Service
public class PortalServiceImpl implements IPortalService
{
    @Autowired
    private HotelMapper hotelMapper;

    @Autowired
    private HotelRoomTypeMapper roomTypeMapper;

    @Autowired
    private HotelRoomMapper roomMapper;

    @Autowired
    private HotelOrderMapper orderMapper;

    @Autowired
    private HotelCustomerMapper customerMapper;

    @Autowired
    private IOrderService orderService;

    @Autowired
    private IRoomTypeService roomTypeService;

    @Override
    public List<Hotel> portalHotelList(Hotel hotel)
    {
        hotel.setStatus("0");
        return hotelMapper.selectHotelList(hotel);
    }

    @Override
    public Hotel portalHotelDetail(Long hotelId)
    {
        return hotelMapper.selectHotelById(hotelId);
    }

    @Override
    public List<HotelRoomType> portalRoomTypes(Long hotelId)
    {
        Hotel hotel = hotelMapper.selectHotelById(hotelId);
        if (hotel == null)
        {
            throw new ServiceException("酒店不存在");
        }
        return roomTypeMapper.selectRoomTypeListByDeptId(hotel.getDeptId());
    }

    @Override
    public HotelOrder reserve(HotelOrder order, String source)
    {
        validateOrder(order);
        // 未指定房间时, 按房型自动分配一个空闲房间
        if (order.getRoomId() == null)
        {
            Long deptId = resolveDeptId(order.getHotelId(), order.getRoomTypeId());
            HotelRoom query = new HotelRoom();
            query.setDeptId(deptId);
            query.setRoomTypeId(order.getRoomTypeId());
            List<HotelRoom> rooms = roomMapper.selectAvailableRooms(query);
            if (rooms.isEmpty())
            {
                throw new ServiceException("该房型暂无空闲房间");
            }
            order.setRoomId(rooms.get(0).getRoomId());
            order.setDeptId(deptId);
        }
        else
        {
            HotelRoom room = roomMapper.selectRoomById(order.getRoomId());
            if (room == null)
            {
                throw new ServiceException("房间不存在");
            }
            if (!"0".equals(room.getRoomStatus()))
            {
                throw new ServiceException("该房间当前不可预订");
            }
            order.setDeptId(room.getDeptId());
        }
        fillPricing(order);
        order.setOrderNo(orderService.generateOrderNo());
        order.setOrderStatus("0");
        order.setSource(source);
        if (order.getBreakfastCount() == null) order.setBreakfastCount(0L);
        if (order.getDeposit() == null) order.setDeposit(new BigDecimal("0"));
        HotelCustomer customer = customerMapper.selectCustomerByPhone(order.getPhone());
        if (customer != null)
        {
            order.setCustomerId(customer.getCustomerId());
        }
        order.setCreateBy("portal");
        orderMapper.insertOrder(order);
        return order;
    }

    @Override
    public HotelOrder portalCheckin(HotelOrder order)
    {
        validateOrder(order);
        if (order.getRoomId() == null)
        {
            throw new ServiceException("请选择房间");
        }
        HotelRoom room = roomMapper.selectRoomById(order.getRoomId());
        if (room == null)
        {
            throw new ServiceException("房间不存在");
        }
        if (!"0".equals(room.getRoomStatus()))
        {
            throw new ServiceException("该房间当前不可入住");
        }
        order.setDeptId(room.getDeptId());
        fillPricing(order);
        order.setOrderNo(orderService.generateOrderNo());
        order.setOrderStatus("2");
        order.setSource("3");
        if (order.getBreakfastCount() == null) order.setBreakfastCount(0L);
        if (order.getDeposit() == null) order.setDeposit(new BigDecimal("0"));
        HotelCustomer customer = customerMapper.selectCustomerByPhone(order.getPhone());
        if (customer != null)
        {
            order.setCustomerId(customer.getCustomerId());
        }
        room.setRoomStatus("1");
        roomMapper.updateRoom(room);
        order.setRoomStatus("已入住");
        order.setCleanStatus(room.getCleanStatus());
        order.setCreateBy("miniapp");
        orderMapper.insertOrder(order);
        return order;
    }

    @Override
    public List<HotelRoom> portalRooms(Long hotelId, Long roomTypeId)
    {
        Hotel hotel = hotelMapper.selectHotelById(hotelId);
        if (hotel == null)
        {
            throw new ServiceException("酒店不存在");
        }
        HotelRoom query = new HotelRoom();
        query.setDeptId(hotel.getDeptId());
        query.setRoomTypeId(roomTypeId);
        return roomMapper.selectAvailableRooms(query);
    }

    @Override
    public List<HotelOrder> myOrders(HotelOrder order)
    {
        return orderMapper.selectMyOrders(order);
    }

    @Override
    public HotelOrder checkinByOrder(String orderNo, String phone)
    {
        HotelOrder order = orderMapper.selectOrderByNo(orderNo);
        if (order == null)
        {
            throw new ServiceException("订单不存在");
        }
        if (StringUtils.isNotEmpty(phone) && !phone.equals(order.getPhone()))
        {
            throw new ServiceException("无权操作该订单");
        }
        if (!"0".equals(order.getOrderStatus()) && !"1".equals(order.getOrderStatus()))
        {
            throw new ServiceException("仅待确认/已预订的订单可办理入住");
        }
        orderService.checkinOrder(order.getOrderId());
        return orderMapper.selectOrderById(order.getOrderId());
    }

    @Override
    public int cancelOrder(String orderNo, String phone)
    {
        HotelOrder order = orderMapper.selectOrderByNo(orderNo);
        if (order == null)
        {
            throw new ServiceException("订单不存在");
        }
        if (StringUtils.isNotEmpty(phone) && !phone.equals(order.getPhone()))
        {
            throw new ServiceException("无权操作该订单");
        }
        if (!"0".equals(order.getOrderStatus()) && !"1".equals(order.getOrderStatus()))
        {
            throw new ServiceException("该订单状态不允许取消");
        }
        return orderService.cancelOrder(order.getOrderId());
    }

    @Override
    public int register(HotelCustomer customer)
    {
        if (StringUtils.isEmpty(customer.getPhone()) || StringUtils.isEmpty(customer.getPassword()))
        {
            throw new ServiceException("手机号和密码不能为空");
        }
        if (!isValidPhone(customer.getPhone()))
        {
            throw new ServiceException("手机号格式不正确");
        }
        if (customer.getPassword().length() < 6 || customer.getPassword().length() > 20)
        {
            throw new ServiceException("密码长度需为 6-20 位");
        }
        if (StringUtils.isEmpty(customer.getRealName()))
        {
            throw new ServiceException("姓名不能为空");
        }
        if (!isValidIdCard(customer.getIdCard()))
        {
            throw new ServiceException("身份证号不合法");
        }
        HotelCustomer exists = customerMapper.selectCustomerByPhone(customer.getPhone());
        if (exists != null)
        {
            throw new ServiceException("该手机号已注册");
        }
        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
        customer.setPassword(encoder.encode(customer.getPassword()));
        if (customer.getSex() == null) customer.setSex("2");
        customer.setStatus("0");
        return customerMapper.insertCustomer(customer);
    }

    @Override
    public HotelCustomer login(String phone, String password)
    {
        HotelCustomer customer = customerMapper.selectCustomerByPhone(phone);
        if (customer == null)
        {
            throw new ServiceException("账号不存在");
        }
        if (!"0".equals(customer.getStatus()))
        {
            throw new ServiceException("账号已停用");
        }
        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
        if (!encoder.matches(password, customer.getPassword()))
        {
            throw new ServiceException("密码错误");
        }
        customer.setPassword(null);
        return customer;
    }

    private void validateOrder(HotelOrder order)
    {
        if (StringUtils.isEmpty(order.getGuestName()))
        {
            throw new ServiceException("请填写入住人姓名");
        }
        if (!isValidPhone(order.getPhone()))
        {
            throw new ServiceException("联系电话格式不正确");
        }
        if (!isValidIdCard(order.getIdCard()))
        {
            throw new ServiceException("身份证号不合法");
        }
        if (order.getCheckInTime() == null || order.getCheckOutTime() == null)
        {
            throw new ServiceException("请选择入住和退房时间");
        }
        // 退房时间必须晚于入住时间
        if (!order.getCheckOutTime().after(order.getCheckInTime()))
        {
            throw new ServiceException("退房时间必须晚于入住时间");
        }
        // 入住时间不能早于今天
        java.time.LocalDate today = java.time.LocalDate.now();
        java.time.LocalDate checkInDay = order.getCheckInTime().toInstant().atZone(java.time.ZoneId.systemDefault()).toLocalDate();
        if (checkInDay.isBefore(today))
        {
            throw new ServiceException("入住时间不能早于今天");
        }
    }

    private Long resolveDeptId(Long hotelId, Long roomTypeId)
    {
        if (hotelId == null && roomTypeId == null)
        {
            throw new ServiceException("请选择酒店或房型");
        }
        if (roomTypeId != null)
        {
            HotelRoomType rt = roomTypeMapper.selectRoomTypeById(roomTypeId);
            if (rt != null)
            {
                return rt.getDeptId();
            }
        }
        if (hotelId != null)
        {
            Hotel hotel = hotelMapper.selectHotelById(hotelId);
            if (hotel != null)
            {
                return hotel.getDeptId();
            }
        }
        throw new ServiceException("未找到对应酒店信息");
    }

    /**
     * 计算房价与订单总价: 每晚房价 × 间数 × 晚数
     */
    private void fillPricing(HotelOrder order)
    {
        Long rtId = order.getRoomTypeId();
        if (rtId == null && order.getRoomId() != null)
        {
            HotelRoom room = roomMapper.selectRoomById(order.getRoomId());
            if (room != null)
            {
                rtId = room.getRoomTypeId();
                order.setRoomTypeId(rtId);
            }
        }
        BigDecimal price = BigDecimal.ZERO;
        if (rtId != null)
        {
            HotelRoomType rt = roomTypeMapper.selectRoomTypeById(rtId);
            if (rt != null && rt.getPrice() != null)
            {
                price = rt.getPrice();
            }
        }
        if (order.getRoomPrice() == null)
        {
            order.setRoomPrice(price);
        }
        if (order.getRoomCount() == null || order.getRoomCount() < 1)
        {
            order.setRoomCount(1L);
        }
        if (order.getGuestCount() == null || order.getGuestCount() < 1)
        {
            order.setGuestCount(1L);
        }
        long nights = calcNights(order);
        order.setRentDays(nights);
        order.setTotalAmount(price.multiply(BigDecimal.valueOf(order.getRoomCount())).multiply(BigDecimal.valueOf(nights)));
    }

    /**
     * 计算入住晚数(退房日-入住日, 至少 1 晚)
     */
    private long calcNights(HotelOrder order)
    {
        if (order.getCheckInTime() == null || order.getCheckOutTime() == null)
        {
            return 1L;
        }
        java.time.LocalDate inDay = order.getCheckInTime().toInstant().atZone(java.time.ZoneId.systemDefault()).toLocalDate();
        java.time.LocalDate outDay = order.getCheckOutTime().toInstant().atZone(java.time.ZoneId.systemDefault()).toLocalDate();
        long days = java.time.temporal.ChronoUnit.DAYS.between(inDay, outDay);
        return days > 0 ? days : 1L;
    }

    /**
     * 手机号校验 (中国大陆 11 位)
     */
    private boolean isValidPhone(String phone)
    {
        return StringUtils.isNotEmpty(phone) && phone.matches("^1[3-9]\\d{9}$");
    }

    /**
     * 身份证校验 (18 位, 校验生日与校验码)
     */
    private boolean isValidIdCard(String idCard)
    {
        if (StringUtils.isEmpty(idCard))
        {
            return false;
        }
        String s = idCard.trim().toUpperCase();
        if (s.length() != 18 || !s.substring(0, 17).matches("\\d{17}") || !s.substring(17).matches("[0-9X]"))
        {
            return false;
        }
        // 生日校验
        try
        {
            int y = Integer.parseInt(s.substring(6, 10));
            int m = Integer.parseInt(s.substring(10, 12));
            int d = Integer.parseInt(s.substring(12, 14));
            java.time.LocalDate birth = java.time.LocalDate.of(y, m, d);
            if (birth.isAfter(java.time.LocalDate.now()))
            {
                return false;
            }
        }
        catch (Exception e)
        {
            return false;
        }
        // 校验码
        int[] w = { 7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2 };
        char[] map = { '1', '0', 'X', '9', '8', '7', '6', '5', '4', '3', '2' };
        int sum = 0;
        for (int i = 0; i < 17; i++)
        {
            sum += (s.charAt(i) - '0') * w[i];
        }
        return map[sum % 11] == s.charAt(17);
    }
}
