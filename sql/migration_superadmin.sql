-- ============================================================
-- DEV-ONLY seed data. Do NOT run against production.
-- ============================================================
-- SharedFarm3 - superadmin 角色迁移
-- 适用于 SQL Server 2012+，在 SharedFarm 数据库上执行
-- 本文件仅做 Schema 迁移（新增 is_disabled 字段）。
-- 测试 superadmin 账号的种子数据已迁移到 sql/dev_seed.sql。
SET QUOTED_IDENTIFIER ON;
GO

-- 1) 若 member 没有 is_disabled 字段，加上
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('member') AND name = 'is_disabled')
    ALTER TABLE member ADD is_disabled BIT DEFAULT 0;
GO

PRINT N'superadmin Schema 迁移完成（is_disabled 字段已就绪）';
GO
