<template>
  <div class="bigscreen">
    <div class="header">
      <h1>八股文科技连锁酒店 · 经营数据大屏</h1>
      <div class="time">{{ now }}</div>
    </div>

    <div class="stat-row">
      <div class="stat-item" v-for="s in stats" :key="s.label">
        <div class="stat-num" :style="{ color: s.color }">{{ s.value }}</div>
        <div class="stat-label">{{ s.label }}</div>
      </div>
    </div>

    <div class="chart-row">
      <div class="chart-box">
        <div class="chart-title">订单状态分布</div>
        <div ref="orderRef" class="chart"></div>
      </div>
      <div class="chart-box">
        <div class="chart-title">房间状态分布</div>
        <div ref="roomRef" class="chart"></div>
      </div>
      <div class="chart-box">
        <div class="chart-title">各酒店订单分布</div>
        <div ref="hotelRef" class="chart"></div>
      </div>
    </div>

    <div class="list-box">
      <div class="chart-title">最近订单</div>
      <el-table :data="recentOrders" size="small" class="dark-table">
        <el-table-column label="订单号" prop="orderNo" width="180" />
        <el-table-column label="酒店" prop="hotelName" min-width="200" />
        <el-table-column label="房间" prop="roomNo" width="80" />
        <el-table-column label="房型" prop="typeName" width="110" />
        <el-table-column label="顾客" prop="guestName" width="90" />
        <el-table-column label="电话" prop="phone" width="130" />
        <el-table-column label="状态" width="90">
          <template #default="scope">
            <el-tag :type="statusType(scope.row.orderStatus)">{{ orderStatusText(scope.row.orderStatus) }}</el-tag>
          </template>
        </el-table-column>
      </el-table>
    </div>
  </div>
</template>

<script setup name="BigScreen">
import * as echarts from 'echarts'
import { getBigscreen } from '@/api/hotel/dashboard'

const now = ref('')
const stats = ref([
  { label: '酒店总数', value: 0, color: '#4facfe' },
  { label: '房间总数', value: 0, color: '#f093fb' },
  { label: '在住房间', value: 0, color: '#43e97b' },
  { label: '已预订/待确认', value: 0, color: '#fee140' },
  { label: '在住/退租客', value: 0, color: '#fa709a' },
  { label: '订单总数', value: 0, color: '#a18cd1' }
])
const recentOrders = ref([])
const orderRef = ref()
const roomRef = ref()
const hotelRef = ref()
const orderChart = ref()
const roomChart = ref()
const hotelChart = ref()
let timer = null
let timeTimer = null

const orderStatusMap = { '0': '待确认', '1': '已预订', '2': '已入住', '3': '已退房', '4': '已取消' }
const roomStatusMap = { '0': '空闲', '1': '已入住', '2': '已预订', '3': '维修' }
function orderStatusText(v) { return orderStatusMap[v] || v }
function roomStatusText(v) { return roomStatusMap[v] || v }
function statusType(v) { return { '0': 'warning', '1': 'success', '2': 'danger', '3': 'info', '4': 'info' }[v] || 'info' }

function updateTime() {
  const d = new Date()
  const pad = n => String(n).padStart(2, '0')
  now.value = `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`
}

function renderPie(ref, data, textFn) {
  const chart = echarts.init(ref.value)
  const d = (data || []).map(x => ({ name: textFn(x.name), value: x.value }))
  chart.setOption({
    tooltip: { trigger: 'item' },
    legend: { bottom: 0, textStyle: { color: '#a6b0cf' } },
    series: [{ type: 'pie', radius: ['35%', '62%'], center: ['50%', '45%'], data: d, label: { color: '#a6b0cf', formatter: '{b}: {c}' } }]
  })
  return chart
}

function renderBar(data) {
  const chart = echarts.init(hotelRef.value)
  const d = (data || []).slice().reverse()
  chart.setOption({
    tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
    grid: { left: 10, right: 20, top: 10, bottom: 10, containLabel: true },
    xAxis: { type: 'value', splitLine: { lineStyle: { type: 'dashed', color: 'rgba(166,176,207,.2)' } }, axisLabel: { color: '#a6b0cf' } },
    yAxis: { type: 'category', data: d.map(x => x.name), axisLabel: { color: '#a6b0cf', width: 130, overflow: 'truncate' } },
    series: [{ type: 'bar', barWidth: 16, data: d.map(x => x.value), itemStyle: { color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [{ offset: 0, color: '#00f2fe' }, { offset: 1, color: '#4facfe' }]) } }]
  })
  return chart
}

function load() {
  getBigscreen().then(response => {
    const d = response.data || {}
    stats.value.forEach(s => {
      const key = { '酒店总数': 'hotelCount', '房间总数': 'roomCount', '在住房间': 'occupiedCount', '已预订/待确认': 'pendingCount', '在住/退租客': 'guestCount', '订单总数': 'orderCount' }[s.label]
      s.value = d[key] ?? 0
    })
    recentOrders.value = d.recentOrders || []
    if (!orderChart.value) {
      orderChart.value = renderPie(orderRef, d.orderStatusDist, orderStatusText)
      roomChart.value = renderPie(roomRef, d.roomStatusDist, roomStatusText)
      hotelChart.value = renderBar(d.hotelOrderDist)
    } else {
      orderChart.value.dispose(); roomChart.value.dispose(); hotelChart.value.dispose()
      orderChart.value = renderPie(orderRef, d.orderStatusDist, orderStatusText)
      roomChart.value = renderPie(roomRef, d.roomStatusDist, roomStatusText)
      hotelChart.value = renderBar(d.hotelOrderDist)
    }
  })
}

function handleResize() {
  orderChart.value && orderChart.value.resize()
  roomChart.value && roomChart.value.resize()
  hotelChart.value && hotelChart.value.resize()
}

onMounted(() => {
  updateTime()
  load()
  timeTimer = setInterval(updateTime, 1000)
  timer = setInterval(load, 30000)
  window.addEventListener('resize', handleResize)
})

onBeforeUnmount(() => {
  clearInterval(timeTimer)
  clearInterval(timer)
  window.removeEventListener('resize', handleResize)
  orderChart.value && orderChart.value.dispose()
  roomChart.value && roomChart.value.dispose()
  hotelChart.value && hotelChart.value.dispose()
})
</script>

<style scoped>
.bigscreen {
  min-height: calc(100vh - 84px);
  background: radial-gradient(ellipse at top, #1e2b5a 0%, #0b1030 60%, #070a1e 100%);
  color: #fff;
  padding: 20px 24px;
  border-radius: 8px;
}
.header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  border-bottom: 1px solid rgba(166, 176, 207, 0.2);
  padding-bottom: 12px;
  margin-bottom: 16px;
}
.header h1 {
  font-size: 24px;
  background: linear-gradient(90deg, #4facfe, #00f2fe);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  margin: 0;
}
.time { color: #a6b0cf; font-size: 14px; }
.stat-row { display: flex; gap: 16px; margin-bottom: 16px; flex-wrap: wrap; }
.stat-item {
  flex: 1;
  min-width: 150px;
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(166, 176, 207, 0.15);
  border-radius: 8px;
  text-align: center;
  padding: 14px 8px;
}
.stat-num { font-size: 30px; font-weight: 700; }
.stat-label { color: #a6b0cf; font-size: 13px; margin-top: 4px; }
.chart-row { display: flex; gap: 16px; margin-bottom: 16px; flex-wrap: wrap; }
.chart-box {
  flex: 1;
  min-width: 320px;
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(166, 176, 207, 0.15);
  border-radius: 8px;
  padding: 12px;
}
.chart-title { color: #a6b0cf; font-size: 14px; margin-bottom: 8px; }
.chart { height: 280px; }
.list-box {
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(166, 176, 207, 0.15);
  border-radius: 8px;
  padding: 12px;
}
:deep(.dark-table) {
  --el-table-bg-color: transparent;
  --el-table-tr-bg-color: transparent;
  --el-table-header-bg-color: transparent;
  --el-table-border-color: rgba(166,176,207,.15);
  --el-table-text-color: #dfe4f5;
  --el-table-header-text-color: #a6b0cf;
  --el-table-row-hover-bg-color: rgba(79, 172, 254, 0.08);
}
</style>
