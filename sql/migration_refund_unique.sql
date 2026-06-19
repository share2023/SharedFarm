-- 退款申请去重迁移 (#5 修复)
-- refund_request 表上创建"待处理"状态的唯一过滤索引

SET QUOTED_IDENTIFIER ON;
GO

-- 0) 清理历史脏数据
IF EXISTS (SELECT * FROM sysobjects WHERE name='refund_request' AND xtype='U')
BEGIN
    ;WITH dup AS (
        SELECT refund_id,
               ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY apply_date ASC, refund_id ASC) AS rn
        FROM refund_request
        WHERE status = N'待处理'
    )
    UPDATE r SET r.status = N'已拒绝',
                 r.process_date = GETDATE(),
                 r.process_by = ISNULL(r.process_by, 0)
    FROM refund_request r
    INNER JOIN dup d ON r.refund_id = d.refund_id
    WHERE d.rn > 1;
    PRINT N'历史重复的待处理退款已清理';
END
GO

-- 1) 创建唯一过滤索引
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'ux_refund_order_pending' AND object_id = OBJECT_ID('refund_request')
)
BEGIN
    CREATE UNIQUE INDEX ux_refund_order_pending
        ON refund_request(order_id)
        WHERE status = N'待处理';
    PRINT N'唯一过滤索引 ux_refund_order_pending 已建立';
END
ELSE
    PRINT N'唯一过滤索引 ux_refund_order_pending 已存在，跳过';
GO

PRINT N'退款去重迁移完成';
GO
