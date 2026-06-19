-- ============================================================
-- 耕种申请预留标志位迁移 (#14 修复)
-- 在 farming_record 上加 reserved 字段 + 在 plot 上加 reserved_by_record_id
-- （更复杂方案），这里采用 farming_record.reserved 标志方案：
--  - '已申请'  : 有未结的待审批记录，UI 上提示"已有人申请"；
--  - '未申请'  或 NULL : 空闲，可申请。
-- plot.status 保持"空闲"，由 admin approve 时改为"占用"（行为不变）。
-- 此标志用于前端申请页：检测到已有人"待审批"的同地块申请时给出友好提示。
-- 执行方式：在 SQL Server Management Studio 中打开执行
-- 可重复执行（幂等）
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('farming_record') AND name = 'reserved')
BEGIN
    ALTER TABLE farming_record ADD reserved NVARCHAR(20) NULL DEFAULT N'已申请';
    PRINT 'farming_record.reserved 字段已添加';
END
ELSE
BEGIN
    PRINT 'farming_record.reserved 字段已存在，跳过';
END
GO

-- 对已存在的"待审批"记录回填标志（admin approve/reject 流转后会再被业务代码维护）
UPDATE farming_record SET reserved = N'已申请' WHERE approval_status = N'待审批' AND (reserved IS NULL OR reserved = N'');
GO

PRINT '耕种预留标志迁移完成';
