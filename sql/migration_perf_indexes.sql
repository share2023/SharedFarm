-- 性能复合索引迁移（P2 性能优化）
-- 幂等：每条 CREATE 都用 IF NOT EXISTS 包裹，可重复执行
-- 适用数据库：SQL Server

-- order_main 列表查询（按会员 + 时间倒序）
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='ix_order_main_member_date' AND object_id=OBJECT_ID('order_main'))
    CREATE INDEX ix_order_main_member_date ON order_main(member_id, order_date DESC);

-- payment_transaction 会员流水
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='ix_payment_member_date' AND object_id=OBJECT_ID('payment_transaction'))
    CREATE INDEX ix_payment_member_date ON payment_transaction(member_id, transaction_date DESC);

-- 统计查询：type+status+date
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='ix_payment_type_status_date' AND object_id=OBJECT_ID('payment_transaction'))
    CREATE INDEX ix_payment_type_status_date ON payment_transaction(type, status, transaction_date);

-- adoption_record 按会员查
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='ix_adoption_member' AND object_id=OBJECT_ID('adoption_record'))
    CREATE INDEX ix_adoption_member ON adoption_record(member_id);

-- adoption_record 按状态 + 时间排序
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='ix_adoption_status_date' AND object_id=OBJECT_ID('adoption_record'))
    CREATE INDEX ix_adoption_status_date ON adoption_record(approval_status, apply_date);

-- adoption_record 按资源查
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='ix_adoption_resource' AND object_id=OBJECT_ID('adoption_record'))
    CREATE INDEX ix_adoption_resource ON adoption_record(resource_id);

-- cart 按会员查
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='ix_cart_member' AND object_id=OBJECT_ID('cart'))
    CREATE INDEX ix_cart_member ON cart(member_id);

-- product 按分类
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='ix_product_category' AND object_id=OBJECT_ID('product'))
    CREATE INDEX ix_product_category ON product(category);

-- plot 可用地块查询（status + soil_type + area）
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='ix_plot_status_soil_area' AND object_id=OBJECT_ID('plot'))
    CREATE INDEX ix_plot_status_soil_area ON plot(status, soil_type, area);

-- refund_request 按状态筛
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='ix_refund_status' AND object_id=OBJECT_ID('refund_request'))
    CREATE INDEX ix_refund_status ON refund_request(status);

-- refund_request 按订单查
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name='ix_refund_order' AND object_id=OBJECT_ID('refund_request'))
    CREATE INDEX ix_refund_order ON refund_request(order_id);

PRINT '性能索引迁移完成';
