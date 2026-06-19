package com.sharedfarm.listener;

import jakarta.servlet.annotation.WebListener;
import jakarta.servlet.http.HttpSessionEvent;
import jakarta.servlet.http.HttpSessionListener;

import java.util.concurrent.atomic.AtomicInteger;

/**
 * #41 活跃 Session 计数
 *
 * - 用 AtomicInteger 计数，并发安全
 * - 提供静态 getActiveSessions() 供 MetricsServlet 读取
 */
@WebListener
public class SessionCounterListener implements HttpSessionListener {

    private static final AtomicInteger ACTIVE = new AtomicInteger(0);

    @Override
    public void sessionCreated(HttpSessionEvent se) {
        ACTIVE.incrementAndGet();
    }

    @Override
    public void sessionDestroyed(HttpSessionEvent se) {
        // getAttribute 检查避免一些极端情况下计数漂移到负
        if (ACTIVE.get() > 0) {
            ACTIVE.decrementAndGet();
        }
    }

    public static int getActiveSessions() {
        return ACTIVE.get();
    }
}
