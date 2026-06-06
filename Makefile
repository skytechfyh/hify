VERSION   := 1.0.0-SNAPSHOT
APP_NAME  := hify
DIST_DIR  := dist
PACKAGE   := $(APP_NAME)-$(VERSION).tar.gz

BACKEND_JAR := hify-app/target/hify-app-$(VERSION).jar
FRONTEND_DIST := hify-web/dist

.PHONY: start stop restart build build-backend build-frontend \
        clean clean-backend clean-frontend package help

# ── 默认目标 ──────────────────────────────────────────────────────────────────
help:
	@echo "Usage: make <target>"
	@echo ""
	@echo "  start          启动前后端服务"
	@echo "  stop           停止前后端服务"
	@echo "  restart        重启前后端服务"
	@echo "  build          构建后端 + 前端"
	@echo "  clean          清理所有构建产物"
	@echo "  package        打包为可分发的 $(PACKAGE)"
	@echo ""

# ── 启停 ──────────────────────────────────────────────────────────────────────
start:
	@bash start.sh

stop:
	@bash stop.sh

restart: stop start

# ── 构建 ──────────────────────────────────────────────────────────────────────
build: build-backend build-frontend

build-backend:
	@echo "[backend] mvn clean package -DskipTests"
	@mvn clean package -DskipTests -q
	@echo "[backend] 构建完成：$(BACKEND_JAR)"

build-frontend:
	@echo "[frontend] npm run build"
	@cd hify-web && npm run build
	@echo "[frontend] 构建完成：$(FRONTEND_DIST)"

# ── 清理 ──────────────────────────────────────────────────────────────────────
clean: clean-backend clean-frontend
	@rm -rf $(DIST_DIR) $(PACKAGE)
	@echo "[clean] 完成"

clean-backend:
	@mvn clean -q
	@echo "[clean] 后端构建产物已清理"

clean-frontend:
	@rm -rf hify-web/dist
	@echo "[clean] 前端构建产物已清理"

# ── 打包 ──────────────────────────────────────────────────────────────────────
package: build
	@echo "[package] 打包 $(PACKAGE)..."
	@rm -rf $(DIST_DIR)
	@mkdir -p $(DIST_DIR)/$(APP_NAME)

	@# 后端 jar
	@cp $(BACKEND_JAR) $(DIST_DIR)/$(APP_NAME)/

	@# 前端静态资源
	@cp -r $(FRONTEND_DIST) $(DIST_DIR)/$(APP_NAME)/web

	@# 配置与脚本
	@cp hify-app/src/main/resources/application.yml $(DIST_DIR)/$(APP_NAME)/
	@cp start.sh stop.sh $(DIST_DIR)/$(APP_NAME)/
	@chmod +x $(DIST_DIR)/$(APP_NAME)/start.sh $(DIST_DIR)/$(APP_NAME)/stop.sh

	@# 生成 .env 示例（不含真实密码）
	@printf '# 复制此文件为 .env 并填写实际值\n' > $(DIST_DIR)/$(APP_NAME)/.env.example
	@printf 'MYSQL_HOST=localhost\nMYSQL_PORT=3306\nMYSQL_DATABASE=hify\n' >> $(DIST_DIR)/$(APP_NAME)/.env.example
	@printf 'MYSQL_USERNAME=root\nMYSQL_PASSWORD=\n' >> $(DIST_DIR)/$(APP_NAME)/.env.example
	@printf 'REDIS_HOST=localhost\nREDIS_PORT=6379\nREDIS_PASSWORD=\n' >> $(DIST_DIR)/$(APP_NAME)/.env.example
	@printf 'POSTGRES_HOST=localhost\nPOSTGRES_PORT=5432\nPOSTGRES_DATABASE=hify\n' >> $(DIST_DIR)/$(APP_NAME)/.env.example
	@printf 'POSTGRES_USERNAME=postgres\nPOSTGRES_PASSWORD=\n' >> $(DIST_DIR)/$(APP_NAME)/.env.example

	@tar -czf $(PACKAGE) -C $(DIST_DIR) $(APP_NAME)
	@rm -rf $(DIST_DIR)
	@echo "[package] 完成：$(PACKAGE)"
