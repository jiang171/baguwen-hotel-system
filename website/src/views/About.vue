<template>
  <div>
    <div class="page-hero">
      <div class="container">
        <div class="crumb"><router-link to="/">首页</router-link> <span>/</span> <em>关于我们</em></div>
        <h2>关于我们</h2>
        <p>八股文科技连锁酒店 · 让每一段旅程都有归处</p>
      </div>
    </div>

    <!-- 品牌故事 -->
    <section class="section">
      <div class="container story">
        <div class="story-img">
          <img :src="about" alt="酒店大堂" />
          <div class="story-badge"><b>2016</b><span>品牌创立</span></div>
        </div>
        <div class="story-text">
          <span class="section-eyebrow">OUR STORY</span>
          <h2 class="section-title">品牌<span class="gold"> 故事</span></h2>
          <p>八股文科技连锁酒店隶属于八股文科技集团，是一家覆盖多城市的连锁酒店品牌。我们坚持「品质住宿 · 贴心服务」的理念，为商旅客人及家庭游客提供舒适、安全、便捷的住宿体验。</p>
          <p>目前我们在重庆、成都、贵阳等城市核心商圈均设有门店，提供标准单人间、豪华双人间、商务大床房、家庭套房等多种房型，满足不同客群的入住需求。</p>
          <div class="story-stats">
            <div><b>4+</b><span>城市门店</span></div>
            <div><b>23</b><span>品质客房</span></div>
            <div><b>8</b><span>特色房型</span></div>
            <div><b>24h</b><span>贴心服务</span></div>
          </div>
        </div>
      </div>
    </section>

    <!-- 优势 -->
    <section class="section advantages">
      <div class="container">
        <div class="section-head">
          <span class="section-eyebrow">ADVANTAGES</span>
          <h2 class="section-title">我们的<span class="gold"> 优势</span></h2>
        </div>
        <el-row :gutter="28">
          <el-col :xs="24" :sm="12" :md="6" v-for="a in advantages" :key="a.title">
            <div class="adv-card">
              <div class="adv-icon">{{ a.icon }}</div>
              <h4>{{ a.title }}</h4>
              <p>{{ a.desc }}</p>
            </div>
          </el-col>
        </el-row>
      </div>
    </section>

    <!-- 联系 -->
    <section class="section">
      <div class="container">
        <div class="section-head">
          <span class="section-eyebrow">CONTACT</span>
          <h2 class="section-title">联系<span class="gold"> 我们</span></h2>
        </div>
        <div class="contact-grid">
          <div class="contact-card">
            <div class="c-icon">☎</div>
            <h4>预订热线</h4>
            <p>400-888-8888</p>
            <small>7×24 小时为您服务</small>
          </div>
          <div class="contact-card">
            <div class="c-icon">✉</div>
            <h4>电子邮箱</h4>
            <p>service@baguwen-hotel.com</p>
            <small>商务合作与意见反馈</small>
          </div>
          <div class="contact-card">
            <div class="c-icon">◈</div>
            <h4>总部地址</h4>
            <p>八股文科技集团（总部）</p>
            <small>欢迎莅临指导</small>
          </div>
        </div>
      </div>
    </section>
  </div>
</template>

<script setup>
import about from '@/assets/images/about.jpg'

const advantages = [
  { icon: '🛏️', title: '品质客房', desc: '干净整洁，床品一客一换，舒适好眠' },
  { icon: '📍', title: '优越位置', desc: '核心商圈，交通便利，出行无忧' },
  { icon: '🛎️', title: '贴心服务', desc: '24小时前台，随叫随到' },
  { icon: '🌐', title: '在线预约', desc: '官网/小程序快速预订，订单可查' },
  { icon: '💰', title: '价格透明', desc: '明码标价，无隐形消费' },
  { icon: '🔒', title: '安全放心', desc: '实名登记，安全保障' },
  { icon: '🥐', title: '营养早餐', desc: '丰富早餐，元气出发' },
  { icon: '🧹', title: '洁净保障', desc: '一客一洁一消毒，住得安心' }
]
</script>

<style scoped>
.crumb { font-size: 13px; opacity: .8; margin-bottom: 16px; }
.crumb a:hover { color: var(--gold-light); }
.crumb em { font-style: normal; color: var(--gold-light); }

.story { display: flex; gap: 56px; align-items: center; flex-wrap: wrap; }
.story-img { position: relative; flex: 1; min-width: 320px; }
.story-img img { border-radius: var(--radius); box-shadow: var(--shadow-lg); width: 100%; height: 420px; object-fit: cover; }
.story-badge {
  position: absolute; right: -20px; bottom: 30px;
  background: linear-gradient(135deg, var(--navy), var(--navy-deep));
  color: #fff; border-radius: 14px; padding: 18px 24px; text-align: center;
  box-shadow: var(--shadow-md);
}
.story-badge b { display: block; font-family: var(--font-head); font-size: 28px; color: var(--gold-light); }
.story-badge span { font-size: 12px; letter-spacing: 2px; }
.story-text { flex: 1; min-width: 340px; }
.story-text p { color: #556; line-height: 2; margin-top: 16px; font-size: 15px; }
.story-stats { display: flex; gap: 40px; margin-top: 30px; }
.story-stats b { display: block; font-family: var(--font-head); font-size: 30px; color: var(--navy); }
.story-stats span { font-size: 13px; color: var(--muted); }

.advantages { background: var(--paper); border-top: 1px solid var(--line); border-bottom: 1px solid var(--line); }
.adv-card { text-align: center; padding: 28px 16px; border: 1px solid var(--line); border-radius: var(--radius); margin-bottom: 24px; transition: all .3s; }
.adv-card:hover { transform: translateY(-5px); box-shadow: var(--shadow-md); border-color: transparent; }
.adv-icon { font-size: 38px; margin-bottom: 12px; }
.adv-card h4 { color: var(--ink); margin-bottom: 8px; font-size: 16px; }
.adv-card p { font-size: 13px; color: var(--muted); line-height: 1.7; }

.contact-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(260px, 1fr)); gap: 24px; }
.contact-card {
  text-align: center; background: var(--paper); border: 1px solid var(--line);
  border-radius: var(--radius); padding: 34px 20px; transition: all .3s;
}
.contact-card:hover { box-shadow: var(--shadow-md); transform: translateY(-4px); }
.c-icon {
  width: 64px; height: 64px; margin: 0 auto 16px; border-radius: 50%;
  background: linear-gradient(135deg, var(--navy), var(--navy-deep));
  color: var(--gold-light); font-size: 26px;
  display: flex; align-items: center; justify-content: center;
}
.contact-card h4 { color: var(--ink); margin-bottom: 8px; }
.contact-card p { color: var(--navy); font-weight: 600; font-size: 16px; margin-bottom: 6px; }
.contact-card small { color: var(--muted); font-size: 13px; }
</style>
