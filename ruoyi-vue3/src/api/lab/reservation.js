import request from '@/utils/request'

// 查询预约列表
export function listReservation(query) {
  return request({
    url: '/lab/reservation/list',
    method: 'get',
    params: query
  })
}

// 查询预约详细
export function getReservation(reservationId) {
  return request({
    url: '/lab/reservation/' + reservationId,
    method: 'get'
  })
}

// 提交预约申请
export function addReservation(data) {
  return request({
    url: '/lab/reservation',
    method: 'post',
    data: data
  })
}

// 修改预约
export function updateReservation(data) {
  return request({
    url: '/lab/reservation',
    method: 'put',
    data: data
  })
}

// 取消预约
export function cancelReservation(reservationId) {
  return request({
    url: '/lab/reservation/cancel/' + reservationId,
    method: 'put'
  })
}

// 审批预约（status=1 通过，status=2 驳回）
export function approveReservation(data) {
  return request({
    url: '/lab/reservation/approve',
    method: 'put',
    data: data
  })
}

// 删除预约
export function delReservation(reservationId) {
  return request({
    url: '/lab/reservation/' + reservationId,
    method: 'delete'
  })
}