package com.sharedfarm.util;

import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.locks.ReentrantLock;

/**
 * 按 orderId 分配的可重入锁管理器。
 *
 * <p>替代旧的 {@code synchronized("order-lock-" + orderId)} 字符串锁。
 * 字符串锁是 JVM 全局互斥，会序列化所有订单的并发；本类为每个 orderId 维护一把
 * 独立 ReentrantLock，让不同订单的 cancel/pay 操作可真正并发。</p>
 *
 * <p>锁按需创建，永不删除——订单 ID 空间有限（int），即使每个 ID 都残留一个锁对象，
 * 总开销也很小。如果未来需要清理，可定期遍历 values() 回收无竞争锁。</p>
 */
public final class OrderLockManager {

    private static final ConcurrentHashMap<Integer, ReentrantLock> LOCKS = new ConcurrentHashMap<>();

    private OrderLockManager() {}

    /**
     * 获取指定 orderId 的锁（懒创建）。
     * 同一 orderId 多次调用返回同一锁对象（ReentrantLock 跨线程不可重入，但同线程可重入）。
     */
    public static ReentrantLock getLock(int orderId) {
        // computeIfAbsent 原子地创建/获取；避免 put-if-absent 竞态
        return LOCKS.computeIfAbsent(orderId, id -> new ReentrantLock());
    }
}
