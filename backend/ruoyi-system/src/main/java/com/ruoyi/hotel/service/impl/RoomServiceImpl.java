package com.ruoyi.hotel.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.common.annotation.DataScope;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.hotel.domain.HotelRoom;
import com.ruoyi.hotel.mapper.HotelRoomMapper;
import com.ruoyi.hotel.service.IRoomService;import com.ruoyi.hotel.utils.DataScopeUtil;


/**
 * 房间 服务层实现
 *
 * @author ruoyi
 */
@Service
public class RoomServiceImpl implements IRoomService
{
    @Autowired
    private HotelRoomMapper roomMapper;
    @Autowired
    private DataScopeUtil dataScopeUtil;


    @Override
    public HotelRoom selectRoomById(Long roomId)
    {
        HotelRoom room = roomMapper.selectRoomById(roomId);
        if (room != null)
        {
            dataScopeUtil.checkDept(room.getDeptId());
        }
        return room;
    }

    @Override
    @DataScope(deptAlias = "r")
    public List<HotelRoom> selectRoomList(HotelRoom room)
    {
        return roomMapper.selectRoomList(room);
    }

    @Override
    @DataScope(deptAlias = "r")
    public List<HotelRoom> selectAvailableRooms(HotelRoom room)
    {
        return roomMapper.selectAvailableRooms(room);
    }

    @Override
    public int insertRoom(HotelRoom room)
    {
        if (room.getRoomStatus() == null)
        {
            room.setRoomStatus("0");
        }
        if (room.getCleanStatus() == null)
        {
            room.setCleanStatus("0");
        }
        room.setCreateBy(SecurityUtils.getUsername());
        return roomMapper.insertRoom(room);
    }

    @Override
    public int updateRoom(HotelRoom room)
    {
        room.setUpdateBy(SecurityUtils.getUsername());
        return roomMapper.updateRoom(room);
    }

    @Override
    public int deleteRoomByIds(Long[] roomIds)
    {
        return roomMapper.deleteRoomByIds(roomIds);
    }
}
