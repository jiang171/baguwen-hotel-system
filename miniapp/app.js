App({
  globalData: {
    // 线上接口地址 (经 nginx 代理到后端)
    baseUrl: 'https://hotel.example.com/api',
    customer: null
  },
  onLaunch() {
    const customer = wx.getStorageSync('customer')
    if (customer) {
      this.globalData.customer = customer
    }
  }
})
