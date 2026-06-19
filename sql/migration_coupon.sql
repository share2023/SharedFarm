-- ============================================================
-- #72 优惠券 + 积分
-- - coupon：优惠券定义表
-- - member_coupon：会员领券/使用情况
-- - order_main：加 coupon_id, discount_amount 两列
-- - member：加 points 积分列
-- ============================================================

-- 1. coupon 表
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'coupon' AND xtype = 'U')
CREATE TABLE coupon (
    coupon_id        INT            IDENTITY(1,1) PRIMARY KEY,
    code             NVARCHAR(50)   NOT NULL,
    name             NVARCHAR(100)  NULL,
    type             NVARCHAR(20)   DEFAULT N'满减',
    discount_amount  DECIMAL(10,2)  DEFAULT 0,
    min_order_amount DECIMAL(10,2)  DEFAULT 0,
    start_date       DATETIME       NULL,
    end_date         DATETIME       NULL,
    total_quantity   INT            DEFAULT 100,
    used_quantity    INT            DEFAULT 0,
    status           NVARCHAR(20)   DEFAULT N'启用'
);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ux_coupon_code' AND object_id = OBJECT_ID('coupon'))
CREATE UNIQUE INDEX ux_coupon_code ON coupon(code);

-- 2. member_coupon 表
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'member_coupon' AND xtype = 'U')
CREATE TABLE member_coupon (
    member_coupon_id INT            IDENTITY(1,1) PRIMARY KEY,
    member_id        INT            NOT NULL,
    coupon_id        INT            NOT NULL,
    status           NVARCHAR(20)   DEFAULT N'未使用',
    claim_date       DATETIME       DEFAULT GETDATE(),
    used_date        DATETIME       NULL
);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_member_coupon_member' AND object_id = OBJECT_ID('member_coupon'))
CREATE INDEX ix_member_coupon_member ON member_coupon(member_id);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_member_coupon_coupon' AND object_id = OBJECT_ID('member_coupon'))
CREATE INDEX ix_member_coupon_coupon ON member_coupon(coupon_id);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ux_member_coupon_once' AND object_id = OBJECT_ID('member_coupon'))
CREATE UNIQUE INDEX ux_member_coupon_once ON member_coupon(member_id, coupon_id);

-- 3. order_main 加 coupon_id, discount_amount
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('order_main') AND name = 'coupon_id')
BEGIN
    ALTER TABLE order_main ADD coupon_id INT NULL;
    PRINT N'order_main.coupon_id 已添加';
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('order_main') AND name = 'discount_amount')
BEGIN
    ALTER TABLE order_main ADD discount_amount DECIMAL(10,2) DEFAULT 0;
    PRINT N'order_main.discount_amount 已添加';
END
GO

-- 4. member 加 points
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('member') AND name = 'points')
BEGIN
    ALTER TABLE member ADD points INT DEFAULT 0;
    PRINT N'member.points 已添加';
END
GO

-- 5. 测试数据
IF NOT EXISTS (SELECT 1 FROM coupon WHERE code = N'WELCOME10')
    INSERT INTO coupon (code, name, type, discount_amount, min_order_amount, total_quantity, status)
    VALUES (N'WELCOME10', N'欢迎券 10 元', N'满减', 10, 50, 1000, N'启用');
IF NOT EXISTS (SELECT 1 FROM coupon WHERE code = N'FARM20')
    INSERT INTO coupon (code, name, type, discount_amount, min_order_amount, total_quantity, status)
    VALUES (N'FARM20', N'农庄满 100 减 20', N'满减', 20, 100, 500, N'启用');
IF NOT EXISTS (SELECT 1 FROM coupon WHERE code = N'VIP5')
    INSERT INTO coupon (code, name, type, discount_amount, min_order_amount, total_quantity, status)
    VALUES (N'VIP5', N'小额 5 元券', N'满减', 5, 30, 9999, N'启用');

PRINT N'#72 优惠券/积分表与字段就绪';
GO
