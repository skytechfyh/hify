package com.hify.common.log;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.slf4j.MDC;
import org.springframework.web.servlet.HandlerInterceptor;

import java.util.UUID;

@Slf4j
public class RequestLogInterceptor implements HandlerInterceptor {

    private static final String START_TIME_KEY = "reqStartTime";
    private static final String TRACE_ID_KEY   = "traceId";
    private static final long   SLOW_MS        = 1_000L;

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response,
                             Object handler) {
        // 16 字符短 ID：可读性好，碰撞概率极低（UUID 128 位取高 64 位）
        String traceId = UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        MDC.put(TRACE_ID_KEY, traceId);
        request.setAttribute(START_TIME_KEY, System.currentTimeMillis());
        return true;
    }

    @Override
    public void afterCompletion(HttpServletRequest request, HttpServletResponse response,
                                Object handler, Exception ex) {
        try {
            Long start = (Long) request.getAttribute(START_TIME_KEY);
            if (start == null) return;

            long elapsed = System.currentTimeMillis() - start;
            String method = request.getMethod();
            String path   = request.getRequestURI();
            int    status = response.getStatus();

            if (elapsed > SLOW_MS) {
                log.warn("SLOW {} {} {} {}ms", method, path, status, elapsed);
            } else {
                log.info("{} {} {} {}ms", method, path, status, elapsed);
            }
        } finally {
            // 线程（含虚拟线程）归还线程池前必须清理，否则下一个请求会读到旧 traceId
            MDC.clear();
        }
    }
}
