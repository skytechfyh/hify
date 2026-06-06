package com.hify.common.http;

import lombok.Getter;

@Getter
public class LlmApiException extends RuntimeException {

    public enum Type {
        TIMEOUT,
        AUTH_FAILED,
        RATE_LIMITED,
        NETWORK_ERROR
    }

    private final Type type;
    /** HTTP 状态码；无 HTTP 响应时为 0 */
    private final int statusCode;

    public LlmApiException(Type type, String message) {
        super(message);
        this.type = type;
        this.statusCode = 0;
    }

    public LlmApiException(Type type, String message, Throwable cause) {
        super(message, cause);
        this.type = type;
        this.statusCode = 0;
    }

    public LlmApiException(Type type, int statusCode, String message) {
        super(message);
        this.type = type;
        this.statusCode = statusCode;
    }

    public LlmApiException(Type type, int statusCode, String message, Throwable cause) {
        super(message, cause);
        this.type = type;
        this.statusCode = statusCode;
    }
}
