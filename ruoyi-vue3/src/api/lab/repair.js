import request from '@/utils/request'

// 查询报修列表
export function listRepair(query) {
  return request({
    url: '/lab/repair/list',
    method: 'get',
    params: query
  })
}

// 查询报修详细
export function getRepair(repairId) {
  return request({
    url: '/lab/repair/' + repairId,
    method: 'get'
  })
}

// 提交报修
export function addRepair(data) {
  return request({
    url: '/lab/repair',
    method: 'post',
    data: data
  })
}

// 处理报修（status=1 开始维修，status=2 维修完成）
export function handleRepair(data) {
  return request({
    url: '/lab/repair/handle',
    method: 'put',
    data: data
  })
}

// 删除报修记录
export function delRepair(repairId) {
  return request({
    url: '/lab/repair/' + repairId,
    method: 'delete'
  })
}