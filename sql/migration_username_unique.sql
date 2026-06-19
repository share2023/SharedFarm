-- ============================================================
-- 共享农庄平台 - member.username 软删过滤唯一索引迁移 (#10 修复)
--
-- 背景：
--   member 表原始 UNIQUE(username) 不区分"软删"（is_deleted=1）。
--   一旦会员被注销（软删），其 username 即被永久占用，导致新会员无法用该名注册。
--
-- 方案：
--   1) 删除原 UNIQUE(username) 约束
--   2) 在 is_deleted = 0 的有效行上建立唯一过滤索引
--   3) 历史已存在的重复 username 软删行会被索引拒绝——先做冲突清理
--
-- 兼容：SQL Server 2008+（过滤索引）
-- 执行方式：在 SQL Server Management Studio 中打开执行
-- 可重复执行（幂等）
-- ============================================================

SET QUOTED_IDENTIFIER ON;
GO

-- 0) 清理冲突：同一 username 若有多条 is_deleted=0 记录，保留最早一条，其余置为 is_deleted=1
IF EXISTS (SELECT * FROM sysobjects WHERE name='member' AND xtype='U')
BEGIN
    ;WITH dup_active AS (
        SELECT member_id,
               ROW_NUMBER() OVER (PARTITION BY username ORDER BY created_at ASC, member_id ASC) AS rn
        FROM member
        WHERE is_deleted = 0
    )
    UPDATE m SET m.is_deleted = 1, m.deleted_at = GETDATE()
    FROM member m
    INNER JOIN dup_active d ON m.member_id = d.member_id
    WHERE d.rn > 1;
    PRINT N'已清理 username 重复的活跃会员';
END
GO

-- 1) 删除原 UNIQUE 约束（命名约定 UQ__member__XXXX 形式不固定，按 sys.key_constraints 查找）
DECLARE @constraintName NVARCHAR(200);
SELECT @constraintName = name
FROM sys.key_constraints
WHERE type = 'UQ'
  AND parent_object_id = OBJECT_ID('member')
  AND EXISTS (
      SELECT 1 FROM sys.index_columns ic
      JOIN sys.columns c ON ic.object_id = c.object_id AND ic.column_id = c.column_id
      WHERE ic.object_id = OBJECT_ID('member') AND c.name = 'username'
  );

IF @constraintName IS NOT NULL
BEGIN
    DECLARE @dropSql NVARCHAR(500) = N'ALTER TABLE member DROP CONSTRAINT ' + QUOTENAME(@constraintName);
    EXEC sp_executesql @dropSql;
    PRINT N'已删除原 UNIQUE(username) 约束: ' + @constraintName;
END
ELSE
BEGIN
    PRINT N'未找到原 UNIQUE(username) 约束（可能已是过滤索引），跳过';
END
GO

-- 2) 在活跃行（is_deleted=0）上建立唯一过滤索引
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'ux_member_username_active' AND object_id = OBJECT_ID('member')
)
BEGIN
    CREATE UNIQUE INDEX ux_member_username_active
        ON member(username)
        WHERE is_deleted = 0;
    PRINT N'唯一过滤索引 ux_member_username_active 已建立';
END
ELSE
BEGIN
    PRINT N'唯一过滤索引 ux_member_username_active 已存在，跳过';
END
GO

PRINT 'member.username 软删过滤唯一索引迁移完成';
