import { createRouter, createWebHistory } from 'vue-router'

const routes = [
  { path: '/', name: 'Home', component: () => import('@/views/Home.vue'), meta: { title: '首页' } },
  { path: '/hotel/:id', name: 'HotelDetail', component: () => import('@/views/HotelDetail.vue'), meta: { title: '酒店详情' } },
  { path: '/booking', name: 'Booking', component: () => import('@/views/Booking.vue'), meta: { title: '在线预约' } },
  { path: '/my-orders', name: 'MyOrders', component: () => import('@/views/MyOrders.vue'), meta: { title: '我的订单' } },
  { path: '/login', name: 'Login', component: () => import('@/views/Login.vue'), meta: { title: '登录' } },
  { path: '/about', name: 'About', component: () => import('@/views/About.vue'), meta: { title: '关于我们' } }
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior() { return { top: 0 } }
})

router.afterEach((to) => {
  document.title = to.meta.title ? to.meta.title + ' - 八股文科技连锁酒店' : '八股文科技连锁酒店'
})

export default router
