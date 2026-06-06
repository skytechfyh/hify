<template>
  <div class="hify-layout" :class="{ 'is-collapsed': isCollapsed }">

    <!-- ===================== 侧边栏 ===================== -->
    <aside class="hify-sidebar">

      <!-- 顶部光晕装饰 -->
      <div class="sidebar-glow" aria-hidden="true" />

      <!-- Logo 区域 -->
      <div class="sidebar-logo">
        <div class="logo-mark">H</div>
        <div class="logo-info">
          <span class="logo-brand">Hify</span>
          <span class="logo-tagline">AI Agent Platform</span>
        </div>
      </div>

      <div class="sidebar-sep" />

      <!-- 导航菜单 -->
      <nav class="sidebar-nav" aria-label="主导航">
        <el-tooltip
          v-for="item in menuItems"
          :key="item.path"
          :content="item.label"
          placement="right"
          :disabled="!isCollapsed"
          :show-after="300"
          :hide-after="0"
          effect="dark"
        >
          <router-link
            :to="item.path"
            class="nav-item"
            exact-active-class="is-active"
          >
            <span class="nav-icon">
              <el-icon><component :is="item.icon" /></el-icon>
            </span>
            <span class="nav-text">{{ item.label }}</span>
          </router-link>
        </el-tooltip>
      </nav>

      <div class="sidebar-spacer" />

      <!-- 底部：版本号 + 折叠按钮 -->
      <div class="sidebar-footer">
        <span class="version-tag">v0.1.0</span>
        <button
          class="collapse-btn"
          @click="isCollapsed = !isCollapsed"
          :title="isCollapsed ? '展开侧边栏' : '收起侧边栏'"
          aria-label="切换侧边栏"
        >
          <el-icon class="collapse-icon" :class="{ 'is-collapsed': isCollapsed }">
            <ArrowLeft />
          </el-icon>
        </button>
      </div>
    </aside>

    <!-- ===================== 主区域 ===================== -->
    <div class="hify-main">
      <!-- 顶栏：面包屑 + 用户信息 -->
      <header class="hify-header">
        <el-breadcrumb class="header-breadcrumb" separator="/">
          <el-breadcrumb-item>Hify</el-breadcrumb-item>
          <el-breadcrumb-item>{{ route.meta.title }}</el-breadcrumb-item>
        </el-breadcrumb>

        <div class="header-actions">
          <div class="header-user">
            <div class="user-avatar">A</div>
            <span class="user-name">管理员</span>
            <el-icon class="user-chevron"><ArrowDown /></el-icon>
          </div>
        </div>
      </header>

      <!-- 内容区 -->
      <main class="hify-content">
        <router-view />
      </main>
    </div>

  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRoute } from 'vue-router'

const route = useRoute()
const isCollapsed = ref(false)

const menuItems = [
  { path: '/providers', label: '模型提供商', icon: 'Setting'      },
  { path: '/agents',    label: 'Agent 管理', icon: 'User'          },
  { path: '/chat',      label: '对话',       icon: 'ChatDotRound'  },
  { path: '/knowledge', label: '知识库',     icon: 'Reading'       },
  { path: '/workflow',  label: '工作流',     icon: 'Share'         },
  { path: '/mcp',       label: 'MCP 工具',   icon: 'Tools'         },
]
</script>

<style scoped>
/* ============================================================
   顶层布局
   ============================================================ */
.hify-layout {
  display: flex;
  height: 100vh;
  overflow: hidden;
  background: var(--bg-app);
}

/* ============================================================
   侧边栏
   ============================================================ */
.hify-sidebar {
  width: 220px;
  background: var(--color-bg-dark);
  display: flex;
  flex-direction: column;
  flex-shrink: 0;
  overflow: hidden;
  position: relative;
  /* 宽度折叠动画 */
  transition: width 260ms cubic-bezier(0.4, 0, 0.2, 1);
}

.hify-layout.is-collapsed .hify-sidebar {
  width: 64px;
}

/* 顶部紫色辉光：科技感点缀，不抢眼 */
.sidebar-glow {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 220px;
  background: radial-gradient(ellipse 80% 60% at 50% 0%,
    rgba(99, 102, 241, 0.15) 0%,
    transparent 70%
  );
  pointer-events: none;
  z-index: 0;
}

/* ============================================================
   Logo
   ============================================================ */
.sidebar-logo {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 0 14px;
  height: 60px;
  flex-shrink: 0;
  position: relative;
  z-index: 1;
}

/* 品牌图标块：渐变背景 + 微发光 */
.logo-mark {
  width: 34px;
  height: 34px;
  background: linear-gradient(135deg, #6366F1 0%, #8B5CF6 100%);
  border-radius: 9px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 17px;
  font-weight: 800;
  color: #fff;
  flex-shrink: 0;
  box-shadow: 0 2px 10px rgba(99, 102, 241, 0.45),
              0 0 0 1px rgba(99, 102, 241, 0.3);
  letter-spacing: -0.02em;
  font-family: var(--font-sans);
}

/* 文字区：折叠时淡出 */
.logo-info {
  display: flex;
  flex-direction: column;
  min-width: 0;
  opacity: 1;
  transform: translateX(0);
  transition: opacity 150ms ease, transform 150ms ease;
}

.hify-layout.is-collapsed .logo-info {
  opacity: 0;
  transform: translateX(-6px);
  pointer-events: none;
}

/* "Hify" 渐变文字 */
.logo-brand {
  font-size: 18px;
  font-weight: 700;
  line-height: 1.2;
  letter-spacing: -0.02em;
  background: linear-gradient(90deg, #06B6D4 0%, #818CF8 60%, #A78BFA 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  white-space: nowrap;
}

/* "AI Agent Platform" 副标题 */
.logo-tagline {
  font-size: 10px;
  font-weight: 500;
  color: rgba(255, 255, 255, 0.30);
  letter-spacing: 0.08em;
  text-transform: uppercase;
  white-space: nowrap;
  margin-top: 2px;
}

/* ============================================================
   分隔线
   ============================================================ */
.sidebar-sep {
  height: 1px;
  margin: 0 12px;
  background: rgba(255, 255, 255, 0.07);
  flex-shrink: 0;
  position: relative;
  z-index: 1;
}

/* ============================================================
   导航菜单
   ============================================================ */
.sidebar-nav {
  flex: 1;
  padding: 10px 8px;
  display: flex;
  flex-direction: column;
  gap: 1px;
  overflow-y: auto;
  overflow-x: hidden;
  position: relative;
  z-index: 1;
  /* 隐藏滚动条 */
  scrollbar-width: none;
}
.sidebar-nav::-webkit-scrollbar { width: 0; }

/* 菜单项 */
.nav-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 0 10px;
  height: 40px;
  border-radius: 7px;
  color: rgba(255, 255, 255, 0.55);
  text-decoration: none;
  font-size: 13.5px;
  font-weight: 500;
  white-space: nowrap;
  position: relative;
  overflow: hidden;
  /* 颜色过渡 */
  transition: background-color 140ms ease, color 140ms ease;
}

/* 图标 */
.nav-icon {
  width: 18px;
  height: 18px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  font-size: 16px;
  transition: color 140ms ease;
}

/* 文字标签：折叠时淡出 */
.nav-text {
  opacity: 1;
  transition: opacity 140ms ease;
  overflow: hidden;
  line-height: 1;
  flex: 1;
  min-width: 0;
}

.hify-layout.is-collapsed .nav-text {
  opacity: 0;
  pointer-events: none;
}

/* Hover：背景微亮（10% 白色） */
.nav-item:hover {
  background-color: rgba(255, 255, 255, 0.08);
  color: rgba(255, 255, 255, 0.88);
}

/* 激活态：左侧 3px 竖线 + 背景微亮 */
.nav-item.is-active {
  background-color: rgba(99, 102, 241, 0.15);
  color: #ffffff;
}

.nav-item.is-active::before {
  content: '';
  position: absolute;
  left: 0;
  top: 50%;
  transform: translateY(-50%);
  width: 3px;
  height: 22px;
  background: linear-gradient(180deg, #6366F1 0%, #8B5CF6 100%);
  border-radius: 0 3px 3px 0;
}

.nav-item.is-active .nav-icon {
  color: #818CF8;
}

/* ============================================================
   侧边栏底部
   ============================================================ */
.sidebar-spacer {
  flex: 1;
  min-height: 0;
}

.sidebar-footer {
  height: 52px;
  padding: 0 8px 0 14px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  border-top: 1px solid rgba(255, 255, 255, 0.07);
  flex-shrink: 0;
  position: relative;
  z-index: 1;
  /* 折叠时居中对齐按钮 */
  transition: padding 260ms cubic-bezier(0.4, 0, 0.2, 1);
}

.hify-layout.is-collapsed .sidebar-footer {
  padding: 0 8px;
  justify-content: center;
}

/* 版本号 */
.version-tag {
  font-size: 11px;
  color: rgba(255, 255, 255, 0.22);
  font-family: var(--font-mono);
  letter-spacing: 0.05em;
  opacity: 1;
  transform: translateX(0);
  transition: opacity 150ms ease, transform 150ms ease;
  white-space: nowrap;
}

.hify-layout.is-collapsed .version-tag {
  opacity: 0;
  transform: translateX(-6px);
  pointer-events: none;
}

/* 折叠 / 展开按钮 */
.collapse-btn {
  width: 30px;
  height: 30px;
  border-radius: 7px;
  border: 1px solid rgba(255, 255, 255, 0.10);
  background: rgba(255, 255, 255, 0.04);
  color: rgba(255, 255, 255, 0.35);
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  flex-shrink: 0;
  transition: background 140ms ease, color 140ms ease, border-color 140ms ease;
  outline: none;
  padding: 0;
}

.collapse-btn:hover {
  background: rgba(255, 255, 255, 0.10);
  color: rgba(255, 255, 255, 0.80);
  border-color: rgba(255, 255, 255, 0.18);
}

.collapse-btn:focus-visible {
  outline: 2px solid rgba(99, 102, 241, 0.5);
  outline-offset: 2px;
}

/* 箭头图标：折叠时旋转 180° */
.collapse-icon {
  font-size: 14px;
  transition: transform 260ms cubic-bezier(0.4, 0, 0.2, 1);
}

.collapse-icon.is-collapsed {
  transform: rotate(180deg);
}

/* ============================================================
   主内容区
   ============================================================ */
.hify-main {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  min-width: 0;
  background: var(--color-bg-secondary);
}

/* 顶栏 */
.hify-header {
  height: 54px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 24px;
  background: var(--bg-surface);
  border-bottom: 1px solid var(--border-color);
  box-shadow: 0 1px 0 rgba(0, 0, 0, 0.05);
  flex-shrink: 0;
  position: relative;
  z-index: 10;
}

/* 面包屑 */
.header-breadcrumb :deep(.el-breadcrumb__item .el-breadcrumb__inner) {
  color: var(--text-tertiary);
  font-size: 13px;
  font-weight: 400;
  transition: color var(--transition-fast);
}

.header-breadcrumb :deep(.el-breadcrumb__item:last-child .el-breadcrumb__inner) {
  color: var(--text-secondary);
  font-weight: 500;
}

.header-breadcrumb :deep(.el-breadcrumb__separator) {
  color: var(--color-slate-300);
  font-weight: 400;
}

/* 右侧操作区 */
.header-actions {
  display: flex;
  align-items: center;
  gap: 12px;
}

/* 用户信息 */
.header-user {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 4px 8px 4px 4px;
  border-radius: var(--radius-full);
  cursor: pointer;
  transition: background-color var(--transition-fast);
}

.header-user:hover {
  background-color: var(--bg-elevated);
}

.user-avatar {
  width: 28px;
  height: 28px;
  border-radius: 50%;
  background: var(--gradient-primary);
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: 600;
  flex-shrink: 0;
  box-shadow: 0 1px 4px rgba(99, 102, 241, 0.3);
}

.user-name {
  font-size: 13px;
  font-weight: 500;
  color: var(--text-secondary);
  white-space: nowrap;
}

.user-chevron {
  font-size: 12px;
  color: var(--text-tertiary);
}

/* 内容区 */
.hify-content {
  flex: 1;
  overflow-y: auto;
  padding: 24px;
}
</style>
