const api = require('../../utils/api')
const validate = require('../../utils/validate')

function pad(n) { return n < 10 ? '0' + n : '' + n }
function today() {
  const d = new Date()
  return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate())
}

Page({
  data: {
    hotels: [],
    hotelIndex: -1,
    rooms: [],
    roomIndex: -1,
    hotelName: '',
    roomLabel: '',
    guestName: '',
    phone: '',
    idCard: '',
    checkOutDate: '',
    deposit: '100',
    submitting: false,
    reservedOrders: []
  },
  onLoad() {
    const customer = getApp().globalData.customer
    if (customer) {
      this.setData({ phone: customer.phone || '', guestName: customer.realName || '' })
      this.loadReserved()
    }
    api.getHotels().then(res => this.setData({ hotels: res.data || [] }))
  },
  loadReserved() {
    const customer = getApp().globalData.customer
    const params = { orderStatus: '1' }
    if (customer && customer.phone) {
      params.phone = customer.phone
      if (customer.customerId) params.customerId = customer.customerId
    }
    api.myOrders(params).then(res => {
      this.setData({ reservedOrders: res.data || [] })
    })
  },
  checkinReserved(e) {
    const no = e.currentTarget.dataset.no
    if (!this.data.phone) return wx.showToast({ title: '请先登录', icon: 'none' })
    wx.showModal({
      title: '办理入住',
      content: '确认订单【' + no + '】到店办理入住？到店请出示身份证件核验。',
      success: (r) => {
        if (r.confirm) {
          api.checkinByOrder(no, this.data.phone).then(() => {
            wx.showToast({ title: '办理入住成功', icon: 'success' })
            this.loadReserved()
          })
        }
      }
    })
  },
  onHotel(e) {
    const i = Number(e.detail.value)
    const hotel = this.data.hotels[i]
    if (!hotel) return
    this.setData({ hotelIndex: i, hotelName: hotel.hotelName, rooms: [], roomIndex: -1, roomLabel: '' })
    api.getRooms(hotel.hotelId).then(res => {
      const rooms = (res.data || []).map(r => ({ roomId: r.roomId, label: r.roomNo + '（' + r.typeName + '）' }))
      this.setData({ rooms })
    })
  },
  onRoom(e) {
    const i = Number(e.detail.value)
    const room = this.data.rooms[i]
    if (!room) return
    this.setData({ roomIndex: i, roomLabel: room.label })
  },
  goBooking() { wx.navigateTo({ url: '/pages/booking/booking' }) },
  onName(e) { this.setData({ guestName: e.detail.value }) },
  onPhone(e) { this.setData({ phone: e.detail.value }) },
  onIdCard(e) { this.setData({ idCard: e.detail.value }) },
  onCheckOut(e) { this.setData({ checkOutDate: e.detail.value }) },
  onDeposit(e) { this.setData({ deposit: e.detail.value }) },
  submit() {
    const d = this.data
    if (d.hotelIndex < 0) return wx.showToast({ title: '请选择酒店', icon: 'none' })
    if (d.roomIndex < 0) return wx.showToast({ title: '请选择房间', icon: 'none' })
    if (!d.guestName) return wx.showToast({ title: '请输入入住人', icon: 'none' })
    if (!validate.isPhone(d.phone)) return wx.showToast({ title: '手机号格式不正确', icon: 'none' })
    if (!validate.isIdCard(d.idCard)) return wx.showToast({ title: '身份证号不合法', icon: 'none' })
    if (!d.checkOutDate) return wx.showToast({ title: '请选择退房日期', icon: 'none' })
    if (d.checkOutDate <= today()) return wx.showToast({ title: '退房日期必须晚于今天', icon: 'none' })
    const hotel = d.hotels[d.hotelIndex]
    const room = d.rooms[d.roomIndex]
    this.setData({ submitting: true })
    api.checkin({
      hotelId: hotel.hotelId,
      roomId: room.roomId,
      guestName: d.guestName,
      phone: d.phone,
      idCard: d.idCard,
      checkInTime: today() + ' 14:00:00',
      checkOutTime: d.checkOutDate + ' 12:00:00',
      deposit: Number(d.deposit) || 0
    }).then(res => {
      this.setData({ submitting: false })
      wx.showModal({
        title: '入住成功',
        content: '订单号：' + res.data.orderNo + '\n欢迎入住 ' + hotel.hotelName,
        showCancel: false,
        success: () => wx.switchTab({ url: '/pages/orders/orders' })
      })
    }).catch(() => this.setData({ submitting: false }))
  }
})
