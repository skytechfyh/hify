package com.hify.common.exception;

import lombok.Getter;

@Getter
public enum ErrorCode {

    // ===== 通用 1000-1999 =====
    SUCCESS(200, "success"),
    PARAM_ERROR(1000, "参数错误"),
    UNAUTHORIZED(1001, "未授权"),
    FORBIDDEN(1002, "无权限"),
    NOT_FOUND(1003, "资源不存在"),
    SYSTEM_ERROR(1999, "系统内部错误"),

    // ===== Provider 2000-2999 =====
    PROVIDER_NOT_FOUND(2000, "模型提供商不存在"),
    PROVIDER_CONNECTION_FAILED(2001, "连接模型提供商失败"),
    PROVIDER_API_KEY_INVALID(2002, "API Key 无效"),

    // ===== Agent 3000-3999 =====
    AGENT_NOT_FOUND(3000, "Agent 不存在"),

    // ===== Chat 4000-4999 =====
    CONVERSATION_NOT_FOUND(4000, "对话不存在"),
    MESSAGE_NOT_FOUND(4001, "消息不存在"),

    // ===== MCP 5000-5999 =====
    MCP_TOOL_NOT_FOUND(5000, "MCP 工具不存在"),
    MCP_CALL_FAILED(5001, "MCP 工具调用失败"),

    // ===== Workflow 6000-6999 =====
    WORKFLOW_NOT_FOUND(6000, "工作流不存在"),
    WORKFLOW_EXEC_FAILED(6001, "工作流执行失败"),

    // ===== Knowledge 7000-7999 =====
    KNOWLEDGE_BASE_NOT_FOUND(7000, "知识库不存在"),
    DOCUMENT_NOT_FOUND(7001, "文档不存在");

    private final int code;
    private final String message;

    ErrorCode(int code, String message) {
        this.code = code;
        this.message = message;
    }
}
