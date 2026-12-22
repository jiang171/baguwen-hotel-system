const api = require('../../utils/api')

const hotelImages = {
  1: '/images/rooms/single.jpg',
  2: '/images/rooms/king.jpg',
  3: '/images/rooms/double.jpg',
  4: '/images/rooms/family.jpg'
}

Page({
  data: {
    keyword: '',
    hotels: []
  },
  onShow() {
    this.loadHotels()
  },
  onKeyword(e) {
    this.setData({ keyword: e.detail.value })
  },
  loadHotels() {
    const params = {}
    const kw = this.data.keyword.trim()
    if (kw) {
      params.city = kw
      params.hotelName = kw
    }
    api.getHotels(params).then(res => {
      const hotels = (res.data || []).map(function (h) { h.img = hotelImages[h.hotelId] || '/images/hero.jpg'; return h })
      this.setData({ hotels })
    })
  },
  goDetail(e) {
    wx.navigateTo({ url: '/pages/hotel/hotel?id=' + e.currentTarget.dataset.id })
  }
})
