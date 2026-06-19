-- ============================================================
-- #75 下架时间戳
-- product / adoption_resource 加 offline_at DATETIME NULL
-- 上架时 NULL，下架时 GETDATE()
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('product') AND name = 'offline_at')
BEGIN
    ALTER TABLE product ADD offline_at DATETIME NULL;
    PRINT N'product.offline_at 已添加';
END
ELSE
    PRINT N'product.offline_at 已存在，跳过';
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('adoption_resource') AND name = 'offline_at')
BEGIN
    ALTER TABLE adoption_resource ADD offline_at DATETIME NULL;
    PRINT N'adoption_resource.offline_at 已添加';
END
ELSE
    PRINT N'adoption_resource.offline_at 已存在，跳过';
GO

PRINT N'#75 下架时间戳迁移完成';
GO
