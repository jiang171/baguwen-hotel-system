import request from '@/utils/request'

// 查询租客列表
export function listGuest(query) {
  return request({
    url: '/hotel/guest/list',
    method: 'get',
    params: query
  })
}

// 查询租客详细
export function getGuest(orderId) {
  return request({
    url: '/hotel/guest/' + orderId,
    method: 'get'
  })
}

// 新增租客
export function addGuest(data) {
  return request({
    url: '/hotel/guest',
    method: 'post',
    data: data
  })
}

// 修改租客
export function updateGuest(data) {
  return request({
    url: '/hotel/guest',
    method: 'put',
    data: data
  })
}

// 删除租客
export function delGuest(orderId) {
  return request({
    url: '/hotel/guest/' + orderId,
    method: 'delete'
  })
}
