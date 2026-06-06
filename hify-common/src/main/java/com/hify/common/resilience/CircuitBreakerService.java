package com.hify.common.resilience;

import com.hify.common.http.LlmApiException;
import io.github.resilience4j.circuitbreaker.CallNotPermittedException;
import io.github.resilience4j.circuitbreaker.CircuitBreaker;
import io.github.resilience4j.circuitbreaker.CircuitBreakerConfig;
import io.github.resilience4j.circuitbreaker.CircuitBreakerRegistry;
import io.github.resilience4j.retry.Retry;
import io.github.resilience4j.retry.RetryConfig;
import io.github.resilience4j.retry.RetryRegistry;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.util.function.Supplier;

@Slf4j
@Component
public class CircuitBreakerService {

    private static final String CB_CONFIG_NAME = "llm-default";

    private final CircuitBreakerRegistry cbRegistry;
    private final CircuitBreakerConfig enhancedConfig;
    private final Retry retry;

    public CircuitBreakerService(CircuitBreakerRegistry cbRegistry) {
        this.cbRegistry = cbRegistry;

        // 从 YAML 的 llm-default 继承窗口/阈值，叠加 ignoreException 谓词
        // AUTH_FAILED / RATE_LIMITED 不计入熔断（4xx 客户端错误，不代表服务端故障）
        CircuitBreakerConfig base = cbRegistry.getConfiguration(CB_CONFIG_NAME)
                .orElse(CircuitBreakerConfig.ofDefaults());
        this.enhancedConfig = CircuitBreakerConfig.from(base)
                .ignoreException(e -> e instanceof LlmApiException ex
                        && (ex.getType() == LlmApiException.Type.AUTH_FAILED
                            || ex.getType() == LlmApiException.Type.RATE_LIMITED))
                .build();

        this.retry = buildRetry();
    }

    /**
     * 按 providerName 获取或创建独立熔断器实例。
     * CircuitBreakerRegistry 内部加锁，并发安全。
     */
    public CircuitBreaker getOrCreate(String providerName) {
        return cbRegistry.circuitBreaker(providerName, enhancedConfig);
    }

    /**
     * 用熔断器 + 重试策略执行一次 LLM 调用。
     * 装饰顺序：Retry → CircuitBreaker → call
     * 每次重试都会经过熔断器，熔断器记录每次尝试的结果。
     */
    public <T> T execute(String providerName, Supplier<T> call) {
        CircuitBreaker cb = getOrCreate(providerName);
        Supplier<T> decorated = Retry.decorateSupplier(retry, CircuitBreaker.decorateSupplier(cb, call));
        return decorated.get();
    }

    // -------------------------------------------------------------------------

    private static Retry buildRetry() {
        RetryConfig config = RetryConfig.custom()
                .maxAttempts(3) // 1 次初始调用 + 最多重试 2 次
                .retryOnException(e -> {
                    // 熔断器打开时抛 CallNotPermittedException，不重试
                    if (e instanceof CallNotPermittedException) return false;
                    if (e instanceof LlmApiException ex) {
                        return ex.getType() != LlmApiException.Type.AUTH_FAILED;
                    }
                    return false;
                })
                // 根据异常类型决定等待时长：RATE_LIMITED 退避 2s/4s，其余固定 1s
                .intervalBiFunction((attempt, either) -> {
                    if (either.isLeft() && either.getLeft() instanceof LlmApiException ex
                            && ex.getType() == LlmApiException.Type.RATE_LIMITED) {
                        long wait = attempt == 1 ? 2_000L : 4_000L;
                        log.info("Rate limited, retry {} after {}ms", attempt, wait);
                        return wait;
                    }
                    log.info("Retry attempt {} after 1000ms", attempt);
                    return 1_000L;
                })
                .build();

        return RetryRegistry.ofDefaults().retry("llm-retry", config);
    }
}
