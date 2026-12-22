package com.ruoyi.web.controller.portal;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.hotel.domain.Hotel;
import com.ruoyi.hotel.domain.HotelCustomer;
import com.ruoyi.hotel.domain.HotelOrder;
import com.ruoyi.hotel.domain.HotelRoom;
import com.ruoyi.hotel.domain.HotelRoomType;
import com.ruoyi.hotel.service.IPortalService;

/**
 * 前台官网 / 小程序 公开接口 (无需登录)
 *
 * @author ruoyi
 */
@RestController
@RequestMapping("/portal")
public class PortalController extends BaseController
{
    @Autowired
    private IPortalService portalService;

    /**
     * 营业中的酒店列表
     */
    @GetMapping("/hotels")
    public AjaxResult hotels(Hotel hotel)
    {
        return success(portalService.portalHotelList(hotel));
    }

    /**
     * 酒店详情
     */
    @GetMapping("/hotel/{hotelId}")
    public AjaxResult hotelDetail(@PathVariable("hotelId") Long hotelId)
    {
        return success(portalService.portalHotelDetail(hotelId));
    }

    /**
     * 酒店房型列表
     */
    @GetMapping("/roomTypes")
    public AjaxResult roomTypes(Long hotelId)
    {
        return success(portalService.portalRoomTypes(hotelId));
    }

    /**
     * 酒店可订房间
     */
    @GetMapping("/rooms")
    public AjaxResult rooms(Long hotelId, Long roomTypeId)
    {
        return success(portalService.portalRooms(hotelId, roomTypeId));
    }

    /**
     * 提交预约 (官网/小程序)
     */
    @PostMapping("/order/reserve")
    public AjaxResult reserve(@RequestBody HotelOrder order, String source)
    {
        if (source == null || source.isEmpty())
        {
            source = "2";
        }
        return success(portalService.reserve(order, source));
    }

    /**
     * 小程序自助办理入住
     */
    @PostMapping("/order/checkin")
    public AjaxResult checkin(@RequestBody HotelOrder order)
    {
        return success(portalService.portalCheckin(order));
    }

    /**
     * 我的订单 (按手机号或客户ID查询)
     */
    @GetMapping("/order/my")
    public AjaxResult myOrders(HotelOrder order)
    {
        return success(portalService.myOrders(order));
    }

    /**
     * 对已有订单办理入住
     */
    @PutMapping("/order/checkinByOrder")
    public AjaxResult checkinByOrder(String orderNo, String phone)
    {
        return success(portalService.checkinByOrder(orderNo, phone));
    }

    /**
     * 取消订单
     */
    @PutMapping("/order/cancel")
    public AjaxResult cancel(String orderNo, String phone)
    {
        return toAjax(portalService.cancelOrder(orderNo, phone));
    }

    /**
     * 注册
     */
    @PostMapping("/auth/register")
    public AjaxResult register(@RequestBody HotelCustomer customer)
    {
        return toAjax(portalService.register(customer));
    }

    /**
     * 登录
     */
    @PostMapping("/auth/login")
    public AjaxResult login(@RequestBody HotelCustomer customer)
    {
        return success(portalService.login(customer.getPhone(), customer.getPassword()));
    }
}
