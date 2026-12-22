package com.ruoyi.hotel.service;

import java.util.List;
import com.ruoyi.hotel.domain.HotelRoom;

/**
 * 房间 服务层
 *
 * @author ruoyi
 */
public interface IRoomService
{
    public HotelRoom selectRoomById(Long roomId);

    public List<HotelRoom> selectRoomList(HotelRoom room);

    public List<HotelRoom> selectAvailableRooms(HotelRoom room);

    public int insertRoom(HotelRoom room);

    public int updateRoom(HotelRoom room);

    public int deleteRoomByIds(Long[] roomIds);
}
