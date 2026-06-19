-- ============================================================
-- SharedFarm3 — Project-Authoritative Full Schema
-- ============================================================
-- DEV-ONLY-friendly (idempotent: IF NOT EXISTS everywhere) but
-- authoritative for new-DB initialization.  Source of truth is
-- the CURRENT Java DAO layer, NOT the 2026-05 PDF design doc
-- (which only defines business scope + base naming).
--
-- USAGE
--   For a brand-new database, run this file alone.
--   For an existing dev DB seeded with sql/init_full.sql +
--   sql/migration_*.sql, do NOT run this file directly —
--   those legacy scripts already created the tables.  This
--   file is the consolidated reference for what the code
--   actually expects; legacy scripts remain valid.
--
-- Three deliberate deviations from sql/init_full.sql
-- (required to match current DAO code):
--   1. `farming_task`        — NOT `task_node` / `worker_task`
--      Fields: task_type, plan_date, staff_id, task_status
--      (NOT task_name, planned_date, assignee_id)
--   2. `adoption_task`       — NOT `adoption_task_node`
--      Fields: task_name, planned_date, staff_id, task_status
--   3. `farming_crop_detail` — fields DIFFER from PDF + init_full
--      DAO uses: record_id, crop_id, plant_area,
--                sow_date, expected_harvest_date
--      (PDF + init_full wrote: crop_name, plant_date,
--       harvest_date, yield_amount — all WRONG for code)
--
-- Plus additions that the code depends on but init_full lacks:
--   coupon + member_coupon  (coupon system)
--   review                  (review system)
-- And evolved columns added by migration_*.sql over time are
-- folded in here (offline_at, is_deleted, deleted_by, etc.)
--
-- This file does NOT seed test data.  Use sql/dev_seed.sql
-- for that (placeholder-only passwords).
-- ============================================================

SET QUOTED_IDENTIFIER ON;
GO

-- ============================================================
-- 一、用户准入管理（member）
-- ============================================================
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'member')
CREATE TABLE member (
    member_id        INT IDENTITY(1,1) PRIMARY KEY,
    username         NVARCHAR(50)  NOT NULL,
    password         NVARCHAR(100) NOT NULL,
    real_name        NVARCHAR(50)  NULL,
    id_card          NVARCHAR(20)  NULL,
    phone            NVARCHAR(20)  NULL,
    email            NVARCHAR(100) NULL,
    role             NVARCHAR(20)  NOT NULL,
    approval_status  NVARCHAR(20)  NULL,
    created_at       DATETIME      NULL,
    approved_by      INT           NULL,
    approved_at      DATETIME      NULL,
    is_deleted       BIT           DEFAULT 0,
    deleted_at       DATETIME      NULL,
    deleted_by       INT           NULL,
    is_disabled      BIT           DEFAULT 0,
    points           INT           DEFAULT 0
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ux_member_username' AND object_id = OBJECT_ID('member'))
CREATE UNIQUE INDEX ux_member_username ON member(username) WHERE is_deleted = 0;
GO

-- ============================================================
-- 二、农产品交易
-- ============================================================
-- 2.1 product（注意：DAO 不使用 status 列；上下架用 offline_at IS NULL/NOT NULL 表达）
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'product')
CREATE TABLE product (
    product_id        INT IDENTITY(1,1) PRIMARY KEY,
    plot_id           INT NULL,
    product_name      NVARCHAR(100) NOT NULL,
    category          NVARCHAR(50)  NULL,
    price             DECIMAL(10,2) NULL,
    unit              NVARCHAR(20)  NULL,
    stock             INT           DEFAULT 0,
    origin            NVARCHAR(100) NULL,
    organic_cert      NVARCHAR(100) NULL,
    description       NVARCHAR(500) NULL,
    image_url         NVARCHAR(200) NULL,
    trace_code        NVARCHAR(100) NULL,
    max_per_order     INT           DEFAULT 9999,
    max_per_member    INT           DEFAULT 9999,
    offline_at        DATETIME      NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_product_plot_id' AND object_id = OBJECT_ID('product'))
CREATE INDEX ix_product_plot_id ON product(plot_id);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_product_offline_at' AND object_id = OBJECT_ID('product'))
CREATE INDEX ix_product_offline_at ON product(offline_at);
GO

-- 2.2 order_main（含 coupon_id / discount_amount / delivery_id 演进列）
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'order_main')
CREATE TABLE order_main (
    order_id           INT IDENTITY(1,1) PRIMARY KEY,
    member_id          INT NOT NULL,
    order_date         DATETIME NULL,
    total_amount       DECIMAL(10,2) NULL,
    status             NVARCHAR(20) NULL,
    shipping_address   NVARCHAR(200) NULL,
    receiver_name      NVARCHAR(50) NULL,
    receiver_phone     NVARCHAR(20) NULL,
    logistics_no       NVARCHAR(50) NULL,
    coupon_id          INT NULL,
    discount_amount    DECIMAL(10,2) NULL,
    delivery_id        INT NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_order_main_member_id' AND object_id = OBJECT_ID('order_main'))
CREATE INDEX ix_order_main_member_id ON order_main(member_id);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_order_main_status_date' AND object_id = OBJECT_ID('order_main'))
CREATE INDEX ix_order_main_status_date ON order_main(status, order_date);
GO

-- 2.3 order_item
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'order_item')
CREATE TABLE order_item (
    item_id     INT IDENTITY(1,1) PRIMARY KEY,
    order_id    INT NOT NULL,
    product_id  INT NOT NULL,
    quantity    INT NULL,
    unit_price  DECIMAL(10,2) NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_order_item_order_id' AND object_id = OBJECT_ID('order_item'))
CREATE INDEX ix_order_item_order_id ON order_item(order_id);
GO

-- 2.4 cart
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'cart')
CREATE TABLE cart (
    cart_id     INT IDENTITY(1,1) PRIMARY KEY,
    member_id   INT NOT NULL,
    product_id  INT NOT NULL,
    quantity    INT NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ux_cart_member_product' AND object_id = OBJECT_ID('cart'))
CREATE UNIQUE INDEX ux_cart_member_product ON cart(member_id, product_id);
GO

-- 2.5 delivery
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'delivery')
CREATE TABLE delivery (
    delivery_id      INT IDENTITY(1,1) PRIMARY KEY,
    delivery_name    NVARCHAR(100) NULL,
    description      NVARCHAR(500) NULL,
    price            DECIMAL(10,2) NULL,
    estimated_days   INT NULL,
    status           NVARCHAR(20) NULL,
    created_at       DATETIME NULL
);
GO

-- 2.6 coupon + member_coupon（coupon 系统 — init_full 没有，DAO 依赖）
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'coupon')
CREATE TABLE coupon (
    coupon_id          INT IDENTITY(1,1) PRIMARY KEY,
    code               NVARCHAR(50) NOT NULL,
    name               NVARCHAR(100) NULL,
    type               NVARCHAR(20) NULL,
    discount_amount    DECIMAL(10,2) NULL,
    min_order_amount   DECIMAL(10,2) NULL,
    start_date         DATE NULL,
    end_date           DATE NULL,
    total_quantity     INT NULL,
    used_quantity      INT DEFAULT 0,
    status             NVARCHAR(20) NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'member_coupon')
CREATE TABLE member_coupon (
    member_coupon_id  INT IDENTITY(1,1) PRIMARY KEY,
    member_id         INT NOT NULL,
    coupon_id         INT NOT NULL,
    status            NVARCHAR(20) NULL,
    claim_date        DATETIME NULL,
    used_date         DATETIME NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_member_coupon_member_id' AND object_id = OBJECT_ID('member_coupon'))
CREATE INDEX ix_member_coupon_member_id ON member_coupon(member_id);
GO

-- 2.7 review（评价系统 — init_full 没有，DAO 依赖）
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'review')
CREATE TABLE review (
    review_id     INT IDENTITY(1,1) PRIMARY KEY,
    product_id    INT NOT NULL,
    member_id     INT NOT NULL,
    order_id      INT NULL,
    item_id       INT NULL,
    rating        INT NOT NULL,
    content       NVARCHAR(1000) NULL,
    review_date   DATETIME NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = 'ck_review_rating' AND parent_object_id = OBJECT_ID('review'))
ALTER TABLE review ADD CONSTRAINT ck_review_rating CHECK (rating BETWEEN 1 AND 5);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ux_review_member_product' AND object_id = OBJECT_ID('review'))
CREATE UNIQUE INDEX ux_review_member_product ON review(member_id, product_id);
GO

-- ============================================================
-- 三、农事服务核心
-- ============================================================
-- 3.1 plot
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'plot')
CREATE TABLE plot (
    plot_id      INT IDENTITY(1,1) PRIMARY KEY,
    plot_name    NVARCHAR(100) NULL,
    location     NVARCHAR(200) NULL,
    area         DECIMAL(10,2) NULL,
    soil_type    NVARCHAR(50)  NULL,
    facilities   NVARCHAR(200) NULL,
    rent_price   DECIMAL(10,2) NULL,
    status       NVARCHAR(20)  NULL,
    farm_id      INT NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_plot_status' AND object_id = OBJECT_ID('plot'))
CREATE INDEX ix_plot_status ON plot(status);
GO

-- 3.2 farming_record（含 reserved / deposit_status 演进列）
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'farming_record')
CREATE TABLE farming_record (
    record_id        INT IDENTITY(1,1) PRIMARY KEY,
    member_id        INT NULL,
    plot_id          INT NULL,
    farming_mode     NVARCHAR(50) NULL,
    apply_date       DATETIME NULL,
    approval_status  NVARCHAR(20) NULL,
    deposit          DECIMAL(10,2) NULL,
    start_date       DATE NULL,
    end_date         DATE NULL,
    farming_status   NVARCHAR(20) NULL,
    agreement_no     NVARCHAR(50) NULL,
    reserved         NVARCHAR(20) NULL,
    deposit_status   NVARCHAR(20) NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_farming_record_member_id' AND object_id = OBJECT_ID('farming_record'))
CREATE INDEX ix_farming_record_member_id ON farming_record(member_id);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_farming_record_plot_id' AND object_id = OBJECT_ID('farming_record'))
CREATE INDEX ix_farming_record_plot_id ON farming_record(plot_id);
GO

-- 3.3 farming_crop_detail — DAO 字段，非 PDF 字段
-- PDF 写的 crop_name/plant_date/harvest_date/yield_amount
-- DAO 实际写: record_id, crop_id, plant_area, sow_date, expected_harvest_date
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'farming_crop_detail')
CREATE TABLE farming_crop_detail (
    detail_id              INT IDENTITY(1,1) PRIMARY KEY,
    record_id              INT NOT NULL,
    crop_id                INT NULL,
    plant_area             DECIMAL(10,2) NULL,
    sow_date               DATE NULL,
    expected_harvest_date  DATE NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_farming_crop_detail_record_id' AND object_id = OBJECT_ID('farming_crop_detail'))
CREATE INDEX ix_farming_crop_detail_record_id ON farming_crop_detail(record_id);
GO

-- 3.4 farming_task — 不是 task_node / worker_task
-- DAO 字段: task_type, plan_date, staff_id, task_status（非 task_name, planned_date, assignee_id）
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'farming_task')
CREATE TABLE farming_task (
    task_id       INT IDENTITY(1,1) PRIMARY KEY,
    record_id     INT NOT NULL,
    task_type     NVARCHAR(50) NULL,
    task_stage    NVARCHAR(50) NULL,
    plan_date     DATE NULL,
    actual_date   DATE NULL,
    staff_id      INT NULL,
    task_status   NVARCHAR(20) NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_farming_task_record_id' AND object_id = OBJECT_ID('farming_task'))
CREATE INDEX ix_farming_task_record_id ON farming_task(record_id);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_farming_task_staff_id' AND object_id = OBJECT_ID('farming_task'))
CREATE INDEX ix_farming_task_staff_id ON farming_task(staff_id);
GO

-- 3.5 adoption_resource（含 offline_at 演进列）
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'adoption_resource')
CREATE TABLE adoption_resource (
    resource_id     INT IDENTITY(1,1) PRIMARY KEY,
    resource_name   NVARCHAR(100) NULL,
    resource_type   NVARCHAR(50) NULL,
    price           DECIMAL(10,2) NULL,
    stock           INT DEFAULT 0,
    description     NVARCHAR(500) NULL,
    image_url       NVARCHAR(200) NULL,
    status          NVARCHAR(20) NULL,
    offline_at      DATETIME NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_adoption_resource_offline_at' AND object_id = OBJECT_ID('adoption_resource'))
CREATE INDEX ix_adoption_resource_offline_at ON adoption_resource(offline_at);
GO

-- 3.6 adoption_record
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'adoption_record')
CREATE TABLE adoption_record (
    record_id         INT IDENTITY(1,1) PRIMARY KEY,
    member_id         INT NULL,
    resource_id       INT NULL,
    quantity          INT NULL,
    total_price       DECIMAL(10,2) NULL,
    apply_date        DATETIME NULL,
    approval_status   NVARCHAR(20) NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_adoption_record_member_id' AND object_id = OBJECT_ID('adoption_record'))
CREATE INDEX ix_adoption_record_member_id ON adoption_record(member_id);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_adoption_record_status_date' AND object_id = OBJECT_ID('adoption_record'))
CREATE INDEX ix_adoption_record_status_date ON adoption_record(approval_status, apply_date);
GO

-- 3.7 adoption_task — 不是 adoption_task_node
-- DAO 字段: task_name, planned_date, staff_id, task_status
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'adoption_task')
CREATE TABLE adoption_task (
    task_id              INT IDENTITY(1,1) PRIMARY KEY,
    adoption_record_id   INT NOT NULL,
    task_name            NVARCHAR(100) NULL,
    task_stage           NVARCHAR(50) NULL,
    planned_date         DATE NULL,
    actual_date          DATE NULL,
    staff_id             INT NULL,
    task_status          NVARCHAR(20) NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_adoption_task_record_id' AND object_id = OBJECT_ID('adoption_task'))
CREATE INDEX ix_adoption_task_record_id ON adoption_task(adoption_record_id);
GO

-- 3.8 progress_report
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'progress_report')
CREATE TABLE progress_report (
    report_id    INT IDENTITY(1,1) PRIMARY KEY,
    task_id      INT NOT NULL,
    staff_id     INT NULL,
    report_date  DATETIME NULL,
    farm_stage   NVARCHAR(50) NULL,
    content      NVARCHAR(1000) NULL,
    image_url    NVARCHAR(200) NULL
);
GO

-- 3.9 adoption_progress_report
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'adoption_progress_report')
CREATE TABLE adoption_progress_report (
    report_id    INT IDENTITY(1,1) PRIMARY KEY,
    task_id      INT NOT NULL,
    staff_id     INT NULL,
    report_date  DATETIME NULL,
    farm_stage   NVARCHAR(50) NULL,
    content      NVARCHAR(1000) NULL,
    image_url    NVARCHAR(200) NULL
);
GO

-- 3.10 crop（作物字典 — FarmingCropDetailDao JOIN 用）
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'crop')
CREATE TABLE crop (
    crop_id            INT IDENTITY(1,1) PRIMARY KEY,
    crop_name          NVARCHAR(100) NULL,
    variety            NVARCHAR(100) NULL,
    growth_cycle       INT NULL,
    plant_season       NVARCHAR(50) NULL,
    organic_standard   NVARCHAR(50) NULL
);
GO

-- ============================================================
-- 四、农庄人员作业
-- ============================================================
-- 4.1 worker（含 assigned_plot_id 演进列）
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'worker')
CREATE TABLE worker (
    worker_id            INT IDENTITY(1,1) PRIMARY KEY,
    worker_name          NVARCHAR(50) NULL,
    phone                NVARCHAR(20) NULL,
    role                 NVARCHAR(20) NULL,
    id_card              NVARCHAR(20) NULL,
    created_at           DATETIME NULL,
    status               NVARCHAR(20) NULL,
    assigned_plot_id     INT NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'fk_worker_assigned_plot')
ALTER TABLE worker ADD CONSTRAINT fk_worker_assigned_plot FOREIGN KEY (assigned_plot_id) REFERENCES plot(plot_id);
GO

-- ============================================================
-- 五、平台运营管控
-- ============================================================
-- 5.1 refund_request（含 bank_* / original_payment_* 演进列）
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'refund_request')
CREATE TABLE refund_request (
    refund_id                  INT IDENTITY(1,1) PRIMARY KEY,
    order_id                   INT NULL,
    member_id                  INT NULL,
    refund_amount              DECIMAL(10,2) NULL,
    reason                     NVARCHAR(500) NULL,
    status                     NVARCHAR(20) NULL,
    apply_date                 DATETIME NULL,
    process_date               DATETIME NULL,
    process_by                 INT NULL,
    bank_account               NVARCHAR(50) NULL,
    bank_name                  NVARCHAR(100) NULL,
    account_name               NVARCHAR(50) NULL,
    original_payment_method    NVARCHAR(50) NULL,
    original_transaction_id    INT NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_refund_request_member_id' AND object_id = OBJECT_ID('refund_request'))
CREATE INDEX ix_refund_request_member_id ON refund_request(member_id);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_refund_request_status_date' AND object_id = OBJECT_ID('refund_request'))
CREATE INDEX ix_refund_request_status_date ON refund_request(status, apply_date);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ux_refund_request_dedup' AND object_id = OBJECT_ID('refund_request'))
CREATE UNIQUE INDEX ux_refund_request_dedup ON refund_request(order_id, member_id, refund_amount) WHERE status <> N'已拒绝';
GO

-- 5.2 approval_flow
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'approval_flow')
CREATE TABLE approval_flow (
    flow_id        INT IDENTITY(1,1) PRIMARY KEY,
    flow_name      NVARCHAR(100) NULL,
    business_type  NVARCHAR(50) NULL,
    flow_steps     NVARCHAR(500) NULL,
    created_at     DATETIME NULL,
    created_by     INT NULL,
    status         NVARCHAR(20) NULL
);
GO

-- 5.3 approval_record
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'approval_record')
CREATE TABLE approval_record (
    record_id           INT IDENTITY(1,1) PRIMARY KEY,
    business_type       NVARCHAR(50) NULL,
    business_id         INT NULL,
    member_id           INT NULL,
    status              NVARCHAR(20) NULL,
    current_step        NVARCHAR(50) NULL,
    apply_date          DATETIME NULL,
    approve_date        DATETIME NULL,
    approver_id         INT NULL,
    approver_comment    NVARCHAR(500) NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_approval_record_biz' AND object_id = OBJECT_ID('approval_record'))
CREATE INDEX ix_approval_record_biz ON approval_record(business_type, business_id);
GO

-- 5.4 payment_transaction
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'payment_transaction')
CREATE TABLE payment_transaction (
    transaction_id     INT IDENTITY(1,1) PRIMARY KEY,
    order_id           INT NULL,
    member_id          INT NULL,
    type               NVARCHAR(20) NULL,
    amount             DECIMAL(10,2) NULL,
    payment_method     NVARCHAR(50) NULL,
    status             NVARCHAR(20) NULL,
    transaction_date   DATETIME NULL,
    remark             NVARCHAR(200) NULL
);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_payment_tx_order_id' AND object_id = OBJECT_ID('payment_transaction'))
CREATE INDEX ix_payment_tx_order_id ON payment_transaction(order_id);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_payment_tx_member_id' AND object_id = OBJECT_ID('payment_transaction'))
CREATE INDEX ix_payment_tx_member_id ON payment_transaction(member_id);
GO

PRINT N'init_project_full.sql done. Schema matches current DAO access (farming_task + adoption_task + farming_crop_detail fields corrected).';
GO