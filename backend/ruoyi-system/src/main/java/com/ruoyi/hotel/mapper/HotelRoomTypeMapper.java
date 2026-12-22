package com.ruoyi.hotel.mapper;

import java.util.List;
import com.ruoyi.hotel.domain.HotelRoomType;

/**
 * 房间类型 数据层
 *
 * @author ruoyi
 */
public interface HotelRoomTypeMapper
{
    public HotelRoomType selectRoomTypeById(Long roomTypeId);

    public List<HotelRoomType> selectRoomTypeList(HotelRoomType roomType);

    public List<HotelRoomType> selectRoomTypeListByDeptId(Long deptId);

    public int insertRoomType(HotelRoomType roomType);

    public int updateRoomType(HotelRoomType roomType);

    public int deleteRoomTypeById(Long roomTypeId);

    public int deleteRoomTypeByIds(Long[] roomTypeIds);
}
