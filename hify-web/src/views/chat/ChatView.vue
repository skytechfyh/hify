<template>
  <div class="chat-view">
    <!-- 左侧：会话列表 -->
    <aside class="chat-sidebar">
      <div class="chat-sidebar-header">
        <span class="chat-sidebar-title">对话列表</span>
        <el-button type="primary" size="small">
          <el-icon><Plus /></el-icon>
        </el-button>
      </div>
      <div class="chat-list">
        <div class="chat-empty">暂无对话</div>
      </div>
    </aside>

    <!-- 右侧：对话区域 -->
    <div class="chat-main">
      <div class="chat-empty-state">
        <el-icon class="chat-empty-icon"><ChatDotRound /></el-icon>
        <p class="chat-empty-title">开始一段对话</p>
        <p class="chat-empty-desc">从左侧选择会话，或点击「新建对话」与 Agent 交互</p>
        <el-button type="primary" style="margin-top: 16px;">
          <el-icon style="margin-right: 4px;"><Plus /></el-icon>
          新建对话
        </el-button>
      </div>
    </div>
  </div>
</template>

<style scoped>
.chat-view {
  display: flex;
  height: 100%;
  gap: 0;
  overflow: hidden;
}

/* 左侧会话列表 */
.chat-sidebar {
  width: 240px;
  flex-shrink: 0;
  background: var(--bg-surface);
  border-radius: var(--radius-lg);
  border: 1px solid var(--border-color);
  box-shadow: var(--shadow-card);
  display: flex;
  flex-direction: column;
  overflow: hidden;
  margin-right: 16px;
}

.chat-sidebar-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 16px;
  border-bottom: 1px solid var(--border-color);
  flex-shrink: 0;
}

.chat-sidebar-title {
  font-size: 14px;
  font-weight: 600;
  color: var(--text-primary);
}

.chat-list {
  flex: 1;
  overflow-y: auto;
  padding: 8px;
}

.chat-empty {
  padding: 24px 16px;
  text-align: center;
  color: var(--text-tertiary);
  font-size: 13px;
}

/* 右侧对话区域 */
.chat-main {
  flex: 1;
  background: var(--bg-surface);
  border-radius: var(--radius-lg);
  border: 1px solid var(--border-color);
  box-shadow: var(--shadow-card);
  display: flex;
  align-items: center;
  justify-content: center;
  overflow: hidden;
}

.chat-empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
  padding: 40px;
}

.chat-empty-icon {
  font-size: 48px;
  color: var(--color-slate-300);
  margin-bottom: 16px;
}

.chat-empty-title {
  margin: 0 0 6px;
  font-size: 16px;
  font-weight: 600;
  color: var(--text-secondary);
}

.chat-empty-desc {
  margin: 0;
  font-size: 13.5px;
  color: var(--text-tertiary);
  max-width: 280px;
  line-height: 1.6;
}
</style>
