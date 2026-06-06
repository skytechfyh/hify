package com.hify.common.config;

import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.concurrent.Executor;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;

@Configuration
public class ThreadPoolConfig {

    /**
     * LLM 调用线程池。
     * 与业务请求线程隔离：LLM 响应慢（秒级），若共用容器线程池会耗尽所有线程。
     * CallerRunsPolicy：队列满时由调用方线程直接执行，形成自然背压，避免丢请求。
     */
    @Bean
    @Qualifier("llmExecutor")
    public Executor llmExecutor() {
        return new ThreadPoolExecutor(
                10, 50,
                60L, TimeUnit.SECONDS,
                new LinkedBlockingQueue<>(100),
                Thread.ofVirtual().name("llm-", 0).factory(),
                new ThreadPoolExecutor.CallerRunsPolicy()
        );
    }

    /**
     * 通用异步线程池，用于日志异步写入等非关键任务。
     * 拒绝策略用 DiscardPolicy：非关键任务超载时静默丢弃，不影响主流程。
     */
    @Bean
    @Qualifier("asyncExecutor")
    public Executor asyncExecutor() {
        return new ThreadPoolExecutor(
                5, 20,
                60L, TimeUnit.SECONDS,
                new LinkedBlockingQueue<>(200),
                Thread.ofVirtual().name("async-", 0).factory(),
                new ThreadPoolExecutor.DiscardPolicy()
        );
    }
}
