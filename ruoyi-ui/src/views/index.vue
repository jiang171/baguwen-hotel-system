<template>
  <div class="app-container">
    <el-row :gutter="20" class="stat-cards">
      <el-col :span="4" v-for="card in cards" :key="card.key">
        <div class="stat-card" :style="{ background: card.color }">
          <div class="stat-icon"><el-icon :size="34"><component :is="card.icon" /></el-icon></div>
          <div class="stat-info">
            <div class="stat-value">{{ card.value }}</div>
            <div class="stat-label">{{ card.label }}</div>
          </div>
        </div>
      </el-col>
    </el-row>

    <el-row :gutter="20" class="mt20">
      <el-col :xs="24" :sm="12" :lg="8">
        <el-card shadow="hover">
          <template #header><span>订单状态分布</span></template>
          <div ref="orderStatusRef" style="height: 300px"></div>
        </el-card>
      </el-col>
      <el-col :xs="24" :sm="12" :lg="8">
        <el-card shadow="hover">
          <template #header><span>房间状态分布</span></template>
          <div ref="roomStatusRef" style="height: 300px"></div>
        </el-card>
      </el-col>
      <el-col :xs="24" :sm="12" :lg="8">
        <el-card shadow="hover">
          <template #header><span>各酒店订单分布</span></template>
          <div ref="hotelOrderRef" style="height: 300px"></div>
        </el-card>
      </el-col>
    </el-row>

    <el-card shadow="hover" class="mt20">
      <template #header><span>最近订单</span></template>
      <el-table :data="recentOrders" size="small">
        <el-table-column label="订单号" prop="orderNo" width="170" />
        <el-table-column label="所属酒店" prop="hotelName" min-width="180" />
        <el-table-column label="房间号" prop="roomNo" width="80" />
        <el-table-column label="房型" prop="typeName" width="110" />
        <el-table-column label="顾客" prop="guestName" width="90" />
        <el-table-column label="电话" prop="phone" width="120" />
        <el-table-column label="状态" width="90">
          <template #default="scope">
            <el-tag :type="statusType(scope.row.orderStatus)">{{ orderStatusText(scope.row.orderStatus) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="创建时间" prop="createTime" width="170" />
      </el-table>
    </el-card>
  </div>
</template>

<script setup name="Index">
import * as echarts from 'echarts'
import { getStats, getBigscreen } from '@/api/hotel/dashboard'

const cards = ref([
  { key: 'hotelCount', label: '酒店总数', value: 0, icon: 'OfficeBuilding', color: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)' },
  { key: 'roomCount', label: '房间总数', value: 0, icon: 'House', color: 'linear-gradient(135deg, #f093fb 0%, #f5576c 100%)' },
  { key: 'occupiedCount', label: '在住房间', value: 0, icon: 'Suitcase', color: 'linear-gradient(135deg, #4facfe 0%, #00f2fe 100%)' },
  { key: 'pendingCount', label: '已预订/待确认', value: 0, icon: 'Calendar', color: 'linear-gradient(135deg, #43e97b 0%, #38f9d7 100%)' },
  { key: 'guestCount', label: '在住/退租客', value: 0, icon: 'User', color: 'linear-gradient(135deg, #fa709a 0%, #fee140 100%)' },
  { key: 'orderCount', label: '订单总数', value: 0, icon: 'Tickets', color: 'linear-gradient(135deg, #a18cd1 0%, #fbc2eb 100%)' }
])

const recentOrders = ref([])
const orderStatusRef = ref()
const roomStatusRef = ref()
const hotelOrderRef = ref()
const orderChart = ref()
const roomChart = ref()
const hotelChart = ref()

const orderStatusMap = { '0': '待确认', '1': '已预订', '2': '已入住', '3': '已退房', '4': '已取消' }
const roomStatusMap = { '0': '空闲', '1': '已入住', '2': '已预订', '3': '维修' }

function orderStatusText(v) { return orderStatusMap[v] || v }
function statusType(v) { return { '0': 'warning', '1': 'success', '2': 'danger', '3': 'info', '4': 'info' }[v] || 'info' }

function initCharts() {
  if (orderChart.value) orderChart.value.dispose()
  if (roomChart.value) roomChart.value.dispose()
  if (hotelChart.value) hotelChart.value.dispose()
  orderChart.value = echarts.init(orderStatusRef.value)
  roomChart.value = echarts.init(roomStatusRef.value)
  hotelChart.value = echarts.init(hotelOrderRef.value)
}

function renderOrderPie(data) {
  const d = (data || []).map(x => ({ name: orderStatusText(x.name), value: x.value }))
  orderChart.value.setOption({
    tooltip: { trigger: 'item' },
    legend: { bottom: 0 },
    series: [{ type: 'pie', radius: ['35%', '62%'], center: ['50%', '45%'], data: d, label: { formatter: '{b}: {c}' } }]
  })
}

function renderRoomPie(data) {
  const d = (data || []).map(x => ({ name: roomStatusText(x.name), value: x.value }))
  roomChart.value.setOption({
    tooltip: { trigger: 'item' },
    legend: { bottom: 0 },
    series: [{ type: 'pie', radius: ['35%', '62%'], center: ['50%', '45%'], data: d, label: { formatter: '{b}: {c}' } }]
  })
}

function roomStatusText(v) { return roomStatusMap[v] || v }

function renderHotelBar(data) {
  const d = (data || []).slice().reverse()
  hotelChart.value.setOption({
    tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
    grid: { left: 10, right: 20, top: 10, bottom: 10, containLabel: true },
    xAxis: { type: 'value', splitLine: { lineStyle: { type: 'dashed' } } },
    yAxis: { type: 'category', data: d.map(x => x.name), axisLabel: { width: 120, overflow: 'truncate' } },
    series: [{ type: 'bar', barWidth: 18, data: d.map(x => x.value), itemStyle: { color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [{ offset: 0, color: '#83aaff' }, { offset: 1, color: '#3a7afe' }]) } }]
  })
}

function loadStats() {
  getStats().then(response => {
    const d = response.data || {}
    cards.value.forEach(c => { c.value = d[c.key] ?? 0 })
  })
}

function loadBigscreen() {
  getBigscreen().then(response => {
    const d = response.data || {}
    if (d.recentOrders) recentOrders.value = d.recentOrders
    renderOrderPie(d.orderStatusDist)
    renderRoomPie(d.roomStatusDist)
    renderHotelBar(d.hotelOrderDist)
  })
}

function handleResize() {
  orderChart.value && orderChart.value.resize()
  roomChart.value && roomChart.value.resize()
  hotelChart.value && hotelChart.value.resize()
}

onMounted(() => {
  loadStats()
  initCharts()
  loadBigscreen()
  window.addEventListener('resize', handleResize)
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', handleResize)
  orderChart.value && orderChart.value.dispose()
  roomChart.value && roomChart.value.dispose()
  hotelChart.value && hotelChart.value.dispose()
})
</script>

<style scoped>
.stat-cards .el-col { margin-bottom: 20px; }
.stat-card {
  border-radius: 8px;
  color: #fff;
  display: flex;
  align-items: center;
  padding: 20px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.12);
}
.stat-icon { margin-right: 16px; opacity: 0.9; }
.stat-value { font-size: 26px; font-weight: 700; line-height: 1.2; }
.stat-label { font-size: 13px; opacity: 0.9; margin-top: 2px; }
.mt20 { margin-top: 20px; }
</style>
