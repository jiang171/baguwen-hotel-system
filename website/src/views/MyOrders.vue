<template>
  <div>
    <div class="page-hero">
      <div class="container">
        <div class="crumb"><router-link to="/">首页</router-link> <span>/</span> <em>我的订单</em></div>
        <h2>我的订单</h2>
        <p>输入预约手机号，随时查询订单状态</p>
      </div>
    </div>

    <div class="container orders">
      <div class="query-bar">
        <el-input v-model="phone" placeholder="请输入预约时填写的手机号" size="large" clearable
                  @keyup.enter="load" class="q-input">
          <template #prefix><span>📱</span></template>
        </el-input>
        <el-button type="primary" size="large" class="q-btn" @click="load">
          <el-icon style="margin-right:6px"><Search /></el-icon> 查询订单
        </el-button>
      </div>

      <div v-loading="loading">
        <div class="order-card" v-for="o in orders" :key="o.orderId">
          <div class="order-top">
            <span class="order-no">{{ o.orderNo }}</span>
            <span class="order-status" :class="'s' + o.orderStatus">{{ statusText(o.orderStatus) }}</span>
          </div>
          <div class="order-main">
            <div class="order-hotel">
              <div class="oh-name">🏨 {{ o.hotelName }}</div>
              <div class="oh-room">{{ o.roomNo }} · {{ o.typeName }}</div>
            </div>
            <div class="order-times">
              <div><small>入住</small><b>{{ o.checkInTime }}</b></div>
              <div class="arrow">→</div>
              <div><small>退房</small><b>{{ o.checkOutTime }}</b></div>
            </div>
            <div class="order-deposit">
              <small>订单总价</small><b>¥{{ money(o.totalAmount) }}</b>
              <span class="od-sub" v-if="o.rentDays">{{ o.roomCount || 1 }} 间 × {{ o.rentDays }} 晚</span>
            </div>
            <div class="order-actions">
              <el-button v-if="o.orderStatus === '0' || o.orderStatus === '1'" type="danger" plain round @click="cancel(o)">取消预约</el-button>
            </div>
          </div>
        </div>
        <el-empty v-if="searched && !orders.length" description="未查询到订单，请核对手机号" />
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { myOrders, cancelOrder } from '@/api/portal'
import { getCustomer } from '@/utils/auth'

const phone = ref('')
const orders = ref([])
const loading = ref(false)
const searched = ref(false)

const statusMap = { '0': '待确认', '1': '已预订', '2': '已入住', '3': '已退房', '4': '已取消' }
function statusText(v) { return statusMap[v] || v }
function money(v) { return Number(v || 0).toFixed(2) }

const customer = getCustomer()
if (customer && customer.phone) {
  phone.value = customer.phone
}

function load() {
  if (!phone.value.trim()) { ElMessage.warning('请输入手机号'); return }
  loading.value = true
  myOrders({ phone: phone.value.trim() }).then(res => {
    orders.value = res.data || []
    searched.value = true
    loading.value = false
  })
}

function cancel(row) {
  ElMessageBox.confirm('确认取消订单【' + row.orderNo + '】？', '提示', { type: 'warning', confirmButtonText: '确认取消', cancelButtonText: '再想想' }).then(() => {
    return cancelOrder(row.orderNo, phone.value.trim())
  }).then(() => {
    ElMessage.success('取消成功')
    load()
  }).catch(() => {})
}
</script>

<style scoped>
.crumb { font-size: 13px; opacity: .8; margin-bottom: 16px; }
.crumb a:hover { color: var(--gold-light); }
.crumb em { font-style: normal; color: var(--gold-light); }

.orders { padding: 40px 20px 70px; }
.query-bar { display: flex; gap: 14px; max-width: 640px; margin: 0 auto 34px; }
.q-input { flex: 1; }
.q-input :deep(.el-input__wrapper) { border-radius: 12px; }
.q-btn { border-radius: 12px; padding: 0 30px; }

.order-card {
  background: var(--paper); border-radius: var(--radius); box-shadow: var(--shadow-sm);
  margin-bottom: 18px; overflow: hidden; transition: box-shadow .3s;
}
.order-card:hover { box-shadow: var(--shadow-md); }
.order-top {
  display: flex; justify-content: space-between; align-items: center;
  padding: 14px 24px; background: var(--navy-deep); color: #fff;
}
.order-no { font-family: var(--font-head); letter-spacing: 1px; font-size: 15px; }
.order-status { padding: 4px 16px; border-radius: 30px; font-size: 13px; }
.order-status.s0 { background: var(--gold); color: #fff; }
.order-status.s1 { background: #22a05a; }
.order-status.s2 { background: #d9514e; }
.order-status.s3, .order-status.s4 { background: rgba(255,255,255,.18); }

.order-main {
  display: flex; align-items: center; gap: 28px; padding: 20px 24px; flex-wrap: wrap;
}
.order-hotel { flex: 1; min-width: 200px; }
.oh-name { font-size: 16px; color: var(--ink); font-weight: 600; margin-bottom: 6px; }
.oh-room { font-size: 13px; color: var(--muted); }
.order-times { display: flex; align-items: center; gap: 14px; }
.order-times small { display: block; font-size: 11px; color: var(--muted); margin-bottom: 3px; }
.order-times b { font-size: 14px; color: #445; font-weight: 500; }
.order-times .arrow { color: var(--gold); }
.order-deposit small { display: block; font-size: 11px; color: var(--muted); margin-bottom: 3px; }
.order-deposit b { font-size: 18px; color: var(--gold); font-family: var(--font-head); }
.order-deposit .od-sub { display: block; font-size: 11px; color: var(--muted); margin-top: 2px; }
.order-actions { margin-left: auto; }
</style>
