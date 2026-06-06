#!/usr/bin/env bash
set -euo pipefail

# ── 颜色输出 ──────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC}  $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; }

# ── 固定在脚本所在目录执行 ───────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# ── 加载 .env ─────────────────────────────────────────────────────────────────
if [[ -f .env ]]; then
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ "$line" =~ ^[[:space:]]*# ]] && continue
    [[ -z "${line// }" ]] && continue
    key="${line%%=*}"
    value="${line#*=}"
    [[ -n "$key" ]] && export "$key=$value"
  done < .env
fi

MYSQL_HOST="${MYSQL_HOST:-localhost}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
REDIS_HOST="${REDIS_HOST:-localhost}"
REDIS_PORT="${REDIS_PORT:-6379}"
BACKEND_PORT=8080
HEALTH_URL="http://localhost:${BACKEND_PORT}/api/v1/health"
BACKEND_LOG="hify-app.log"
BACKEND_PID=""
FRONTEND_PID=""

# ── 启动异常时清理进程和 PID 文件 ────────────────────────────────────────────
cleanup() {
  if [[ -n "$FRONTEND_PID" ]] && kill -0 "$FRONTEND_PID" 2>/dev/null; then
    warn "停止前端进程 (PID: $FRONTEND_PID)..."
    kill "$FRONTEND_PID" 2>/dev/null || true
  fi
  if [[ -n "$BACKEND_PID" ]] && kill -0 "$BACKEND_PID" 2>/dev/null; then
    warn "停止后端进程 (PID: $BACKEND_PID)..."
    kill "$BACKEND_PID" 2>/dev/null || true
  fi
  rm -f "$SCRIPT_DIR/hify-app.pid" "$SCRIPT_DIR/hify-web.pid"
}
trap cleanup EXIT

# ── TCP 连通性检测（bash /dev/tcp 内建，无需外部工具）──────────────────────
check_tcp() {
  local host=$1 port=$2
  timeout 3 bash -c "echo >/dev/tcp/${host}/${port}" 2>/dev/null
}

# ── 1. 检查 MySQL ─────────────────────────────────────────────────────────────
info "检查 MySQL（${MYSQL_HOST}:${MYSQL_PORT}）..."
if ! check_tcp "$MYSQL_HOST" "$MYSQL_PORT"; then
  error "MySQL 不可达（${MYSQL_HOST}:${MYSQL_PORT}），请确认服务已启动"
  exit 1
fi
info "MySQL 可用"

# ── 2. 检查 Redis ─────────────────────────────────────────────────────────────
info "检查 Redis（${REDIS_HOST}:${REDIS_PORT}）..."
if ! check_tcp "$REDIS_HOST" "$REDIS_PORT"; then
  error "Redis 不可达（${REDIS_HOST}:${REDIS_PORT}），请确认服务已启动"
  exit 1
fi
info "Redis 可用"

# ── 3. 构建后端 ───────────────────────────────────────────────────────────────
info "构建后端（mvn clean package -DskipTests）..."
if ! mvn clean package -DskipTests -q; then
  error "Maven 构建失败"
  exit 1
fi

BACKEND_JAR=$(find hify-app/target -name "hify-app-*.jar" ! -name "*-sources.jar" 2>/dev/null | head -1)
if [[ -z "$BACKEND_JAR" ]]; then
  error "找不到 jar 文件：hify-app/target/hify-app-*.jar"
  exit 1
fi
info "构建完成：$BACKEND_JAR"

# ── 4. 后台启动后端 ───────────────────────────────────────────────────────────
info "启动后端，日志写入 ${BACKEND_LOG}..."
java -Xmx512m -jar "$BACKEND_JAR" > "$BACKEND_LOG" 2>&1 &
BACKEND_PID=$!
echo "$BACKEND_PID" > "$SCRIPT_DIR/hify-app.pid"
info "后端 PID：${BACKEND_PID}"

# ── 5. 轮询健康检查 ───────────────────────────────────────────────────────────
info "等待后端就绪（最多 60s）..."
MAX_WAIT=60
elapsed=0
while true; do
  if ! kill -0 "$BACKEND_PID" 2>/dev/null; then
    error "后端进程已意外退出，查看 ${BACKEND_LOG} 了解详情"
    exit 1
  fi

  code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 3 "$HEALTH_URL" 2>/dev/null || true)
  if [[ "$code" == "200" ]]; then
    info "后端就绪"
    break
  fi

  if [[ $elapsed -ge $MAX_WAIT ]]; then
    error "后端在 ${MAX_WAIT}s 内未就绪，查看 ${BACKEND_LOG} 了解详情"
    exit 1
  fi

  sleep 2
  elapsed=$((elapsed + 2))
done

# ── 6. 启动前端开发服务器 ─────────────────────────────────────────────────────
cd hify-web
if [[ ! -d node_modules ]]; then
  info "安装前端依赖..."
  if ! npm install; then
    error "npm install 失败"
    exit 1
  fi
fi

info "启动前端开发服务器（运行 stop.sh 或 Ctrl+C 停止所有服务）..."
npm run dev &
FRONTEND_PID=$!
echo "$FRONTEND_PID" > "$SCRIPT_DIR/hify-web.pid"
info "前端 PID：${FRONTEND_PID}"

wait "$FRONTEND_PID" || true
