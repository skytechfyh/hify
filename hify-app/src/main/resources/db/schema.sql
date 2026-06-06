-- =============================================================
-- Hify 业务表初始化 DDL
-- 执行前请确认已创建数据库：CREATE DATABASE hify DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
--
-- 规范遵循 CLAUDE.md：
--   · 主键 id BIGINT 自增，禁止 UUID
--   · 时间字段 DATETIME(3)（毫秒精度，message 同秒入库排序稳定）
--   · 逻辑删除 deleted TINYINT(1) DEFAULT 0，不物理删除
--   · 禁止 NULL，空值用 '' 或 0
--   · 枚举用 VARCHAR(32)，不用 MySQL ENUM
--   · 索引命名 idx_{表名}_{字段}，逻辑删除字段必须进组合索引
--   · 唯一约束用 UNIQUE INDEX，不只在代码层校验
--   · 禁止数据库级外键约束，引用完整性由应用层维护
-- =============================================================

-- -------------------------------------------------------------
-- 1. provider：模型提供商
--    type 枚举：OPENAI / CLAUDE / GEMINI / OLLAMA
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `provider` (
    `id`         BIGINT       NOT NULL AUTO_INCREMENT          COMMENT '主键',
    `name`       VARCHAR(64)  NOT NULL                         COMMENT '提供商名称（用户自定义，如"我的 OpenAI"）',
    `type`       VARCHAR(32)  NOT NULL                         COMMENT '提供商类型：OPENAI / CLAUDE / GEMINI / OLLAMA',
    `api_key`    VARCHAR(512) NOT NULL DEFAULT ''              COMMENT 'API Key（生产环境建议加密后存储）',
    `base_url`   VARCHAR(256) NOT NULL DEFAULT ''              COMMENT '自定义 Base URL，空时走各 SDK 默认值',
    `status`     VARCHAR(32)  NOT NULL DEFAULT 'ENABLED'       COMMENT '状态：ENABLED / DISABLED',
    `created_at` DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updated_at` DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    `deleted`    TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    -- name 全局唯一；逻辑删除后名称仍被占用，如需复用须改名
    UNIQUE INDEX `idx_provider_name` (`name`),
    INDEX `idx_provider_type_deleted`   (`type`,   `deleted`),
    INDEX `idx_provider_status_deleted` (`status`, `deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='模型提供商';


-- -------------------------------------------------------------
-- 2. model_config：提供商下的模型配置
--    type 枚举：CHAT / EMBEDDING
--    同一提供商下同一 model_id 不允许重复（含已删除）
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `model_config` (
    `id`             BIGINT       NOT NULL AUTO_INCREMENT    COMMENT '主键',
    `provider_id`    BIGINT       NOT NULL                   COMMENT '所属提供商 ID',
    `model_id`       VARCHAR(128) NOT NULL                   COMMENT '模型标识符，如 gpt-4o、claude-opus-4-8',
    `name`           VARCHAR(64)  NOT NULL                   COMMENT '模型显示名称',
    `type`           VARCHAR(32)  NOT NULL DEFAULT 'CHAT'    COMMENT '模型类型：CHAT / EMBEDDING',
    `context_length` INT          NOT NULL DEFAULT 0         COMMENT '上下文窗口长度（token 数），0 表示未知',
    `max_tokens`     INT          NOT NULL DEFAULT 0         COMMENT '单次最大输出 token 数，0 表示不限',
    `status`         VARCHAR(32)  NOT NULL DEFAULT 'ENABLED' COMMENT '状态：ENABLED / DISABLED',
    `created_at`     DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updated_at`     DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    `deleted`        TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    -- 同一 provider 下同一 model_id 唯一，防重复录入
    UNIQUE INDEX `idx_model_config_provider_model` (`provider_id`, `model_id`),
    INDEX `idx_model_config_provider_id_deleted` (`provider_id`, `deleted`),
    INDEX `idx_model_config_type_deleted`        (`type`,        `deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='模型配置';


-- -------------------------------------------------------------
-- 3. agent：AI Agent 配置
--    status 枚举：ENABLED / DISABLED
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `agent` (
    `id`              BIGINT        NOT NULL AUTO_INCREMENT    COMMENT '主键',
    `name`            VARCHAR(64)   NOT NULL                   COMMENT 'Agent 名称',
    `description`     VARCHAR(512)  NOT NULL DEFAULT ''        COMMENT 'Agent 用途描述',
    `provider_id`     BIGINT        NOT NULL                   COMMENT '使用的模型提供商 ID',
    `model_config_id` BIGINT        NOT NULL                   COMMENT '使用的模型配置 ID',
    `system_prompt`   TEXT          NOT NULL                   COMMENT '系统提示词',
    `temperature`     DECIMAL(3,2)  NOT NULL DEFAULT 0.70      COMMENT '生成温度，范围 0.00-2.00',
    `max_tokens`      INT           NOT NULL DEFAULT 2048      COMMENT '单轮最大输出 token 数',
    `max_tool_calls`  INT           NOT NULL DEFAULT 5         COMMENT '单轮工具调用次数上限，防止 Agent 无限循环',
    `status`          VARCHAR(32)   NOT NULL DEFAULT 'ENABLED' COMMENT '状态：ENABLED / DISABLED',
    `created_at`      DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updated_at`      DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    `deleted`         TINYINT(1)    NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    INDEX `idx_agent_provider_id_deleted`     (`provider_id`,     `deleted`),
    INDEX `idx_agent_model_config_id_deleted` (`model_config_id`, `deleted`),
    INDEX `idx_agent_status_deleted`          (`status`,          `deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='AI Agent 配置';


-- -------------------------------------------------------------
-- 4. mcp_server：MCP 服务配置
--    type 枚举：STDIO / SSE / HTTP
--    · STDIO 类型填 command + args + env
--    · SSE / HTTP 类型填 url
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `mcp_server` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT    COMMENT '主键',
    `name`        VARCHAR(64)  NOT NULL                   COMMENT 'MCP 服务名称',
    `description` VARCHAR(512) NOT NULL DEFAULT ''        COMMENT '服务用途描述',
    `type`        VARCHAR(32)  NOT NULL DEFAULT 'STDIO'   COMMENT '连接类型：STDIO / SSE / HTTP',
    `command`     VARCHAR(512) NOT NULL DEFAULT ''        COMMENT 'STDIO 启动命令，如 node、python',
    `args`        TEXT         NOT NULL                   COMMENT 'STDIO 启动参数（JSON Array），如 ["server.js"]',
    `env`         TEXT         NOT NULL                   COMMENT '进程环境变量（JSON Object），如 {"API_KEY":"..."}',
    `url`         VARCHAR(512) NOT NULL DEFAULT ''        COMMENT 'SSE / HTTP 连接地址',
    `status`      VARCHAR(32)  NOT NULL DEFAULT 'ENABLED' COMMENT '状态：ENABLED / DISABLED',
    `created_at`  DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updated_at`  DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    `deleted`     TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE INDEX `idx_mcp_server_name` (`name`),
    INDEX `idx_mcp_server_type_deleted`   (`type`,   `deleted`),
    INDEX `idx_mcp_server_status_deleted` (`status`, `deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='MCP 服务配置';


-- -------------------------------------------------------------
-- 5. agent_tool：Agent 与 MCP 服务的绑定关系（多对多）
--    多对多关联表，两个方向都建索引（CLAUDE.md 规范）
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `agent_tool` (
    `id`            BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键',
    `agent_id`      BIGINT      NOT NULL                COMMENT 'Agent ID',
    `mcp_server_id` BIGINT      NOT NULL                COMMENT 'MCP 服务 ID',
    `created_at`    DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updated_at`    DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    `deleted`       TINYINT(1)  NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    -- agent → mcp_server 方向：查某 Agent 绑了哪些工具
    INDEX `idx_agent_tool_agent_id_deleted`      (`agent_id`,      `deleted`),
    -- mcp_server → agent 方向：查某 MCP 服务被哪些 Agent 使用（删除 MCP 服务时级联检查）
    INDEX `idx_agent_tool_mcp_server_id_deleted` (`mcp_server_id`, `deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Agent 工具绑定关系';


-- -------------------------------------------------------------
-- 6. chat_session：对话会话
--    status 枚举：ACTIVE / ARCHIVED
--    user_id = 0 表示匿名（一期无 RBAC，user 表后续补充）
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `chat_session` (
    `id`         BIGINT       NOT NULL AUTO_INCREMENT     COMMENT '主键',
    `agent_id`   BIGINT       NOT NULL                    COMMENT '使用的 Agent ID',
    `user_id`    BIGINT       NOT NULL DEFAULT 0          COMMENT '发起用户 ID，0 表示匿名',
    `title`      VARCHAR(256) NOT NULL DEFAULT ''         COMMENT '会话标题，首条消息截取前 20 字自动生成',
    `status`     VARCHAR(32)  NOT NULL DEFAULT 'ACTIVE'   COMMENT '状态：ACTIVE / ARCHIVED',
    `created_at` DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updated_at` DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    `deleted`    TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    INDEX `idx_chat_session_agent_id_deleted` (`agent_id`, `deleted`),
    INDEX `idx_chat_session_user_id_deleted`  (`user_id`,  `deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='对话会话';


-- -------------------------------------------------------------
-- 7. chat_message：对话消息
--    增长最快的表（CLAUDE.md 特别标注），(session_id, created_at) 索引必须建
--    role 枚举：USER / ASSISTANT / SYSTEM / TOOL
--    · tool_calls：ASSISTANT 角色调用工具时，存储 LLM 返回的 tool_calls JSON Array
--    · tool_call_id：TOOL 角色时，对应本条消息所回应的 tool call ID
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `chat_message` (
    `id`           BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键',
    `session_id`   BIGINT      NOT NULL                COMMENT '所属会话 ID',
    `role`         VARCHAR(32) NOT NULL                COMMENT '角色：USER / ASSISTANT / SYSTEM / TOOL',
    `content`      TEXT        NOT NULL                 COMMENT '消息正文',
    `token_count`  INT         NOT NULL DEFAULT 0      COMMENT '本条消息 token 数（由应用层回填）',
    `tool_calls`   TEXT        NOT NULL                 COMMENT 'ASSISTANT 调用工具的请求列表（JSON Array），非工具调用时为空字符串',
    `tool_call_id` VARCHAR(128) NOT NULL DEFAULT ''    COMMENT 'TOOL 角色时对应的 tool_call.id，与上游 ASSISTANT 消息关联',
    `created_at`   DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updated_at`   DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    `deleted`      TINYINT(1)  NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    -- CLAUDE.md 明确要求此索引；session_id 等值在前，created_at 范围在后，deleted 加入组合索引
    INDEX `idx_chat_message_session_id_created_at_deleted` (`session_id`, `created_at`, `deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='对话消息';



CREATE TABLE demo_item
(
    id         BIGINT      NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(64) NOT NULL,
    status     INT         NOT NULL DEFAULT 0,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    deleted    TINYINT(1)  NOT NULL DEFAULT 0
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4;