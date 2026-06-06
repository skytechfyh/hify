<template>
  <PageLayout
    title="工作流"
    description="编排和管理 AI 工作流，通过 JSON 配置定义线性或条件分支的执行逻辑"
  >
    <template #actions>
      <el-button type="primary">
        <el-icon style="margin-right: 4px;"><Plus /></el-icon>
        新建工作流
      </el-button>
    </template>

    <div class="page-card--table">
      <el-table :data="workflows" v-loading="loading" empty-text="暂无工作流，点击「新建工作流」开始创建">
        <el-table-column prop="name" label="工作流名称" min-width="160" />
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
            <el-button size="small">运行</el-button>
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

interface Workflow {
  id: number
  name: string
  description: string
  enabled: boolean
}

const loading = ref(false)
const workflows = ref<Workflow[]>([])

onMounted(() => {
  // TODO: 加载工作流列表
})
</script>
