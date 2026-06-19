-- ============================================================
-- 共享农庄平台 - member.deleted_by 审计列迁移 (#33 修复)
--
-- 背景：
--   软删会员时需要记录"由谁执行注销"，用于审计追溯。
--   此前只写 is_deleted/deleted_at，没有 deleted_by 字段。
--
-- 兼容：SQL Server 2008+
-- 执行方式：在 SQL Server Management Studio 中打开执行
-- 可重复执行（幂等）
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('member') AND name = 'deleted_by')
BEGIN
    ALTER TABLE member ADD deleted_by INT NULL;
    PRINT 'member.deleted_by 列已添加';
END
ELSE
BEGIN
    PRINT 'member.deleted_by 列已存在，跳过';
END
GO

PRINT 'member.deleted_by 审计列迁移完成';
