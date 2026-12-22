package com.ruoyi.hotel.mapper;

import java.util.List;
import com.ruoyi.hotel.domain.Hotel;

/**
 * 酒店信息 数据层
 *
 * @author ruoyi
 */
public interface HotelMapper
{
    public Hotel selectHotelById(Long hotelId);

    public Hotel selectHotelByDeptId(Long deptId);

    public List<Hotel> selectHotelList(Hotel hotel);

    public int insertHotel(Hotel hotel);

    public int updateHotel(Hotel hotel);

    public int deleteHotelById(Long hotelId);

    public int deleteHotelByIds(Long[] hotelIds);
}
