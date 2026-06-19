-- ============================================================
-- #73 退款原路返回
-- refund_request 加 original_payment_method + original_transaction_id 两列
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('refund_request') AND name = 'original_payment_method')
BEGIN
    ALTER TABLE refund_request ADD original_payment_method NVARCHAR(50) NULL;
    PRINT N'refund_request.original_payment_method 已添加';
END
ELSE
    PRINT N'refund_request.original_payment_method 已存在，跳过';
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('refund_request') AND name = 'original_transaction_id')
BEGIN
    ALTER TABLE refund_request ADD original_transaction_id INT NULL;
    PRINT N'refund_request.original_transaction_id 已添加';
END
ELSE
    PRINT N'refund_request.original_transaction_id 已存在，跳过';
GO

PRINT N'#73 退款原路返回字段迁移完成';
GO
