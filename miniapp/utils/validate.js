// 通用合法性校验
// 手机号: 中国大陆 11 位
function isPhone(v) {
  return /^1[3-9]\d{9}$/.test((v || '').trim())
}

// 身份证: 18 位, 校验生日 + 校验码
function isIdCard(v) {
  const s = (v || '').trim().toUpperCase()
  if (!/^\d{17}[\dX]$/.test(s)) return false
  const num = s.substring(0, 17)
  const check = s[17]
  // 生日校验
  const y = +s.substring(6, 10)
  const m = +s.substring(10, 12)
  const d = +s.substring(12, 14)
  if (m < 1 || m > 12 || d < 1 || d > 31) return false
  const birth = new Date(y, m - 1, d)
  if (birth.getFullYear() !== y || birth.getMonth() !== m - 1 || birth.getDate() !== d) return false
  if (birth.getTime() > Date.now()) return false
  // 校验码
  const w = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
  const map = ['1', '0', 'X', '9', '8', '7', '6', '5', '4', '3', '2']
  let sum = 0
  for (let i = 0; i < 17; i++) sum += +num[i] * w[i]
  return map[sum % 11] === check
}

// 密码: 6-20 位
function isPassword(v) {
  return /^[\S]{6,20}$/.test(v || '')
}

module.exports = { isPhone, isIdCard, isPassword }
