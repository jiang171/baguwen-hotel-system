const api = require('../../utils/api')
const app = getApp()

Page({
  data: {
    phone: '',
    orders: []
  },
  onShow() {
    const customer = app.globalData.customer
    if (customer && customer.phone) {
      this.setData({ phone: customer.phone })
      this.load()
    }
  },
  onPhone(e) { this.setData({ phone: e.detail.value }) },
  load() {
    if (!this.data.phone) return wx.showToast({ title: '请输入手机号', icon: 'none' })
    const params = { phone: this.data.phone }
    const customer = app.globalData.customer
    if (customer && customer.customerId) {
      params.customerId = customer.customerId
    }
    api.myOrders(params).then(res => {
      this.setData({ orders: res.data || [] })
    })
  },
  statusText(v) {
    return { '0': '待确认', '1': '已预订', '2': '已入住', '3': '已退房', '4': '已取消' }[v] || v
  },
  statusClass(v) {
    return { '0': 'tag-warning', '1': 'tag-success', '2': 'tag-danger', '3': 'tag-info', '4': 'tag-info' }[v] || 'tag-info'
  },
  checkin(e) {
    const no = e.currentTarget.dataset.no
    wx.showModal({
      title: '办理入住',
      content: '确认订单【' + no + '】到店办理入住？到店请出示身份证件核验。',
      success: (r) => {
        if (r.confirm) {
          api.checkinByOrder(no, this.data.phone).then(() => {
            wx.showToast({ title: '办理入住成功', icon: 'success' })
            this.load()
          })
        }
      }
    })
  },
  cancel(e) {
    const no = e.currentTarget.dataset.no
    wx.showModal({
      title: '提示',
      content: '确认取消订单【' + no + '】？',
      success: (r) => {
        if (r.confirm) {
          api.cancelOrder(no, this.data.phone).then(() => {
            wx.showToast({ title: '取消成功', icon: 'success' })
            this.load()
          })
        }
      }
    })
  }
})
