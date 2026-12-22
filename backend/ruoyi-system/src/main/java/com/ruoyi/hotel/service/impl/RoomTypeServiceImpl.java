package com.ruoyi.hotel.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.common.annotation.DataScope;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.hotel.domain.HotelRoomType;
import com.ruoyi.hotel.mapper.HotelRoomTypeMapper;
import com.ruoyi.hotel.service.IRoomTypeService;import com.ruoyi.hotel.utils.DataScopeUtil;


/**
 * 房间类型 服务层实现
 *
 * @author ruoyi
 */
@Service
public class RoomTypeServiceImpl implements IRoomTypeService
{
    @Autowired
    private HotelRoomTypeMapper roomTypeMapper;
    @Autowired
    private DataScopeUtil dataScopeUtil;


    @Override
    public HotelRoomType selectRoomTypeById(Long roomTypeId)
    {
        HotelRoomType roomType = roomTypeMapper.selectRoomTypeById(roomTypeId);
        if (roomType != null)
        {
            dataScopeUtil.checkDept(roomType.getDeptId());
        }
        return roomType;
    }

    @Override
    @DataScope(deptAlias = "rt")
    public List<HotelRoomType> selectRoomTypeList(HotelRoomType roomType)
    {
        return roomTypeMapper.selectRoomTypeList(roomType);
    }

    @Override
    public List<HotelRoomType> selectRoomTypeListByDeptId(Long deptId)
    {
        return roomTypeMapper.selectRoomTypeListByDeptId(deptId);
    }

    @Override
    public int insertRoomType(HotelRoomType roomType)
    {
        roomType.setCreateBy(SecurityUtils.getUsername());
        return roomTypeMapper.insertRoomType(roomType);
    }

    @Override
    public int updateRoomType(HotelRoomType roomType)
    {
        roomType.setUpdateBy(SecurityUtils.getUsername());
        return roomTypeMapper.updateRoomType(roomType);
    }

    @Override
    public int deleteRoomTypeByIds(Long[] roomTypeIds)
    {
        return roomTypeMapper.deleteRoomTypeByIds(roomTypeIds);
    }
}
