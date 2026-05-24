# CLAUDE.md

本文件为 Claude Code 在本仓库工作时提供项目指引。

## 项目概述

Hify 是一个简版的 AI Agent 开发平台(参考 Dify),可本地部署,面向团队内部小规模使用(20-50 人同时在线)。

### 做什么

- 多模型提供商管理(OpenAI、Claude、Gemini、Ollama)
- Agent 创建与配置(选模型、绑工具、设系统提示词)
- 对话引擎(流式响应、多轮对话、上下文管理)
- 知识库 + RAG(一期只支持 TXT 文档,固定长度分块)
- 简版工作流(JSON 配置,线性 + 条件分支,不做可视化拖拽)
- MCP 工具接入(Agent 可通过 MCP 协议调用外部工具)
- 管理控制台(模型管理、Agent 配置、对话界面)

### 不做什么

- 不做可视化工作流拖拽编排
- 不做多租户隔离与角色权限体系(user 表仍会建立,仅用于对话归属,无 RBAC)
- 不做对外 API(供外部系统调用的接口,后期再考虑)
- 不做插件市场、计费系统
- 不做文本生成应用、WebApp 发布、嵌入组件
- 不做标注与微调

### 技术栈

- 后端:Java 21(LLM 调用线程池用虚拟线程,SSE/阻塞 IO 场景红利明显)+ Spring Boot 3.x + MyBatis-Plus
- 数据存储:MySQL 8.x(业务数据,含 `knowledge_base` / `document` / `document_chunk` 元数据)+ PostgreSQL + pgvector(仅存向量)+ Redis 7.x(缓存)
- 前端:Vue 3 + TypeScript + Vite + Element Plus
- 容器化:Docker;开发用 Compose,生产用 K8s

### 部署架构

生产环境:K8s
- 前端:Nginx 容器,托管静态资源 + API 反向代理;SSE 路径必须 `proxy_buffering off` 且 `proxy_read_timeout ≥180s`(nginx 默认 60s 会主动断流)
- 后端:Spring Boot,K8s Deployment,一期单副本
- MySQL / PostgreSQL+pgvector / Redis 三者作为外部服务部署,不进 K8s 集群内 StatefulSet(简化备份/升级路径)
- LLM API Key、DB 密码统一走 K8s Secret 注入,不进镜像

本地开发:`java -jar` + `npm run dev`,提供 `start.sh` 一键启动。

### 部署与运维预期

- 目标 20-50 人同时在线,峰值聚合 QPS 约 3-5;真正的负载指标是并发 SSE 长连接数与上游 LLM 延迟,不是请求速率
- JVM 设 `-Xmx512m` 限制堆;容器 `mem_limit` 设 1GB,为堆外内存(Netty Direct Buffer 等)留余量 —— 二者配合才能避免 OOM Kill
- 监控:起步 Actuator + 日志,后期 Prometheus + Grafana
- 运维安全要点:Token 成本硬上限(单请求 Token 上限、Agent 工具调用次数上限、每用户日预算);数据卷定时备份;容器日志轮转;LLM API Key 经 K8s Secret 注入,不进镜像
- 缓存策略与数据库规范见下方 ## 架构设计

## 架构设计

### 应用架构

模块化单体:一个 Spring Boot 应用,用 Maven 多模块组织。

模块划分:
- hify-app:启动模块(Spring Boot 主类),聚合装配各功能模块
- hify-provider:模型提供商管理
- hify-agent:Agent 管理与配置
- hify-chat:对话引擎
- hify-mcp:MCP 工具管理与调用
- hify-workflow:工作流编排与执行
- hify-knowledge:知识库与 RAG
- hify-common:公共模块(工具类、常量、异常、Result 包装、基础配置)

前端 hify-web 与部署配置 deploy 是独立目录,不是 Maven 模块,不写入父 pom 的 `<modules>`。

依赖原则:
- 单向依赖,不可循环。依赖只能从上层指向下层:hify-app → hify-chat →(hify-agent / hify-workflow / hify-knowledge)→(hify-provider / hify-mcp)→ hify-common
- 共用逻辑下沉 hify-common;hify-common 不依赖任何功能模块
- 新增模块间依赖前,先确认不破坏上述方向
- hify-app 主类置于根包 `com.hify`,使组件扫描覆盖全部模块;Mapper 扫描用 `@MapperScan("com.hify.**.mapper")`

### 代码组织

每个业务模块统一结构:controller / service / mapper / entity / dto / config

分层规则:
- Controller 只做参数校验和调用 Service,不写业务逻辑
- Service 处理所有业务逻辑,包括事务管理
- 跨模块调用走 Service 接口,不直接引用其他模块的 Mapper 或 Entity
- Entity 不直接返回给前端,用 DTO 做转换

### 外部调用处理

- LLM 调用使用独立线程池,与业务请求隔离;流式响应用 SseEmitter + 该独立线程池,不引入 WebFlux
- 容错用 Resilience4j:每个提供商独立熔断器,互不影响;4xx 客户端错误(密钥错、请求格式错)不计入熔断
- 每个提供商设并发上限并做信号量隔离;Ollama 为本地服务,受单机 GPU 限制,上限尤其要小
- 超时分层,不用单一总超时:同步调用 60s、连通性测试 10s;流式调用除总时长上限(SseEmitter 120s)外,还需首 token 超时与流间隙空闲超时
- 重试按异常类型区分:网络抖动重试、限流(429)退避重试、认证失败不重试
- 重试只在首 token 返回前安全;已开始流式输出后,中途失败不重试,保留已输出内容并发送错误事件
- 客户端断开 SSE 连接时,立即中断对上游 LLM 的调用,停止 token 计费

### 缓存策略

- Provider / Agent 配置:Redis Cache-Aside,TTL 30min
- 对话上下文(送入 LLM 的窗口):Redis,TTL 2h
- 对话消息、知识库文档原文:不缓存,直接走数据库
- LLM 响应:不缓存(语义缓存是规模化阶段的事,见下方 ### 扩展路径)

### 数据库规范

**通用字段规范**:
- 主键 `id BIGINT` 自增,禁止 UUID
- 时间字段 `created_at` / `updated_at` 用 `DATETIME(3)`(毫秒精度,避免 message 同秒入库时排序不稳)
- 逻辑删除字段 `deleted TINYINT(1)`
- 禁止 NULL,空值用空字符串或 0
- 枚举类型用 `VARCHAR(32)`,不用 MySQL ENUM

**索引规则**:
- 命名 `idx_{表名}_{字段名}`
- 逻辑删除字段必须加进组合索引(否则带 `WHERE deleted=0` 的查询会失效)
- 组合索引等值列在前,范围列在后
- 多对多关联表两个方向都要索引
- 唯一约束用 `UNIQUE INDEX`,不只在代码层校验
- 禁止在 TEXT / BLOB 字段建索引
- 不建数据库级外键约束,引用完整性由应用层维护

**分页规则**:
- 默认游标分页(`WHERE id < lastId ORDER BY id DESC LIMIT N`)
- OFFSET 分页限制最大 10000 条
- COUNT 只在第一页查,翻页不重复查

**大表预判**:
- `message`:增长最快,必须建 `(conversation_id, created_at)` 索引
- `document_chunk`:MySQL 只存元数据(chunk 文本、所属 document、offset 等),向量存 pgvector

**pgvector 规范**:
- 向量维度固定 1536(对齐 OpenAI text-embedding-3-small)
- 必须建 HNSW 索引
- 检索必须带 LIMIT,禁止全量排序

**跨库操作规范**(MySQL chunk 元数据 + pgvector 向量的双库设计要求):
- 写入 chunk 时先写 MySQL 再写 pgvector;pgvector 失败要回滚 MySQL 的 chunk 行,**不允许出现"有元数据无向量"或"有向量无元数据"**
- RAG 检索分两步:pgvector 按距离拿 top-k 的 chunk_id,再用 `SELECT ... WHERE id IN (...)` 一次性回 MySQL 取文本;**严禁循环单查产生 N+1**

### 扩展路径

按触发条件演进,**条件不到不动**。触发判据用"并发活跃 SSE 流"+ "月度 LLM 成本",不用单纯注册用户数。

| 阶段 | 触发条件 | 关键改动 |
|---|---|---|
| 一期 | 当前 | 单副本 Spring Boot + 单库 + 单 Redis |
| stage 1 | 峰值并发流 ≥ 50 持续出现 | 状态外移(限流计数/会话上下文/熔断器入 Redis)+ 多 API Key 池化 + 多副本 + SSE 粘性 |
| stage 2 | 峰值并发流 ≥ 200 或 DB 连接池告急 | MySQL 主从分离 + 异步队列(embedding 流水线)+ HPA 按并发流自定义指标 + 完整可观测 |
| stage 3 | 峰值并发流 ≥ 500 或月 LLM 成本 5 位数 USD 或知识库 chunk 千万级 | 微服务拆分 + Redis 集群 + 多 AZ + 语义缓存 + 向量库视情况换 Qdrant/Milvus |

---

## 接口规范

### 路径
RESTful 风格：/api/v1/{资源复数名}
```
GET    /api/v1/providers          # 列表（分页）
POST   /api/v1/providers          # 创建
GET    /api/v1/providers/{id}     # 详情
PUT    /api/v1/providers/{id}     # 更新
DELETE /api/v1/providers/{id}     # 删除
POST   /api/v1/providers/{id}/test-connection  # 非 CRUD 操作用动词
```

### 统一响应
所有接口返回 Result<T>：
```json
{ "code": 200, "message": "success", "data": {...} }
```

### 分页
- 请求：page（从 1 开始）、pageSize（默认 20，最大 100）
- 响应：Result<PageResult<T>>，PageResult 包含 list、total、page、pageSize

### 空值处理
- 列表字段空时返回 []，不返回 null
- 字符串字段空时返回 ""，不返回 null
- 对象不存在时返回 null

### 错误码
四位数字，按模块分段：
```
1000-1999  通用（参数错误、未授权、系统内部错误等）
2000-2999  Provider
3000-3999  Agent
4000-4999  Chat
5000-5999  MCP
6000-6999  Workflow
7000-7999  Knowledge
```

---

## 行为指令

### 写代码时
- 每个功能用最简单直接的方式实现
- 不引入不必要的设计模式，除非我明确要求
- 不做过度抽象，不过度工程化
- 不引入技术栈以外的依赖，需要时先问我
- 所有外部调用必须有超时设置
- 配置项外化到 application.yml，不硬编码
- 异常处理必须使用 ErrorCode 枚举，禁止硬编码错误码和错误信息

### 改代码时
- 先理解相关模块的设计意图
- 不要为了新功能破坏已有接口契约
- 改完确保已有测试通过

### 不确定时
- 架构选择给我 2-3 个方案对比，我来拍板
- 规范没覆盖的情况，先问我，不要自己编规矩

### 线程池使用
- LLM 调用必须使用 @Qualifier("llmExecutor") 注入的线程池
- 异步非关键任务使用 @Qualifier("asyncExecutor")
- 禁止在业务代码中 new Thread() 或使用默认线程池