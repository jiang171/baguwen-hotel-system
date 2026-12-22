const app = getApp()

Page({
  data: {
    customer: null,
    avatarChar: '客'
  },
  onShow() {
    const customer = app.globalData.customer
    this.setData({
      customer,
      avatarChar: customer && customer.realName ? customer.realName[0] : '客'
    })
  },
  goLogin() { wx.navigateTo({ url: '/pages/login/login' }) },
  goOrders() { wx.switchTab({ url: '/pages/orders/orders' }) },
  goBooking() { wx.navigateTo({ url: '/pages/booking/booking' }) },
  goCheckin() { wx.navigateTo({ url: '/pages/checkin/checkin' }) },
  goAbout() { wx.showModal({ title: '关于我们', content: '八股文科技连锁酒店，覆盖多城市核心商圈，品质住宿 · 贴心服务。', showCancel: false }) },
  callHotline() { wx.makePhoneCall({ phoneNumber: '4008888888' }) },
  logout() {
    wx.removeStorageSync('customer')
    app.globalData.customer = null
    this.setData({ customer: null, avatarChar: '客' })
    wx.showToast({ title: '已退出登录', icon: 'success' })
  }
})
