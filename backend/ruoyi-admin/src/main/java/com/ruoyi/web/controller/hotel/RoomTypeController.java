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
import com.ruoyi.hotel.domain.HotelRoomType;
import com.ruoyi.hotel.service.IRoomTypeService;

/**
 * 房间类型管理
 *
 * @author ruoyi
 */
@RestController
@RequestMapping("/hotel/roomType")
public class RoomTypeController extends BaseController
{
    @Autowired
    private IRoomTypeService roomTypeService;

    /**
     * 查询房间类型列表
     */
    @PreAuthorize("@ss.hasPermi('hotel:roomType:list')")
    @GetMapping("/list")
    public TableDataInfo list(HotelRoomType roomType)
    {
        startPage();
        List<HotelRoomType> list = roomTypeService.selectRoomTypeList(roomType);
        return getDataTable(list);
    }

    /**
     * 按酒店查询房型(下拉用)
     */
    @PreAuthorize("@ss.hasPermi('hotel:roomType:list')")
    @GetMapping("/listByDept")
    public AjaxResult listByDept(Long deptId)
    {
        // 走带 @DataScope 的列表查询, 防止越权查看其他酒店房型
        HotelRoomType query = new HotelRoomType();
        query.setDeptId(deptId);
        return success(roomTypeService.selectRoomTypeList(query));
    }

    /**
     * 导出房间类型列表
     */
    @PreAuthorize("@ss.hasPermi('hotel:roomType:export')")
    @Log(title = "房间类型", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, HotelRoomType roomType)
    {
        List<HotelRoomType> list = roomTypeService.selectRoomTypeList(roomType);
        ExcelUtil<HotelRoomType> util = new ExcelUtil<HotelRoomType>(HotelRoomType.class);
        util.exportExcel(response, list, "房间类型数据");
    }

    /**
     * 获取房间类型详细信息
     */
    @PreAuthorize("@ss.hasPermi('hotel:roomType:query')")
    @GetMapping(value = "/{roomTypeId}")
    public AjaxResult getInfo(@PathVariable("roomTypeId") Long roomTypeId)
    {
        return success(roomTypeService.selectRoomTypeById(roomTypeId));
    }

    /**
     * 新增房间类型
     */
    @PreAuthorize("@ss.hasPermi('hotel:roomType:add')")
    @Log(title = "房间类型", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody HotelRoomType roomType)
    {
        return toAjax(roomTypeService.insertRoomType(roomType));
    }

    /**
     * 修改房间类型
     */
    @PreAuthorize("@ss.hasPermi('hotel:roomType:edit')")
    @Log(title = "房间类型", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody HotelRoomType roomType)
    {
        return toAjax(roomTypeService.updateRoomType(roomType));
    }

    /**
     * 删除房间类型
     */
    @PreAuthorize("@ss.hasPermi('hotel:roomType:remove')")
    @Log(title = "房间类型", businessType = BusinessType.DELETE)
    @DeleteMapping("/{roomTypeIds}")
    public AjaxResult remove(@PathVariable Long[] roomTypeIds)
    {
        return toAjax(roomTypeService.deleteRoomTypeByIds(roomTypeIds));
    }
}
