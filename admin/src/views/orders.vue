<template>
  <div class="orders-page">
    <!-- 搜索栏 -->
    <el-card class="search-card">
      <el-form :inline="true" :model="filters">
        <el-form-item label="订单号">
          <el-input v-model="filters.orderNo" placeholder="请输入订单号" clearable style="width: 180px" />
        </el-form-item>
        <el-form-item label="服务类型">
          <el-select v-model="filters.serviceType" placeholder="全部" clearable style="width: 140px">
            <el-option label="取快递" value="pickup" />
            <el-option label="代买代购" value="shopping" />
            <el-option label="文件传递" value="document" />
            <el-option label="食堂代打饭" value="canteen" />
            <el-option label="应急配送" value="emergency" />
          </el-select>
        </el-form-item>
        <el-form-item label="订单状态">
          <el-select v-model="filters.status" placeholder="全部" clearable style="width: 140px">
            <el-option label="待接单" :value="0" />
            <el-option label="已接单" :value="1" />
            <el-option label="配送中" :value="2" />
            <el-option label="已送达" :value="3" />
            <el-option label="已完成" :value="4" />
            <el-option label="已取消" :value="5" />
            <el-option label="申诉中" :value="6" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="search">搜索</el-button>
          <el-button @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 订单表格 -->
    <el-card>
      <template #header>
        <div class="card-header">
          <span>订单列表 (共 {{ total }} 条)</span>
        </div>
      </template>
      <el-table :data="orders" stripe v-loading="loading">
        <el-table-column prop="id" label="ID" width="70" />
        <el-table-column prop="orderNo" label="订单号" width="190" />
        <el-table-column label="服务类型" width="120">
          <template #default="{ row }">
            <el-tag>{{ typeNames[row.serviceType] || '其他' }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="itemDesc" label="物品描述" min-width="140" show-overflow-tooltip />
        <el-table-column prop="userNickname" label="发单人" width="120" />
        <el-table-column prop="runnerNickname" label="跑腿员" width="120">
          <template #default="{ row }">{{ row.runnerNickname || '-' }}</template>
        </el-table-column>
        <el-table-column label="订单金额" width="100">
          <template #default="{ row }">¥{{ row.totalAmount }}</template>
        </el-table-column>
        <el-table-column label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="statusTag(row.status)">{{ statusLabels[row.status] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="创建时间" width="170" />
        <el-table-column label="操作" width="140" fixed="right">
          <template #default="{ row }">
            <el-dropdown @command="(cmd) => handleCommand(cmd, row)">
              <el-button type="primary" link>操作<el-icon><ArrowDown /></el-icon></el-button>
              <template #dropdown>
                <el-dropdown-menu>
                  <el-dropdown-item command="detail">查看详情</el-dropdown-item>
                  <el-dropdown-item v-if="row.status === 6" command="resolve">处理纠纷</el-dropdown-item>
                  <el-dropdown-item v-if="row.status === 5" command="delete" divided>删除订单</el-dropdown-item>
                </el-dropdown-menu>
              </template>
            </el-dropdown>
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
          @size-change="fetchOrders"
          @current-change="fetchOrders"
        />
      </div>
    </el-card>

    <!-- 详情弹窗 -->
    <el-dialog v-model="showDetail" title="订单详情" width="650px">
      <el-descriptions v-if="currentOrder" :column="2" border>
        <el-descriptions-item label="订单号">{{ currentOrder.orderNo }}</el-descriptions-item>
        <el-descriptions-item label="状态">
          <el-tag :type="statusTag(currentOrder.status)">{{ statusLabels[currentOrder.status] }}</el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="服务类型">{{ typeNames[currentOrder.serviceType] }}</el-descriptions-item>
        <el-descriptions-item label="订单备注">{{ currentOrder.note || '-' }}</el-descriptions-item>
        <el-descriptions-item label="订单金额">¥{{ currentOrder.totalAmount }}</el-descriptions-item>
        <el-descriptions-item label="跑腿收益">¥{{ currentOrder.runnerIncome }}</el-descriptions-item>
        <el-descriptions-item label="发单人">{{ currentOrder.userNickname || '-' }}</el-descriptions-item>
        <el-descriptions-item label="跑腿员">{{ currentOrder.runnerNickname || '-' }}</el-descriptions-item>
        <el-descriptions-item label="取件地址" :span="2">{{ currentOrder.pickupAddr || '-' }}</el-descriptions-item>
        <el-descriptions-item label="送达地址" :span="2">{{ currentOrder.deliveryAddr || '-' }}</el-descriptions-item>
        <el-descriptions-item label="创建时间">{{ currentOrder.createTime }}</el-descriptions-item>
        <el-descriptions-item label="完成时间">{{ currentOrder.completeTime || '-' }}</el-descriptions-item>
      </el-descriptions>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getOrders, updateOrderStatus } from '@/api/index'
import { ElMessage, ElMessageBox } from 'element-plus'

const orders = ref([])
const total = ref(0)
const page = ref(1)
const size = ref(20)
const loading = ref(false)
const showDetail = ref(false)
const currentOrder = ref(null)

const typeNames = { pickup: '取快递', shopping: '代买代购', document: '文件传递', canteen: '食堂代打饭', emergency: '应急配送' }
const statusLabels = { 0: '待接单', 1: '已接单', 2: '配送中', 3: '已送达', 4: '已完成', 5: '已取消', 6: '申诉中' }

const statusTag = (s) => {
  const m = { 0: 'warning', 1: 'primary', 2: 'success', 3: '', 4: 'info', 5: 'info', 6: 'danger' }
  return m[s] || 'info'
}

const filters = ref({ orderNo: '', serviceType: '', status: '' })

const fetchOrders = async () => {
  loading.value = true
  try {
    const params = { page: page.value, size: size.value, ...filters.value }
    Object.keys(params).forEach(k => { if (!params[k] && params[k] !== 0) delete params[k] })
    const data = await getOrders(params)
    orders.value = data?.records || []
    total.value = data?.total || 0
  } catch (e) {
    orders.value = []
  }
  loading.value = false
}

const search = () => {
  page.value = 1
  fetchOrders()
}

const reset = () => {
  filters.value = { orderNo: '', serviceType: '', status: '' }
  page.value = 1
  fetchOrders()
}

const handleCommand = (cmd, row) => {
  if (cmd === 'detail') {
    currentOrder.value = row
    showDetail.value = true
  } else if (cmd === 'resolve') {
    // 跳转到纠纷处理
  } else if (cmd === 'delete') {
    ElMessageBox.confirm('确定删除该订单吗？此操作不可恢复', '警告', { type: 'warning' })
      .then(async () => {
        await updateOrderStatus(row.id, -1)
        ElMessage.success('已删除')
        fetchOrders()
      })
  }
}

onMounted(fetchOrders)
</script>

<style scoped>
.orders-page { }

.search-card { margin-bottom: 16px; }

.card-header { display: flex; justify-content: space-between; align-items: center; }

.pagination { margin-top: 16px; display: flex; justify-content: flex-end; }
</style>
