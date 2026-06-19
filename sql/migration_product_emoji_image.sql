-- #88 产品图片：用 emoji + 背景色当占位图（最稳定，不依赖外部服务）
-- 改 image_url 字段语义：以前存 URL，现在存 emoji 字符
-- 6 个示例产品各分一个对应 emoji

SET QUOTED_IDENTIFIER ON;
GO

-- 先把已存在的 emoji 也清掉（幂等）
UPDATE product SET image_url = NULL;
GO

-- 按 product_name 关键词匹配
UPDATE product SET image_url = N'🍅' WHERE product_name LIKE N'%番茄%';
UPDATE product SET image_url = N'🥬' WHERE product_name LIKE N'%生菜%';
UPDATE product SET image_url = N'🎃' WHERE product_name LIKE N'%南瓜%';
UPDATE product SET image_url = N'🌽' WHERE product_name LIKE N'%玉米%';
UPDATE product SET image_url = N'🥚' WHERE product_name LIKE N'%鸡蛋%';
UPDATE product SET image_url = N'🍑' WHERE product_name LIKE N'%桃%';
GO

-- 剩余 NULL 的（没有匹配关键词的），给个默认蔬菜 emoji
UPDATE product SET image_url = N'🥦' WHERE image_url IS NULL;
GO

PRINT N'产品图片 emoji 迁移完成';
GO
