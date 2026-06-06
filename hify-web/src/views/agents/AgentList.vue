<template>
  <PageLayout
    title="Agent 管理"
    description="创建和配置 AI Agent，为每个 Agent 选择模型、绑定工具和设置系统提示词"
  >
    <template #actions>
      <el-button type="primary">
        <el-icon style="margin-right: 4px;"><Plus /></el-icon>
        新建 Agent
      </el-button>
    </template>

    <div class="page-card--table">
      <el-table :data="agents" v-loading="loading" empty-text="暂无 Agent，点击「新建 Agent」开始创建">
        <el-table-column prop="name" label="Agent 名称" min-width="140" />
        <el-table-column prop="model" label="模型" min-width="160">
          <template #default="{ row }">
            <span class="model-name">{{ row.model }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="description" label="描述" min-width="200" show-overflow-tooltip />
        <el-table-column prop="enabled" label="状态" width="90">
          <template #default="{ row }">
            <el-tag :type="row.enabled ? 'success' : 'info'" size="small">
              {{ row.enabled ? '已启用' : '已禁用' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="160" fixed="right">
          <template #default>
            <el-button size="small" type="primary" plain>编辑</el-button>
            <el-button size="small">对话</el-button>
            <el-button size="small" type="danger" plain>删除</el-button>
          </template>
        </el-table-column>
      </el-table>
    </div>
  </PageLayout>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import PageLayout from '@/components/PageLayout.vue'

interface Agent {
  id: number
  name: string
  model: string
  description: string
  enabled: boolean
}

const loading = ref(false)
const agents = ref<Agent[]>([])

onMounted(() => {
  // TODO: 加载 Agent 列表
})
</script>
