package com.sharedfarm.util;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * 事务执行模板：封装获取连接 -> setAutoCommit(false) -> 回调 -> 提交/回滚 -> 关闭 的样板代码。
 *
 * <p>使用方式：</p>
 * <pre>{@code
 * TransactionTemplate.execute(conn -> {
 *     orderDao.updateOrderStatusIfCurrent(conn, id, "待付款", "已取消");
 *     productDao.incrementStock(conn, pid, qty);
 *     return null;
 * });
 * }</pre>
 *
 * <p>回调抛出 SQLException 时回滚；任何 RuntimeException 也回滚。
 * finally 块中恢复 autoCommit 并关闭连接（连接来自池，会归还）。</p>
 */
public final class TransactionTemplate {

    private static final Logger LOG = Logger.getLogger(TransactionTemplate.class.getName());

    private TransactionTemplate() {}

    /**
     * 在事务中执行回调，成功则提交、失败则回滚。
     * 始终在 finally 中恢复 autoCommit + 关闭连接。
     *
     * @param callback 业务回调，接收连接并返回结果（或抛 SQLException）
     * @param <T>      返回类型
     * @return callback.doInTransaction 的返回值
     * @throws SQLException 业务失败抛出（已回滚）
     */
    public static <T> T execute(ConnectionCallback<T> callback) throws SQLException {
        if (callback == null) throw new IllegalArgumentException("callback 不能为空");
        Connection conn = null;
        boolean originalAutoCommit = true;
        try {
            conn = DBUtil.getConnection();
            originalAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            T result = callback.doInTransaction(conn);
            conn.commit();
            return result;
        } catch (SQLException e) {
            rollbackQuietly(conn, e);
            throw e;
        } catch (RuntimeException e) {
            rollbackQuietly(conn, e);
            throw e;
        } finally {
            if (conn != null) {
                try {
                    if (!conn.isClosed()) {
                        conn.setAutoCommit(originalAutoCommit);
                    }
                } catch (SQLException ignored) {
                    // 静默：连接即将关闭
                }
                try {
                    conn.close();
                } catch (SQLException ignored) {
                    // 池连接关闭失败
                }
            }
        }
    }

    /**
     * 静默回滚，仅记录日志。
     */
    private static void rollbackQuietly(Connection conn, Throwable cause) {
        if (conn == null) return;
        try {
            conn.rollback();
        } catch (SQLException rbEx) {
            LOG.log(Level.WARNING, "事务回滚失败（原异常：" + cause + "）", rbEx);
        }
    }

    /**
     * 事务回调接口。
     */
    @FunctionalInterface
    public interface ConnectionCallback<T> {
        T doInTransaction(Connection conn) throws SQLException;
    }
}
