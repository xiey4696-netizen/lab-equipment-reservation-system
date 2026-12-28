import request from '@/utils/request'

// 获取实验室设备统计看板数据
export function getDashboardData() {
  return request({
    url: '/lab/dashboard/data',
    method: 'get'
  })
}