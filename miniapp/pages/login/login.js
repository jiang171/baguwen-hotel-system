const api = require('../../utils/api')
const app = getApp()
const validate = require('../../utils/validate')

Page({
  data: {
    mode: 'login',
    phone: '',
    password: '',
    realName: '',
    idCard: '',
    submitting: false
  },
  switchMode(e) { this.setData({ mode: e.currentTarget.dataset.mode }) },
  onPhone(e) { this.setData({ phone: e.detail.value }) },
  onPassword(e) { this.setData({ password: e.detail.value }) },
  onRealName(e) { this.setData({ realName: e.detail.value }) },
  onIdCard(e) { this.setData({ idCard: e.detail.value }) },
  submit() {
    const d = this.data
    if (!d.phone.trim()) return wx.showToast({ title: '请输入手机号', icon: 'none' })
    if (!validate.isPhone(d.phone)) return wx.showToast({ title: '手机号格式不正确', icon: 'none' })
    if (!d.password) return wx.showToast({ title: '请输入密码', icon: 'none' })
    if (d.mode === 'register' && !validate.isPassword(d.password)) return wx.showToast({ title: '密码需 6-20 位', icon: 'none' })
    this.setData({ submitting: true })
    if (d.mode === 'login') {
      api.login({ phone: d.phone, password: d.password }).then(res => {
        this.afterAuth(res.data)
      }).catch(() => this.setData({ submitting: false }))
    } else {
      if (!d.realName.trim()) { this.setData({ submitting: false }); return wx.showToast({ title: '请输入姓名', icon: 'none' }) }
      if (!validate.isIdCard(d.idCard)) { this.setData({ submitting: false }); return wx.showToast({ title: '身份证号不合法', icon: 'none' }) }
      api.register({ phone: d.phone, password: d.password, realName: d.realName, idCard: d.idCard, sex: '2' }).then(() => {
        wx.showToast({ title: '注册成功', icon: 'success' })
        this.setData({ mode: 'login', submitting: false })
      }).catch(() => this.setData({ submitting: false }))
    }
  },
  afterAuth(customer) {
    this.setData({ submitting: false })
    wx.setStorageSync('customer', customer)
    app.globalData.customer = customer
    wx.showToast({ title: '登录成功', icon: 'success' })
    setTimeout(() => wx.navigateBack({ fail: () => wx.switchTab({ url: '/pages/mine/mine' }) }), 600)
  }
})
