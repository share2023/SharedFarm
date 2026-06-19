-- ============================================================
-- #56: 提现申请展示完整银行账户信息
-- 给 refund_request 表添加银行账户、银行名称、开户人姓名 3 列
-- 幂等（重复执行安全）
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('refund_request') AND name = 'bank_account')
    ALTER TABLE refund_request ADD bank_account NVARCHAR(50) NULL;

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('refund_request') AND name = 'bank_name')
    ALTER TABLE refund_request ADD bank_name NVARCHAR(50) NULL;

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('refund_request') AND name = 'account_name')
    ALTER TABLE refund_request ADD account_name NVARCHAR(50) NULL;
