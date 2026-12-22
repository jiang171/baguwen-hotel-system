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
    roomTypes: [],
    typeIndex: -1,
    hotelName: '',
    typeName: '',
    guestName: '',
    phone: '',
    idCard: '',
    checkInDate: '',
    checkOutDate: '',
    breakfastCount: 0,
    deposit: '100',
    remark: '',
    submitting: false
  },
  onLoad(options) {
    const customer = getApp().globalData.customer
    if (customer) {
      this.setData({ phone: customer.phone || '', guestName: customer.realName || '' })
    }
    api.getHotels().then(res => {
      const hotels = res.data || []
      this.setData({ hotels })
      if (options.hotelId) {
        const idx = hotels.findIndex(h => h.hotelId == options.hotelId)
        if (idx >= 0) {
          this.setData({ hotelIndex: idx, hotelName: hotels[idx].hotelName })
          this.loadTypes(hotels[idx].hotelId, options.roomTypeId)
        }
      }
    })
  },
  loadTypes(hotelId, roomTypeId) {
    api.getRoomTypes(hotelId).then(res => {
      const types = res.data || []
      const idx = roomTypeId ? types.findIndex(t => t.roomTypeId == roomTypeId) : -1
      const typeName = idx >= 0 ? types[idx].typeName : ''
      this.setData({ roomTypes: types, typeIndex: idx, typeName })
    })
  },
  onHotel(e) {
    const i = Number(e.detail.value)
    this.setData({ hotelIndex: i, hotelName: this.data.hotels[i].hotelName, typeIndex: -1, typeName: '', roomTypes: [] })
    this.loadTypes(this.data.hotels[i].hotelId)
  },
  onType(e) {
    const i = Number(e.detail.value)
    this.setData({ typeIndex: i, typeName: this.data.roomTypes[i].typeName })
  },
  onName(e) { this.setData({ guestName: e.detail.value }) },
  onPhone(e) { this.setData({ phone: e.detail.value }) },
  onIdCard(e) { this.setData({ idCard: e.detail.value }) },
  onCheckIn(e) { this.setData({ checkInDate: e.detail.value }) },
  onCheckOut(e) { this.setData({ checkOutDate: e.detail.value }) },
  onDeposit(e) { this.setData({ deposit: e.detail.value }) },
  onRemark(e) { this.setData({ remark: e.detail.value }) },
  minusBreakfast() { this.setData({ breakfastCount: Math.max(0, this.data.breakfastCount - 1) }) },
  plusBreakfast() { this.setData({ breakfastCount: this.data.breakfastCount + 1 }) },
  submit() {
    const d = this.data
    if (d.hotelIndex < 0) return wx.showToast({ title: '请选择酒店', icon: 'none' })
    if (d.typeIndex < 0) return wx.showToast({ title: '请选择房型', icon: 'none' })
    if (!d.guestName) return wx.showToast({ title: '请输入入住人', icon: 'none' })
    if (!validate.isPhone(d.phone)) return wx.showToast({ title: '手机号格式不正确', icon: 'none' })
    if (!validate.isIdCard(d.idCard)) return wx.showToast({ title: '身份证号不合法', icon: 'none' })
    if (!d.checkInDate || !d.checkOutDate) return wx.showToast({ title: '请选择日期', icon: 'none' })
    if (d.checkInDate < today()) return wx.showToast({ title: '入住日期不能早于今天', icon: 'none' })
    if (d.checkOutDate <= d.checkInDate) return wx.showToast({ title: '退房日期必须晚于入住日期', icon: 'none' })
    const hotel = d.hotels[d.hotelIndex]
    const type = d.roomTypes[d.typeIndex]
    this.setData({ submitting: true })
    api.reserve({
      hotelId: hotel.hotelId,
      roomTypeId: type.roomTypeId,
      guestName: d.guestName,
      phone: d.phone,
      idCard: d.idCard,
      checkInTime: d.checkInDate + ' 14:00:00',
      checkOutTime: d.checkOutDate + ' 12:00:00',
      breakfastCount: d.breakfastCount,
      deposit: Number(d.deposit) || 0,
      remark: d.remark
    }).then(res => {
      this.setData({ submitting: false })
      wx.showModal({
        title: '预约成功',
        content: '订单号：' + res.data.orderNo + '\n酒店前台将尽快与您确认',
        showCancel: false,
        success: () => wx.switchTab({ url: '/pages/orders/orders' })
      })
    }).catch(() => this.setData({ submitting: false }))
  }
})
