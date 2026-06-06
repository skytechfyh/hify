<template>
  <PageLayout
    title="模型提供商管理"
    description="配置 AI 模型服务商及 API 密钥，支持 OpenAI、Claude、Gemini、Ollama 等主流提供商"
  >
    <template #actions>
      <el-button type="primary" @click="openAdd">
        <el-icon style="margin-right: 4px;"><Plus /></el-icon>
        新增提供商
      </el-button>
    </template>

    <!-- 提供商列表 -->
    <HifyTable :data="list" :loading="loading" empty-text="暂无提供商，点击「新增提供商」开始配置">
      <!-- 名称 -->
      <el-table-column prop="name" label="名称" min-width="150" />

      <!-- 类型 -->
      <el-table-column label="类型" width="130">
        <template #default="{ row }">
          <el-tag :type="TYPE_META[row.type].tagType" size="small" class="type-tag">
            {{ TYPE_META[row.type].label }}
          </el-tag>
        </template>
      </el-table-column>

      <!-- Base URL -->
      <el-table-column prop="baseUrl" label="Base URL" min-width="240" show-overflow-tooltip>
        <template #default="{ row }">
          <span class="url-text">{{ row.baseUrl }}</span>
        </template>
      </el-table-column>

      <!-- 状态 -->
      <el-table-column label="状态" width="90" align="center">
        <template #default="{ row }">
          <el-tag :type="row.enabled ? 'success' : 'info'" size="small">
            {{ row.enabled ? '已启用' : '已禁用' }}
          </el-tag>
        </template>
      </el-table-column>

      <!-- 创建时间 -->
      <el-table-column prop="createdAt" label="创建时间" width="150" />

      <!-- 操作 -->
      <el-table-column label="操作" width="148" fixed="right">
        <template #default="{ row }">
          <div class="row-actions">
            <el-button size="small" type="primary" plain @click="openEdit(row)">编辑</el-button>
            <el-button size="small" type="danger" plain @click="handleDelete(row)">删除</el-button>
          </div>
        </template>
      </el-table-column>
    </HifyTable>

    <!-- 新增 / 编辑弹窗 -->
    <HifyFormDialog
      v-model="dialogVisible"
      :title="isEdit ? '编辑提供商' : '新增提供商'"
      :loading="submitting"
      width="540px"
      @confirm="handleSubmit"
      @closed="resetForm"
    >
      <el-form
        ref="formRef"
        :model="form"
        :rules="formRules"
        label-width="90px"
        label-position="right"
        style="padding-right: 20px;"
      >
        <!-- 名称 -->
        <el-form-item label="名称" prop="name">
          <el-input
            v-model="form.name"
            placeholder="请输入提供商名称，如「OpenAI 生产环境」"
            maxlength="64"
            show-word-limit
          />
        </el-form-item>

        <!-- 类型 -->
        <el-form-item label="类型" prop="type">
          <el-select
            v-model="form.type"
            placeholder="请选择模型类型"
            style="width: 100%;"
            @change="onTypeChange"
          >
            <el-option
              v-for="t in TYPE_OPTIONS"
              :key="t.value"
              :label="t.label"
              :value="t.value"
            >
              <div class="type-option">
                <el-tag :type="t.tagType" size="small" style="margin-right: 8px;">{{ t.label }}</el-tag>
                <span class="type-option-desc">{{ t.desc }}</span>
              </div>
            </el-option>
          </el-select>
        </el-form-item>

        <!-- API Key（Ollama 不需要） -->
        <el-form-item
          v-if="form.type !== 'OLLAMA'"
          label="API Key"
          prop="apiKey"
        >
          <el-input
            v-model="form.apiKey"
            type="password"
            show-password
            placeholder="请输入 API Key"
            autocomplete="new-password"
          />
        </el-form-item>

        <!-- Base URL -->
        <el-form-item label="Base URL" prop="baseUrl">
          <el-input
            v-model="form.baseUrl"
            :placeholder="TYPE_META[form.type]?.placeholder ?? '请输入 API 地址'"
          />
          <div v-if="form.type === 'OLLAMA'" class="field-tip">
            Ollama 为本地服务，无需 API Key，默认监听 11434 端口
          </div>
        </el-form-item>
      </el-form>
    </HifyFormDialog>
  </PageLayout>
</template>

<script setup lang="ts">
import { ref, reactive, computed } from 'vue'
import type { FormInstance, FormRules } from 'element-plus'
import { ElMessage } from 'element-plus'
import PageLayout from '@/components/PageLayout.vue'
import HifyTable from '@/components/HifyTable.vue'
import HifyFormDialog from '@/components/HifyFormDialog.vue'
import { useConfirm } from '@/composables/useConfirm'

// ================================================================
// 类型定义
// ================================================================
type ProviderType = 'OPENAI' | 'CLAUDE' | 'GEMINI' | 'OLLAMA'

interface Provider {
  id: number
  name: string
  type: ProviderType
  apiKey: string
  baseUrl: string
  enabled: boolean
  createdAt: string
}

interface ProviderForm {
  name: string
  type: ProviderType | ''
  apiKey: string
  baseUrl: string
}

// ================================================================
// 常量：类型映射表
// ================================================================
const TYPE_META: Record<ProviderType, {
  label: string
  tagType: '' | 'success' | 'warning' | 'info' | 'danger'
  placeholder: string
}> = {
  OPENAI: { label: 'OpenAI',  tagType: '',        placeholder: 'https://api.openai.com/v1' },
  CLAUDE: { label: 'Claude',  tagType: 'warning',  placeholder: 'https://api.anthropic.com' },
  GEMINI: { label: 'Gemini',  tagType: 'success',  placeholder: 'https://generativelanguage.googleapis.com/v1beta' },
  OLLAMA: { label: 'Ollama',  tagType: 'info',     placeholder: 'http://localhost:11434' },
}

const TYPE_OPTIONS = [
  { value: 'OPENAI', label: 'OpenAI',  tagType: ''        as const, desc: 'GPT-4o / GPT-3.5 等系列模型' },
  { value: 'CLAUDE', label: 'Claude',  tagType: 'warning' as const, desc: 'Claude 3.5 / Claude 3 系列' },
  { value: 'GEMINI', label: 'Gemini',  tagType: 'success' as const, desc: 'Gemini Pro / Flash 系列' },
  { value: 'OLLAMA', label: 'Ollama',  tagType: 'info'    as const, desc: '本地部署，无需 API Key' },
]

// ================================================================
// Mock 数据（5 条，类型分布开）
// ================================================================
const MOCK_PROVIDERS: Provider[] = [
  {
    id: 1,
    name: 'OpenAI GPT-4o',
    type: 'OPENAI',
    apiKey: 'sk-proj-xxxxxxxxxxxxxxxxxxxxxxxxxxx1',
    baseUrl: 'https://api.openai.com/v1',
    enabled: true,
    createdAt: '2024-01-15 09:30',
  },
  {
    id: 2,
    name: 'Anthropic Claude 3.5',
    type: 'CLAUDE',
    apiKey: 'sk-ant-api03-xxxxxxxxxxxxxxxxx1',
    baseUrl: 'https://api.anthropic.com',
    enabled: true,
    createdAt: '2024-01-22 14:20',
  },
  {
    id: 3,
    name: 'Google Gemini Pro',
    type: 'GEMINI',
    apiKey: 'AIzaSy-xxxxxxxxxxxxxxxxx1',
    baseUrl: 'https://generativelanguage.googleapis.com/v1beta',
    enabled: true,
    createdAt: '2024-02-03 10:15',
  },
  {
    id: 4,
    name: 'Ollama 本地',
    type: 'OLLAMA',
    apiKey: '',
    baseUrl: 'http://localhost:11434',
    enabled: true,
    createdAt: '2024-02-10 16:45',
  },
  {
    id: 5,
    name: 'OpenAI GPT-3.5 Turbo',
    type: 'OPENAI',
    apiKey: 'sk-proj-xxxxxxxxxxxxxxxxxxxxxxxxxxx2',
    baseUrl: 'https://api.openai.com/v1',
    enabled: false,
    createdAt: '2024-02-18 11:00',
  },
]

// ================================================================
// 状态
// ================================================================
const { confirm } = useConfirm()

const loading = ref(false)
const list = ref<Provider[]>([...MOCK_PROVIDERS])

const dialogVisible = ref(false)
const submitting = ref(false)
const isEdit = ref(false)
const editId = ref<number | null>(null)
const formRef = ref<FormInstance>()

const initForm = (): ProviderForm => ({ name: '', type: '', apiKey: '', baseUrl: '' })
const form = reactive<ProviderForm>(initForm())

// ================================================================
// 表单校验规则
// ================================================================
const formRules = computed<FormRules>(() => ({
  name: [
    { required: true, message: '请输入提供商名称', trigger: 'blur' },
    { max: 64, message: '名称不超过 64 个字符', trigger: 'blur' },
  ],
  type: [
    { required: true, message: '请选择类型', trigger: 'change' },
  ],
  apiKey: form.type !== 'OLLAMA'
    ? [{ required: true, message: '请输入 API Key', trigger: 'blur' }]
    : [],
  baseUrl: [
    { required: true, message: '请输入 Base URL', trigger: 'blur' },
    { type: 'url', message: '请输入合法的 URL 格式', trigger: 'blur' },
  ],
}))

// ================================================================
// 交互：类型切换自动填充 Base URL
// ================================================================
const onTypeChange = (type: ProviderType) => {
  if (!form.baseUrl) {
    form.baseUrl = TYPE_META[type]?.placeholder ?? ''
  }
}

// ================================================================
// 新增
// ================================================================
const openAdd = () => {
  isEdit.value = false
  editId.value = null
  Object.assign(form, initForm())
  dialogVisible.value = true
}

// ================================================================
// 编辑
// ================================================================
const openEdit = (row: Provider) => {
  isEdit.value = true
  editId.value = row.id
  Object.assign(form, {
    name: row.name,
    type: row.type,
    apiKey: row.apiKey,
    baseUrl: row.baseUrl,
  })
  dialogVisible.value = true
}

// ================================================================
// 提交（校验 → 模拟请求 → 更新本地 list）
// ================================================================
const handleSubmit = async () => {
  // 1. 表单校验
  try {
    await formRef.value?.validate()
  } catch {
    return
  }

  // 2. 模拟请求
  submitting.value = true
  try {
    await new Promise(resolve => setTimeout(resolve, 600))

    if (isEdit.value && editId.value !== null) {
      const idx = list.value.findIndex(p => p.id === editId.value)
      if (idx !== -1) {
        list.value[idx] = {
          ...list.value[idx],
          name: form.name,
          type: form.type as ProviderType,
          apiKey: form.apiKey,
          baseUrl: form.baseUrl,
        }
      }
      ElMessage.success('提供商已更新')
    } else {
      const now = new Date()
      const createdAt = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')} ${String(now.getHours()).padStart(2, '0')}:${String(now.getMinutes()).padStart(2, '0')}`
      list.value.unshift({
        id: Date.now(),
        name: form.name,
        type: form.type as ProviderType,
        apiKey: form.apiKey,
        baseUrl: form.baseUrl,
        enabled: true,
        createdAt,
      })
      ElMessage.success('提供商已新增')
    }

    dialogVisible.value = false
  } finally {
    submitting.value = false
  }
}

// ================================================================
// 删除（带确认框）
// ================================================================
const handleDelete = async (row: Provider) => {
  try {
    await confirm(
      `确定删除提供商「${row.name}」？\n删除后无法恢复，请谨慎操作。`,
      { title: '删除确认', type: 'warning' }
    )
    list.value = list.value.filter(p => p.id !== row.id)
    ElMessage.success('已删除')
  } catch {
    // 用户点取消，静默忽略
  }
}

// ================================================================
// 重置表单（dialog closed 后调用）
// ================================================================
const resetForm = () => {
  formRef.value?.clearValidate()
  Object.assign(form, initForm())
}
</script>

<style scoped>
/* 类型 tag 统一宽度，视觉对齐 */
.type-tag {
  min-width: 56px;
  text-align: center;
  font-weight: 500;
  letter-spacing: 0.02em;
}

/* URL 等宽显示 */
.url-text {
  font-family: var(--font-mono);
  font-size: 12.5px;
  color: var(--text-secondary);
}

/* 下拉选项内容 */
.type-option {
  display: flex;
  align-items: center;
}

.type-option-desc {
  font-size: 12px;
  color: var(--text-tertiary);
}

/* 操作按钮组：强制同行，不换行 */
.row-actions {
  display: flex;
  align-items: center;
  gap: 6px;
  flex-wrap: nowrap;
}

/* Base URL 下方提示文字 */
.field-tip {
  margin-top: 5px;
  font-size: 12px;
  color: var(--text-tertiary);
  line-height: 1.5;
}
</style>
