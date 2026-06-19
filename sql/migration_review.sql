-- ============================================================
-- #71 商品评价
-- 业务规则：只有"已完成"订单对该 product 评价过才允许
-- 唯一过滤索引：防止同会员对同商品重复评价
-- ============================================================

IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = 'review' AND xtype = 'U')
CREATE TABLE review (
    review_id   INT            IDENTITY(1,1) PRIMARY KEY,
    product_id  INT            NOT NULL,
    member_id   INT            NOT NULL,
    rating      INT            NOT NULL CHECK (rating BETWEEN 1 AND 5),
    content     NVARCHAR(500)  NULL,
    review_date DATETIME       DEFAULT GETDATE()
);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_review_product' AND object_id = OBJECT_ID('review'))
CREATE INDEX ix_review_product ON review(product_id);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ux_review_member_product' AND object_id = OBJECT_ID('review'))
CREATE UNIQUE INDEX ux_review_member_product ON review(member_id, product_id);

PRINT N'#71 review 表 + 索引已就绪';
GO
