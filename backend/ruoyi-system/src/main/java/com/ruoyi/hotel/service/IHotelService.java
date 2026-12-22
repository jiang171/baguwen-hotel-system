package com.ruoyi.hotel.service;

import java.util.List;
import com.ruoyi.hotel.domain.Hotel;

/**
 * 酒店信息 服务层
 *
 * @author ruoyi
 */
public interface IHotelService
{
    public Hotel selectHotelById(Long hotelId);

    public List<Hotel> selectHotelList(Hotel hotel);

    public int insertHotel(Hotel hotel);

    public int updateHotel(Hotel hotel);

    public int deleteHotelByIds(Long[] hotelIds);
}
