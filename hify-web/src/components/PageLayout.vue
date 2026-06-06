<template>
  <div class="page-view">
    <!-- 页面标题区 -->
    <div class="page-head">
      <div class="page-head-left">
        <h2 class="page-title">{{ title }}</h2>
        <p v-if="description" class="page-desc">{{ description }}</p>
      </div>
      <div v-if="$slots.actions" class="page-head-right">
        <slot name="actions" />
      </div>
    </div>

    <!-- 页面内容区 -->
    <div class="page-body">
      <slot />
    </div>
  </div>
</template>

<script setup lang="ts">
defineProps<{
  title: string
  description?: string
}>()
</script>

<style scoped>
.page-view {
  display: flex;
  flex-direction: column;
  height: 100%;
}

/* 标题区：左侧 title + desc，右侧 actions */
.page-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  margin-bottom: 20px;
  gap: 16px;
}

.page-head-left {
  flex: 1;
  min-width: 0;
}

.page-title {
  margin: 0;
  font-size: 20px;
  font-weight: 700;
  color: var(--text-primary);
  letter-spacing: -0.02em;
  line-height: 1.3;
}

.page-desc {
  margin: 5px 0 0;
  font-size: 13.5px;
  color: var(--text-tertiary);
  line-height: 1.5;
}

/* 操作按钮区 */
.page-head-right {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-shrink: 0;
  padding-top: 2px;
}

.page-body {
  flex: 1;
  min-height: 0;
}
</style>
