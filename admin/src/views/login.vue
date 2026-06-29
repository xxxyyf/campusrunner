<template>
  <div class="login-page">
    <div class="login-card">
      <div class="login-header">
        <span class="login-icon">🏃</span>
        <h1>校园跑腿 · 管理后台</h1>
        <p>请使用管理员账号登录</p>
      </div>
      <el-form :model="form" label-width="0" size="large">
        <el-form-item>
          <el-input v-model="form.openid" placeholder="管理员 OpenID" clearable />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" :loading="loading" style="width: 100%" @click="handleLogin">
            登 录
          </el-button>
        </el-form-item>
      </el-form>
      <div class="login-tip">
        <p>默认管理员 OpenID：<code>admin_openid_001</code></p>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import axios from 'axios'
import { ElMessage } from 'element-plus'

const router = useRouter()
const loading = ref(false)
const form = ref({ openid: 'admin_openid_001' })

const handleLogin = async () => {
  if (!form.value.openid.trim()) {
    ElMessage.warning('请输入管理员 OpenID')
    return
  }
  loading.value = true
  try {
    const res = await axios.post('/api/auth/login', {
      openid: form.value.openid,
      nickname: '管理员',
      avatarUrl: 'https://img.cqut.edu.cn/avatar/admin.png'
    })
    if (res.data.code === 200) {
      localStorage.setItem('admin_token', res.data.data.token)
      ElMessage.success('登录成功')
      router.replace('/')
    } else {
      ElMessage.error(res.data.message || '登录失败')
    }
  } catch (e) {
    ElMessage.error('登录失败，请检查后端服务')
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.login-page {
  height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #667eea, #764ba2);
}

.login-card {
  width: 400px;
  background: #fff;
  border-radius: 12px;
  padding: 48px 40px;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.15);
}

.login-header {
  text-align: center;
  margin-bottom: 32px;
}

.login-icon {
  font-size: 48px;
  display: block;
  margin-bottom: 12px;
}

.login-header h1 {
  font-size: 22px;
  color: #333;
  margin: 0 0 8px;
}

.login-header p {
  font-size: 14px;
  color: #999;
  margin: 0;
}

.login-tip {
  text-align: center;
  margin-top: 20px;
  font-size: 13px;
  color: #999;
}

.login-tip code {
  background: #f5f5f5;
  padding: 2px 8px;
  border-radius: 4px;
  font-family: monospace;
}
</style>
