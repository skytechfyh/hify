import { createRouter, createWebHistory } from 'vue-router'
import LayoutView from '@/views/layout/LayoutView.vue'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    {
      path: '/',
      component: LayoutView,
      redirect: '/providers',
      children: [
        { path: 'providers', component: () => import('@/views/providers/ProviderList.vue'), meta: { title: '模型提供商' } },
        { path: 'agents',    component: () => import('@/views/agents/AgentList.vue'),       meta: { title: 'Agent 管理' } },
        { path: 'chat',      component: () => import('@/views/chat/ChatView.vue'),          meta: { title: '对话' } },
        { path: 'knowledge', component: () => import('@/views/knowledge/KnowledgeList.vue'), meta: { title: '知识库' } },
        { path: 'workflow',  component: () => import('@/views/workflow/WorkflowList.vue'),   meta: { title: '工作流' } },
        { path: 'mcp',       component: () => import('@/views/mcp/McpList.vue'),             meta: { title: 'MCP 工具' } },
      ]
    }
  ]
})

export default router
