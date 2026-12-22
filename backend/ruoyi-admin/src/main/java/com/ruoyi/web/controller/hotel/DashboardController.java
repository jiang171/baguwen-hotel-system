package com.ruoyi.web.controller.hotel;

import java.util.Map;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.hotel.service.IDashboardService;

/**
 * 经营数据大屏
 *
 * @author ruoyi
 */
@RestController
@RequestMapping("/hotel/dashboard")
public class DashboardController extends BaseController
{
    @Autowired
    private IDashboardService dashboardService;

    /**
     * 首页统计
     */
    @PreAuthorize("@ss.hasPermi('hotel:hotel:list')")
    @GetMapping("/stats")
    public AjaxResult stats()
    {
        return success(dashboardService.stats());
    }

    /**
     * 数据大屏
     */
    @PreAuthorize("@ss.hasPermi('hotel:bigscreen:view')")
    @GetMapping("/bigscreen")
    public AjaxResult bigscreen()
    {
        return success(dashboardService.bigscreen());
    }
}
