package com.ruoyi.web.controller.hotel;

import java.util.List;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.core.page.TableDataInfo;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.common.utils.poi.ExcelUtil;
import com.ruoyi.hotel.domain.HotelOrder;
import com.ruoyi.hotel.service.IOrderService;

/**
 * 订单管理 (预约管理 / 开房管理 / 退房管理 共用, 通过状态区分)
 *
 * @author ruoyi
 */
@RestController
@RequestMapping("/hotel/order")
public class OrderController extends BaseController
{
    @Autowired
    private IOrderService orderService;

    /**
     * 查询订单列表 (statuses=0,1 预约; 2 开房; 3 退房)
     */
    @PreAuthorize("@ss.hasPermi('hotel:order:query')")
    @GetMapping("/list")
    public TableDataInfo list(HotelOrder order)
    {
        startPage();
        List<HotelOrder> list = orderService.selectOrderList(order);
        return getDataTable(list);
    }

    /**
     * 导出订单列表
     */
    @PreAuthorize("@ss.hasPermi('hotel:order:export')")
    @Log(title = "订单管理", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, HotelOrder order)
    {
        List<HotelOrder> list = orderService.selectOrderList(order);
        ExcelUtil<HotelOrder> util = new ExcelUtil<HotelOrder>(HotelOrder.class);
        util.exportExcel(response, list, "订单数据");
    }

    /**
     * 获取订单详细信息
     */
    @PreAuthorize("@ss.hasPermi('hotel:order:query')")
    @GetMapping(value = "/{orderId}")
    public AjaxResult getInfo(@PathVariable("orderId") Long orderId)
    {
        return success(orderService.selectOrderById(orderId));
    }

    /**
     * 新增订单
     */
    @PreAuthorize("@ss.hasPermi('hotel:order:add')")
    @Log(title = "订单管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody HotelOrder order)
    {
        return toAjax(orderService.insertOrder(order));
    }

    /**
     * 修改订单
     */
    @PreAuthorize("@ss.hasPermi('hotel:order:edit')")
    @Log(title = "订单管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody HotelOrder order)
    {
        return toAjax(orderService.updateOrder(order));
    }

    /**
     * 删除订单
     */
    @PreAuthorize("@ss.hasPermi('hotel:order:remove')")
    @Log(title = "订单管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{orderIds}")
    public AjaxResult remove(@PathVariable Long[] orderIds)
    {
        return toAjax(orderService.deleteOrderByIds(orderIds));
    }

    /**
     * 确认预约
     */
    @PreAuthorize("@ss.hasPermi('hotel:order:confirm')")
    @Log(title = "预约确认", businessType = BusinessType.UPDATE)
    @PutMapping("/confirm/{orderId}")
    public AjaxResult confirm(@PathVariable Long orderId)
    {
        return toAjax(orderService.confirmOrder(orderId));
    }

    /**
     * 取消预约
     */
    @PreAuthorize("@ss.hasPermi('hotel:order:cancel')")
    @Log(title = "预约取消", businessType = BusinessType.UPDATE)
    @PutMapping("/cancel/{orderId}")
    public AjaxResult cancel(@PathVariable Long orderId)
    {
        return toAjax(orderService.cancelOrder(orderId));
    }

    /**
     * 办理入住
     */
    @PreAuthorize("@ss.hasPermi('hotel:order:checkin')")
    @Log(title = "办理入住", businessType = BusinessType.UPDATE)
    @PutMapping("/checkin/{orderId}")
    public AjaxResult checkin(@PathVariable Long orderId)
    {
        return toAjax(orderService.checkinOrder(orderId));
    }

    /**
     * 办理退房
     */
    @PreAuthorize("@ss.hasPermi('hotel:order:checkout')")
    @Log(title = "办理退房", businessType = BusinessType.UPDATE)
    @PutMapping("/checkout/{orderId}")
    public AjaxResult checkout(@PathVariable Long orderId)
    {
        return toAjax(orderService.checkoutOrder(orderId));
    }
}
