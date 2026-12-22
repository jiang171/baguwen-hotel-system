<template>
  <div class="site">
    <header class="site-header" :class="{ scrolled: scrolled }">
      <div class="container header-inner">
        <router-link to="/" class="logo">
          <span class="logo-mark">八</span>
          <span class="logo-text">八股文科技连锁酒店<small>BAGUWEN HOTEL</small></span>
        </router-link>
        <nav class="nav">
          <router-link to="/" exact-active-class="active">首页</router-link>
          <router-link to="/about" active-class="active">关于我们</router-link>
          <router-link to="/booking" active-class="active">在线预约</router-link>
          <router-link to="/my-orders" active-class="active">我的订单</router-link>
        </nav>
        <a class="hotline" href="tel:400-888-8888">
          <span class="hotline-icon">☎</span>
          <span><small>预订热线</small>400-888-8888</span>
        </a>
        <div class="user-area">
          <template v-if="customer">
            <el-dropdown>
              <span class="user-name">{{ customer.realName }}<el-icon style="margin-left:4px"><ArrowDown /></el-icon></span>
              <template #dropdown>
                <el-dropdown-menu>
                  <el-dropdown-item @click="$router.push('/my-orders')">我的订单</el-dropdown-item>
                  <el-dropdown-item divided @click="logout">退出登录</el-dropdown-item>
                </el-dropdown-menu>
              </template>
            </el-dropdown>
          </template>
          <router-link v-else to="/login" class="login-link">登录 / 注册</router-link>
        </div>
      </div>
    </header>

    <main class="site-main">
      <router-view />
    </main>

    <footer class="site-footer">
      <div class="container footer-inner">
        <div class="footer-brand">
          <div class="footer-logo">
            <span class="logo-mark">八</span>
            <span class="footer-logo-text">八股文科技连锁酒店<small>BAGUWEN HOTEL</small></span>
          </div>
          <p>品质住宿 · 贴心服务 · 连锁品牌</p>
          <p class="footer-slogan">让每一次出行，都成为舒适的旅程。</p>
        </div>
        <div class="footer-links">
          <div class="fcol">
            <h4>快速链接</h4>
            <router-link to="/">首页</router-link>
            <router-link to="/about">关于我们</router-link>
            <router-link to="/booking">在线预约</router-link>
            <router-link to="/my-orders">我的订单</router-link>
          </div>
          <div class="fcol">
            <h4>联系我们</h4>
            <p>☎ 400-888-8888</p>
            <p>✉ service@baguwen-hotel.com</p>
            <p>◈ 八股文科技集团（总部）</p>
          </div>
          <div class="fcol">
            <h4>关注我们</h4>
            <p>微信公众号：八股文酒店</p>
            <p>小程序：八股文连锁酒店</p>
          </div>
        </div>
      </div>
      <div class="copyright">
        <div class="container">© 2026 八股文科技连锁酒店管理系统 版权所有</div>
      </div>
    </footer>
  </div>
</template>

<script setup>
import { ref, onMounted, onBeforeUnmount } from 'vue'
import { getCustomer, removeCustomer } from '@/utils/auth'
import { ElMessage } from 'element-plus'

const scrolled = ref(false)
const customer = ref(getCustomer())
function onScroll() {
  scrolled.value = window.scrollY > 30
}
function logout() {
  removeCustomer()
  customer.value = null
  ElMessage.success('已退出登录')
}
onMounted(() => window.addEventListener('scroll', onScroll))
onBeforeUnmount(() => window.removeEventListener('scroll', onScroll))
</script>

<style>
/* ============ 设计变量 ============ */
:root {
  --ink: #14273d;
  --navy: #173a5e;
  --navy-deep: #0f2740;
  --gold: #c8a45d;
  --gold-light: #e3c98b;
  --cream: #faf8f5;
  --paper: #ffffff;
  --text: #2b3440;
  --muted: #7a8699;
  --line: #ece7de;
  --shadow-sm: 0 2px 10px rgba(20, 39, 61, .06);
  --shadow-md: 0 10px 30px rgba(20, 39, 61, .10);
  --shadow-lg: 0 24px 60px rgba(20, 39, 61, .16);
  --radius: 14px;
  --font-head: "Noto Serif SC", "Songti SC", "STSong", "SimSun", serif;
  --font-body: "PingFang SC", "Microsoft YaHei", "Helvetica Neue", Arial, sans-serif;
}

* { margin: 0; padding: 0; box-sizing: border-box; }
html { scroll-behavior: smooth; }
body {
  font-family: var(--font-body);
  color: var(--text);
  background: var(--cream);
  -webkit-font-smoothing: antialiased;
}
a { text-decoration: none; color: inherit; }
img { display: block; max-width: 100%; }
.container { max-width: 1200px; margin: 0 auto; padding: 0 20px; }

/* ============ 头部 ============ */
.site-header {
  position: sticky; top: 0; z-index: 100;
  background: rgba(255, 255, 255, .92);
  backdrop-filter: blur(10px);
  transition: box-shadow .3s;
}
.site-header.scrolled { box-shadow: var(--shadow-md); }
.header-inner { display: flex; align-items: center; justify-content: space-between; height: 76px; gap: 24px; }
.logo { display: flex; align-items: center; gap: 12px; }
.logo-mark {
  width: 42px; height: 42px; border-radius: 10px;
  background: linear-gradient(135deg, var(--navy), var(--navy-deep));
  color: var(--gold-light); font-family: var(--font-head);
  font-size: 22px; font-weight: 700;
  display: flex; align-items: center; justify-content: center;
  box-shadow: inset 0 0 0 1px rgba(200, 164, 93, .35);
}
.logo-text { font-family: var(--font-head); font-size: 20px; font-weight: 700; color: var(--ink); line-height: 1.1; }
.logo-text small { display: block; font-family: var(--font-body); font-size: 9px; letter-spacing: 3px; color: var(--gold); font-weight: 600; margin-top: 3px; }
.nav { display: flex; gap: 34px; }
.nav a {
  position: relative; font-size: 15px; color: #556; padding: 8px 0;
  transition: color .2s;
}
.nav a::after {
  content: ""; position: absolute; left: 50%; bottom: 0; width: 0; height: 2px;
  background: var(--gold); transition: all .25s; transform: translateX(-50%);
}
.nav a:hover, .nav a.active { color: var(--navy); font-weight: 600; }
.nav a:hover::after, .nav a.active::after { width: 100%; }
.hotline { display: flex; align-items: center; gap: 10px; color: var(--navy); }
.hotline-icon {
  width: 40px; height: 40px; border-radius: 50%;
  background: var(--gold); color: #fff; font-size: 18px;
  display: flex; align-items: center; justify-content: center;
  box-shadow: 0 6px 16px rgba(200, 164, 93, .4);
}
.hotline small { display: block; font-size: 11px; color: var(--muted); }
.hotline span:last-child { font-weight: 700; font-size: 16px; letter-spacing: .5px; }
.user-area { margin-left: 6px; }
.user-name { color: var(--navy); font-weight: 600; cursor: pointer; display: inline-flex; align-items: center; font-size: 14px; }
.login-link { background: linear-gradient(135deg, #c8a45d, #b98f4a); color: #fff; padding: 8px 18px; border-radius: 30px; font-size: 14px; font-weight: 600; }

/* ============ 通用段落标题 ============ */
.section { padding: 72px 0; }
.section-head { text-align: center; margin-bottom: 44px; }
.section-eyebrow {
  display: inline-block; font-size: 12px; letter-spacing: 4px;
  color: var(--gold); font-weight: 600; margin-bottom: 12px;
}
.section-title { font-family: var(--font-head); font-size: 34px; color: var(--ink); font-weight: 700; }
.section-sub { color: var(--muted); margin-top: 10px; font-size: 15px; }
.section-title .gold { color: var(--gold); }

/* ============ 页面小横幅 ============ */
.page-hero {
  position: relative; color: #fff; text-align: center;
  padding: 96px 0 84px; overflow: hidden;
  background: linear-gradient(135deg, var(--navy-deep), var(--navy) 60%, #2c5f8a);
}
.page-hero::after {
  content: ""; position: absolute; inset: 0;
  background: radial-gradient(600px 240px at 20% 0%, rgba(200,164,93,.25), transparent 60%),
              radial-gradient(500px 220px at 85% 100%, rgba(44,95,138,.5), transparent 60%);
}
.page-hero .container { position: relative; z-index: 1; }
.page-hero h2 { font-family: var(--font-head); font-size: 40px; letter-spacing: 2px; }
.page-hero p { opacity: .9; margin-top: 12px; font-size: 16px; letter-spacing: 1px; }
.page-hero .crumb { margin-top: 18px; font-size: 13px; opacity: .75; letter-spacing: 2px; }
.page-hero .crumb a:hover { color: var(--gold-light); }

/* ============ 页脚 ============ */
.site-footer { background: var(--navy-deep); color: #aab6c8; margin-top: 0; }
.footer-inner { display: flex; justify-content: space-between; padding: 56px 20px 40px; gap: 40px; flex-wrap: wrap; }
.footer-brand { max-width: 320px; }
.footer-logo { display: flex; align-items: center; gap: 12px; margin-bottom: 16px; }
.footer-logo-text { font-family: var(--font-head); font-size: 20px; color: #fff; font-weight: 700; }
.footer-logo-text small { display: block; font-family: var(--font-body); font-size: 9px; letter-spacing: 3px; color: var(--gold); margin-top: 3px; }
.footer-brand p { font-size: 14px; line-height: 1.9; }
.footer-slogan { color: var(--gold-light); margin-top: 6px; }
.footer-links { display: flex; gap: 64px; }
.fcol h4 { color: #fff; font-size: 15px; margin-bottom: 16px; letter-spacing: 2px; }
.fcol a, .fcol p { display: block; margin-bottom: 10px; font-size: 14px; transition: color .2s; }
.fcol a:hover { color: var(--gold-light); }
.copyright { border-top: 1px solid rgba(255,255,255,.08); padding: 18px 0; text-align: center; font-size: 13px; color: #7c8aa0; }

/* ============ Element 微调 ============ */
.el-button--primary {
  --el-button-bg-color: var(--navy);
  --el-button-border-color: var(--navy);
  --el-button-hover-bg-color: #225a8a;
  --el-button-hover-border-color: #225a8a;
  --el-button-active-bg-color: #123a5e;
  --el-button-active-border-color: #123a5e;
}
.el-card { border-radius: var(--radius); border: 1px solid var(--line); }
</style>
