package com.ruoyi.hotel.mapper;

import java.util.List;
import com.ruoyi.hotel.domain.HotelRoom;

/**
 * 房间 数据层
 *
 * @author ruoyi
 */
public interface HotelRoomMapper
{
    public HotelRoom selectRoomById(Long roomId);

    public List<HotelRoom> selectRoomList(HotelRoom room);

    public List<HotelRoom> selectAvailableRooms(HotelRoom room);

    public int insertRoom(HotelRoom room);

    public int updateRoom(HotelRoom room);

    public int deleteRoomById(Long roomId);

    public int deleteRoomByIds(Long[] roomIds);
}
