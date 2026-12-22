import request from '@/utils/request'

// 营业中的酒店列表
export function getHotels(params) {
  return request({ url: '/portal/hotels', method: 'get', params })
}

// 酒店详情
export function getHotel(id) {
  return request({ url: '/portal/hotel/' + id, method: 'get' })
}

// 酒店房型
export function getRoomTypes(hotelId) {
  return request({ url: '/portal/roomTypes', method: 'get', params: { hotelId } })
}

// 酒店可订房间
export function getRooms(hotelId, roomTypeId) {
  return request({ url: '/portal/rooms', method: 'get', params: { hotelId, roomTypeId } })
}

// 提交预约
export function reserveOrder(data) {
  return request({ url: '/portal/order/reserve', method: 'post', data, params: { source: '2' } })
}

// 我的订单
export function myOrders(params) {
  return request({ url: '/portal/order/my', method: 'get', params })
}

// 取消订单
export function cancelOrder(orderNo, phone) {
  return request({ url: '/portal/order/cancel', method: 'put', params: { orderNo, phone } })
}

// 登录
export function login(data) {
  return request({ url: '/portal/auth/login', method: 'post', data })
}

// 注册
export function register(data) {
  return request({ url: '/portal/auth/register', method: 'post', data })
}
