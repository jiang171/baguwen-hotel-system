import request from '@/utils/request'

// 首页统计
export function getStats() {
  return request({
    url: '/hotel/dashboard/stats',
    method: 'get'
  })
}

// 数据大屏
export function getBigscreen() {
  return request({
    url: '/hotel/dashboard/bigscreen',
    method: 'get'
  })
}
