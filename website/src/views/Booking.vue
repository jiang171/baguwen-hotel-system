<template>
  <div>
    <div class="page-hero">
      <div class="container">
        <div class="crumb"><router-link to="/">首页</router-link> <span>/</span> <em>填写订单</em></div>
        <h2>填写订单</h2>
        <p>确认房型与日期，填写入住人信息即可提交</p>
      </div>
    </div>

    <!-- 提交成功 -->
    <div class="container" v-if="result">
      <el-card shadow="never" class="success-card">
        <div class="success-icon">✅</div>
        <h2>订单提交成功</h2>
        <p class="success-tip">酒店前台将尽快与您确认，请保持电话畅通</p>
        <div class="success-info">
          <div class="si-row"><span>订单号</span><b>{{ result.orderNo }}</b></div>
          <div class="si-row"><span>酒店</span><b>{{ result.hotelName }}</b></div>
          <div class="si-row"><span>房型</span><b>{{ result.typeName }}</b></div>
          <div class="si-row"><span>入住 / 离店</span><b>{{ fmtDate(result.checkInTime) }} 至 {{ fmtDate(result.checkOutTime) }}</b></div>
          <div class="si-row"><span>间晚</span><b>{{ result.roomCount }} 间 × {{ result.rentDays }} 晚</b></div>
          <div class="si-row total"><span>订单总价</span><b>¥ {{ money(result.totalAmount) }}</b></div>
          <div class="si-row"><span>状态</span><b class="status">待酒店确认</b></div>
        </div>
        <div class="success-actions">
          <el-button type="primary" size="large" round @click="goMyOrders">查看我的订单</el-button>
          <el-button size="large" round @click="again">继续预订</el-button>
        </div>
      </el-card>
    </div>

    <!-- 填写订单 -->
    <div class="container booking" v-else>
      <div class="form-wrap">
        <el-card shadow="never" class="form-card">
          <div class="card-title">
            <span class="t-num">01</span>
            <div><h3>预订房型</h3><p>ROOM &amp; DATE</p></div>
          </div>
          <el-form ref="formRef" :model="form" :rules="rules" label-position="top">
            <el-row :gutter="20">
              <el-col :xs="24" :sm="12">
                <el-form-item label="酒店" prop="hotelId">
                  <el-select v-model="form.hotelId" placeholder="请选择酒店" filterable @change="onHotelChange" style="width:100%" size="large">
                    <el-option v-for="h in hotels" :key="h.hotelId" :label="h.hotelName" :value="h.hotelId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :xs="24" :sm="12">
                <el-form-item label="房型" prop="roomTypeId">
                  <el-select v-model="form.roomTypeId" placeholder="请选择房型" style="width:100%" size="large">
                    <el-option v-for="t in roomTypes" :key="t.roomTypeId"
                               :label="t.typeName + (t.price ? ' · ¥' + Math.round(t.price) + '/晚' : '')"
                               :value="t.roomTypeId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :xs="24" :sm="8">
                <el-form-item label="入住日期" prop="checkIn">
                  <el-date-picker v-model="form.checkIn" type="date" value-format="YYYY-MM-DD" :clearable="false" style="width:100%" size="large" />
                </el-form-item>
              </el-col>
              <el-col :xs="24" :sm="8">
                <el-form-item label="离店日期" prop="checkOut">
                  <el-date-picker v-model="form.checkOut" type="date" value-format="YYYY-MM-DD" :clearable="false" style="width:100%" size="large" />
                </el-form-item>
              </el-col>
              <el-col :xs="12" :sm="4">
                <el-form-item label="房间数">
                  <el-input-number v-model="form.roomCount" :min="1" :max="10" controls-position="right" style="width:100%" size="large" />
                </el-form-item>
              </el-col>
              <el-col :xs="12" :sm="4">
                <el-form-item label="入住人数">
                  <el-input-number v-model="form.guestCount" :min="1" :max="20" controls-position="right" style="width:100%" size="large" />
                </el-form-item>
              </el-col>
            </el-row>

            <div class="card-title mt">
              <span class="t-num">02</span>
              <div><h3>入住信息</h3><p>GUEST INFO</p></div>
            </div>
            <el-row :gutter="20">
              <el-col :xs="24" :sm="12">
                <el-form-item label="入住人" prop="guestName">
                  <el-input v-model="form.guestName" placeholder="请输入入住人姓名" size="large" />
                </el-form-item>
              </el-col>
              <el-col :xs="24" :sm="12">
                <el-form-item label="联系电话" prop="phone">
                  <el-input v-model="form.phone" placeholder="请输入手机号" size="large" />
                </el-form-item>
              </el-col>
              <el-col :xs="24" :sm="12">
                <el-form-item label="身份证号" prop="idCard">
                  <el-input v-model="form.idCard" placeholder="办理入住需出示本人身份证" size="large" />
                </el-form-item>
              </el-col>
              <el-col :xs="24" :sm="12">
                <el-form-item label="预计到店时间">
                  <el-select v-model="form.arrivalTime" placeholder="请选择（可选）" clearable style="width:100%" size="large">
                    <el-option v-for="t in arrivalOptions" :key="t" :label="t" :value="t" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="24">
                <el-form-item label="备注">
                  <el-input v-model="form.remark" type="textarea" :rows="2" placeholder="如有特殊需求请备注（可选）" />
                </el-form-item>
              </el-col>
            </el-row>
          </el-form>
        </el-card>
      </div>

      <div class="side">
        <el-card shadow="never" class="summary-card">
          <h3>订单摘要</h3>
          <div class="sum-row"><span>酒店</span><b>{{ selectedHotel ? selectedHotel.hotelName : (form.hotelName || '请选择') }}</b></div>
          <div class="sum-row"><span>房型</span><b>{{ selectedTypeName || '请选择' }}</b></div>
          <div class="sum-row"><span>入住</span><b>{{ form.checkIn || '—' }}</b></div>
          <div class="sum-row"><span>离店</span><b>{{ form.checkOut || '—' }}</b></div>
          <div class="sum-row"><span>间 / 晚</span><b>{{ form.roomCount }} 间 × {{ nights }} 晚</b></div>
          <div class="sum-row"><span>房价</span><b>¥ {{ money(price) }} / 晚</b></div>
          <div class="sum-divider"></div>
          <div class="sum-total"><span>订单总价</span><b>¥ {{ money(totalAmount) }}</b></div>
          <p class="sum-policy" v-if="cancelPolicy">🛡 {{ cancelPolicy }}</p>
          <el-checkbox v-model="agree" class="agree">我已阅读并同意《预订须知》</el-checkbox>
          <el-button type="primary" size="large" class="submit-btn" :loading="submitting" @click="submit">提交订单</el-button>
        </el-card>

        <el-card shadow="never" class="notice-card">
          <h4>预订须知</h4>
          <ul>
            <li>订单提交后由酒店前台确认，确认后房间为您保留。</li>
            <li>到店办理入住时请携带本人有效身份证件。</li>
            <li>如需取消，请在我的订单中操作或致电酒店。</li>
            <li>房价为每间每晚价格，总价 = 房价 × 间数 × 晚数。</li>
          </ul>
        </el-card>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { getHotels, getRoomTypes, reserveOrder } from '@/api/portal'
import { getCustomer } from '@/utils/auth'

const route = useRoute()
const router = useRouter()
const formRef = ref()
const hotels = ref([])
const roomTypes = ref([])
const submitting = ref(false)
const agree = ref(false)
const result = ref(null)

const arrivalOptions = ['14:00 前', '14:00-18:00', '18:00-21:00', '21:00 以后']

const form = reactive({
  hotelId: undefined,
  roomTypeId: undefined,
  hotelName: '',
  checkIn: '',
  checkOut: '',
  roomCount: 1,
  guestCount: 1,
  guestName: '',
  phone: '',
  idCard: '',
  arrivalTime: '',
  remark: ''
})

const rules = {
  hotelId: [{ required: true, message: '请选择酒店', trigger: 'change' }],
  roomTypeId: [{ required: true, message: '请选择房型', trigger: 'change' }],
  checkIn: [{ required: true, message: '请选择入住日期', trigger: 'change' }],
  checkOut: [{ required: true, message: '请选择离店日期', trigger: 'change' }],
  guestName: [{ required: true, message: '请输入入住人姓名', trigger: 'blur' }],
  phone: [{ required: true, message: '请输入联系电话', trigger: 'blur' }],
  idCard: [{ required: true, message: '请输入身份证号', trigger: 'blur' }]
}

const selectedHotel = computed(() => hotels.value.find(h => h.hotelId === form.hotelId))
const selectedType = computed(() => roomTypes.value.find(t => t.roomTypeId === form.roomTypeId))
const selectedTypeName = computed(() => selectedType.value ? selectedType.value.typeName : (route.query.typeName || ''))
const price = computed(() => {
  if (selectedType.value && selectedType.value.price != null) return Number(selectedType.value.price)
  if (route.query.price) return Number(route.query.price)
  return 0
})
const nights = computed(() => {
  if (!form.checkIn || !form.checkOut) return 1
  const d = (new Date(form.checkOut) - new Date(form.checkIn)) / 86400000
  return d > 0 ? Math.round(d) : 1
})
const totalAmount = computed(() => price.value * (form.roomCount || 1) * nights.value)
const cancelPolicy = computed(() => selectedType.value ? selectedType.value.cancelPolicy : '')

function money(v) {
  const n = Number(v || 0)
  return n.toFixed(2)
}
function fmtDate(v) {
  if (!v) return ''
  return String(v).substring(0, 10)
}

function onHotelChange(hotelId) {
  form.roomTypeId = undefined
  loadRoomTypes(hotelId)
}
function loadRoomTypes(hotelId) {
  if (!hotelId) { roomTypes.value = []; return }
  getRoomTypes(hotelId).then(res => { roomTypes.value = res.data || [] })
}

function submit() {
  if (!agree.value) { ElMessage.warning('请先阅读并同意《预订须知》'); return }
  formRef.value.validate(valid => {
    if (!valid) return
    if (nights.value < 1) { ElMessage.warning('离店日期需晚于入住日期'); return }
    submitting.value = true
    const payload = {
      hotelId: form.hotelId,
      roomTypeId: form.roomTypeId,
      guestName: form.guestName,
      phone: form.phone,
      idCard: form.idCard,
      arrivalTime: form.arrivalTime,
      remark: form.remark,
      roomCount: form.roomCount,
      guestCount: form.guestCount,
      roomPrice: price.value,
      totalAmount: totalAmount.value,
      rentDays: nights.value,
      checkInTime: form.checkIn + ' 14:00:00',
      checkOutTime: form.checkOut + ' 12:00:00'
    }
    reserveOrder(payload).then(res => {
      submitting.value = false
      result.value = Object.assign({
        hotelName: form.hotelName || (selectedHotel.value ? selectedHotel.value.hotelName : ''),
        typeName: selectedTypeName.value
      }, res.data || {})
    }).catch(() => { submitting.value = false })
  })
}

function goMyOrders() {
  router.push({ path: '/my-orders' })
}
function again() {
  result.value = null
  form.roomTypeId = undefined
  form.remark = ''
}

onMounted(async () => {
  const customer = getCustomer()
  if (!customer) {
    ElMessage.warning('请先登录后再预订')
    router.replace({ path: '/login', query: { redirect: route.fullPath } })
    return
  }
  form.guestName = customer.realName || ''
  form.phone = customer.phone || ''
  form.idCard = customer.idCard || ''
  form.hotelName = route.query.hotelName || ''

  const pad = n => String(n).padStart(2, '0')
  const fmt = d => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`
  form.checkIn = route.query.checkIn || fmt(new Date())
  form.checkOut = route.query.checkOut || fmt(new Date(Date.now() + 86400000))
  if (route.query.guests) form.guestCount = Number(route.query.guests)

  const res = await getHotels()
  hotels.value = res.data || []

  if (route.query.hotelId) form.hotelId = Number(route.query.hotelId)
  if (form.hotelId) {
    await loadRoomTypes(form.hotelId)
    if (route.query.roomTypeId) form.roomTypeId = Number(route.query.roomTypeId)
  }
})
</script>

<style scoped>
.crumb { font-size: 13px; opacity: .8; margin-bottom: 16px; }
.crumb a:hover { color: var(--gold-light); }
.crumb em { font-style: normal; color: var(--gold-light); }

.booking { display: flex; gap: 28px; padding: 44px 20px 70px; align-items: flex-start; flex-wrap: wrap; }
.form-wrap { flex: 1; min-width: 460px; }
.form-card { border-radius: var(--radius); padding: 8px 12px; }
.card-title { display: flex; align-items: center; gap: 14px; margin-bottom: 22px; }
.card-title.mt { margin-top: 30px; }
.t-num {
  width: 44px; height: 44px; border-radius: 12px;
  background: linear-gradient(135deg, var(--navy), var(--navy-deep));
  color: var(--gold-light); font-family: var(--font-head); font-size: 18px; font-weight: 700;
  display: flex; align-items: center; justify-content: center;
}
.card-title h3 { font-size: 18px; color: var(--ink); }
.card-title p { font-size: 11px; letter-spacing: 3px; color: var(--gold); margin-top: 2px; }
.form-card :deep(.el-form-item__label) { color: #556; font-weight: 500; }

.side { width: 380px; position: sticky; top: 96px; }
.summary-card { border-radius: var(--radius); overflow: hidden; }
.summary-card > h3 { font-family: var(--font-head); font-size: 20px; color: var(--ink); border-bottom: 1px solid var(--line); padding-bottom: 14px; margin-bottom: 6px; }
.sum-row { display: flex; justify-content: space-between; gap: 12px; padding: 10px 0; font-size: 14px; }
.sum-row span { color: var(--muted); flex-shrink: 0; }
.sum-row b { color: #445; text-align: right; }
.sum-divider { border-top: 1px dashed var(--line); margin: 8px 0; }
.sum-total { display: flex; justify-content: space-between; align-items: baseline; padding: 6px 0 10px; }
.sum-total span { color: var(--muted); font-size: 14px; }
.sum-total b { color: var(--gold); font-size: 26px; font-family: var(--font-head); }
.sum-policy { font-size: 12px; color: #2a7a4a; margin: 4px 0 12px; }
.agree { margin: 6px 0 14px; font-size: 13px; }
.submit-btn { width: 100%; }

.notice-card { margin-top: 18px; border-radius: var(--radius); background: var(--cream); }
.notice-card h4 { color: var(--ink); margin-bottom: 12px; font-size: 15px; }
.notice-card li { margin-bottom: 9px; font-size: 13px; color: #667; line-height: 1.7; }

.success-card { max-width: 620px; margin: 46px auto 80px; border-radius: var(--radius); text-align: center; padding: 20px; }
.success-icon { font-size: 54px; }
.success-card h2 { font-family: var(--font-head); font-size: 26px; color: var(--ink); margin: 8px 0; }
.success-tip { color: var(--muted); font-size: 14px; margin-bottom: 26px; }
.success-info { text-align: left; max-width: 440px; margin: 0 auto; }
.si-row { display: flex; justify-content: space-between; padding: 10px 0; border-bottom: 1px dashed var(--line); font-size: 14px; }
.si-row span { color: var(--muted); }
.si-row b { color: #445; }
.si-row.total b { color: var(--gold); font-size: 20px; font-family: var(--font-head); }
.si-row .status { color: #d08b00; }
.success-actions { margin-top: 30px; display: flex; gap: 14px; justify-content: center; }
</style>
