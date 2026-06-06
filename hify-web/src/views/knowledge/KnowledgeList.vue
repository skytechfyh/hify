<template>
  <PageLayout
    title="知识库"
    description="管理文档和知识库，为 Agent 提供 RAG 检索能力（当前支持 TXT 格式）"
  >
    <template #actions>
      <el-button type="primary">
        <el-icon style="margin-right: 4px;"><Plus /></el-icon>
        新建知识库
      </el-button>
    </template>

    <div class="page-card--table">
      <el-table :data="knowledgeBases" v-loading="loading" empty-text="暂无知识库，点击「新建知识库」开始创建">
        <el-table-column prop="name" label="知识库名称" min-width="160" />
        <el-table-column prop="description" label="描述" min-width="200" show-overflow-tooltip />
        <el-table-column prop="documentCount" label="文档数" width="90" align="center">
          <template #default="{ row }">
            <span class="count-badge">{{ row.documentCount }}</span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="160" fixed="right">
          <template #default>
            <el-button size="small" type="primary" plain>管理文档</el-button>
            <el-button size="small">编辑</el-button>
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

interface KnowledgeBase {
  id: number
  name: string
  description: string
  documentCount: number
}

const loading = ref(false)
const knowledgeBases = ref<KnowledgeBase[]>([])

onMounted(() => {
  // TODO: 加载知识库列表
})
</script>

<style scoped>
.count-badge {
  font-family: var(--font-mono);
  font-size: 13px;
  font-weight: 600;
  color: var(--text-secondary);
}
</style>
