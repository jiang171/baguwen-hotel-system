// 接口封装
const app = getApp()

function request(path, method = 'GET', data = {}) {
  return new Promise((resolve, reject) => {
    wx.request({
      url: app.globalData.baseUrl + path,
      method,
      data,
      header: { 'content-type': 'application/json' },
      success(res) {
        if (res.data && res.data.code === 200) {
          resolve(res.data)
        } else {
          const msg = (res.data && res.data.msg) || '请求失败'
          wx.showToast({ title: msg, icon: 'none' })
          reject(new Error(msg))
        }
      },
      fail(err) {
        wx.showToast({ title: '网络异常，请检查后端服务', icon: 'none' })
        reject(err)
      }
    })
  })
}

module.exports = {
  getHotels: (params) => request('/portal/hotels?' + obj2str(params)),
  getHotel: (id) => request('/portal/hotel/' + id),
  getRoomTypes: (hotelId) => request('/portal/roomTypes?hotelId=' + hotelId),
  getRooms: (hotelId, roomTypeId) => request('/portal/rooms?hotelId=' + hotelId + '&roomTypeId=' + (roomTypeId || '')),
  reserve: (data) => request('/portal/order/reserve?source=3', 'POST', data),
  checkin: (data) => request('/portal/order/checkin', 'POST', data),
  myOrders: (params) => request('/portal/order/my?' + obj2str(params)),
  checkinByOrder: (orderNo, phone) => request('/portal/order/checkinByOrder?orderNo=' + orderNo + '&phone=' + phone, 'PUT'),
  cancelOrder: (orderNo, phone) => request('/portal/order/cancel?orderNo=' + orderNo + '&phone=' + phone, 'PUT'),
  register: (data) => request('/portal/auth/register', 'POST', data),
  login: (data) => request('/portal/auth/login', 'POST', data)
}

function obj2str(obj) {
  if (!obj) return ''
  return Object.keys(obj).filter(k => obj[k] !== undefined && obj[k] !== null && obj[k] !== '').map(k => k + '=' + encodeURIComponent(obj[k])).join('&')
}
