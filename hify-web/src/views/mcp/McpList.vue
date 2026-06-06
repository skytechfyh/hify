<template>
  <PageLayout
    title="MCP 工具"
    description="管理 MCP 协议工具服务，Agent 可通过 MCP 调用外部能力和数据源"
  >
    <template #actions>
      <el-button>
        <el-icon style="margin-right: 4px;"><Refresh /></el-icon>
        刷新状态
      </el-button>
      <el-button type="primary">
        <el-icon style="margin-right: 4px;"><Plus /></el-icon>
        接入工具
      </el-button>
    </template>

    <div class="page-card--table">
      <el-table :data="mcpTools" v-loading="loading" empty-text="暂无 MCP 工具，点击「接入工具」添加">
        <el-table-column prop="name" label="工具名称" min-width="140" />
        <el-table-column prop="description" label="描述" min-width="180" show-overflow-tooltip />
        <el-table-column prop="serverUrl" label="Server URL" min-width="200">
          <template #default="{ row }">
            <span class="model-name">{{ row.serverUrl }}</span>
          </template>
        </el-table-column>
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
            <el-button size="small">测试</el-button>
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

interface McpTool {
  id: number
  name: string
  description: string
  serverUrl: string
  enabled: boolean
}

const loading = ref(false)
const mcpTools = ref<McpTool[]>([])

onMounted(() => {
  // TODO: 加载 MCP 工具列表
})
</script>
