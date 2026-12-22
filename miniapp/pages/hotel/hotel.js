const api = require('../../utils/api')

const roomImages = {
  '标准单人间': '/images/rooms/single.jpg', '经济单人间': '/images/rooms/single.jpg', '普通单人间': '/images/rooms/single.jpg',
  '豪华双人间': '/images/rooms/double.jpg', '标准双床房': '/images/rooms/double.jpg', '商务双人间': '/images/rooms/double.jpg', '标准双人间': '/images/rooms/double.jpg',
  '商务大床房': '/images/rooms/king.jpg', '豪华大床房': '/images/rooms/king.jpg',
  '行政套房': '/images/rooms/suite.jpg', '家庭套房': '/images/rooms/family.jpg'
}

Page({
  data: {
    hotel: null,
    roomTypes: [],
    heroImg: '/images/hotel-exterior.jpg',
    facilities: [
      { icon: '📶', name: '免费WiFi' }, { icon: '🥐', name: '早餐' },
      { icon: '🅿️', name: '停车' }, { icon: '🛎️', name: '24h前台' },
      { icon: '🧺', name: '洗衣' }, { icon: '🏋️', name: '健身' }
    ]
  },
  onLoad(options) {
    const id = options.id
    api.getHotel(id).then(res => {
      const hotel = res.data
      this.setData({ hotel })
      if (hotel && hotel.city === '重庆市') {
        this.setData({ heroImg: '/images/rooms/king.jpg' })
      } else if (hotel && hotel.city === '成都市') {
        this.setData({ heroImg: '/images/rooms/double.jpg' })
      }
    })
    api.getRoomTypes(id).then(res => {
      const types = (res.data || []).map(function (t) { t.img = roomImages[t.typeName] || '/images/rooms/single.jpg'; return t })
      this.setData({ roomTypes: types })
      this.loadCounts(id, types)
    })
  },
  loadCounts(hotelId, types) {
    types.forEach(t => {
      api.getRooms(hotelId, t.roomTypeId).then(r => {
        t.available = (r.data || []).length
        this.setData({ roomTypes: this.data.roomTypes })
      })
    })
  },
  goBack() { wx.navigateBack() },
  goBooking(e) {
    const t = e.currentTarget.dataset.type
    wx.navigateTo({ url: '/pages/booking/booking?hotelId=' + this.data.hotel.hotelId + '&roomTypeId=' + t })
  }
})
