import request from '@/utils/request'

// 查询借用记录列表
export function listBorrow(query) {
  return request({
    url: '/lab/borrow/list',
    method: 'get',
    params: query
  })
}

// 查询借用记录详细
export function getBorrow(borrowId) {
  return request({
    url: '/lab/borrow/' + borrowId,
    method: 'get'
  })
}

// 借出登记
export function addBorrow(data) {
  return request({
    url: '/lab/borrow',
    method: 'post',
    data: data
  })
}

// 归还验收
export function returnBorrow(data) {
  return request({
    url: '/lab/borrow/return',
    method: 'put',
    data: data
  })
}

// 删除借用记录
export function delBorrow(borrowId) {
  return request({
    url: '/lab/borrow/' + borrowId,
    method: 'delete'
  })
}