<template>
  <div v-loading="loading">
    <!-- 头部横幅 -->
    <section class="detail-hero">
      <div class="detail-hero-bg" :style="{ backgroundImage: `url(${banner})` }"></div>
      <div class="detail-hero-mask"></div>
      <div class="container detail-hero-inner">
        <div class="crumb">
          <router-link to="/">首页</router-link> <span>/</span> <a @click="$router.back()">酒店列表</a> <span>/</span> <em>酒店详情</em>
        </div>
        <h1 v-if="hotel">{{ hotel.hotelName }}</h1>
        <div class="hero-tags" v-if="hotel">
          <span class="tag star">{{ hotel.starLevel || '经济型' }}</span>
          <span class="tag" :class="hotel.status === '0' ? 'on' : 'off'">{{ hotel.status === '0' ? '营业中' : '装修中' }}</span>
          <span class="tag plain"><el-icon><Location /></el-icon> {{ hotel.city }}</span>
          <span class="tag plain score" v-if="hotel.score">⭐ {{ hotel.score }} · {{ hotel.reviewCount || 0 }}条点评</span>
        </div>
      </div>
    </section>

    <div class="container detail-body" v-if="hotel">
      <!-- 酒店信息 -->
      <div class="info-card">
        <div class="info-left">
          <h2>{{ hotel.hotelName }}</h2>
          <ul class="info-list">
            <li><span class="k">详细地址</span><span class="v">{{ hotel.address }}</span></li>
            <li><span class="k">联系电话</span><span class="v">{{ hotel.phone }}</span></li>
            <li><span class="k">营业时间</span><span class="v">{{ hotel.businessHours }}</span></li>
            <li><span class="k">负责人</span><span class="v">{{ hotel.manager }}（{{ hotel.managerPhone }}）</span></li>
            <li v-if="hotel.remark"><span class="k">酒店备注</span><span class="v">{{ hotel.remark }}</span></li>
          </ul>
        </div>
        <div class="info-right">
          <div class="facility" v-for="f in facilities" :key="f.name">
            <span class="f-icon">{{ f.icon }}</span><span>{{ f.name }}</span>
          </div>
        </div>
      </div>

      <!-- 房型 -->
      <div class="date-bar">
        <div class="db-item"><span class="db-label">入住</span>
          <el-date-picker v-model="checkIn" type="date" value-format="YYYY-MM-DD" :clearable="false" style="width:150px" />
        </div>
        <div class="db-item"><span class="db-label">离店</span>
          <el-date-picker v-model="checkOut" type="date" value-format="YYYY-MM-DD" :clearable="false" style="width:150px" />
        </div>
        <div class="db-item"><span class="db-label">人数</span>
          <el-input-number v-model="guests" :min="1" :max="10" controls-position="right" style="width:110px" />
        </div>
        <span class="db-nights">共 {{ nights }} 晚</span>
      </div>
      <div class="room-head">
        <h2>房型与客房</h2>
        <span>ROOMS &amp; SUITES</span>
      </div>
      <div class="room-grid">
        <div class="room-card" v-for="t in roomTypes" :key="t.roomTypeId">
          <div class="room-img" :style="{ backgroundImage: `url(${roomImage(t)})` }">
            <span class="room-code">{{ t.typeCode }}</span>
            <span class="room-short">{{ t.shortName }}</span>
          </div>
          <div class="room-body">
            <div class="room-title">
              <h3>{{ t.typeName }}</h3>
              <span class="room-available" :class="hasRooms(t.roomTypeId) ? 'yes' : 'no'">
                {{ hasRooms(t.roomTypeId) ? (roomCount(t.roomTypeId) + ' 间可订') : '已订满' }}
              </span>
            </div>
            <div class="room-tags">
              <span class="r-tag breakfast">{{ breakfastText(t.breakfastType) }}</span>
              <span class="r-tag" v-for="tag in tagList(t)" :key="tag">{{ tag }}</span>
            </div>
            <p class="room-desc">{{ t.remark || '舒适客房，静享好眠' }}</p>
            <ul class="room-specs">
              <li><b>{{ t.capacity }}</b> 人入住</li>
              <li><b>{{ t.area }}</b></li>
              <li>楼层 {{ t.floors }}</li>
            </ul>
            <p class="room-cancel" v-if="t.cancelPolicy">🛡 {{ t.cancelPolicy }}</p>
            <div class="room-foot">
              <div class="room-price">
                <template v-if="t.price">
                  <span class="rp-cur">¥</span><span class="rp-num">{{ Math.round(t.price) }}</span><span class="rp-unit">/晚</span>
                </template>
                <template v-else><span class="rp-unit">价格待定</span></template>
              </div>
              <el-button type="primary" round :disabled="!hasRooms(t.roomTypeId)" @click="book(t)">订</el-button>
            </div>
          </div>
        </div>
      </div>
      <el-empty v-if="!roomTypes.length" description="该酒店暂未配置房型" />
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { getHotel, getRoomTypes, getRooms } from '@/api/portal'
import hero from '@/assets/images/hotel-exterior.jpg'
import roomSingle from '@/assets/images/room-single.jpg'
import roomDouble from '@/assets/images/room-double.jpg'
import roomKing from '@/assets/images/room-king.jpg'
import roomSuite from '@/assets/images/room-suite.jpg'
import roomFamily from '@/assets/images/room-family.jpg'

const route = useRoute()
const router = useRouter()
const hotel = ref(null)
const roomTypes = ref([])
const roomsByType = ref({})
const loading = ref(true)
const banner = ref(hero)
const checkIn = ref('')
const checkOut = ref('')
const guests = ref(1)

const nights = computed(() => {
  if (!checkIn.value || !checkOut.value) return 1
  const d = (new Date(checkOut.value) - new Date(checkIn.value)) / 86400000
  return d > 0 ? Math.round(d) : 1
})

const facilities = [
  { icon: '📶', name: '免费 WiFi' },
  { icon: '🥐', name: '营养早餐' },
  { icon: '🅿️', name: '免费停车' },
  { icon: '🛎️', name: '24h 前台' },
  { icon: '🏋️', name: '健身设施' },
  { icon: '🧺', name: '洗衣服务' }
]

const roomImages = {
  '标准单人间': roomSingle, '经济单人间': roomSingle, '普通单人间': roomSingle,
  '豪华双人间': roomDouble, '标准双床房': roomDouble, '商务双人间': roomDouble, '标准双人间': roomDouble,
  '商务大床房': roomKing, '豪华大床房': roomKing,
  '行政套房': roomSuite, '家庭套房': roomFamily
}

function roomImage(t) {
  return roomImages[t.typeName] || roomSingle
}
function hasRooms(id) { return (roomsByType.value[id] || []).length > 0 }
function roomCount(id) { return (roomsByType.value[id] || []).length }

function breakfastText(v) { return v === '2' ? '含双早' : v === '1' ? '含单早' : '无早餐' }
function tagList(t) { return t.tags ? String(t.tags).split(',').filter(Boolean) : [] }

function book(t) {
  router.push({ path: '/booking', query: {
    hotelId: hotel.value.hotelId,
    roomTypeId: t.roomTypeId,
    hotelName: hotel.value.hotelName,
    typeName: t.typeName,
    price: t.price,
    checkIn: checkIn.value,
    checkOut: checkOut.value,
    guests: guests.value
  } })
}

onMounted(async () => {
  const pad = n => String(n).padStart(2, '0')
  const fmt = d => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`
  checkIn.value = route.query.checkIn || fmt(new Date())
  checkOut.value = route.query.checkOut || fmt(new Date(Date.now() + 86400000))
  guests.value = route.query.guests ? Number(route.query.guests) : 1
  const id = route.params.id
  const res = await getHotel(id)
  hotel.value = res.data
  if (res.data && res.data.hotelName && res.data.hotelName.includes('重庆')) {
    banner.value = roomKing
  }
  const rt = await getRoomTypes(id)
  roomTypes.value = rt.data || []
  for (const t of roomTypes.value) {
    const r = await getRooms(id, t.roomTypeId)
    roomsByType.value[t.roomTypeId] = r.data || []
  }
  loading.value = false
})
</script>

<style scoped>
.detail-hero { position: relative; color: #fff; overflow: hidden; min-height: 360px; display: flex; align-items: flex-end; }
.detail-hero-bg { position: absolute; inset: 0; background-size: cover; background-position: center; transform: scale(1.02); }
.detail-hero-mask { position: absolute; inset: 0; background: linear-gradient(180deg, rgba(15,39,64,.35), rgba(15,39,64,.85)); }
.detail-hero-inner { position: relative; z-index: 1; padding: 70px 20px 40px; width: 100%; }
.crumb { font-size: 13px; opacity: .85; margin-bottom: 18px; letter-spacing: 1px; }
.crumb a { cursor: pointer; }
.crumb a:hover { color: var(--gold-light); }
.crumb em { font-style: normal; color: var(--gold-light); }
.detail-hero h1 { font-family: var(--font-head); font-size: 42px; letter-spacing: 2px; margin-bottom: 16px; text-shadow: 0 4px 24px rgba(0,0,0,.35); }
.hero-tags { display: flex; gap: 12px; }
.tag { padding: 5px 16px; border-radius: 30px; font-size: 13px; display: flex; align-items: center; gap: 4px; }
.tag.star { background: rgba(255,255,255,.95); color: var(--navy); font-weight: 600; }
.tag.on { background: rgba(46,160,90,.92); }
.tag.off { background: rgba(217,81,78,.9); }
.tag.plain { background: rgba(255,255,255,.18); border: 1px solid rgba(255,255,255,.3); }
.tag.score { background: rgba(212,175,55,.24); border-color: rgba(212,175,55,.5); }

.detail-body { padding: 40px 20px 70px; }
.info-card {
  display: flex; gap: 40px; background: var(--paper); border-radius: var(--radius);
  box-shadow: var(--shadow-sm); padding: 30px 34px; margin-bottom: 48px; flex-wrap: wrap;
}
.info-left { flex: 1; min-width: 320px; }
.info-left h2 { font-family: var(--font-head); font-size: 24px; color: var(--ink); margin-bottom: 18px; }
.info-list { list-style: none; }
.info-list li { display: flex; padding: 10px 0; border-bottom: 1px dashed var(--line); font-size: 14px; }
.info-list li:last-child { border-bottom: none; }
.info-list .k { width: 90px; color: var(--muted); flex-shrink: 0; }
.info-list .v { color: #445; }
.info-right {
  width: 320px; display: grid; grid-template-columns: 1fr 1fr; gap: 14px; align-content: start;
}
.facility {
  display: flex; flex-direction: column; align-items: center; gap: 6px;
  background: var(--cream); border: 1px solid var(--line); border-radius: 12px;
  padding: 18px 8px; font-size: 13px; color: #556;
}
.f-icon { font-size: 24px; }

.date-bar {
  display: flex; align-items: center; gap: 18px; flex-wrap: wrap;
  background: var(--paper); border-radius: var(--radius); box-shadow: var(--shadow-sm);
  padding: 16px 22px; margin-bottom: 34px;
}
.db-item { display: flex; align-items: center; gap: 8px; }
.db-label { font-size: 13px; color: var(--muted); }
.db-nights { margin-left: auto; font-size: 14px; color: var(--navy); font-weight: 600; }

.room-head { display: flex; align-items: baseline; gap: 14px; margin-bottom: 26px; }
.room-head h2 { font-family: var(--font-head); font-size: 28px; color: var(--ink); }
.room-head span { font-size: 12px; letter-spacing: 3px; color: var(--gold); font-weight: 600; }

.room-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(340px, 1fr)); gap: 28px; }
.room-card { background: var(--paper); border-radius: var(--radius); overflow: hidden; box-shadow: var(--shadow-sm); transition: transform .35s, box-shadow .35s; }
.room-card:hover { transform: translateY(-6px); box-shadow: var(--shadow-md); }
.room-img { position: relative; height: 190px; background-size: cover; background-position: center; }
.room-code { position: absolute; top: 14px; left: 14px; background: rgba(15,39,64,.82); color: var(--gold-light); padding: 4px 12px; border-radius: 6px; font-size: 12px; letter-spacing: 1px; }
.room-short { position: absolute; bottom: 12px; left: 14px; color: #fff; font-size: 15px; font-weight: 600; text-shadow: 0 2px 8px rgba(0,0,0,.4); }
.room-body { padding: 20px 22px 22px; }
.room-title { display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px; }
.room-title h3 { font-size: 18px; color: var(--ink); }
.room-available { font-size: 13px; padding: 3px 12px; border-radius: 20px; }
.room-available.yes { background: #e8f7ee; color: #22a05a; }
.room-available.no { background: #f4f4f4; color: #999; }
.room-tags { display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 10px; }
.r-tag { font-size: 12px; color: #7a6a2f; background: #faf3dd; border: 1px solid #efe2b0; border-radius: 4px; padding: 2px 8px; }
.r-tag.breakfast { color: #2a7a4a; background: #e8f7ee; border-color: #bfe6cf; }
.room-desc { color: var(--muted); font-size: 13px; margin-bottom: 14px; min-height: 18px; }
.room-specs { list-style: none; display: flex; gap: 18px; color: #556; font-size: 14px; margin-bottom: 16px; }
.room-specs b { color: var(--navy); font-size: 16px; }
.room-cancel { font-size: 12px; color: #2a7a4a; margin-bottom: 14px; }
.room-foot { display: flex; justify-content: space-between; align-items: center; border-top: 1px dashed var(--line); padding-top: 14px; }
.room-price { display: flex; align-items: baseline; gap: 1px; }
.room-price .rp-cur { color: var(--gold); font-size: 15px; font-weight: 700; }
.room-price .rp-num { color: var(--gold); font-size: 26px; font-weight: 700; font-family: var(--font-head); }
.room-price .rp-unit { color: var(--muted); font-size: 12px; margin-left: 2px; }
</style>
