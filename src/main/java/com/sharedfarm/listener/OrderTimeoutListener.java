package com.sharedfarm.listener;

import com.sharedfarm.dao.OrderDao;
import com.sharedfarm.dao.ProductDao;
import com.sharedfarm.entity.Order;
import com.sharedfarm.entity.OrderItem;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * 订单 30 分钟支付超时自动关单 + 恢复库存。
 * <p>
 * 监听 ServletContext 生命周期：服务启动后每 1 分钟扫描一次
 * order_main 表中 status = N'支付中' 且 order_date < GETDATE() - 30 分钟
 * 的订单，逐单更新为 N'已取消' 并按明细恢复库存。
 * <p>
 * 注意：依赖 DBUtilListener 先于本类初始化（web.xml 中顺序加载）。
 */
@WebListener
public class OrderTimeoutListener implements ServletContextListener {

    private static final Logger LOG = Logger.getLogger(OrderTimeoutListener.class.getName());

    /** 调度间隔（分钟）。 */
    private static final long SCAN_INTERVAL_MINUTES = 1L;
    /** 超时阈值（分钟）。 */
    private static final long TIMEOUT_MINUTES = 30L;

    private ScheduledExecutorService scheduler;

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        try {
            scheduler = Executors.newSingleThreadScheduledExecutor(r -> {
                Thread t = new Thread(r, "order-timeout-scanner");
                t.setDaemon(true);
                return t;
            });
            scheduler.scheduleWithFixedDelay(
                    new OrderTimeoutScanner(),
                    SCAN_INTERVAL_MINUTES,        // 启动后延迟 1 分钟首次执行
                    SCAN_INTERVAL_MINUTES,
                    TimeUnit.MINUTES);
            LOG.info("[OrderTimeoutListener] started; scan every " + SCAN_INTERVAL_MINUTES
                    + " min, timeout " + TIMEOUT_MINUTES + " min");
        } catch (Exception e) {
            LOG.log(Level.SEVERE, "[OrderTimeoutListener] failed to start scheduler", e);
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        if (scheduler != null) {
            scheduler.shutdownNow();
            try {
                if (!scheduler.awaitTermination(5, TimeUnit.SECONDS)) {
                    LOG.warning("[OrderTimeoutListener] scheduler did not terminate cleanly");
                }
            } catch (InterruptedException ie) {
                Thread.currentThread().interrupt();
            }
            scheduler = null;
            LOG.info("[OrderTimeoutListener] stopped");
        }
    }

    /**
     * 单次扫描任务：扫描超时未支付订单，逐单关闭并恢复库存。
     */
    private static final class OrderTimeoutScanner implements Runnable {
        private final OrderDao orderDao = new OrderDao();
        private final ProductDao productDao = new ProductDao();

        @Override
        public void run() {
            try {
                scan();
            } catch (Throwable t) {
                // 隔离异常，避免调度线程被中断后不再触发后续任务
                LOG.log(Level.SEVERE, "[OrderTimeoutScanner] scan failed", t);
            }
        }

        private void scan() throws SQLException {
            List<Integer> timeoutOrderIds = findTimeoutOrderIds();
            if (timeoutOrderIds.isEmpty()) return;

            int cancelled = 0, restored = 0;
            for (Integer orderId : timeoutOrderIds) {
                try {
                    int cancelledRows = orderDao.updateOrderStatusIfCurrent(
                            orderId, "支付中", "已取消");
                    if (cancelledRows == 0) {
                        // 状态已被并发修改（用户刚好支付 / 已被关单），跳过库存回滚
                        continue;
                    }
                    cancelled++;

                    List<OrderItem> items = orderDao.getOrderItems(orderId);
                    for (OrderItem item : items) {
                        // 单条恢复用独立连接，失败不影响其它商品
                        try {
                            productDao.incrementStock(item.getProductId(), item.getQuantity());
                            restored++;
                        } catch (SQLException ex) {
                            LOG.log(Level.WARNING,
                                    "[OrderTimeoutScanner] restore stock failed orderId="
                                            + orderId + ", productId=" + item.getProductId(), ex);
                        }
                    }
                    LOG.info("[OrderTimeoutScanner] cancelled order " + orderId
                            + " and restored " + items.size() + " items");
                } catch (SQLException ex) {
                    LOG.log(Level.WARNING, "[OrderTimeoutScanner] process orderId="
                            + orderId + " failed", ex);
                }
            }
            if (cancelled > 0) {
                LOG.info("[OrderTimeoutScanner] this tick cancelled=" + cancelled
                        + ", stock-restored=" + restored);
            }
        }

        /**
         * 查询所有超时未支付订单的 ID。
         * 单独走一次轻量查询，避免对整张大表做回滚。
         */
        private List<Integer> findTimeoutOrderIds() throws SQLException {
            List<Integer> ids = new java.util.ArrayList<>();
            String sql = "SELECT order_id FROM order_main " +
                         "WHERE status = N'支付中' " +
                         "AND order_date < DATEADD(MINUTE, -?, GETDATE())";
            try (Connection conn = com.sharedfarm.util.DBUtil.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, (int) TIMEOUT_MINUTES);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        ids.add(rs.getInt("order_id"));
                    }
                }
            }
            return ids;
        }
    }

    /**
     * 提供给测试 / 管理命令使用的入口：手动触发一次扫描。
     */
    public static void triggerOnce() {
        try {
            new OrderTimeoutScanner().run();
        } catch (Throwable t) {
            LOG.log(Level.WARNING, "triggerOnce failed", t);
        }
    }
}