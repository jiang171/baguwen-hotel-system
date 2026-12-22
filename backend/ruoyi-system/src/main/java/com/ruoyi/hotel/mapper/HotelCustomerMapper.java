package com.ruoyi.hotel.mapper;

import com.ruoyi.hotel.domain.HotelCustomer;

/**
 * 租客/客户 数据层
 *
 * @author ruoyi
 */
public interface HotelCustomerMapper
{
    public HotelCustomer selectCustomerById(Long customerId);

    public HotelCustomer selectCustomerByPhone(String phone);

    public int insertCustomer(HotelCustomer customer);

    public int updateCustomer(HotelCustomer customer);
}
