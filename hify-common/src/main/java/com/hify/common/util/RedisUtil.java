package com.hify.common.util;

import lombok.RequiredArgsConstructor;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Component;

import java.time.Duration;

@Component
@RequiredArgsConstructor
public class RedisUtil {

    private final RedisTemplate<String, Object> redisTemplate;

    /** 取值；反序列化依赖存入时写入的 @class，返回原始类型，调用方强转即可 */
    @SuppressWarnings("unchecked")
    public <T> T get(String key) {
        return (T) redisTemplate.opsForValue().get(key);
    }

    /** 永久存储，不设 TTL */
    public void set(String key, Object value) {
        redisTemplate.opsForValue().set(key, value);
    }

    /** 存储并设置 TTL */
    public void set(String key, Object value, Duration ttl) {
        redisTemplate.opsForValue().set(key, value, ttl);
    }

    /** 删除 key，返回是否成功 */
    public Boolean delete(String key) {
        return redisTemplate.delete(key);
    }

    /** 刷新/设置 key 的过期时间 */
    public Boolean expire(String key, Duration ttl) {
        return redisTemplate.expire(key, ttl);
    }

    public Boolean hasKey(String key) {
        return redisTemplate.hasKey(key);
    }
}
