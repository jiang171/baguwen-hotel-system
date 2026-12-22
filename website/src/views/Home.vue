<template>
  <div>
    <!-- ===== Hero ===== -->
    <section class="hero">
      <div class="hero-bg"></div>
      <div class="hero-mask"></div>
      <div class="container hero-inner">
        <p class="hero-eyebrow">WELCOME TO BAGUWEN HOTEL</p>
        <h1>在一座城，安放一段旅程</h1>
        <p class="hero-sub">八股文科技连锁酒店 · 覆盖多城市核心商圈，以星级品质款待每一位旅人</p>

        <div class="hero-search">
          <div class="search-grid">
            <div class="sg-item sg-key">
              <label>目的地 / 酒店</label>
              <el-input v-model="keyword" placeholder="城市或酒店名称" size="large" clearable
                        @keyup.enter="goSearch" class="search-input">
                <template #prefix><span style="font-size:15px">📍</span></template>
              </el-input>
            </div>
            <div class="sg-item sg-date">
              <label>入住 - 离店</label>
              <el-date-picker v-model="dateRange" type="daterange" value-format="YYYY-MM-DD"
                              range-separator="至" start-placeholder="入住" end-placeholder="离店"
                              size="large" style="width:100%" />
            </div>
            <div class="sg-item sg-guest">
              <label>房间 / 人数</label>
              <el-input-number v-model="guests" :min="1" :max="10" size="large" controls-position="right" style="width:100%" />
            </div>
            <el-button type="primary" size="large" class="search-btn" @click="goSearch">
              <el-icon style="margin-right:6px"><Search /></el-icon> 查找酒店
            </el-button>
          </div>
          <div class="search-tags">
            <span>热门：</span>
            <a v-for="c in hotCities" :key="c" @click.prevent="quickSearch(c)">{{ c }}</a>
          </div>
        </div>

        <div class="hero-stats">
          <div v-for="s in stats" :key="s.label" class="hero-stat">
            <div class="hero-stat-num"><span class="count">{{ s.value }}</span><span class="unit">{{ s.unit }}</span></div>
            <div class="hero-stat-label">{{ s.label }}</div>
          </div>
        </div>
      </div>
      <div class="hero-wave"></div>
    </section>

    <!-- ===== 精选酒店 ===== -->
    <section class="section" id="hotels">
      <div class="container">
        <div class="section-head">
          <span class="section-eyebrow">OUR HOTELS</span>
          <h2 class="section-title">精选酒店<span class="gold"> · 门店</span></h2>
          <p class="section-sub">共 {{ hotels.length }} 家营业中门店，总有一处适合您的旅程</p>
        </div>

        <el-row :gutter="28">
          <el-col :xs="24" :sm="12" :md="8" v-for="h in hotels" :key="h.hotelId">
            <div class="hotel-card" @click="goHotel(h)">
              <div class="hotel-img" :style="{ backgroundImage: `url(${hotelImage(h)})` }">
                <span class="hotel-star">{{ starText(h.starLevel) }}</span>
                <span class="hotel-status" :class="h.status === '0' ? 'on' : 'off'">{{ h.status === '0' ? '营业中' : '装修中' }}</span>
                <div class="hotel-img-mask"></div>
                <div class="hotel-city-tag"><el-icon><Location /></el-icon> {{ h.city }}</div>
              </div>
              <div class="hotel-body">
                <div class="hotel-title-row">
                  <h3>{{ h.hotelName }}</h3>
                  <div class="hotel-score" v-if="h.score">
                    <span class="score-num">{{ h.score }}</span>
                    <span class="score-word">{{ scoreWord(h.score) }}</span>
                    <span class="score-cnt" v-if="h.reviewCount">{{ h.reviewCount }}点评</span>
                  </div>
                </div>
                <p class="hotel-addr">{{ h.address }}</p>
                <div class="hotel-meta">
                  <span><el-icon><Phone /></el-icon> {{ h.phone }}</span>
                  <span class="hours"><el-icon><Clock /></el-icon> {{ h.businessHours }}</span>
                </div>
                <div class="hotel-foot">
                  <div class="hotel-price">
                    <template v-if="h.minPrice">
                      <span class="hp-label">起价</span>
                      <span class="hp-cur">¥</span><span class="hp-num">{{ Math.round(h.minPrice) }}</span><span class="hp-unit">/晚起</span>
                    </template>
                    <template v-else><span class="hp-label">价格待定</span></template>
                  </div>
                  <el-button type="primary" round class="book-btn">查看房型</el-button>
                </div>
              </div>
            </div>
          </el-col>
        </el-row>
        <el-empty v-if="!hotels.length && loaded" description="暂无营业中的酒店" />
      </div>
    </section>

    <!-- ===== 服务特色 ===== -->
    <section class="section services">
      <div class="container">
        <div class="section-head">
          <span class="section-eyebrow">SERVICES</span>
          <h2 class="section-title">为什么选择<span class="gold"> 八股文</span></h2>
          <p class="section-sub">从入住到离店，每个细节都用心以待</p>
        </div>
        <el-row :gutter="28">
          <el-col :xs="24" :sm="12" :md="6" v-for="f in features" :key="f.title">
            <div class="feature-card">
              <div class="feature-icon">{{ f.icon }}</div>
              <h4>{{ f.title }}</h4>
              <p>{{ f.desc }}</p>
            </div>
          </el-col>
        </el-row>
      </div>
    </section>

    <!-- ===== 预订流程 ===== -->
    <section class="section steps-section">
      <div class="container">
        <div class="section-head">
          <span class="section-eyebrow">HOW TO BOOK</span>
          <h2 class="section-title">四步轻松<span class="gold"> 预订</span></h2>
        </div>
        <div class="steps">
          <div class="step" v-for="(s, i) in steps" :key="s.title">
            <div class="step-num">0{{ i + 1 }}</div>
            <div class="step-icon">{{ s.icon }}</div>
            <h4>{{ s.title }}</h4>
            <p>{{ s.desc }}</p>
            <div class="step-line" v-if="i < steps.length - 1"></div>
          </div>
        </div>
      </div>
    </section>

    <!-- ===== CTA ===== -->
    <section class="cta">
      <div class="cta-bg"></div>
      <div class="cta-mask"></div>
      <div class="container cta-inner">
        <h2>开启您的品质之旅</h2>
        <p>现在预订，即可享受舒适客房与贴心服务</p>
        <div class="cta-btns">
          <el-button size="large" round class="cta-primary" @click="$router.push('/booking')">立即在线预约</el-button>
          <el-button size="large" round class="cta-ghost" @click="$router.push('/about')">了解我们</el-button>
        </div>
      </div>
    </section>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { getHotels } from '@/api/portal'
import roomSingle from '@/assets/images/room-single.jpg'
import roomDouble from '@/assets/images/room-double.jpg'
import roomKing from '@/assets/images/room-king.jpg'
import roomSuite from '@/assets/images/room-suite.jpg'
import roomFamily from '@/assets/images/room-family.jpg'
import hero from '@/assets/images/hero.jpg'

const router = useRouter()
const hotels = ref([])
const allHotels = ref([])
const keyword = ref('')
const loaded = ref(false)
const dateRange = ref([])
const guests = ref(1)
const hotCities = ['重庆市', '成都市', '贵阳市', '春熙路', '解放碑']

const stats = [
  { value: '4', unit: '+', label: '城市门店' },
  { value: '23', unit: '间', label: '品质客房' },
  { value: '8', unit: '种', label: '特色房型' },
  { value: '24', unit: 'h', label: '贴心服务' }
]

const features = [
  { icon: '🛏️', title: '品质客房', desc: '床品一客一换，干湿分离卫浴，深度好眠' },
  { icon: '📍', title: '优越位置', desc: '核心商圈与交通枢纽，出行便捷高效' },
  { icon: '🛎️', title: '24h 前台', desc: '随到随办，行李寄存，深夜也安心' },
  { icon: '🌐', title: '线上预订', desc: '官网 / 小程序快速下单，订单实时可查' },
  { icon: '🥐', title: '营养早餐', desc: '多种早餐套餐，开启元气满满的一天' },
  { icon: '🔒', title: '安全放心', desc: '实名登记，智能门锁，安全保障' },
  { icon: '💰', title: '价格透明', desc: '明码标价，无隐形消费，童叟无欺' },
  { icon: '🧹', title: '洁净保障', desc: '专业清洁团队，一客一洁一消毒' }
]

const steps = [
  { icon: '🏨', title: '选择酒店', desc: '浏览门店与房型，挑选心仪之选' },
  { icon: '📅', title: '在线预约', desc: '填写信息提交，订单号即时生成' },
  { icon: '✅', title: '前台确认', desc: '酒店致电确认，房间为您保留' },
  { icon: '🔑', title: '到店入住', desc: '出示证件办理入住，开启旅程' }
]

const images = {
  '标准单人间': roomSingle, '经济单人间': roomSingle, '普通单人间': roomSingle,
  '豪华双人间': roomDouble, '标准双床房': roomDouble, '商务双人间': roomDouble, '标准双人间': roomDouble,
  '商务大床房': roomKing, '豪华大床房': roomKing,
  '行政套房': roomSuite, '家庭套房': roomFamily
}

const hotelImages = {
  1: roomSingle, 2: roomKing, 3: roomDouble, 4: roomFamily
}

function hotelImage(h) {
  return hotelImages[h.hotelId] || hero
}

function starText(s) {
  return s || '经济型'
}

function scoreWord(s) {
  const n = Number(s)
  if (n >= 4.8) return '超棒'
  if (n >= 4.5) return '很好'
  if (n >= 4.0) return '不错'
  return '一般'
}

function goHotel(h) {
  router.push({
    path: '/hotel/' + h.hotelId,
    query: {
      checkIn: dateRange.value ? dateRange.value[0] : undefined,
      checkOut: dateRange.value ? dateRange.value[1] : undefined,
      guests: guests.value
    }
  })
}

function applyFilter() {
  const kw = keyword.value.trim()
  if (!kw) {
    hotels.value = allHotels.value
    return
  }
  hotels.value = allHotels.value.filter(h =>
    (h.hotelName || '').includes(kw) ||
    (h.city || '').includes(kw) ||
    (h.address || '').includes(kw)
  )
}

function goSearch() {
  applyFilter()
}

function quickSearch(c) {
  keyword.value = c
  applyFilter()
}

function loadHotels() {
  getHotels().then(res => {
    allHotels.value = res.data || []
    applyFilter()
    loaded.value = true
  })
}

onMounted(() => loadHotels())
</script>

<style scoped>
/* ===== Hero ===== */
.hero { position: relative; color: #fff; min-height: 620px; display: flex; align-items: center; overflow: hidden; }
.hero-bg {
  position: absolute; inset: 0;
  background: url("@/assets/images/hero.jpg") center 60% / cover no-repeat;
  transform: scale(1.02);
}
.hero-mask {
  position: absolute; inset: 0;
  background: linear-gradient(180deg, rgba(15,39,64,.82) 0%, rgba(20,39,61,.62) 45%, rgba(15,39,64,.88) 100%);
}
.hero-inner { position: relative; z-index: 2; padding: 120px 20px 150px; text-align: center; }
.hero-eyebrow {
  font-size: 13px; letter-spacing: 6px; color: var(--gold-light);
  margin-bottom: 18px; font-weight: 600;
}
.hero h1 { font-family: var(--font-head); font-size: 54px; letter-spacing: 4px; line-height: 1.25; text-shadow: 0 4px 30px rgba(0,0,0,.3); }
.hero-sub { margin-top: 18px; font-size: 17px; opacity: .92; letter-spacing: 1px; }

.hero-search {
  max-width: 900px; margin: 40px auto 0;
  background: rgba(255,255,255,.12);
  border: 1px solid rgba(255,255,255,.22);
  backdrop-filter: blur(12px);
  border-radius: 20px; padding: 20px;
  box-shadow: 0 20px 50px rgba(0,0,0,.25);
}
.search-grid { display: flex; gap: 11px; align-items: flex-end; flex-wrap: wrap; }
.sg-item { display: flex; flex-direction: column; gap: 6px; }
.sg-item label { font-size: 12px; color: rgba(255,255,255,.85); padding-left: 4px; letter-spacing: 1px; white-space: nowrap; }
.sg-key { flex: 1.3; min-width: 170px; }
.sg-date { flex: 1.7; min-width: 250px; }
.sg-guest { width: 150px; flex-shrink: 0; }
.search-input :deep(.el-input__wrapper) { background: #fff; border-radius: 12px; box-shadow: none; }
.search-btn { border-radius: 12px; height: 40px; padding: 0 26px; }
.search-tags { margin-top: 14px; color: rgba(255,255,255,.85); font-size: 13px; }
.search-tags a { color: #fff; margin-right: 12px; cursor: pointer; border-bottom: 1px dashed rgba(255,255,255,.5); }

.hero-stats { display: flex; justify-content: center; gap: 56px; margin-top: 52px; }
.hero-stat-num { font-family: var(--font-head); font-size: 42px; font-weight: 700; color: var(--gold-light); }
.hero-stat-num .unit { font-size: 20px; margin-left: 4px; color: #fff; }
.hero-stat-label { margin-top: 4px; font-size: 14px; opacity: .85; letter-spacing: 2px; }

.hero-wave {
  position: absolute; left: 0; right: 0; bottom: -1px; height: 90px; z-index: 2;
  background: var(--cream);
  clip-path: polygon(0 45%, 18% 30%, 38% 52%, 58% 26%, 78% 48%, 100% 28%, 100% 100%, 0 100%);
}

/* ===== 酒店卡片 ===== */
.hotel-card {
  background: var(--paper); border-radius: var(--radius); overflow: hidden;
  box-shadow: var(--shadow-sm); cursor: pointer; margin-bottom: 30px;
  transition: transform .35s, box-shadow .35s;
}
.hotel-card:hover { transform: translateY(-8px); box-shadow: var(--shadow-lg); }
.hotel-img { position: relative; height: 210px; background-size: cover; background-position: center; }
.hotel-star {
  position: absolute; top: 14px; left: 14px; z-index: 2;
  background: rgba(255,255,255,.94); color: var(--navy);
  padding: 4px 14px; border-radius: 30px; font-size: 13px; font-weight: 600;
}
.hotel-status {
  position: absolute; top: 14px; right: 14px; z-index: 2;
  padding: 4px 12px; border-radius: 30px; font-size: 12px;
}
.hotel-status.on { background: rgba(46,160,90,.92); color: #fff; }
.hotel-status.off { background: rgba(217,81,78,.9); color: #fff; }
.hotel-img-mask { position: absolute; inset: 0; background: linear-gradient(180deg, transparent 55%, rgba(15,39,64,.5)); }
.hotel-city-tag {
  position: absolute; left: 14px; bottom: 12px; z-index: 2; color: #fff; font-size: 14px;
  display: flex; align-items: center; gap: 4px;
}
.hotel-body { padding: 20px 22px 22px; }
.hotel-title-row { display: flex; justify-content: space-between; align-items: flex-start; gap: 10px; margin-bottom: 8px; }
.hotel-title-row h3 { font-size: 19px; color: var(--ink); font-weight: 700; }
.hotel-score { display: flex; align-items: baseline; gap: 5px; flex-shrink: 0; }
.hotel-score .score-num { font-family: var(--font-head); font-size: 18px; font-weight: 700; color: var(--gold); }
.hotel-score .score-word { font-size: 13px; color: var(--gold); font-weight: 600; }
.hotel-score .score-cnt { font-size: 12px; color: var(--muted); }
.hotel-addr { color: var(--muted); font-size: 14px; margin-bottom: 14px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.hotel-meta { display: flex; justify-content: space-between; color: #667; font-size: 13px; margin-bottom: 16px; }
.hotel-meta span { display: flex; align-items: center; gap: 5px; }
.hotel-foot { display: flex; justify-content: space-between; align-items: center; border-top: 1px dashed var(--line); padding-top: 14px; }
.hotel-price { display: flex; align-items: baseline; gap: 2px; }
.hotel-price .hp-label { font-size: 12px; color: var(--muted); margin-right: 4px; }
.hotel-price .hp-cur { color: var(--gold); font-size: 15px; font-weight: 700; }
.hotel-price .hp-num { color: var(--gold); font-size: 24px; font-weight: 700; font-family: var(--font-head); }
.hotel-price .hp-unit { color: var(--muted); font-size: 12px; margin-left: 2px; }
.book-btn { --el-button-size: 34px; padding: 0 22px; }

/* ===== 服务 ===== */
.services { background: var(--paper); border-top: 1px solid var(--line); border-bottom: 1px solid var(--line); }
.feature-card { text-align: center; padding: 30px 18px; border-radius: var(--radius); transition: all .3s; margin-bottom: 24px; }
.feature-card:hover { background: var(--cream); transform: translateY(-4px); box-shadow: var(--shadow-sm); }
.feature-icon { font-size: 40px; margin-bottom: 14px; }
.feature-card h4 { font-size: 16px; color: var(--ink); margin-bottom: 8px; }
.feature-card p { font-size: 13px; color: var(--muted); line-height: 1.7; }

/* ===== 步骤 ===== */
.steps-section { background: var(--navy-deep); color: #fff; }
.steps-section .section-eyebrow { color: var(--gold); }
.steps-section .section-title { color: #fff; }
.steps { display: flex; gap: 28px; }
.step { position: relative; flex: 1; text-align: center; padding: 30px 18px; background: rgba(255,255,255,.05); border: 1px solid rgba(255,255,255,.1); border-radius: var(--radius); }
.step-num { font-family: var(--font-head); font-size: 13px; color: var(--gold); letter-spacing: 3px; margin-bottom: 8px; }
.step-icon { font-size: 38px; margin-bottom: 10px; }
.step h4 { font-size: 17px; margin-bottom: 8px; }
.step p { font-size: 13px; color: #9fb0c8; line-height: 1.7; }
.step-line {
  position: absolute; top: 50%; right: -28px; width: 28px; height: 1px;
  background: linear-gradient(90deg, var(--gold), transparent);
}

/* ===== CTA ===== */
.cta { position: relative; color: #fff; text-align: center; padding: 90px 0; overflow: hidden; }
.cta-bg { position: absolute; inset: 0; background: url("@/assets/images/hotel-lobby.jpg") center / cover no-repeat; }
.cta-mask { position: absolute; inset: 0; background: linear-gradient(135deg, rgba(15,39,64,.9), rgba(23,58,94,.82)); }
.cta-inner { position: relative; z-index: 1; }
.cta h2 { font-family: var(--font-head); font-size: 38px; letter-spacing: 3px; }
.cta p { margin-top: 12px; opacity: .9; font-size: 16px; }
.cta-btns { margin-top: 32px; display: flex; gap: 16px; justify-content: center; }
.cta-primary { background: var(--gold); border-color: var(--gold); color: #fff; padding: 0 36px; }
.cta-primary:hover { background: var(--gold-light); border-color: var(--gold-light); color: var(--ink); }
.cta-ghost { background: transparent; border: 1px solid rgba(255,255,255,.6); color: #fff; padding: 0 36px; }
.cta-ghost:hover { background: rgba(255,255,255,.15); color: #fff; }

@media (max-width: 768px) {
  .hero h1 { font-size: 34px; }
  .hero-stats { gap: 24px; }
  .hero-stat-num { font-size: 30px; }
  .steps { flex-wrap: wrap; }
  .step { min-width: 45%; }
  .nav { display: none; }
}
</style>
