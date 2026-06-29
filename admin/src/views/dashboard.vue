<template>
  <div class="dashboard">
    <!-- 统计卡片 -->
    <el-row :gutter="16" class="stats-row">
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-content">
            <div class="stat-info">
              <span class="stat-label">今日订单</span>
              <span class="stat-value">{{ dashboard.todayOrders || 0 }}</span>
              <span class="stat-trend up">↑ 12%</span>
            </div>
            <div class="stat-icon orange">
              <el-icon :size="32"><Document /></el-icon>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-content">
            <div class="stat-info">
              <span class="stat-label">今日流水</span>
              <span class="stat-value">¥{{ dashboard.todayRevenue || 0 }}</span>
              <span class="stat-trend up">↑ 8%</span>
            </div>
            <div class="stat-icon green">
              <el-icon :size="32"><Money /></el-icon>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-content">
            <div class="stat-info">
              <span class="stat-label">注册用户</span>
              <span class="stat-value">{{ dashboard.totalUsers || 0 }}</span>
              <span class="stat-trend up">↑ 23</span>
            </div>
            <div class="stat-icon blue">
              <el-icon :size="32"><User /></el-icon>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-content">
            <div class="stat-info">
              <span class="stat-label">待审核认证</span>
              <span class="stat-value">{{ dashboard.pendingCert || 0 }}</span>
              <span class="stat-trend warn">待处理</span>
            </div>
            <div class="stat-icon red">
              <el-icon :size="32"><Warning /></el-icon>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 图表区 -->
    <el-row :gutter="16" class="charts-row">
      <el-col :span="16">
        <el-card>
          <template #header>
            <span>近7天订单趋势</span>
          </template>
          <div ref="orderChart" class="chart"></div>
        </el-card>
      </el-col>
      <el-col :span="8">
        <el-card>
          <template #header>
            <span>订单品类分布</span>
          </template>
          <div ref="pieChart" class="chart"></div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 最近订单 -->
    <el-card class="recent-card">
      <template #header>
        <div class="card-header">
          <span>最近订单</span>
          <el-button type="primary" link @click="$router.push('/orders')">查看全部</el-button>
        </div>
      </template>
      <el-table :data="recentOrders" stripe style="width: 100%">
        <el-table-column prop="orderNo" label="订单号" width="180" />
        <el-table-column label="服务类型" width="120">
          <template #default="{ row }">
            <el-tag>{{ typeNames[row.serviceType] || '其他' }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="userNickname" label="用户" width="120" />
        <el-table-column prop="runnerNickname" label="跑腿员" width="120" />
        <el-table-column prop="totalAmount" label="金额" width="100">
          <template #default="{ row }">¥{{ row.totalAmount }}</template>
        </el-table-column>
        <el-table-column label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="statusTag(row.status)">{{ statusLabels[row.status] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="时间" width="170" />
      </el-table>
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted, nextTick } from 'vue'
import * as echarts from 'echarts'
import { getDashboard, getOrders } from '@/api/index'

const dashboard = ref({})
const recentOrders = ref([])
const orderChart = ref(null)
const pieChart = ref(null)

const typeNames = { pickup: '取快递', shopping: '代买代购', document: '文件传递', canteen: '食堂代打饭', emergency: '应急配送' }
const statusLabels = { 0: '待接单', 1: '已接单', 2: '配送中', 3: '已送达', 4: '已完成', 5: '已取消', 6: '申诉中' }

const statusTag = (status) => {
  const map = { 0: 'warning', 1: 'primary', 2: 'success', 3: '', 4: 'info', 5: 'info', 6: 'danger' }
  return map[status] || 'info'
}

const fetchData = async () => {
  try {
    dashboard.value = await getDashboard()
  } catch (e) {
    // Mock fallback
    dashboard.value = { todayOrders: 86, todayRevenue: 1248, totalUsers: 1512, pendingCert: 8 }
  }
  try {
    const data = await getOrders({ page: 1, size: 10 })
    recentOrders.value = data?.records || []
  } catch (e) {
    recentOrders.value = []
  }
}

const initCharts = () => {
  // 折线图
  const lineChart = echarts.init(orderChart.value)
  lineChart.setOption({
    tooltip: { trigger: 'axis' },
    xAxis: { type: 'category', data: ['6/19', '6/20', '6/21', '6/22', '6/23', '6/24', '6/25'] },
    yAxis: { type: 'value' },
    series: [{
      data: [62, 58, 71, 55, 68, 79, 86],
      type: 'line',
      smooth: true,
      color: '#ff6b35',
      areaStyle: { color: 'rgba(255,107,53,0.1)' },
    }],
    grid: { left: 40, right: 20, top: 20, bottom: 30 },
  })

  // 饼图
  const pChart = echarts.init(pieChart.value)
  pChart.setOption({
    tooltip: { trigger: 'item' },
    series: [{
      type: 'pie',
      radius: ['50%', '75%'],
      center: ['50%', '50%'],
      data: [
        { value: 320, name: '取快递', itemStyle: { color: '#ff6b35' } },
        { value: 180, name: '代买代购', itemStyle: { color: '#52c41a' } },
        { value: 120, name: '文件传递', itemStyle: { color: '#4a90d9' } },
        { value: 95, name: '食堂代打饭', itemStyle: { color: '#faad14' } },
        { value: 45, name: '应急配送', itemStyle: { color: '#722ed1' } },
      ],
      label: { formatter: '{b}\n{d}%' },
    }],
  })
}

onMounted(async () => {
  await fetchData()
  nextTick(initCharts)
})
</script>

<style scoped>
.dashboard { }
.stats-row { margin-bottom: 16px; }

.stat-card :deep(.el-card__body) { padding: 20px; }

.stat-content { display: flex; justify-content: space-between; align-items: center; }

.stat-info { display: flex; flex-direction: column; gap: 8px; }

.stat-label { font-size: 13px; color: #999; }
.stat-value { font-size: 28px; font-weight: 700; color: #333; }
.stat-trend { font-size: 12px; color: #999; }
.stat-trend.up { color: #52c41a; }
.stat-trend.warn { color: #ff6b35; }

.stat-icon {
  width: 64px;
  height: 64px;
  border-radius: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.stat-icon.orange { background: rgba(255,107,53,0.1); color: #ff6b35; }
.stat-icon.green { background: rgba(82,196,26,0.1); color: #52c41a; }
.stat-icon.blue { background: rgba(74,144,217,0.1); color: #4a90d9; }
.stat-icon.red { background: rgba(255,77,79,0.1); color: #ff4d4f; }

.charts-row { margin-bottom: 16px; }

.chart { width: 100%; height: 300px; }

.recent-card { }

.card-header { display: flex; justify-content: space-between; align-items: center; }
</style>
