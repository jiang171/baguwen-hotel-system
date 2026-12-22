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
 * 租客管理 (基于订单的入住/退租信息)
 *
 * @author ruoyi
 */
@RestController
@RequestMapping("/hotel/guest")
public class GuestController extends BaseController
{
    @Autowired
    private IOrderService orderService;

    /**
     * 查询租客列表
     */
    @PreAuthorize("@ss.hasPermi('hotel:guest:list')")
    @GetMapping("/list")
    public TableDataInfo list(HotelOrder order)
    {
        startPage();
        List<HotelOrder> list = orderService.selectGuestList(order);
        return getDataTable(list);
    }

    /**
     * 导出租客列表
     */
    @PreAuthorize("@ss.hasPermi('hotel:guest:export')")
    @Log(title = "租客管理", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, HotelOrder order)
    {
        List<HotelOrder> list = orderService.selectGuestList(order);
        ExcelUtil<HotelOrder> util = new ExcelUtil<HotelOrder>(HotelOrder.class);
        util.exportExcel(response, list, "租客数据");
    }

    /**
     * 获取租客详细信息
     */
    @PreAuthorize("@ss.hasPermi('hotel:guest:query')")
    @GetMapping(value = "/{orderId}")
    public AjaxResult getInfo(@PathVariable("orderId") Long orderId)
    {
        return success(orderService.selectOrderById(orderId));
    }

    /**
     * 新增租客(入住单)
     */
    @PreAuthorize("@ss.hasPermi('hotel:guest:add')")
    @Log(title = "租客管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody HotelOrder order)
    {
        if (order.getOrderStatus() == null)
        {
            order.setOrderStatus("2");
        }
        return toAjax(orderService.insertOrder(order));
    }

    /**
     * 修改租客
     */
    @PreAuthorize("@ss.hasPermi('hotel:guest:edit')")
    @Log(title = "租客管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody HotelOrder order)
    {
        return toAjax(orderService.updateOrder(order));
    }

    /**
     * 删除租客
     */
    @PreAuthorize("@ss.hasPermi('hotel:guest:remove')")
    @Log(title = "租客管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{orderIds}")
    public AjaxResult remove(@PathVariable Long[] orderIds)
    {
        return toAjax(orderService.deleteOrderByIds(orderIds));
    }
}
