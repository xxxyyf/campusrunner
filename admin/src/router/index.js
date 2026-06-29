import { createRouter, createWebHashHistory } from 'vue-router'

const routes = [
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/login.vue'),
    meta: { title: '管理后台登录', noAuth: true },
  },
  {
    path: '/',
    name: 'Dashboard',
    component: () => import('@/views/dashboard.vue'),
    meta: { title: '运营仪表盘' },
  },
  {
    path: '/orders',
    name: 'Orders',
    component: () => import('@/views/orders.vue'),
    meta: { title: '订单管理' },
  },
  {
    path: '/users',
    name: 'Users',
    component: () => import('@/views/users.vue'),
    meta: { title: '用户管理' },
  },
  {
    path: '/certifications',
    name: 'Certifications',
    component: () => import('@/views/certifications.vue'),
    meta: { title: '认证审核' },
  },
  {
    path: '/disputes',
    name: 'Disputes',
    component: () => import('@/views/disputes.vue'),
    meta: { title: '纠纷处理' },
  },
]

const router = createRouter({
  history: createWebHashHistory(),
  routes,
})

router.beforeEach((to, from, next) => {
  const token = localStorage.getItem('admin_token')
  if (to.meta.noAuth) {
    if (token) {
      return next('/')
    }
    return next()
  }
  if (!token) {
    return next('/login')
  }
  next()
})

export default router
