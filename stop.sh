#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC}  $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# graceful_stop <pid_file> <label> <timeout_seconds>
#   SIGTERM → 等待 → 超时则 SIGKILL
graceful_stop() {
  local pid_file=$1
  local label=$2
  local timeout=$3

  if [[ ! -f "$pid_file" ]]; then
    warn "${label}：未找到 PID 文件（${pid_file}），跳过"
    return 0
  fi

  local pid
  pid=$(cat "$pid_file")

  if ! kill -0 "$pid" 2>/dev/null; then
    warn "${label}：进程 ${pid} 已不存在，清理 PID 文件"
    rm -f "$pid_file"
    return 0
  fi

  info "${label}：发送 SIGTERM（PID ${pid}）..."
  kill -TERM "$pid" 2>/dev/null || true

  local elapsed=0
  while kill -0 "$pid" 2>/dev/null; do
    if [[ $elapsed -ge $timeout ]]; then
      warn "${label}：${timeout}s 内未退出，发送 SIGKILL..."
      kill -KILL "$pid" 2>/dev/null || true
      # 等待内核回收，确保端口释放
      sleep 1
      break
    fi
    sleep 1
    elapsed=$((elapsed + 1))
  done

  rm -f "$pid_file"
  info "${label}：已停止"
}

# 先停前端，再停后端
graceful_stop hify-web.pid "前端（npm run dev）"   10
graceful_stop hify-app.pid "后端（Spring Boot）"   15

info "所有服务已停止"
