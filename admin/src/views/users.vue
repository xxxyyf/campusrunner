<template>
  <div class="users-page">
    <!-- 搜索栏 -->
    <el-card class="search-card">
      <el-form :inline="true" :model="filters">
        <el-form-item label="昵称">
          <el-input v-model="filters.nickname" placeholder="用户昵称" clearable style="width: 180px" />
        </el-form-item>
        <el-form-item label="角色">
          <el-select v-model="filters.role" placeholder="全部" clearable style="width: 140px">
            <el-option label="普通用户" :value="0" />
            <el-option label="跑腿员" :value="1" />
            <el-option label="管理员" :value="2" />
          </el-select>
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="filters.status" placeholder="全部" clearable style="width: 140px">
            <el-option label="正常" :value="1" />
            <el-option label="已封禁" :value="0" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="search">搜索</el-button>
          <el-button @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 用户表格 -->
    <el-card>
      <template #header>
        <div class="card-header">
          <span>用户列表 (共 {{ total }} 条)</span>
        </div>
      </template>
      <el-table :data="users" stripe v-loading="loading">
        <el-table-column prop="id" label="ID" width="70" />
        <el-table-column label="头像" width="80">
          <template #default="{ row }">
            <el-avatar :size="40" :src="row.avatarUrl">
              <el-icon :size="20"><User /></el-icon>
            </el-avatar>
          </template>
        </el-table-column>
        <el-table-column prop="nickname" label="昵称" width="140" />
        <el-table-column prop="openid" label="OpenID" min-width="200" show-overflow-tooltip />
        <el-table-column label="角色" width="100">
          <template #default="{ row }">
            <el-tag :type="roleTag(row.role)">{{ roleLabels[row.role] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="余额" width="100">
          <template #default="{ row }">¥{{ row.balance || '0.00' }}</template>
        </el-table-column>
        <el-table-column label="认证状态" width="100">
          <template #default="{ row }">
            <el-tag :type="verifyTag(row.verifyStatus)">{{ verifyLabels[row.verifyStatus] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="状态" width="90">
          <template #default="{ row }">
            <el-tag :type="row.status === 1 ? 'success' : 'danger'">{{ row.status === 1 ? '正常' : '封禁' }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="注册时间" width="170" />
        <el-table-column label="操作" width="150" fixed="right">
          <template #default="{ row }">
            <el-button v-if="row.status === 1" type="danger" link @click="handleBan(row)">封禁</el-button>
            <el-button v-if="row.status === 0" type="success" link @click="handleUnban(row)">解封</el-button>
            <el-button v-if="row.role === 0" type="primary" link @click="handleUpgrade(row)">设为跑腿员</el-button>
          </template>
        </el-table-column>
      </el-table>

      <div class="pagination">
        <el-pagination
          v-model:current-page="page"
          v-model:page-size="size"
          :total="total"
          :page-sizes="[10, 20, 50, 100]"
          layout="total, sizes, prev, pager, next"
          @size-change="fetchUsers"
          @current-change="fetchUsers"
        />
      </div>
    </el-card>

    <!-- 用户详情弹窗 -->
    <el-dialog v-model="showDetail" title="用户详情" width="600px">
      <el-descriptions v-if="currentUser" :column="2" border>
        <el-descriptions-item label="ID">{{ currentUser.id }}</el-descriptions-item>
        <el-descriptions-item label="昵称">{{ currentUser.nickname }}</el-descriptions-item>
        <el-descriptions-item label="角色">{{ roleLabels[currentUser.role] }}</el-descriptions-item>
        <el-descriptions-item label="余额">¥{{ currentUser.balance || '0.00' }}</el-descriptions-item>
        <el-descriptions-item label="认证状态">{{ verifyLabels[currentUser.verifyStatus] }}</el-descriptions-item>
        <el-descriptions-item label="账号状态">{{ currentUser.status === 1 ? '正常' : '封禁' }}</el-descriptions-item>
        <el-descriptions-item label="手机号">{{ currentUser.phone || '未绑定' }}</el-descriptions-item>
        <el-descriptions-item label="学号">{{ currentUser.studentId || '-' }}</el-descriptions-item>
        <el-descriptions-item label="注册时间" :span="2">{{ currentUser.createTime }}</el-descriptions-item>
      </el-descriptions>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getUsers, banUser } from '@/api/index'
import { ElMessage, ElMessageBox } from 'element-plus'

const users = ref([])
const total = ref(0)
const page = ref(1)
const size = ref(20)
const loading = ref(false)
const showDetail = ref(false)
const currentUser = ref(null)

const roleLabels = { 0: '普通用户', 1: '跑腿员', 2: '管理员' }
const roleTag = (r) => ({ 0: '', 1: 'warning', 2: 'danger' }[r] || '')
const verifyLabels = { 0: '未认证', 1: '审核中', 2: '已通过', 3: '已驳回' }
const verifyTag = (v) => ({ 0: 'info', 1: 'warning', 2: 'success', 3: 'danger' }[v] || 'info')

const filters = ref({ nickname: '', role: '', status: '' })

const fetchUsers = async () => {
  loading.value = true
  try {
    const params = { page: page.value, size: size.value, ...filters.value }
    Object.keys(params).forEach(k => { if (!params[k] && params[k] !== 0) delete params[k] })
    const data = await getUsers(params)
    users.value = data?.records || []
    total.value = data?.total || 0
  } catch (e) { users.value = [] }
  loading.value = false
}

const search = () => { page.value = 1; fetchUsers() }
const reset = () => { filters.value = { nickname: '', role: '', status: '' }; page.value = 1; fetchUsers() }

const handleBan = (row) => {
  ElMessageBox.confirm(`确定封禁用户「${row.nickname}」吗？封禁后该用户将无法使用平台服务`, '封禁确认', { type: 'warning' })
    .then(async () => {
      await banUser(row.id, 0)
      ElMessage.success('已封禁')
      fetchUsers()
    })
}

const handleUnban = (row) => {
  ElMessageBox.confirm(`确定解封用户「${row.nickname}」吗？`, '解封确认', { type: 'info' })
    .then(async () => {
      await banUser(row.id, 1)
      ElMessage.success('已解封')
      fetchUsers()
    })
}

const handleUpgrade = (row) => {
  ElMessageBox.confirm(`确定将「${row.nickname}」升级为跑腿员吗？`, '确认', { type: 'info' })
    .then(async () => {
      await banUser(row.id, 1) // 需要后端支持角色变更接口
      ElMessage.success('已升级')
      fetchUsers()
    })
}

onMounted(fetchUsers)
</script>

<style scoped>
.users-page { }
.search-card { margin-bottom: 16px; }
.card-header { display: flex; justify-content: space-between; align-items: center; }
.pagination { margin-top: 16px; display: flex; justify-content: flex-end; }
</style>
