-- ============================================================
-- #74 商品限购
-- product 加 max_per_order / max_per_member 两列
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('product') AND name = 'max_per_order')
BEGIN
    ALTER TABLE product ADD max_per_order INT DEFAULT 9999;
    PRINT N'product.max_per_order 已添加';
END
ELSE
    PRINT N'product.max_per_order 已存在，跳过';
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('product') AND name = 'max_per_member')
BEGIN
    ALTER TABLE product ADD max_per_member INT DEFAULT 9999;
    PRINT N'product.max_per_member 已添加';
END
ELSE
    PRINT N'product.max_per_member 已存在，跳过';
GO

-- 给历史数据兜底（防止 max_per_order 为 NULL 影响 COALESCE 逻辑）
UPDATE product SET max_per_order = 9999 WHERE max_per_order IS NULL;
UPDATE product SET max_per_member = 9999 WHERE max_per_member IS NULL;

PRINT N'#74 限购字段迁移完成';
GO
