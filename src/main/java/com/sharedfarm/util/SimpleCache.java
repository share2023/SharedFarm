package com.sharedfarm.util;

import java.util.concurrent.ConcurrentHashMap;
import java.util.function.Supplier;

/**
 * 极简进程内缓存（#38 性能优化）
 *
 * 特性：
 * - 线程安全（ConcurrentHashMap）
 * - 每条带 expiresAt，get 时检查 TTL
 * - 不引入 Caffeine 依赖（避免 jar 膨胀）
 * - 仅用于读多写少、容忍秒级过期的数据（商品列表、可用地块等）
 *
 * 注意：缓存值是不可变快照，写操作（如下单、改库存）后建议调用 invalidate()。
 */
public class SimpleCache {

    private static final class CacheEntry {
        final Object value;
        final long expiresAt;  // System.currentTimeMillis()

        CacheEntry(Object value, long expiresAt) {
            this.value = value;
            this.expiresAt = expiresAt;
        }

        boolean isExpired() {
            return System.currentTimeMillis() >= expiresAt;
        }
    }

    private static final ConcurrentHashMap<String, CacheEntry> STORE = new ConcurrentHashMap<>();

    private SimpleCache() {}

    /**
     * 获取缓存值；若不存在或已过期则通过 loader 加载并写入缓存。
     *
     * @param key      缓存 key
     * @param ttlMs    过期时间（毫秒）
     * @param loader   加载器：仅在缓存 miss/expired 时调用
     */
    @SuppressWarnings("unchecked")
    public static <T> T getOrLoad(String key, long ttlMs, Supplier<T> loader) {
        CacheEntry entry = STORE.get(key);
        if (entry != null && !entry.isExpired()) {
            return (T) entry.value;
        }
        // 双重检查：避免并发击穿时多个线程都跑 loader
        synchronized (key.intern()) {
            entry = STORE.get(key);
            if (entry != null && !entry.isExpired()) {
                return (T) entry.value;
            }
            T fresh = loader.get();
            STORE.put(key, new CacheEntry(fresh, System.currentTimeMillis() + ttlMs));
            return fresh;
        }
    }

    /**
     * 主动失效某个 key（写操作后调用）。
     */
    public static void invalidate(String key) {
        STORE.remove(key);
    }

    /**
     * 清空全部缓存（管理接口用）。
     */
    public static void invalidateAll() {
        STORE.clear();
    }

    /**
     * 当前缓存条目数（监控/调试用）。
     */
    public static int size() {
        return STORE.size();
    }
}
