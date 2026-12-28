<template>
  <div class="app-container lab-dashboard" v-loading="loading">
    <!-- 顶部问候栏 -->
    <div class="dash-hero">
      <div class="hero-left">
        <div class="hero-eyebrow">{{ isManager ? '设备管理员工作台 · LABORATORY OPERATION' : '学生服务工作台 · MY LAB SPACE' }}</div>
        <div class="hero-title">{{ greeting }}，{{ nickName }}</div>
        <div class="hero-sub">{{ todayText }} · 数据更新于 {{ lastUpdated || '--:--:--' }}</div>
      </div>
      <div class="hero-right">
        <div class="hero-stat">
          <span>在册资产总值</span>
          <b>¥{{ assetText }}</b>
        </div>
        <div class="hero-divider"></div>
        <div class="hero-stat">
          <span>设备分类</span>
          <b>{{ d.categoryCount || 0 }} 类</b>
        </div>
        <div class="hero-divider"></div>
        <div class="hero-stat">
          <span>实验室</span>
          <b>{{ d.labCount || 0 }} 间</b>
        </div>
        <el-button class="hero-refresh" icon="Refresh" :loading="loading" @click="loadData(true)">刷新</el-button>
      </div>
    </div>

    <template v-if="data">
      <!-- 设备状态 KPI -->
      <div class="section-head">
        <div class="section-title"><i class="title-bar"></i>设备资产总览</div>
        <span class="section-tip">点击卡片可直达对应设备清单</span>
      </div>
      <div class="kpi-grid">
        <div
          v-for="item in kpiCards"
          :key="item.key"
          class="kpi-card"
          :style="{ '--accent': item.color, '--accent-soft': item.color + '1a' }"
          @click="go(item.path, item.query)"
        >
          <div class="kpi-top">
            <div class="kpi-icon"><el-icon :size="20"><component :is="item.icon" /></el-icon></div>
            <span class="kpi-foot">{{ item.foot }}</span>
          </div>
          <div class="kpi-value">{{ item.value }}<span class="kpi-unit">台</span></div>
          <div class="kpi-label">{{ item.label }}</div>
        </div>
      </div>

      <!-- 待办 / 我的进度 -->
      <div class="section-head">
        <div class="section-title"><i class="title-bar"></i>{{ isManager ? '待办事项' : '我的进度' }}</div>
        <span class="section-tip">{{ isManager ? '点击卡片直达对应处理页面' : '点击卡片查看我的预约与借用详情' }}</span>
      </div>
      <div class="todo-grid">
        <div
          v-for="item in todoCards"
          :key="item.label"
          class="todo-card"
          :class="{ 'is-alert': item.alert }"
          @click="go(item.path, item.query)"
        >
          <div class="todo-main">
            <div class="todo-icon" :style="{ background: item.color + '1a', color: item.color }">
              <el-icon :size="22"><component :is="item.icon" /></el-icon>
            </div>
            <div class="todo-info">
              <div class="todo-value">{{ item.value }}<span class="todo-unit">{{ item.unit }}</span></div>
              <div class="todo-label">{{ item.label }}</div>
            </div>
          </div>
          <div class="todo-tip">
            <span>{{ item.tip }}</span>
            <el-icon><ArrowRight /></el-icon>
          </div>
        </div>
      </div>

      <!-- 管理端：最新待审批预约 + 逾期未还提醒 -->
      <el-row v-if="isManager" :gutter="16" class="panel-row">
        <el-col :xs="24" :lg="12">
          <div class="panel-card">
            <div class="panel-head">
              <div class="panel-title">
                <el-icon class="panel-ico" color="#C8A24A"><Bell /></el-icon>最新待审批预约
                <el-tag v-if="pendingCount > 0" type="warning" effect="light" round size="small">{{ pendingCount }} 条待审批</el-tag>
              </div>
              <el-button link type="primary" @click="go('/lab/audit', { status: '0' })">查看全部 <el-icon><ArrowRight /></el-icon></el-button>
            </div>
            <div v-if="pendingList.length" class="panel-list">
              <div v-for="item in pendingList" :key="item.reservationId" class="panel-item">
                <div class="item-avatar">{{ (item.applicantName || '?').slice(0, 1) }}</div>
                <div class="item-main">
                  <div class="item-title">{{ item.equipmentName }}<span class="item-no">{{ item.reservationNo }}</span></div>
                  <div class="item-sub">{{ item.applicantName }} · {{ item.useDate }} {{ item.startTime }}-{{ item.endTime }} · {{ item.labName || '—' }}</div>
                </div>
                <el-button size="small" type="warning" plain round @click.stop="go('/lab/audit', { status: '0' })">去审批</el-button>
              </div>
            </div>
            <el-empty v-else description="暂无待审批预约" :image-size="72" />
          </div>
        </el-col>
        <el-col :xs="24" :lg="12">
          <div class="panel-card">
            <div class="panel-head">
              <div class="panel-title">
                <el-icon class="panel-ico" color="#DC2626"><Warning /></el-icon>逾期未还提醒
                <el-tag v-if="overdueList.length > 0" type="danger" effect="light" round size="small">{{ overdueList.length }} 单逾期</el-tag>
              </div>
              <el-button link type="primary" @click="go('/lab/borrow', { status: '2' })">查看全部 <el-icon><ArrowRight /></el-icon></el-button>
            </div>
            <div v-if="overdueList.length" class="panel-list">
              <div v-for="item in overdueList" :key="item.borrowId" class="panel-item">
                <div class="item-avatar danger">{{ (item.borrowerName || '?').slice(0, 1) }}</div>
                <div class="item-main">
                  <div class="item-title">{{ item.equipmentName }}<span class="item-no">{{ item.borrowNo }}</span></div>
                  <div class="item-sub">
                    {{ item.borrowerName }} · 应归还 {{ item.dueTime }}
                    <span class="overdue-tag">已逾期 {{ overdueDays(item.dueTime) }} 天</span>
                  </div>
                </div>
                <el-button size="small" type="danger" plain round @click.stop="go('/lab/borrow', { status: '2' })">去处理</el-button>
              </div>
            </div>
            <el-empty v-else description="当前没有逾期未还设备" :image-size="72" />
          </div>
        </el-col>
      </el-row>

      <!-- 学生端：我的最近预约 -->
      <div v-else class="panel-card my-card">
        <div class="panel-head">
          <div class="panel-title">
            <el-icon class="panel-ico" color="#0E8F84"><Tickets /></el-icon>我的最近预约
            <el-tag v-if="myCompleted > 0" type="success" effect="light" round size="small">已完成 {{ myCompleted }} 条</el-tag>
          </div>
          <div class="my-head-right">
            <el-button size="small" type="primary" plain icon="Plus" @click="go('/lab/reservation')">发起预约</el-button>
            <el-button link type="primary" @click="go('/lab/reservation')">查看全部 <el-icon><ArrowRight /></el-icon></el-button>
          </div>
        </div>
        <el-table :data="recentReservations" class="my-table">
          <el-table-column label="预约单号" prop="reservationNo" width="170" />
          <el-table-column label="设备名称" prop="equipmentName" min-width="160" show-overflow-tooltip />
          <el-table-column label="所属实验室" prop="labName" min-width="130" show-overflow-tooltip />
          <el-table-column label="使用日期" prop="useDate" width="110" align="center" />
          <el-table-column label="使用时段" width="140" align="center">
            <template #default="scope">{{ scope.row.startTime }} - {{ scope.row.endTime }}</template>
          </el-table-column>
          <el-table-column label="状态" width="100" align="center">
            <template #default="scope">
              <dict-tag :options="lab_reservation_status" :value="scope.row.status" />
            </template>
          </el-table-column>
          <template #empty>
            <el-empty description="还没有预约记录，点击右上角“发起预约”开始使用实验室设备" :image-size="72" />
          </template>
        </el-table>
      </div>

      <!-- 可视化图表 -->
      <div class="section-head">
        <div class="section-title"><i class="title-bar"></i>运行数据可视化</div>
        <span class="section-tip">数据取自业务库实时统计，每 60 秒自动刷新</span>
      </div>
      <div class="chart-row-top">
        <div class="chart-card">
          <div class="chart-head"><span>近 7 天预约趋势</span><small>按使用日期统计</small></div>
          <div ref="trendRef" class="chart chart-tall"></div>
        </div>
        <div class="chart-card">
          <div class="chart-head"><span>设备状态分布</span><small>共 {{ d.totalEquipment || 0 }} 台</small></div>
          <div ref="statusRef" class="chart chart-tall"></div>
        </div>
      </div>
      <div class="chart-row-bottom">
        <div class="chart-card">
          <div class="chart-head"><span>各分类设备数量</span><small>未删除设备</small></div>
          <div ref="categoryRef" class="chart"></div>
        </div>
        <div class="chart-card">
          <div class="chart-head"><span>各实验室设备数量</span><small>未删除设备</small></div>
          <div ref="labRef" class="chart"></div>
        </div>
        <div class="chart-card">
          <div class="chart-head"><span>借用状态分布</span><small>全部借用单</small></div>
          <div ref="borrowRef" class="chart"></div>
        </div>
        <div class="chart-card">
          <div class="chart-head"><span>报修状态分布</span><small>全部报修单</small></div>
          <div ref="repairRef" class="chart"></div>
        </div>
      </div>
    </template>
  </div>
</template>

<script setup name="LabDashboard">
import * as echarts from "echarts"
import { getDashboardData } from "@/api/lab/dashboard"
import useUserStore from "@/store/modules/user"

const { proxy } = getCurrentInstance()
const router = useRouter()
const userStore = useUserStore()
const { lab_equipment_status, lab_reservation_status, lab_borrow_status, lab_repair_status } = useDict(
  "lab_equipment_status",
  "lab_reservation_status",
  "lab_borrow_status",
  "lab_repair_status"
)

const loading = ref(false)
const data = ref(null)
const lastUpdated = ref("")
const trendRef = ref(null)
const statusRef = ref(null)
const categoryRef = ref(null)
const labRef = ref(null)
const borrowRef = ref(null)
const repairRef = ref(null)

const charts = {}
let refreshTimer = null

/** 看板数据快捷引用 */
const d = computed(() => data.value || {})
const isManager = computed(() => !!(data.value && data.value.isManager === true))
const nickName = computed(() => userStore.nickName || userStore.name || "同学")
const myCompleted = computed(() => (d.value.mySummary && d.value.mySummary.completedReservationCount) || 0)

const greeting = computed(() => {
  const h = new Date().getHours()
  if (h < 6) return "夜深了"
  if (h < 9) return "早上好"
  if (h < 12) return "上午好"
  if (h < 14) return "中午好"
  if (h < 18) return "下午好"
  return "晚上好"
})

const todayText = computed(() => {
  const now = new Date()
  const week = ["星期日", "星期一", "星期二", "星期三", "星期四", "星期五", "星期六"][now.getDay()]
  return now.getFullYear() + "年" + (now.getMonth() + 1) + "月" + now.getDate() + "日 " + week
})

const assetText = computed(() => {
  const v = Number(d.value.activeAssetValue || 0)
  if (v >= 10000) {
    return (v / 10000).toFixed(2) + " 万"
  }
  return v.toLocaleString("zh-CN", { minimumFractionDigits: 2, maximumFractionDigits: 2 })
})

/** 计算某状态设备占总数百分比 */
function pct(n) {
  const total = Number(d.value.totalEquipment || 0)
  if (!total) return 0
  return Math.round((Number(n || 0) / total) * 100)
}

const kpiCards = computed(() => {
  const x = d.value
  return [
    { key: "total", label: "设备总数", value: x.totalEquipment || 0, icon: "Collection", color: "#2B6CB0", foot: "在册台账", path: "/lab/equipment" },
    { key: "inStock", label: "在库", value: x.inStockCount || 0, icon: "Box", color: "#0E8F84", foot: "占比 " + pct(x.inStockCount) + "%", path: "/lab/equipment", query: { status: "0" } },
    { key: "reserved", label: "已预约", value: x.reservedCount || 0, icon: "Clock", color: "#C8A24A", foot: "占比 " + pct(x.reservedCount) + "%", path: "/lab/equipment", query: { status: "1" } },
    { key: "borrowed", label: "借出", value: x.borrowedCount || 0, icon: "Van", color: "#3B82F6", foot: "借用中 " + (x.borrowingCount || 0) + " 单", path: "/lab/equipment", query: { status: "2" } },
    { key: "repairing", label: "维修中", value: x.repairingCount || 0, icon: "Tools", color: "#E07B39", foot: "待处理 " + (x.pendingRepairCount || 0) + " 单", path: "/lab/equipment", query: { status: "3" } },
    { key: "scrapped", label: "报废", value: x.scrappedCount || 0, icon: "CircleClose", color: "#94A3B8", foot: "占比 " + pct(x.scrappedCount) + "%", path: "/lab/equipment", query: { status: "4" } }
  ]
})

const todoCards = computed(() => {
  const x = d.value
  if (isManager.value) {
    const overdue = x.overdueCount || 0
    return [
      { label: "待审批预约", value: x.pendingReservationCount || 0, unit: "条", icon: "Bell", color: "#C8A24A", tip: "点击前往审批", path: "/lab/audit", query: { status: "0" } },
      { label: "借用中", value: x.borrowingCount || 0, unit: "单", icon: "Van", color: "#3B82F6", tip: "设备借出待归还", path: "/lab/borrow", query: { status: "0" } },
      { label: "逾期未还", value: overdue, unit: "单", icon: "Warning", color: "#DC2626", alert: overdue > 0, tip: overdue > 0 ? "请及时联系借用人归还" : "当前无逾期记录", path: "/lab/borrow", query: { status: "2" } },
      { label: "待处理报修", value: x.pendingRepairCount || 0, unit: "单", icon: "Tools", color: "#E07B39", tip: "另有 " + (x.repairingTaskCount || 0) + " 单维修中", path: "/lab/repair", query: { status: "0" } }
    ]
  }
  const my = x.mySummary || {}
  const myOverdue = my.overdueCount || 0
  return [
    { label: "待审批预约", value: my.pendingReservationCount || 0, unit: "条", icon: "Clock", color: "#C8A24A", tip: "等待管理员审批", path: "/lab/reservation", query: { status: "0" } },
    { label: "已通过待借出", value: my.approvedReservationCount || 0, unit: "条", icon: "Finished", color: "#0E8F84", tip: "凭预约单到管理员处借出", path: "/lab/reservation", query: { status: "1" } },
    { label: "借用中", value: my.borrowingCount || 0, unit: "单", icon: "Van", color: "#3B82F6", tip: "请按时归还设备", path: "/lab/borrow", query: { status: "0" } },
    { label: "逾期未还", value: myOverdue, unit: "单", icon: "Warning", color: "#DC2626", alert: myOverdue > 0, tip: myOverdue > 0 ? "请尽快归还并办理验收" : "当前无逾期记录", path: "/lab/borrow", query: { status: "2" } }
  ]
})

const pendingCount = computed(() => d.value.pendingReservationCount || 0)
const pendingList = computed(() => d.value.pendingReservationList || [])
const overdueList = computed(() => d.value.overdueBorrowList || [])
const recentReservations = computed(() => d.value.myRecentReservations || [])

/** 计算逾期天数（至少 1 天） */
function overdueDays(dueTime) {
  if (!dueTime) return 0
  const t = new Date(String(dueTime).replace(/-/g, "/")).getTime()
  if (isNaN(t)) return 0
  return Math.max(1, Math.ceil((Date.now() - t) / 86400000))
}

/** 将状态码转换为字典文本 */
function dictLabel(optionsRef, value) {
  const list = optionsRef.value || []
  const item = list.find(i => i.value === value)
  return item ? item.label : value
}

/** 页面跳转 */
function go(path, query) {
  router.push(query ? { path, query } : { path }).catch(() => {})
}

function formatNow() {
  const n = new Date()
  const pad = v => String(v).padStart(2, "0")
  return pad(n.getHours()) + ":" + pad(n.getMinutes()) + ":" + pad(n.getSeconds())
}

/** 获取或初始化图表实例 */
function ensureChart(key, el) {
  if (!el) return null
  if (!charts[key]) {
    charts[key] = echarts.init(el)
  }
  return charts[key]
}

/** 无数据占位 */
function setEmpty(chart, text) {
  chart.clear()
  chart.setOption({
    title: {
      text: text,
      left: "center",
      top: "middle",
      textStyle: { color: "#94A3B8", fontSize: 14, fontWeight: "normal" }
    }
  })
}

/** 渲染全部图表 */
function renderCharts() {
  const x = d.value
  const axisStyle = { axisLine: { lineStyle: { color: "#CBD5E1" } }, axisTick: { show: false }, axisLabel: { color: "#64748B" } }
  const splitLine = { lineStyle: { type: "dashed", color: "#E2E8F0" } }

  // 1. 近 7 天预约趋势
  const trendChart = ensureChart("trend", trendRef.value)
  const trend = x.reservationTrend || []
  if (trendChart) {
    if (!trend.length) {
      setEmpty(trendChart, "暂无预约数据")
    } else {
      trendChart.clear()
      trendChart.setOption({
        tooltip: { trigger: "axis", backgroundColor: "rgba(15,39,66,0.92)", borderWidth: 0, textStyle: { color: "#fff" } },
        grid: { left: 42, right: 26, top: 42, bottom: 30 },
        xAxis: { type: "category", boundaryGap: false, data: trend.map(i => i.label), ...axisStyle },
        yAxis: { type: "value", minInterval: 1, splitLine: splitLine, axisLabel: { color: "#64748B" } },
        series: [{
          name: "预约数",
          type: "line",
          smooth: true,
          symbol: "circle",
          symbolSize: 9,
          lineStyle: { width: 3, color: "#0E8F84" },
          itemStyle: { color: "#0E8F84", borderColor: "#fff", borderWidth: 2 },
          areaStyle: {
            color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
              { offset: 0, color: "rgba(14,143,132,0.28)" },
              { offset: 1, color: "rgba(14,143,132,0.02)" }
            ])
          },
          label: { show: true, position: "top", color: "#0F2742", fontWeight: 600 },
          data: trend.map(i => i.value)
        }]
      }, true)
    }
  }

  // 2. 设备状态分布（环形图）
  const statusChart = ensureChart("status", statusRef.value)
  const statusColor = { "0": "#0E8F84", "1": "#C8A24A", "2": "#3B82F6", "3": "#E07B39", "4": "#94A3B8" }
  const statusData = (x.equipmentStatusStat || []).map(i => ({
    name: dictLabel(lab_equipment_status, i.name),
    value: i.value,
    itemStyle: { color: statusColor[String(i.name)] || "#2B6CB0" }
  }))
  if (statusChart) {
    if (!statusData.length) {
      setEmpty(statusChart, "暂无设备数据")
    } else {
      statusChart.clear()
      statusChart.setOption({
        tooltip: { trigger: "item", formatter: "{b}：{c} 台（{d}%）" },
        legend: { bottom: 0, icon: "circle", itemWidth: 8, itemHeight: 8, itemGap: 12, textStyle: { color: "#475569", fontSize: 12 } },
        title: {
          text: String(x.totalEquipment || 0),
          subtext: "设备总数（台）",
          left: "center",
          top: "35%",
          itemGap: 2,
          textStyle: { fontSize: 26, fontWeight: 700, color: "#0F2742" },
          subtextStyle: { fontSize: 12, color: "#64748B" }
        },
        series: [{
          name: "设备状态",
          type: "pie",
          radius: ["52%", "72%"],
          center: ["50%", "45%"],
          padAngle: 2,
          itemStyle: { borderRadius: 6, borderColor: "#fff", borderWidth: 2 },
          label: { show: false },
          labelLine: { show: false },
          data: statusData
        }]
      }, true)
    }
  }

  // 3. 各分类设备数量（横向条形图）
  const categoryChart = ensureChart("category", categoryRef.value)
  const categoryData = x.categoryStat || []
  if (categoryChart) {
    if (!categoryData.length) {
      setEmpty(categoryChart, "暂无分类数据")
    } else {
      categoryChart.clear()
      categoryChart.setOption({
        tooltip: { trigger: "axis", axisPointer: { type: "shadow" } },
        grid: { left: 8, right: 38, top: 8, bottom: 8, containLabel: true },
        xAxis: { type: "value", minInterval: 1, splitLine: splitLine, axisLabel: { color: "#94A3B8" } },
        yAxis: { type: "category", inverse: true, data: categoryData.map(i => i.name), axisLine: { show: false }, axisTick: { show: false }, axisLabel: { color: "#334155" } },
        series: [{
          name: "设备数量",
          type: "bar",
          barWidth: 14,
          showBackground: true,
          backgroundStyle: { color: "#F1F5F9", borderRadius: 8 },
          itemStyle: {
            borderRadius: 8,
            color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [
              { offset: 0, color: "#2B6CB0" },
              { offset: 1, color: "#38BDF8" }
            ])
          },
          label: { show: true, position: "right", color: "#0F2742", fontWeight: 600 },
          data: categoryData.map(i => i.value)
        }]
      }, true)
    }
  }

  // 4. 各实验室设备数量（横向条形图）
  const labChart = ensureChart("lab", labRef.value)
  const labData = x.labStat || []
  if (labChart) {
    if (!labData.length) {
      setEmpty(labChart, "暂无实验室数据")
    } else {
      labChart.clear()
      labChart.setOption({
        tooltip: { trigger: "axis", axisPointer: { type: "shadow" } },
        grid: { left: 8, right: 38, top: 8, bottom: 8, containLabel: true },
        xAxis: { type: "value", minInterval: 1, splitLine: splitLine, axisLabel: { color: "#94A3B8" } },
        yAxis: { type: "category", inverse: true, data: labData.map(i => i.name), axisLine: { show: false }, axisTick: { show: false }, axisLabel: { color: "#334155", fontSize: 11 } },
        series: [{
          name: "设备数量",
          type: "bar",
          barWidth: 14,
          showBackground: true,
          backgroundStyle: { color: "#F1F5F9", borderRadius: 8 },
          itemStyle: {
            borderRadius: 8,
            color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [
              { offset: 0, color: "#0E8F84" },
              { offset: 1, color: "#34D399" }
            ])
          },
          label: { show: true, position: "right", color: "#0F2742", fontWeight: 600 },
          data: labData.map(i => i.value)
        }]
      }, true)
    }
  }

  // 5. 借用状态分布（柱状图）
  const borrowColors = { "0": "#3B82F6", "1": "#0E8F84", "2": "#DC2626" }
  const borrowChart = ensureChart("borrow", borrowRef.value)
  const borrowData = (x.borrowStatusStat || []).map(i => ({
    name: dictLabel(lab_borrow_status, i.name),
    value: i.value,
    itemStyle: { color: borrowColors[String(i.name)] || "#2B6CB0", borderRadius: [6, 6, 0, 0] }
  }))
  if (borrowChart) {
    if (!borrowData.length) {
      setEmpty(borrowChart, "暂无借用数据")
    } else {
      borrowChart.clear()
      borrowChart.setOption({
        tooltip: { trigger: "axis", axisPointer: { type: "shadow" } },
        grid: { left: 8, right: 12, top: 30, bottom: 8, containLabel: true },
        xAxis: { type: "category", data: borrowData.map(i => i.name), ...axisStyle },
        yAxis: { type: "value", minInterval: 1, splitLine: splitLine, axisLabel: { color: "#94A3B8" } },
        series: [{
          name: "借用单",
          type: "bar",
          barWidth: 26,
          label: { show: true, position: "top", color: "#0F2742", fontWeight: 600 },
          data: borrowData
        }]
      }, true)
    }
  }

  // 6. 报修状态分布（柱状图）
  const repairColors = { "0": "#C8A24A", "1": "#E07B39", "2": "#0E8F84" }
  const repairChart = ensureChart("repair", repairRef.value)
  const repairData = (x.repairStatusStat || []).map(i => ({
    name: dictLabel(lab_repair_status, i.name),
    value: i.value,
    itemStyle: { color: repairColors[String(i.name)] || "#2B6CB0", borderRadius: [6, 6, 0, 0] }
  }))
  if (repairChart) {
    if (!repairData.length) {
      setEmpty(repairChart, "暂无报修数据")
    } else {
      repairChart.clear()
      repairChart.setOption({
        tooltip: { trigger: "axis", axisPointer: { type: "shadow" } },
        grid: { left: 8, right: 12, top: 30, bottom: 8, containLabel: true },
        xAxis: { type: "category", data: repairData.map(i => i.name), ...axisStyle },
        yAxis: { type: "value", minInterval: 1, splitLine: splitLine, axisLabel: { color: "#94A3B8" } },
        series: [{
          name: "报修单",
          type: "bar",
          barWidth: 26,
          label: { show: true, position: "top", color: "#0F2742", fontWeight: 600 },
          data: repairData
        }]
      }, true)
    }
  }
}

function handleResize() {
  Object.values(charts).forEach(chart => chart.resize())
}

/** 加载看板数据；manual 为 true 时给出刷新提示 */
function loadData(manual) {
  loading.value = true
  getDashboardData().then(response => {
    data.value = response.data || {}
    lastUpdated.value = formatNow()
    nextTick(() => {
      renderCharts()
    })
    if (manual) {
      proxy.$modal.msgSuccess("看板数据已刷新")
    }
  }).catch(() => {}).finally(() => {
    loading.value = false
  })
}

onMounted(() => {
  loadData(false)
  window.addEventListener("resize", handleResize)
  refreshTimer = setInterval(() => loadData(false), 60000)
})

onBeforeUnmount(() => {
  window.removeEventListener("resize", handleResize)
  if (refreshTimer) {
    clearInterval(refreshTimer)
    refreshTimer = null
  }
  Object.values(charts).forEach(chart => chart.dispose())
})
</script>

<style scoped>
.lab-dashboard {
  min-height: calc(100vh - 120px);
  padding-bottom: 24px;
}

/* 顶部问候栏 */
.dash-hero {
  position: relative;
  overflow: hidden;
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 18px;
  padding: 22px 26px;
  margin-bottom: 6px;
  border-radius: 16px;
  color: #fff;
  background:
    radial-gradient(circle at 88% 12%, rgba(56, 189, 248, 0.25) 0, rgba(56, 189, 248, 0) 42%),
    linear-gradient(118deg, #0f2742 0%, #1d3e63 52%, #0e6e6a 100%);
  box-shadow: 0 10px 28px rgba(15, 39, 66, 0.22);
}
.dash-hero::after {
  content: "";
  position: absolute;
  right: -60px;
  bottom: -90px;
  width: 230px;
  height: 230px;
  border-radius: 50%;
  background: radial-gradient(circle, rgba(255, 255, 255, 0.1) 0, rgba(255, 255, 255, 0) 70%);
  pointer-events: none;
}
.hero-eyebrow {
  font-size: 12px;
  letter-spacing: 1.5px;
  color: #9fd8d3;
  margin-bottom: 8px;
}
.hero-title {
  font-size: 24px;
  font-weight: 700;
  letter-spacing: 0.5px;
}
.hero-sub {
  margin-top: 8px;
  font-size: 13px;
  color: rgba(255, 255, 255, 0.72);
}
.hero-right {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 18px;
  position: relative;
  z-index: 1;
}
.hero-stat {
  display: flex;
  flex-direction: column;
  gap: 4px;
}
.hero-stat span {
  font-size: 12px;
  color: rgba(255, 255, 255, 0.65);
}
.hero-stat b {
  font-size: 19px;
  font-weight: 700;
  font-variant-numeric: tabular-nums;
}
.hero-divider {
  width: 1px;
  height: 32px;
  background: rgba(255, 255, 255, 0.18);
}
.hero-refresh {
  background: rgba(255, 255, 255, 0.12);
  border: 1px solid rgba(255, 255, 255, 0.28);
  color: #fff;
  border-radius: 10px;
}
.hero-refresh:hover,
.hero-refresh:focus {
  background: rgba(255, 255, 255, 0.22);
  border-color: rgba(255, 255, 255, 0.4);
  color: #fff;
}

/* 区块标题 */
.section-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin: 18px 2px 10px;
}
.section-title {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 15px;
  font-weight: 600;
  color: #0f2742;
}
.title-bar {
  display: inline-block;
  width: 4px;
  height: 16px;
  border-radius: 2px;
  background: linear-gradient(180deg, #0e8f84, #2b6cb0);
}
.section-tip {
  font-size: 12px;
  color: #94a3b8;
}

/* KPI 卡片 */
.kpi-grid {
  display: grid;
  grid-template-columns: repeat(6, minmax(0, 1fr));
  gap: 14px;
}
.kpi-card {
  position: relative;
  overflow: hidden;
  padding: 16px 18px 14px 20px;
  background: #fff;
  border: 1px solid #e8eef5;
  border-radius: 14px;
  box-shadow: 0 2px 10px rgba(15, 39, 66, 0.04);
  cursor: pointer;
  transition: all 0.22s ease;
}
.kpi-card::before {
  content: "";
  position: absolute;
  left: 0;
  top: 0;
  bottom: 0;
  width: 4px;
  background: var(--accent);
}
.kpi-card:hover {
  transform: translateY(-3px);
  border-color: var(--accent);
  box-shadow: 0 10px 24px rgba(15, 39, 66, 0.1);
}
.kpi-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 10px;
}
.kpi-icon {
  width: 38px;
  height: 38px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: var(--accent);
  background: var(--accent-soft);
}
.kpi-foot {
  font-size: 12px;
  color: #94a3b8;
}
.kpi-value {
  font-size: 28px;
  font-weight: 700;
  line-height: 1.1;
  color: #0f2742;
  font-variant-numeric: tabular-nums;
}
.kpi-unit {
  margin-left: 4px;
  font-size: 13px;
  font-weight: 500;
  color: #94a3b8;
}
.kpi-label {
  margin-top: 4px;
  font-size: 13px;
  color: #64748b;
}

/* 待办卡片 */
.todo-grid {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 14px;
}
.todo-card {
  display: flex;
  flex-direction: column;
  gap: 12px;
  padding: 16px 18px;
  background: #fff;
  border: 1px solid #e8eef5;
  border-radius: 14px;
  box-shadow: 0 2px 10px rgba(15, 39, 66, 0.04);
  cursor: pointer;
  transition: all 0.22s ease;
}
.todo-card:hover {
  transform: translateY(-3px);
  box-shadow: 0 10px 24px rgba(15, 39, 66, 0.1);
}
.todo-card.is-alert {
  border-color: #fecaca;
  background: linear-gradient(180deg, #fff7f7 0%, #ffffff 72%);
}
.todo-main {
  display: flex;
  align-items: center;
  gap: 12px;
}
.todo-icon {
  width: 42px;
  height: 42px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}
.todo-value {
  font-size: 24px;
  font-weight: 700;
  line-height: 1.1;
  color: #0f2742;
  font-variant-numeric: tabular-nums;
}
.todo-card.is-alert .todo-value {
  color: #dc2626;
}
.todo-unit {
  margin-left: 3px;
  font-size: 12px;
  font-weight: 400;
  color: #94a3b8;
}
.todo-label {
  margin-top: 3px;
  font-size: 13px;
  color: #475569;
}
.todo-tip {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding-top: 10px;
  border-top: 1px dashed #edf2f7;
  font-size: 12px;
  color: #94a3b8;
}

/* 待审批 / 逾期 / 我的预约面板 */
.panel-row {
  margin-top: 16px;
}
.panel-row .el-col {
  margin-bottom: 16px;
}
.panel-card {
  height: 100%;
  padding: 18px 20px;
  background: #fff;
  border: 1px solid #e8eef5;
  border-radius: 14px;
  box-shadow: 0 2px 10px rgba(15, 39, 66, 0.04);
}
.my-card {
  margin-top: 16px;
}
.panel-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 8px;
  margin-bottom: 12px;
}
.panel-title {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 15px;
  font-weight: 600;
  color: #0f2742;
}
.my-head-right {
  display: flex;
  align-items: center;
  gap: 10px;
}
.panel-list {
  min-height: 72px;
}
.panel-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 10px 4px;
  border-bottom: 1px dashed #edf2f7;
}
.panel-item:last-child {
  border-bottom: none;
}
.item-avatar {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  background: #eef4fb;
  color: #2b6cb0;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 14px;
  font-weight: 600;
  flex-shrink: 0;
}
.item-avatar.danger {
  background: #fef2f2;
  color: #dc2626;
}
.item-main {
  flex: 1;
  min-width: 0;
}
.item-title {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 14px;
  font-weight: 500;
  color: #0f2742;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.item-no {
  font-size: 12px;
  font-weight: 400;
  color: #94a3b8;
}
.item-sub {
  margin-top: 3px;
  font-size: 12px;
  color: #64748b;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.overdue-tag {
  display: inline-block;
  margin-left: 6px;
  padding: 0 6px;
  border-radius: 8px;
  background: #fee2e2;
  color: #dc2626;
  font-size: 11px;
}

/* 图表 */
.chart-row-top {
  display: grid;
  grid-template-columns: 2fr 1fr;
  gap: 16px;
  margin-bottom: 16px;
}
.chart-row-bottom {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 16px;
}
.chart-card {
  padding: 14px 16px 8px;
  background: #fff;
  border: 1px solid #e8eef5;
  border-radius: 14px;
  box-shadow: 0 2px 10px rgba(15, 39, 66, 0.04);
}
.chart-head {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  padding: 2px 4px 4px;
}
.chart-head span {
  font-size: 14px;
  font-weight: 600;
  color: #0f2742;
}
.chart-head small {
  font-size: 12px;
  color: #94a3b8;
}
.chart {
  width: 100%;
  height: 236px;
}
.chart-tall {
  height: 300px;
}

@media (max-width: 1400px) {
  .chart-row-bottom {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}
@media (max-width: 1200px) {
  .kpi-grid {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }
  .todo-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}
@media (max-width: 992px) {
  .chart-row-top {
    grid-template-columns: 1fr;
  }
}
@media (max-width: 768px) {
  .kpi-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
  .todo-grid,
  .chart-row-bottom {
    grid-template-columns: 1fr;
  }
  .hero-divider {
    display: none;
  }
}
</style>