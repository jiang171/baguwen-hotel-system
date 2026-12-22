package com.ruoyi.hotel.service;

import java.util.List;
import com.ruoyi.hotel.domain.HotelRoomType;

/**
 * 房间类型 服务层
 *
 * @author ruoyi
 */
public interface IRoomTypeService
{
    public HotelRoomType selectRoomTypeById(Long roomTypeId);

    public List<HotelRoomType> selectRoomTypeList(HotelRoomType roomType);

    public List<HotelRoomType> selectRoomTypeListByDeptId(Long deptId);

    public int insertRoomType(HotelRoomType roomType);

    public int updateRoomType(HotelRoomType roomType);

    public int deleteRoomTypeByIds(Long[] roomTypeIds);
}
