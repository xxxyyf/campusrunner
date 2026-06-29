import axios from 'axios'
import { ElMessage } from 'element-plus'

const http = axios.create({
  baseURL: '/api',
  timeout: 10000,
})

http.interceptors.request.use((config) => {
  const token = localStorage.getItem('admin_token')
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
})

http.interceptors.response.use(
  (res) => {
    if (res.data.code === 200) {
      return res.data.data
    }
    ElMessage.error(res.data.message || '请求失败')
    return Promise.reject(res.data)
  },
  (err) => {
    if (err.response?.status === 401) {
      localStorage.removeItem('admin_token')
      window.location.hash = '#/login'
    }
    ElMessage.error('网络错误')
    return Promise.reject(err)
  }
)

// 仪表盘
export const getDashboard = () => http.get('/admin/dashboard')

// 订单管理
export const getOrders = (params) => http.get('/admin/orders', { params })
export const updateOrderStatus = (id, status) => http.put(`/admin/orders/${id}/status`, { status })

// 用户管理
export const getUsers = (params) => http.get('/admin/users', { params })
export const banUser = (id, status) => http.put(`/admin/users/${id}/status`, { status })

// 认证审核
export const getCertifications = (status) => http.get('/admin/certifications', { params: { status } })
export const auditCert = (id, data) => http.put(`/admin/certifications/${id}/audit`, data)

// 纠纷处理
export const getDisputes = (params) => http.get('/admin/disputes', { params })
export const resolveDispute = (id, data) => http.put(`/admin/disputes/${id}/resolve`, data)

export default http
