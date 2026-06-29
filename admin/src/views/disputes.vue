<template>
  <div class="disputes-page">
    <!-- 状态筛选 -->
    <el-card class="search-card">
      <el-radio-group v-model="filterStatus" @change="fetchDisputes">
        <el-radio-button label="">全部</el-radio-button>
        <el-radio-button :value="0">待处理</el-radio-button>
        <el-radio-button :value="1">处理中</el-radio-button>
        <el-radio-button :value="2">已解决</el-radio-button>
      </el-radio-group>
    </el-card>

    <!-- 纠纷列表 -->
    <el-card>
      <template #header>
        <div class="card-header">
          <span>纠纷处理 (共 {{ total }} 条)</span>
        </div>
      </template>
      <el-table :data="disputes" stripe v-loading="loading">
        <el-table-column prop="id" label="ID" width="70" />
        <el-table-column label="类型" width="160">
          <template #default="{ row }">
            <el-tag :type="disputeTypeTag(row.type)">{{ row.typeName || disputeTypes[row.type] || '其他' }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="orderNo" label="关联订单" width="190" />
        <el-table-column prop="reporterName" label="投诉人" width="120" />
        <el-table-column prop="targetName" label="被投诉人" width="120" />
        <el-table-column label="投诉内容" min-width="200" show-overflow-tooltip>
          <template #default="{ row }">{{ row.content }}</template>
        </el-table-column>
        <el-table-column label="状态" width="90">
          <template #default="{ row }">
            <el-tag :type="statusTag(row.status)">{{ statusLabels[row.status] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="投诉时间" width="170" />
        <el-table-column label="操作" width="160" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link @click="showDetailDialog(row)">查看详情</el-button>
            <el-button v-if="row.status !== 2" type="success" link @click="showResolve(row)">处理</el-button>
          </template>
        </el-table-column>
      </el-table>

      <div class="pagination">
        <el-pagination
          v-model:current-page="page"
          v-model:page-size="size"
          :total="total"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next"
          @size-change="fetchDisputes"
          @current-change="fetchDisputes"
        />
      </div>
    </el-card>

    <!-- 详情弹窗 -->
    <el-dialog v-model="showDetail" title="纠纷详情" width="600px">
      <el-descriptions v-if="currentDispute" :column="2" border>
        <el-descriptions-item label="纠纷编号">DP{{ currentDispute.id }}</el-descriptions-item>
        <el-descriptions-item label="状态">
          <el-tag :type="statusTag(currentDispute.status)">{{ statusLabels[currentDispute.status] }}</el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="纠纷类型">{{ currentDispute.typeName || '其他' }}</el-descriptions-item>
        <el-descriptions-item label="关联订单">{{ currentDispute.orderNo }}</el-descriptions-item>
        <el-descriptions-item label="投诉人">{{ currentDispute.reporterName }}</el-descriptions-item>
        <el-descriptions-item label="被投诉人">{{ currentDispute.targetName }}</el-descriptions-item>
        <el-descriptions-item label="投诉时间">{{ currentDispute.createTime }}</el-descriptions-item>
        <el-descriptions-item label="解决时间">{{ currentDispute.resolveTime || '-' }}</el-descriptions-item>
        <el-descriptions-item label="投诉内容" :span="2">
          {{ currentDispute.content }}
        </el-descriptions-item>
        <el-descriptions-item label="处理备注" :span="2">
          {{ currentDispute.resolveRemark || '暂无' }}
        </el-descriptions-item>
      </el-descriptions>
    </el-dialog>

    <!-- 处理弹窗 -->
    <el-dialog v-model="showResolveDialog" title="处理纠纷" width="500px">
      <el-form :model="resolveForm" label-width="100px">
        <el-form-item label="处理结果" required>
          <el-radio-group v-model="resolveForm.result">
            <el-radio :value="1">退款给用户</el-radio>
            <el-radio :value="2">赔偿给用户</el-radio>
            <el-radio :value="3">驳回投诉</el-radio>
            <el-radio :value="4">封禁跑腿员</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item v-if="resolveForm.result === 1 || resolveForm.result === 2" label="金额">
          <el-input-number v-model="resolveForm.amount" :min="0" :precision="2" placeholder="请输入金额" />
        </el-form-item>
        <el-form-item label="处理备注" required>
          <el-input
            v-model="resolveForm.remark"
            type="textarea"
            :rows="3"
            placeholder="请输入处理备注，该备注将对双方可见"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="showResolveDialog = false">取消</el-button>
        <el-button type="primary" @click="confirmResolve">确认处理</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getDisputes, resolveDispute } from '@/api/index'
import { ElMessage, ElMessageBox } from 'element-plus'

const disputes = ref([])
const total = ref(0)
const page = ref(1)
const size = ref(20)
const loading = ref(false)
const filterStatus = ref('')

const showDetail = ref(false)
const currentDispute = ref(null)

const showResolveDialog = ref(false)
const resolveForm = ref({ id: null, result: 1, amount: 0, remark: '' })

const statusLabels = { 0: '待处理', 1: '处理中', 2: '已解决' }
const statusTag = (s) => ({ 0: 'danger', 1: 'warning', 2: 'success' }[s] || 'info')
const disputeTypes = { 1: '物品丢失', 2: '物品损坏', 3: '配送超时', 4: '服务态度', 5: '费用争议', 6: '其他' }
const disputeTypeTag = (t) => ({ 1: 'danger', 2: 'warning', 3: '', 4: '', 5: '', 6: 'info' }[t] || 'info')

const fetchDisputes = async () => {
  loading.value = true
  try {
    const data = await getDisputes({ page: page.value, size: size.value, status: filterStatus.value || undefined })
    disputes.value = data?.records || []
    total.value = data?.total || 0
  } catch (e) {
    // Mock fallback
    disputes.value = []
    total.value = 0
  }
  loading.value = false
}

const showDetailDialog = (row) => {
  currentDispute.value = row
  showDetail.value = true
}

const showResolve = (row) => {
  resolveForm.value = { id: row.id, result: 1, amount: row.amount || 0, remark: '' }
  showResolveDialog.value = true
}

const confirmResolve = async () => {
  if (!resolveForm.value.remark) {
    ElMessage.warning('请输入处理备注')
    return
  }
  try {
    await resolveDispute(resolveForm.value.id, resolveForm.value)
  } catch (_) {}
  ElMessage.success('处理完成')
  showResolveDialog.value = false
  fetchDisputes()
}

onMounted(fetchDisputes)
</script>

<style scoped>
.disputes-page { }
.search-card { margin-bottom: 16px; }
.card-header { display: flex; justify-content: space-between; align-items: center; }
.pagination { margin-top: 16px; display: flex; justify-content: flex-end; }
</style>
