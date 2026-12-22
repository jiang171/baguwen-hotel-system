package com.ruoyi.hotel.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.common.annotation.DataScope;
import com.ruoyi.common.constant.UserConstants;
import com.ruoyi.common.core.domain.entity.SysDept;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.hotel.domain.Hotel;
import com.ruoyi.hotel.mapper.HotelMapper;
import com.ruoyi.hotel.service.IHotelService;
import com.ruoyi.system.mapper.SysDeptMapper;import com.ruoyi.hotel.utils.DataScopeUtil;


/**
 * 酒店信息 服务层实现
 *
 * @author ruoyi
 */
@Service
public class HotelServiceImpl implements IHotelService
{
    @Autowired
    private HotelMapper hotelMapper;

    @Autowired
    private SysDeptMapper deptMapper;
    @Autowired
    private DataScopeUtil dataScopeUtil;


    @Override
    public Hotel selectHotelById(Long hotelId)
    {
        Hotel hotel = hotelMapper.selectHotelById(hotelId);
        if (hotel != null)
        {
            dataScopeUtil.checkDept(hotel.getDeptId());
        }
        return hotel;
    }

    /**
     * 查询酒店列表 (数据权限: 总部看全部 / 省级看本省及以下 / 门店只看本店)
     */
    @Override
    @DataScope(deptAlias = "h")
    public List<Hotel> selectHotelList(Hotel hotel)
    {
        return hotelMapper.selectHotelList(hotel);
    }

    @Override
    public int insertHotel(Hotel hotel)
    {
        // 未指定部门时, 根据所选分公司自动创建部门(酒店=部门, 实现小型多租户)
        if (hotel.getDeptId() == null && hotel.getParentId() != null)
        {
            SysDept parent = deptMapper.selectDeptById(hotel.getParentId());
            if (parent == null)
            {
                throw new ServiceException("所选分公司不存在");
            }
            SysDept dept = new SysDept();
            dept.setParentId(hotel.getParentId());
            dept.setAncestors(parent.getAncestors() + "," + parent.getDeptId());
            dept.setDeptName(hotel.getHotelName());
            dept.setOrderNum(1);
            dept.setLeader(hotel.getManager());
            dept.setPhone(hotel.getManagerPhone());
            dept.setStatus("0");
            dept.setCreateBy(SecurityUtils.getUsername());
            deptMapper.insertDept(dept);
            hotel.setDeptId(dept.getDeptId());
        }
        if (hotel.getDeptId() == null)
        {
            throw new ServiceException("请选择所属分公司");
        }
        if (hotel.getStatus() == null)
        {
            hotel.setStatus("0");
        }
        hotel.setCreateBy(SecurityUtils.getUsername());
        return hotelMapper.insertHotel(hotel);
    }

    @Override
    public int updateHotel(Hotel hotel)
    {
        // 支持修改所属分公司(迁移部门)
        if (hotel.getParentId() != null && hotel.getDeptId() != null)
        {
            SysDept dept = deptMapper.selectDeptById(hotel.getDeptId());
            SysDept newParent = deptMapper.selectDeptById(hotel.getParentId());
            if (dept != null && newParent != null && !dept.getDeptId().equals(newParent.getDeptId()))
            {
                dept.setParentId(newParent.getDeptId());
                dept.setAncestors(newParent.getAncestors() + "," + newParent.getDeptId());
                dept.setDeptName(hotel.getHotelName());
                dept.setLeader(hotel.getManager());
                dept.setPhone(hotel.getManagerPhone());
                deptMapper.updateDept(dept);
            }
        }
        hotel.setUpdateBy(SecurityUtils.getUsername());
        return hotelMapper.updateHotel(hotel);
    }

    @Override
    public int deleteHotelByIds(Long[] hotelIds)
    {
        for (Long hotelId : hotelIds)
        {
            Hotel hotel = hotelMapper.selectHotelById(hotelId);
            if (hotel != null && hotel.getDeptId() != null)
            {
                // 部门下存在用户/子部门时不允许删除酒店
                if (deptMapper.hasChildByDeptId(hotel.getDeptId()) > 0)
                {
                    throw new ServiceException(StringUtils.format("酒店[{0}]存在下级部门，不允许删除", hotel.getHotelName()));
                }
                if (deptMapper.checkDeptExistUser(hotel.getDeptId()) > 0)
                {
                    throw new ServiceException(StringUtils.format("酒店[{0}]存在用户，不允许删除", hotel.getHotelName()));
                }
                deptMapper.deleteDeptById(hotel.getDeptId());
            }
        }
        return hotelMapper.deleteHotelByIds(hotelIds);
    }
}
