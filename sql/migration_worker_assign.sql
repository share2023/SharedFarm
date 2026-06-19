-- ============================================================
-- 人员分配功能：给 worker 表加 assigned_plot_id 字段
-- 执行方式：在 SQL Server Management Studio 中打开执行
-- 可重复执行（幂等）
-- ============================================================

-- 1) 添加 assigned_plot_id 字段（可空，允许"未分配"）
IF NOT EXISTS (SELECT * FROM syscolumns WHERE id=OBJECT_ID('worker') AND name='assigned_plot_id')
BEGIN
    ALTER TABLE worker ADD assigned_plot_id INT NULL;
    PRINT 'worker.assigned_plot_id 字段已添加';
END
GO

-- 2) 添加外键约束（保证 worker.assigned_plot_id 必须指向 plot.plot_id）
IF NOT EXISTS (
    SELECT * FROM sys.foreign_keys
    WHERE name = 'FK_worker_plot' AND parent_object_id = OBJECT_ID('worker')
)
BEGIN
    ALTER TABLE worker
        ADD CONSTRAINT FK_worker_plot FOREIGN KEY (assigned_plot_id)
        REFERENCES plot(plot_id);
    PRINT '外键 FK_worker_plot 已建立';
END
GO

-- 3) 添加索引（按地块反查"谁在负责这块地"会用到）
IF NOT EXISTS (
    SELECT * FROM sys.indexes
    WHERE name = 'IX_worker_assigned_plot' AND object_id = OBJECT_ID('worker')
)
BEGIN
    CREATE INDEX IX_worker_assigned_plot ON worker(assigned_plot_id);
    PRINT '索引 IX_worker_assigned_plot 已建立';
END
GO

PRINT '人员分配字段迁移完成';
