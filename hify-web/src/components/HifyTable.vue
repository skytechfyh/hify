<template>
  <div class="hify-table">
    <!-- 可选工具栏：搜索 / 筛选等 -->
    <div v-if="$slots.toolbar" class="hify-table__toolbar">
      <slot name="toolbar" />
    </div>

    <!-- 表格主体 -->
    <el-table
      :data="data"
      v-loading="loading"
      :empty-text="emptyText"
      :row-key="rowKey"
      style="width: 100%"
    >
      <slot />
    </el-table>
  </div>
</template>

<script setup lang="ts">
withDefaults(
  defineProps<{
    data?: any[]
    loading?: boolean
    emptyText?: string
    rowKey?: string
  }>(),
  {
    data: () => [],
    loading: false,
    emptyText: '暂无数据',
  }
)
</script>

<style scoped>
/* 卡片容器 */
.hify-table {
  background: var(--bg-surface);
  border-radius: var(--radius-lg);
  border: 1px solid var(--border-color);
  box-shadow: var(--shadow-card);
  overflow: hidden;
}

/* 工具栏区域 */
.hify-table__toolbar {
  padding: 12px 16px;
  border-bottom: 1px solid var(--border-color);
  display: flex;
  align-items: center;
  gap: 10px;
  background: var(--bg-surface);
}

/* 取消 el-table 自身的 shadow/border，由外层卡片统一提供 */
.hify-table :deep(.el-table) {
  box-shadow: none !important;
  border: none !important;
  border-radius: 0 !important;
}

/* 表头样式统一 */
.hify-table :deep(th.el-table__cell) {
  background-color: var(--bg-elevated);
  color: var(--text-secondary);
  font-weight: 600;
  font-size: 12px;
  text-transform: uppercase;
  letter-spacing: 0.04em;
  border-bottom: 1px solid var(--border-color);
  padding: 12px 16px;
}

/* 行内容 */
.hify-table :deep(td.el-table__cell) {
  border-bottom: 1px solid var(--bg-elevated);
  padding: 12px 12px;
  color: var(--text-primary);
  font-size: 13.5px;
}

/* hover 行 */
.hify-table :deep(.el-table__body tr:hover > td.el-table__cell) {
  background-color: var(--color-primary-50) !important;
}

/* 空状态 */
.hify-table :deep(.el-table__empty-text) {
  color: var(--text-tertiary);
  font-size: 13.5px;
}
</style>
