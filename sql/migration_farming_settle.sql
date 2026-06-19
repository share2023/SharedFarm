-- #76 耕种退押
-- farming_record 加 deposit_status 列
--   - 已下单：申请时写入（默认）
--   - 已结清：管理员点击"结清押金"后写入

SET QUOTED_IDENTIFIER ON;
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('farming_record') AND name = 'deposit_status')
BEGIN
    ALTER TABLE farming_record ADD deposit_status NVARCHAR(20) NULL DEFAULT N'已下单';
    PRINT N'farming_record.deposit_status 已添加';
END
ELSE
    PRINT N'farming_record.deposit_status 已存在，跳过';
GO

-- 回填：所有已存在记录默认 N'已下单'
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('farming_record') AND name = 'deposit_status')
    UPDATE farming_record SET deposit_status = N'已下单' WHERE deposit_status IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_farming_deposit_status' AND object_id = OBJECT_ID('farming_record'))
    CREATE INDEX ix_farming_deposit_status ON farming_record(deposit_status);
GO

PRINT N'#76 退押字段迁移完成';
GO
