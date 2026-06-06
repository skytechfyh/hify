package com.hify.common.http;

import lombok.extern.slf4j.Slf4j;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import okhttp3.ResponseBody;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.HttpServerErrorException;
import org.springframework.web.client.ResourceAccessException;
import org.springframework.web.client.RestTemplate;

import java.io.IOException;
import java.net.SocketTimeoutException;
import java.util.Map;
import java.util.concurrent.TimeUnit;
import java.util.function.Consumer;

@Slf4j
@Component
public class LlmHttpClient {

    private static final okhttp3.MediaType JSON = okhttp3.MediaType.get("application/json");

    private final RestTemplate restTemplate;
    private final OkHttpClient okHttpClient;

    public LlmHttpClient() {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(5_000);
        factory.setReadTimeout(60_000);
        this.restTemplate = new RestTemplate(factory);

        this.okHttpClient = new OkHttpClient.Builder()
                .connectTimeout(5, TimeUnit.SECONDS)
                .readTimeout(120, TimeUnit.SECONDS)
                .build();
    }

    /**
     * 同步 POST，返回响应体字符串。用于非流式 LLM 调用（如连通性测试、Embedding）。
     */
    public String post(String url, Map<String, String> headers, String body) {
        long start = System.currentTimeMillis();
        try {
            HttpHeaders httpHeaders = new HttpHeaders();
            httpHeaders.setContentType(MediaType.APPLICATION_JSON);
            headers.forEach(httpHeaders::set);

            ResponseEntity<String> response = restTemplate.postForEntity(
                    url, new HttpEntity<>(body, httpHeaders), String.class);

            log.info("LLM POST url={} status={} elapsed={}ms",
                    url, response.getStatusCode().value(), elapsed(start));
            return response.getBody();

        } catch (HttpClientErrorException e) {
            int code = e.getStatusCode().value();
            log.warn("LLM POST url={} status={} elapsed={}ms", url, code, elapsed(start));
            throw mapHttpError(code, e.getResponseBodyAsString(), e);

        } catch (HttpServerErrorException e) {
            int code = e.getStatusCode().value();
            log.warn("LLM POST url={} status={} elapsed={}ms", url, code, elapsed(start));
            throw new LlmApiException(LlmApiException.Type.NETWORK_ERROR, code,
                    "LLM server error " + code + ": " + e.getResponseBodyAsString(), e);

        } catch (ResourceAccessException e) {
            log.warn("LLM POST url={} error={} elapsed={}ms", url, e.getMessage(), elapsed(start));
            if (e.getCause() instanceof SocketTimeoutException) {
                throw new LlmApiException(LlmApiException.Type.TIMEOUT,
                        "LLM POST timeout: " + url, e);
            }
            throw new LlmApiException(LlmApiException.Type.NETWORK_ERROR,
                    "LLM POST network error: " + url, e);
        }
    }

    /**
     * 流式 POST，每读到一行非空内容就调用 lineCallback。
     * 调用方应在 llmExecutor 虚拟线程上调用此方法，阻塞读对虚拟线程无负担。
     */
    public void stream(String url, Map<String, String> headers, String body,
                       Consumer<String> lineCallback) {
        long start = System.currentTimeMillis();

        Request.Builder reqBuilder = new Request.Builder()
                .url(url)
                .post(RequestBody.create(body, JSON));
        headers.forEach(reqBuilder::header);

        try (Response response = okHttpClient.newCall(reqBuilder.build()).execute()) {
            int code = response.code();
            log.info("LLM STREAM url={} status={} elapsed={}ms (first byte)",
                    url, code, elapsed(start));

            if (!response.isSuccessful()) {
                ResponseBody errBody = response.body();
                String errText = errBody != null ? errBody.string() : "";
                throw mapHttpError(code, errText, null);
            }

            ResponseBody responseBody = response.body();
            if (responseBody == null) return;

            String line;
            while ((line = responseBody.source().readUtf8Line()) != null) {
                if (!line.isEmpty()) {
                    lineCallback.accept(line);
                }
            }

            log.info("LLM STREAM url={} completed elapsed={}ms", url, elapsed(start));

        } catch (LlmApiException e) {
            throw e;
        } catch (SocketTimeoutException e) {
            log.warn("LLM STREAM url={} timeout elapsed={}ms", url, elapsed(start));
            throw new LlmApiException(LlmApiException.Type.TIMEOUT,
                    "LLM stream timeout: " + url, e);
        } catch (IOException e) {
            log.warn("LLM STREAM url={} error={} elapsed={}ms", url, e.getMessage(), elapsed(start));
            throw new LlmApiException(LlmApiException.Type.NETWORK_ERROR,
                    "LLM stream error: " + url, e);
        }
    }

    private LlmApiException mapHttpError(int code, String body, Throwable cause) {
        LlmApiException.Type type = switch (code) {
            case 401, 403 -> LlmApiException.Type.AUTH_FAILED;
            case 429      -> LlmApiException.Type.RATE_LIMITED;
            default       -> LlmApiException.Type.NETWORK_ERROR;
        };
        String message = String.format("HTTP %d: %s", code, body);
        return cause != null
                ? new LlmApiException(type, code, message, cause)
                : new LlmApiException(type, code, message);
    }

    private long elapsed(long start) {
        return System.currentTimeMillis() - start;
    }
}
