<template>
  <div class="certs-page">
    <!-- 状态筛选 -->
    <el-card class="search-card">
      <el-radio-group v-model="filterStatus" @change="fetchCerts">
        <el-radio-button label="">全部</el-radio-button>
        <el-radio-button :value="1">审核中</el-radio-button>
        <el-radio-button :value="2">已通过</el-radio-button>
        <el-radio-button :value="3">已驳回</el-radio-button>
      </el-radio-group>
    </el-card>

    <!-- 认证列表 -->
    <el-card>
      <template #header>
        <div class="card-header">
          <span>认证审核 (共 {{ total }} 条)</span>
        </div>
      </template>
      <el-table :data="certs" stripe v-loading="loading">
        <el-table-column prop="id" label="ID" width="70" />
        <el-table-column label="头像" width="80">
          <template #default="{ row }">
            <el-avatar :size="40" :src="row.userAvatar">
              <el-icon :size="20"><User /></el-icon>
            </el-avatar>
          </template>
        </el-table-column>
        <el-table-column prop="userNickname" label="申请人" width="130" />
        <el-table-column prop="realName" label="真实姓名" width="120" />
        <el-table-column prop="studentId" label="学号" width="130" />
        <el-table-column prop="idCard" label="身份证号" width="190">
          <template #default="{ row }">{{ maskIdCard(row.idCard) }}</template>
        </el-table-column>
        <el-table-column prop="phone" label="手机号" width="130" />
        <el-table-column prop="department" label="院系" min-width="160" show-overflow-tooltip />
        <el-table-column label="学生证照片" width="120">
          <template #default="{ row }">
            <el-button type="primary" link @click="previewPhotos(row)">查看照片</el-button>
          </template>
        </el-table-column>
        <el-table-column label="状态" width="90">
          <template #default="{ row }">
            <el-tag :type="statusTag(row.status)">{{ statusLabels[row.status] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="申请时间" width="170" />
        <el-table-column label="操作" width="180" fixed="right">
          <template #default="{ row }">
            <template v-if="row.status === 1">
              <el-button type="success" link @click="handleAudit(row, 2)">通过</el-button>
              <el-button type="danger" link @click="showReject(row)">驳回</el-button>
            </template>
            <template v-else>
              <span class="audited">已处理</span>
            </template>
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
          @size-change="fetchCerts"
          @current-change="fetchCerts"
        />
      </div>
    </el-card>

    <!-- 图片预览弹窗 -->
    <el-dialog v-model="showPhotos" title="学生证照片" width="700px">
      <div class="photo-grid">
        <div class="photo-item">
          <span class="photo-subtitle">正面（人像页）</span>
          <el-image :src="previewFront" fit="contain" style="width:100%;height:300px" :preview-src-list="[previewFront]" />
        </div>
        <div class="photo-item">
          <span class="photo-subtitle">信息页</span>
          <el-image :src="previewBack" fit="contain" style="width:100%;height:300px" :preview-src-list="[previewBack]" />
        </div>
      </div>
    </el-dialog>

    <!-- 驳回弹窗 -->
    <el-dialog v-model="showRejectDialog" title="驳回认证" width="450px">
      <el-form :model="rejectForm">
        <el-form-item label="驳回原因" required>
          <el-input
            v-model="rejectForm.reason"
            type="textarea"
            :rows="3"
            placeholder="请输入驳回原因，以便申请人修改后重新提交"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="showRejectDialog = false">取消</el-button>
        <el-button type="danger" @click="confirmReject">确认驳回</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { getCertifications, auditCert } from '@/api/index'
import { ElMessage, ElMessageBox } from 'element-plus'

const certs = ref([])
const total = ref(0)
const page = ref(1)
const size = ref(20)
const loading = ref(false)
const filterStatus = ref('')

const showPhotos = ref(false)
const previewFront = ref('')
const previewBack = ref('')

const showRejectDialog = ref(false)
const rejectForm = ref({ reason: '', id: null })

const statusLabels = { 1: '审核中', 2: '已通过', 3: '已驳回' }
const statusTag = (s) => ({ 1: 'warning', 2: 'success', 3: 'danger' }[s] || 'info')

const maskIdCard = (id) => {
  if (!id) return '-'
  return id.substring(0, 6) + '********' + id.substring(14)
}

const fetchCerts = async () => {
  loading.value = true
  try {
    const data = await getCertifications(filterStatus.value || undefined)
    certs.value = data?.records || []
    total.value = data?.total || 0
  } catch (e) { certs.value = [] }
  loading.value = false
}

const previewPhotos = (row) => {
  previewFront.value = row.studentCardFront || ''
  previewBack.value = row.studentCardBack || ''
  showPhotos.value = true
}

const handleAudit = (row, status) => {
  const text = status === 2 ? '通过' : '驳回'
  ElMessageBox.confirm(`确定${text}该认证申请吗？`, '确认', { type: status === 2 ? 'success' : 'warning' })
    .then(async () => {
      await auditCert(row.id, { status, rejectReason: '' })
      ElMessage.success(`已${text}`)
      fetchCerts()
    })
}

const showReject = (row) => {
  rejectForm.value = { reason: '', id: row.id }
  showRejectDialog.value = true
}

const confirmReject = async () => {
  if (!rejectForm.value.reason) {
    ElMessage.warning('请输入驳回原因')
    return
  }
  await auditCert(rejectForm.value.id, { status: 3, rejectReason: rejectForm.value.reason })
  ElMessage.success('已驳回')
  showRejectDialog.value = false
  fetchCerts()
}

onMounted(fetchCerts)
</script>

<style scoped>
.certs-page { }
.search-card { margin-bottom: 16px; }
.card-header { display: flex; justify-content: space-between; align-items: center; }
.pagination { margin-top: 16px; display: flex; justify-content: flex-end; }
.audited { color: #999; font-size: 13px; }
.photo-grid { display: flex; gap: 24px; }
.photo-item { flex: 1; }
.photo-subtitle { font-size: 14px; color: #666; display: block; margin-bottom: 12px; }
</style>
