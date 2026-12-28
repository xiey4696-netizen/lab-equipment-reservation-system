import request from '@/utils/request'

// 查询设备台账列表
export function listEquipment(query) {
  return request({
    url: '/lab/equipment/list',
    method: 'get',
    params: query
  })
}

// 查询设备台账详细
export function getEquipment(equipmentId) {
  return request({
    url: '/lab/equipment/' + equipmentId,
    method: 'get'
  })
}

// 新增设备
export function addEquipment(data) {
  return request({
    url: '/lab/equipment',
    method: 'post',
    data: data
  })
}

// 修改设备
export function updateEquipment(data) {
  return request({
    url: '/lab/equipment',
    method: 'put',
    data: data
  })
}

// 删除设备
export function delEquipment(equipmentId) {
  return request({
    url: '/lab/equipment/' + equipmentId,
    method: 'delete'
  })
}

// 设备报废（仅“在库”状态可报废）
export function scrapEquipment(equipmentId) {
  return request({
    url: '/lab/equipment/scrap/' + equipmentId,
    method: 'put'
  })
}