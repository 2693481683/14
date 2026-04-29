-- 超市管理系统数据库表结构
-- 数据库: supermarket_management
-- 字符集: utf8mb4
-- 版本: 2.0 (优化版)
-- 优化内容: 
--   1. 删除冗余名称字段，通过关联查询获取
--   2. 添加乐观锁版本号
--   3. 添加外键约束
--   4. 添加复合索引优化查询
--   5. 添加CHECK约束

-- 创建数据库
CREATE DATABASE IF NOT EXISTS supermarket_management 
DEFAULT CHARACTER SET utf8mb4 
DEFAULT COLLATE utf8mb4_general_ci;

USE supermarket_management;

-- ==================== 商品管理模块 ====================

-- 1. 商品分类表
CREATE TABLE IF NOT EXISTS product_category (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    category_code VARCHAR(50) NOT NULL COMMENT '分类编码',
    category_name VARCHAR(100) NOT NULL COMMENT '分类名称',
    parent_id BIGINT DEFAULT 0 COMMENT '父分类ID，0为顶级分类',
    category_level TINYINT DEFAULT 1 COMMENT '分类层级（1：一级，2：二级，3：三级）',
    sort_order INT DEFAULT 0 COMMENT '排序',
    status TINYINT DEFAULT 1 COMMENT '状态（0：禁用，1：启用）',
    version INT DEFAULT 0 COMMENT '乐观锁版本号',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_parent_id (parent_id),
    INDEX idx_parent_level (parent_id, category_level),
    UNIQUE KEY uk_category_code (category_code),
    CONSTRAINT chk_category_level CHECK (category_level IN (1, 2, 3)),
    CONSTRAINT chk_category_status CHECK (status IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品分类表';

-- 2. 商品基础信息表
CREATE TABLE IF NOT EXISTS product (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    product_code VARCHAR(50) NOT NULL COMMENT '商品编码',
    product_name VARCHAR(200) NOT NULL COMMENT '商品名称',
    category_id BIGINT NOT NULL COMMENT '商品分类ID',
    barcode VARCHAR(50) COMMENT '条形码',
    unit VARCHAR(20) COMMENT '单位（个、盒、箱等）',
    purchase_price DECIMAL(10, 2) DEFAULT 0.00 COMMENT '采购价',
    sale_price DECIMAL(10, 2) DEFAULT 0.00 COMMENT '销售价',
    member_price DECIMAL(10, 2) DEFAULT 0.00 COMMENT '会员价',
    minimum_stock INT DEFAULT 0 COMMENT '最低库存（预警值）',
    maximum_stock INT DEFAULT 99999 COMMENT '最高库存',
    shelf_life_days INT COMMENT '保质期（天）',
    description TEXT COMMENT '商品描述',
    image_url VARCHAR(500) COMMENT '商品图片URL',
    supplier VARCHAR(200) COMMENT '供应商',
    brand VARCHAR(100) COMMENT '品牌',
    status TINYINT DEFAULT 1 COMMENT '状态（0：下架，1：上架，2：禁用）',
    version INT DEFAULT 0 COMMENT '乐观锁版本号',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_category_id (category_id),
    INDEX idx_category_status (category_id, status),
    UNIQUE KEY uk_product_code (product_code),
    UNIQUE KEY uk_barcode (barcode),
    CONSTRAINT fk_product_category FOREIGN KEY (category_id) REFERENCES product_category(id),
    CONSTRAINT chk_product_purchase_price CHECK (purchase_price >= 0),
    CONSTRAINT chk_product_sale_price CHECK (sale_price >= 0),
    CONSTRAINT chk_product_min_stock CHECK (minimum_stock >= 0),
    CONSTRAINT chk_product_status CHECK (status IN (0, 1, 2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品基础信息表';

-- 3. 货架信息表
CREATE TABLE IF NOT EXISTS shelf (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    shelf_code VARCHAR(50) NOT NULL COMMENT '货架编码',
    shelf_name VARCHAR(100) NOT NULL COMMENT '货架名称',
    location VARCHAR(200) COMMENT '货架位置（如：A区-第1排）',
    capacity INT COMMENT '货架容量',
    status TINYINT DEFAULT 1 COMMENT '状态（0：禁用，1：启用）',
    version INT DEFAULT 0 COMMENT '乐观锁版本号',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    UNIQUE KEY uk_shelf_code (shelf_code),
    CONSTRAINT chk_shelf_capacity CHECK (capacity > 0),
    CONSTRAINT chk_shelf_status CHECK (status IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='货架信息表';

-- 4. 商品货架陈列表
CREATE TABLE IF NOT EXISTS product_shelf (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    shelf_id BIGINT NOT NULL COMMENT '货架ID',
    display_quantity INT DEFAULT 0 COMMENT '陈列数量',
    display_position VARCHAR(100) COMMENT '陈列位置（如：第2层）',
    last_display_time DATETIME COMMENT '最后陈列时间',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_product_id (product_id),
    INDEX idx_shelf_id (shelf_id),
    INDEX idx_product_shelf (product_id, shelf_id),
    CONSTRAINT fk_ps_product FOREIGN KEY (product_id) REFERENCES product(id),
    CONSTRAINT fk_ps_shelf FOREIGN KEY (shelf_id) REFERENCES shelf(id),
    CONSTRAINT chk_ps_quantity CHECK (display_quantity >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品货架陈列表';

-- ==================== 采购管理模块 ====================

-- 5. 采购申请表
CREATE TABLE IF NOT EXISTS purchase_request (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    request_no VARCHAR(50) NOT NULL COMMENT '采购申请单号',
    category_id BIGINT COMMENT '商品分类ID',
    request_reason TEXT COMMENT '申请原因',
    total_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '申请总金额',
    budget_year INT COMMENT '预算年度',
    budget_month INT COMMENT '预算月度',
    budget_remaining DECIMAL(12, 2) COMMENT '预算剩余金额（申请时的快照）',
    status TINYINT DEFAULT 0 COMMENT '状态（0：草稿，1：待审批，2：审批通过，3：审批驳回，4：已入库）',
    applicant_id BIGINT COMMENT '申请人ID',
    approver_id BIGINT COMMENT '审批人ID',
    approve_remark TEXT COMMENT '审批备注',
    approve_time DATETIME COMMENT '审批时间',
    version INT DEFAULT 0 COMMENT '乐观锁版本号',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_status (status),
    INDEX idx_status_create (status, create_time),
    INDEX idx_category_year (category_id, budget_year, budget_month),
    UNIQUE KEY uk_request_no (request_no),
    CONSTRAINT fk_pr_category FOREIGN KEY (category_id) REFERENCES product_category(id),
    CONSTRAINT chk_pr_amount CHECK (total_amount >= 0),
    CONSTRAINT chk_pr_budget_month CHECK (budget_month BETWEEN 0 AND 12),
    CONSTRAINT chk_pr_status CHECK (status IN (0, 1, 2, 3, 4))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='采购申请表';

-- 6. 采购申请明细表
CREATE TABLE IF NOT EXISTS purchase_request_item (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    request_id BIGINT NOT NULL COMMENT '采购申请单ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    product_code VARCHAR(50) COMMENT '商品编码（业务快照）',
    product_name VARCHAR(200) COMMENT '商品名称（业务快照）',
    unit VARCHAR(20) COMMENT '单位（业务快照）',
    purchase_price DECIMAL(10, 2) DEFAULT 0.00 COMMENT '采购单价',
    request_quantity INT DEFAULT 1 COMMENT '申请数量',
    total_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '小计金额',
    received_quantity INT DEFAULT 0 COMMENT '已入库数量',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_request_id (request_id),
    INDEX idx_product_id (product_id),
    INDEX idx_request_product (request_id, product_id),
    CONSTRAINT fk_pri_request FOREIGN KEY (request_id) REFERENCES purchase_request(id),
    CONSTRAINT fk_pri_product FOREIGN KEY (product_id) REFERENCES product(id),
    CONSTRAINT chk_pri_price CHECK (purchase_price >= 0),
    CONSTRAINT chk_pri_quantity CHECK (request_quantity > 0),
    CONSTRAINT chk_pri_received CHECK (received_quantity >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='采购申请明细表';

-- 7. 采购审批记录表
CREATE TABLE IF NOT EXISTS purchase_approval (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    request_id BIGINT NOT NULL COMMENT '采购申请单ID',
    approval_level TINYINT DEFAULT 1 COMMENT '审批级别（1：一级审批，2：二级审批等）',
    approver_id BIGINT COMMENT '审批人ID',
    approval_status TINYINT DEFAULT 0 COMMENT '审批状态（0：待审批，1：通过，2：驳回）',
    approval_remark TEXT COMMENT '审批备注',
    approval_time DATETIME COMMENT '审批时间',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_request_id (request_id),
    INDEX idx_request_level (request_id, approval_level),
    CONSTRAINT fk_pa_request FOREIGN KEY (request_id) REFERENCES purchase_request(id),
    CONSTRAINT chk_pa_level CHECK (approval_level >= 1),
    CONSTRAINT chk_pa_status CHECK (approval_status IN (0, 1, 2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='采购审批记录表';

-- 8. 入库记录表
CREATE TABLE IF NOT EXISTS stock_in (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    stock_in_no VARCHAR(50) NOT NULL COMMENT '入库单号',
    request_id BIGINT COMMENT '关联采购申请单ID',
    stock_in_type TINYINT DEFAULT 1 COMMENT '入库类型（1：采购入库，2：退货入库，3：盘点入库）',
    total_quantity INT DEFAULT 0 COMMENT '入库总数量',
    total_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '入库总金额',
    operator_id BIGINT COMMENT '操作人ID',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_request_id (request_id),
    INDEX idx_type_create (stock_in_type, create_time),
    UNIQUE KEY uk_stock_in_no (stock_in_no),
    CONSTRAINT fk_si_request FOREIGN KEY (request_id) REFERENCES purchase_request(id),
    CONSTRAINT chk_si_quantity CHECK (total_quantity > 0),
    CONSTRAINT chk_si_amount CHECK (total_amount >= 0),
    CONSTRAINT chk_si_type CHECK (stock_in_type IN (1, 2, 3))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='入库记录表';

-- 9. 入库明细表
CREATE TABLE IF NOT EXISTS stock_in_item (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    stock_in_id BIGINT NOT NULL COMMENT '入库单ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    product_code VARCHAR(50) COMMENT '商品编码（业务快照）',
    product_name VARCHAR(200) COMMENT '商品名称（业务快照）',
    unit VARCHAR(20) COMMENT '单位（业务快照）',
    purchase_price DECIMAL(10, 2) DEFAULT 0.00 COMMENT '采购单价',
    quantity INT DEFAULT 1 COMMENT '入库数量',
    production_date DATE COMMENT '生产日期',
    expiry_date DATE COMMENT '过期日期',
    batch_no VARCHAR(50) COMMENT '批次号',
    shelf_id BIGINT COMMENT '入库货架ID',
    total_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '小计金额',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_stock_in_id (stock_in_id),
    INDEX idx_product_id (product_id),
    INDEX idx_expiry_date (expiry_date),
    INDEX idx_product_batch (product_id, batch_no),
    INDEX idx_expiry_status (expiry_date),
    CONSTRAINT fk_sii_stock_in FOREIGN KEY (stock_in_id) REFERENCES stock_in(id),
    CONSTRAINT fk_sii_product FOREIGN KEY (product_id) REFERENCES product(id),
    CONSTRAINT fk_sii_shelf FOREIGN KEY (shelf_id) REFERENCES shelf(id),
    CONSTRAINT chk_sii_price CHECK (purchase_price >= 0),
    CONSTRAINT chk_sii_quantity CHECK (quantity > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='入库明细表';

-- ==================== 库存管理模块 ====================

-- 10. 库存表 (核心表，添加乐观锁)
CREATE TABLE IF NOT EXISTS stock (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    category_id BIGINT COMMENT '商品分类ID',
    batch_no VARCHAR(50) COMMENT '批次号',
    production_date DATE COMMENT '生产日期',
    expiry_date DATE COMMENT '过期日期',
    total_quantity INT DEFAULT 0 COMMENT '库存总数量',
    shelf_id BIGINT COMMENT '货架ID',
    purchase_price DECIMAL(10, 2) DEFAULT 0.00 COMMENT '采购单价',
    total_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '库存总金额',
    warning_status TINYINT DEFAULT 0 COMMENT '预警状态（0：正常，1：库存不足，2：临期，3：已过期）',
    last_stock_time DATETIME COMMENT '最后库存变动时间',
    version INT DEFAULT 0 COMMENT '乐观锁版本号',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_product_id (product_id),
    INDEX idx_expiry_date (expiry_date),
    INDEX idx_warning_status (warning_status),
    INDEX idx_batch_no (batch_no),
    INDEX idx_product_batch (product_id, batch_no),
    INDEX idx_expiry_warning (expiry_date, warning_status),
    INDEX idx_category_id (category_id),
    CONSTRAINT fk_stock_product FOREIGN KEY (product_id) REFERENCES product(id),
    CONSTRAINT fk_stock_category FOREIGN KEY (category_id) REFERENCES product_category(id),
    CONSTRAINT fk_stock_shelf FOREIGN KEY (shelf_id) REFERENCES shelf(id),
    CONSTRAINT chk_stock_quantity CHECK (total_quantity >= 0),
    CONSTRAINT chk_stock_price CHECK (purchase_price >= 0),
    CONSTRAINT chk_stock_warning CHECK (warning_status IN (0, 1, 2, 3))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='库存表';

-- 11. 库存变更记录表
CREATE TABLE IF NOT EXISTS stock_record (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    record_no VARCHAR(50) NOT NULL COMMENT '记录编号',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    batch_no VARCHAR(50) COMMENT '批次号',
    record_type TINYINT NOT NULL COMMENT '记录类型（1：入库，2：出库，3：销售，4：退货，5：盘点，6：临期下架，7：损耗）',
    change_quantity INT NOT NULL COMMENT '变更数量（正数增加，负数减少）',
    before_quantity INT COMMENT '变更前数量',
    after_quantity INT COMMENT '变更后数量',
    purchase_price DECIMAL(10, 2) COMMENT '采购单价',
    change_amount DECIMAL(12, 2) COMMENT '变更金额',
    reference_id BIGINT COMMENT '关联单据ID（如入库单ID、销售单ID等）',
    reference_no VARCHAR(50) COMMENT '关联单据编号',
    operator_id BIGINT COMMENT '操作人ID',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_product_id (product_id),
    INDEX idx_record_type (record_type),
    INDEX idx_create_time (create_time),
    INDEX idx_product_type (product_id, record_type),
    INDEX idx_product_create (product_id, create_time),
    UNIQUE KEY uk_record_no (record_no),
    CONSTRAINT fk_sr_product FOREIGN KEY (product_id) REFERENCES product(id),
    CONSTRAINT chk_sr_type CHECK (record_type IN (1, 2, 3, 4, 5, 6, 7))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='库存变更记录表';

-- 12. 盘点主表
CREATE TABLE IF NOT EXISTS stock_check (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    check_no VARCHAR(50) NOT NULL COMMENT '盘点单号',
    check_name VARCHAR(200) COMMENT '盘点名称',
    check_type TINYINT DEFAULT 1 COMMENT '盘点类型（1：全量盘点，2：分类盘点，3：临期商品盘点）',
    category_id BIGINT COMMENT '盘点分类ID（分类盘点时使用）',
    check_date DATE COMMENT '盘点日期',
    status TINYINT DEFAULT 0 COMMENT '状态（0：待开始，1：盘点中，2：待审核，3：已完成，4：已取消）',
    total_products INT DEFAULT 0 COMMENT '盘点商品总数',
    normal_count INT DEFAULT 0 COMMENT '正常数量',
    surplus_count INT DEFAULT 0 COMMENT '盘盈数量',
    deficit_count INT DEFAULT 0 COMMENT '盘亏数量',
    surplus_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '盘盈金额',
    deficit_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '盘亏金额',
    operator_id BIGINT COMMENT '盘点人ID',
    check_remark TEXT COMMENT '盘点备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_status (status),
    INDEX idx_status_date (status, check_date),
    UNIQUE KEY uk_check_no (check_no),
    CONSTRAINT fk_sc_category FOREIGN KEY (category_id) REFERENCES product_category(id),
    CONSTRAINT chk_sc_type CHECK (check_type IN (1, 2, 3)),
    CONSTRAINT chk_sc_status CHECK (status IN (0, 1, 2, 3, 4))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='盘点主表';

-- 13. 盘点明细表
CREATE TABLE IF NOT EXISTS stock_check_item (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    check_id BIGINT NOT NULL COMMENT '盘点单ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    batch_no VARCHAR(50) COMMENT '批次号',
    book_quantity INT DEFAULT 0 COMMENT '账面数量',
    actual_quantity INT DEFAULT 0 COMMENT '实际数量',
    difference_quantity INT DEFAULT 0 COMMENT '差异数量',
    purchase_price DECIMAL(10, 2) DEFAULT 0.00 COMMENT '采购单价',
    difference_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '差异金额',
    check_status TINYINT DEFAULT 0 COMMENT '盘点状态（0：正常，1：盘盈，2：盘亏）',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_check_id (check_id),
    INDEX idx_product_id (product_id),
    INDEX idx_check_product (check_id, product_id),
    CONSTRAINT fk_sci_check FOREIGN KEY (check_id) REFERENCES stock_check(id),
    CONSTRAINT fk_sci_product FOREIGN KEY (product_id) REFERENCES product(id),
    CONSTRAINT chk_sci_book_qty CHECK (book_quantity >= 0),
    CONSTRAINT chk_sci_actual_qty CHECK (actual_quantity >= 0),
    CONSTRAINT chk_sci_status CHECK (check_status IN (0, 1, 2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='盘点明细表';

-- 14. 盘点整改报告表
CREATE TABLE IF NOT EXISTS stock_check_report (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    check_id BIGINT NOT NULL COMMENT '盘点单ID',
    report_no VARCHAR(50) NOT NULL COMMENT '报告编号',
    report_title VARCHAR(200) COMMENT '报告标题',
    total_surplus_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '总盘盈金额',
    total_deficit_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '总盘亏金额',
    cause_analysis TEXT COMMENT '原因分析',
    rectification_measures TEXT COMMENT '整改措施',
    responsible_person VARCHAR(100) COMMENT '责任人',
    deadline DATE COMMENT '整改期限',
    status TINYINT DEFAULT 0 COMMENT '状态（0：待整改，1：整改中，2：已完成）',
    completion_time DATETIME COMMENT '完成时间',
    completion_remark TEXT COMMENT '完成备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_check_id (check_id),
    UNIQUE KEY uk_report_no (report_no),
    CONSTRAINT fk_scr_check FOREIGN KEY (check_id) REFERENCES stock_check(id),
    CONSTRAINT chk_scr_status CHECK (status IN (0, 1, 2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='盘点整改报告表';

-- ==================== 销售管理模块 ====================

-- 15. 销售订单主表
CREATE TABLE IF NOT EXISTS sales_order (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    order_no VARCHAR(50) NOT NULL COMMENT '订单编号',
    order_type TINYINT DEFAULT 1 COMMENT '订单类型（1：零售，2：会员，3：批发）',
    customer_name VARCHAR(100) COMMENT '客户名称',
    customer_phone VARCHAR(20) COMMENT '客户电话',
    total_quantity INT DEFAULT 0 COMMENT '商品总数量',
    total_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '订单总金额',
    discount_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '优惠金额',
    actual_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '实付金额',
    payment_method TINYINT DEFAULT 1 COMMENT '支付方式（1：现金，2：微信，3：支付宝，4：银行卡，5：会员余额）',
    status TINYINT DEFAULT 1 COMMENT '状态（0：待付款，1：已付款，2：已发货，3：已完成，4：已取消，5：已退货）',
    cashier_id BIGINT COMMENT '收银员ID',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_status (status),
    INDEX idx_create_time (create_time),
    INDEX idx_status_create (status, create_time),
    UNIQUE KEY uk_order_no (order_no),
    CONSTRAINT chk_so_quantity CHECK (total_quantity > 0),
    CONSTRAINT chk_so_amount CHECK (total_amount >= 0),
    CONSTRAINT chk_so_actual CHECK (actual_amount >= 0),
    CONSTRAINT chk_so_type CHECK (order_type IN (1, 2, 3)),
    CONSTRAINT chk_so_payment CHECK (payment_method IN (1, 2, 3, 4, 5)),
    CONSTRAINT chk_so_status CHECK (status IN (0, 1, 2, 3, 4, 5))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='销售订单主表';

-- 16. 销售订单明细表
CREATE TABLE IF NOT EXISTS sales_order_item (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    order_id BIGINT NOT NULL COMMENT '订单ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    product_code VARCHAR(50) COMMENT '商品编码（业务快照）',
    product_name VARCHAR(200) COMMENT '商品名称（业务快照）',
    unit VARCHAR(20) COMMENT '单位（业务快照）',
    sale_price DECIMAL(10, 2) DEFAULT 0.00 COMMENT '销售单价',
    quantity INT DEFAULT 1 COMMENT '销售数量',
    total_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '小计金额',
    discount_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '优惠金额',
    actual_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '实际金额',
    batch_no VARCHAR(50) COMMENT '批次号',
    shelf_id BIGINT COMMENT '出货货架ID',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_order_id (order_id),
    INDEX idx_product_id (product_id),
    INDEX idx_order_product (order_id, product_id),
    CONSTRAINT fk_soi_order FOREIGN KEY (order_id) REFERENCES sales_order(id),
    CONSTRAINT fk_soi_product FOREIGN KEY (product_id) REFERENCES product(id),
    CONSTRAINT fk_soi_shelf FOREIGN KEY (shelf_id) REFERENCES shelf(id),
    CONSTRAINT chk_soi_price CHECK (sale_price >= 0),
    CONSTRAINT chk_soi_quantity CHECK (quantity > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='销售订单明细表';

-- 17. 退货申请表
CREATE TABLE IF NOT EXISTS sales_return (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    return_no VARCHAR(50) NOT NULL COMMENT '退货单号',
    order_id BIGINT COMMENT '原销售订单ID',
    order_no VARCHAR(50) COMMENT '原订单编号',
    customer_name VARCHAR(100) COMMENT '客户名称',
    customer_phone VARCHAR(20) COMMENT '客户电话',
    return_reason TEXT COMMENT '退货原因',
    total_quantity INT DEFAULT 0 COMMENT '退货总数量',
    total_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '退货总金额',
    status TINYINT DEFAULT 0 COMMENT '状态（0：待审核，1：审核通过，2：审核驳回，3：已退款）',
    applicant_id BIGINT COMMENT '申请人ID',
    approver_id BIGINT COMMENT '审批人ID',
    approve_remark TEXT COMMENT '审批备注',
    approve_time DATETIME COMMENT '审批时间',
    refund_time DATETIME COMMENT '退款时间',
    refund_method TINYINT COMMENT '退款方式（1：原路退回，2：现金，3：会员余额）',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_order_id (order_id),
    INDEX idx_status (status),
    INDEX idx_status_create (status, create_time),
    UNIQUE KEY uk_return_no (return_no),
    CONSTRAINT fk_sr_order FOREIGN KEY (order_id) REFERENCES sales_order(id),
    CONSTRAINT chk_sr_quantity CHECK (total_quantity > 0),
    CONSTRAINT chk_sr_amount CHECK (total_amount >= 0),
    CONSTRAINT chk_sr_status CHECK (status IN (0, 1, 2, 3)),
    CONSTRAINT chk_sr_refund CHECK (refund_method IN (1, 2, 3))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='退货申请表';

-- 18. 退货明细表
CREATE TABLE IF NOT EXISTS sales_return_item (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    return_id BIGINT NOT NULL COMMENT '退货单ID',
    order_item_id BIGINT COMMENT '原订单明细ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    product_code VARCHAR(50) COMMENT '商品编码（业务快照）',
    product_name VARCHAR(200) COMMENT '商品名称（业务快照）',
    unit VARCHAR(20) COMMENT '单位（业务快照）',
    sale_price DECIMAL(10, 2) DEFAULT 0.00 COMMENT '原销售单价',
    return_quantity INT DEFAULT 1 COMMENT '退货数量',
    return_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '退货金额',
    batch_no VARCHAR(50) COMMENT '批次号',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_return_id (return_id),
    INDEX idx_product_id (product_id),
    CONSTRAINT fk_sri_return FOREIGN KEY (return_id) REFERENCES sales_return(id),
    CONSTRAINT fk_sri_product FOREIGN KEY (product_id) REFERENCES product(id),
    CONSTRAINT chk_sri_price CHECK (sale_price >= 0),
    CONSTRAINT chk_sri_quantity CHECK (return_quantity > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='退货明细表';

-- ==================== 预算管理模块 ====================

-- 19. 预算配置表 (核心表，添加乐观锁)
CREATE TABLE IF NOT EXISTS budget_config (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    config_code VARCHAR(50) NOT NULL COMMENT '配置编码',
    category_id BIGINT NOT NULL COMMENT '商品分类ID',
    budget_year INT NOT NULL COMMENT '预算年度',
    budget_month INT DEFAULT 0 COMMENT '预算月度（0：年度预算，1-12：月度预算）',
    budget_type TINYINT DEFAULT 1 COMMENT '预算类型（1：年度预算，2：月度预算）',
    budget_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '预算金额',
    used_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '已使用金额',
    remaining_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '剩余金额',
    warning_threshold DECIMAL(5, 2) DEFAULT 90.00 COMMENT '预警阈值（百分比，如90表示90%）',
    status TINYINT DEFAULT 1 COMMENT '状态（0：禁用，1：启用）',
    remark TEXT COMMENT '备注',
    version INT DEFAULT 0 COMMENT '乐观锁版本号',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_category_id (category_id),
    INDEX idx_budget_year (budget_year),
    INDEX idx_category_year (category_id, budget_year, budget_month),
    INDEX idx_status (status),
    UNIQUE KEY uk_config_code (config_code),
    UNIQUE KEY uk_category_year_month (category_id, budget_year, budget_month),
    CONSTRAINT fk_bc_category FOREIGN KEY (category_id) REFERENCES product_category(id),
    CONSTRAINT chk_bc_year CHECK (budget_year > 2000),
    CONSTRAINT chk_bc_month CHECK (budget_month BETWEEN 0 AND 12),
    CONSTRAINT chk_bc_type CHECK (budget_type IN (1, 2)),
    CONSTRAINT chk_bc_amount CHECK (budget_amount >= 0),
    CONSTRAINT chk_bc_used CHECK (used_amount >= 0),
    CONSTRAINT chk_bc_remaining CHECK (remaining_amount >= 0),
    CONSTRAINT chk_bc_threshold CHECK (warning_threshold >= 0 AND warning_threshold <= 100),
    CONSTRAINT chk_bc_status CHECK (status IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预算配置表';

-- 20. 预算使用记录表
CREATE TABLE IF NOT EXISTS budget_record (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    record_no VARCHAR(50) NOT NULL COMMENT '记录编号',
    budget_config_id BIGINT NOT NULL COMMENT '预算配置ID',
    category_id BIGINT COMMENT '商品分类ID',
    budget_year INT COMMENT '预算年度',
    budget_month INT COMMENT '预算月度',
    record_type TINYINT NOT NULL COMMENT '记录类型（1：采购使用，2：预算调整，3：预警记录）',
    change_amount DECIMAL(12, 2) NOT NULL COMMENT '变更金额（正数增加预算，负数扣减预算）',
    before_amount DECIMAL(12, 2) COMMENT '变更前已使用金额',
    after_amount DECIMAL(12, 2) COMMENT '变更后已使用金额',
    before_remaining DECIMAL(12, 2) COMMENT '变更前剩余金额',
    after_remaining DECIMAL(12, 2) COMMENT '变更后剩余金额',
    reference_id BIGINT COMMENT '关联单据ID（如采购申请单ID）',
    reference_no VARCHAR(50) COMMENT '关联单据编号',
    operator_id BIGINT COMMENT '操作人ID',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_budget_config_id (budget_config_id),
    INDEX idx_record_type (record_type),
    INDEX idx_config_type (budget_config_id, record_type),
    INDEX idx_create_time (create_time),
    UNIQUE KEY uk_record_no (record_no),
    CONSTRAINT fk_br_config FOREIGN KEY (budget_config_id) REFERENCES budget_config(id),
    CONSTRAINT fk_br_category FOREIGN KEY (category_id) REFERENCES product_category(id),
    CONSTRAINT chk_br_type CHECK (record_type IN (1, 2, 3))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预算使用记录表';

-- 21. 预算预警记录表
CREATE TABLE IF NOT EXISTS budget_warning (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    warning_no VARCHAR(50) NOT NULL COMMENT '预警编号',
    budget_config_id BIGINT NOT NULL COMMENT '预算配置ID',
    category_id BIGINT COMMENT '商品分类ID',
    budget_year INT COMMENT '预算年度',
    budget_month INT COMMENT '预算月度',
    warning_type TINYINT DEFAULT 1 COMMENT '预警类型（1：额度预警，2：超支预警）',
    warning_level TINYINT DEFAULT 1 COMMENT '预警级别（1：一般，2：严重，3：紧急）',
    budget_amount DECIMAL(12, 2) COMMENT '预算金额',
    used_amount DECIMAL(12, 2) COMMENT '已使用金额',
    usage_rate DECIMAL(5, 2) COMMENT '使用率（百分比）',
    warning_threshold DECIMAL(5, 2) COMMENT '预警阈值（百分比）',
    request_amount DECIMAL(12, 2) COMMENT '触发预警的申请金额',
    status TINYINT DEFAULT 0 COMMENT '状态（0：未处理，1：已处理，2：已忽略）',
    handler_id BIGINT COMMENT '处理人ID',
    handle_remark TEXT COMMENT '处理备注',
    handle_time DATETIME COMMENT '处理时间',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_budget_config_id (budget_config_id),
    INDEX idx_status (status),
    INDEX idx_config_status (budget_config_id, status),
    INDEX idx_create_time (create_time),
    UNIQUE KEY uk_warning_no (warning_no),
    CONSTRAINT fk_bw_config FOREIGN KEY (budget_config_id) REFERENCES budget_config(id),
    CONSTRAINT fk_bw_category FOREIGN KEY (category_id) REFERENCES product_category(id),
    CONSTRAINT chk_bw_type CHECK (warning_type IN (1, 2)),
    CONSTRAINT chk_bw_level CHECK (warning_level IN (1, 2, 3)),
    CONSTRAINT chk_bw_status CHECK (status IN (0, 1, 2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预算预警记录表';

-- ==================== 巡检管理模块 ====================

-- 22. 巡检计划表
CREATE TABLE IF NOT EXISTS inspection_plan (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    plan_code VARCHAR(50) NOT NULL COMMENT '计划编码',
    plan_name VARCHAR(200) NOT NULL COMMENT '计划名称',
    category_id BIGINT NOT NULL COMMENT '商品分类ID',
    inspection_type TINYINT DEFAULT 1 COMMENT '巡检类型（1：日常巡检，2：周度巡检，3：月度巡检）',
    cycle_days INT DEFAULT 1 COMMENT '巡检周期（天）',
    next_inspection_date DATE COMMENT '下次巡检日期',
    inspection_items TEXT COMMENT '巡检项目（JSON格式存储多项检查内容）',
    responsible_person_id BIGINT COMMENT '负责人ID',
    status TINYINT DEFAULT 1 COMMENT '状态（0：禁用，1：启用）',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_category_id (category_id),
    INDEX idx_next_inspection_date (next_inspection_date),
    INDEX idx_status (status),
    UNIQUE KEY uk_plan_code (plan_code),
    CONSTRAINT fk_ip_category FOREIGN KEY (category_id) REFERENCES product_category(id),
    CONSTRAINT chk_ip_type CHECK (inspection_type IN (1, 2, 3)),
    CONSTRAINT chk_ip_cycle CHECK (cycle_days > 0),
    CONSTRAINT chk_ip_status CHECK (status IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='巡检计划表';

-- 23. 巡检记录表
CREATE TABLE IF NOT EXISTS inspection_record (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    record_no VARCHAR(50) NOT NULL COMMENT '记录编号',
    plan_id BIGINT COMMENT '关联巡检计划ID',
    category_id BIGINT COMMENT '商品分类ID',
    inspection_date DATE COMMENT '巡检日期',
    product_count INT DEFAULT 0 COMMENT '巡检商品总数',
    normal_count INT DEFAULT 0 COMMENT '正常数量',
    abnormal_count INT DEFAULT 0 COMMENT '异常数量',
    inspection_result TINYINT DEFAULT 1 COMMENT '巡检结果（1：正常，2：存在异常）',
    inspector_id BIGINT COMMENT '巡检人ID',
    inspection_remark TEXT COMMENT '巡检备注',
    next_inspection_date DATE COMMENT '下次巡检日期',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_plan_id (plan_id),
    INDEX idx_inspection_date (inspection_date),
    INDEX idx_plan_date (plan_id, inspection_date),
    UNIQUE KEY uk_record_no (record_no),
    CONSTRAINT fk_ir_plan FOREIGN KEY (plan_id) REFERENCES inspection_plan(id),
    CONSTRAINT fk_ir_category FOREIGN KEY (category_id) REFERENCES product_category(id),
    CONSTRAINT chk_ir_count CHECK (product_count >= 0),
    CONSTRAINT chk_ir_result CHECK (inspection_result IN (1, 2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='巡检记录表';

-- 24. 巡检商品明细表
CREATE TABLE IF NOT EXISTS inspection_record_item (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    record_id BIGINT NOT NULL COMMENT '巡检记录ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    batch_no VARCHAR(50) COMMENT '批次号',
    production_date DATE COMMENT '生产日期',
    expiry_date DATE COMMENT '过期日期',
    stock_quantity INT COMMENT '库存数量',
    shelf_life_status TINYINT DEFAULT 1 COMMENT '保质期状态（1：正常，2：临期，3：已过期）',
    days_to_expiry INT COMMENT '距离过期天数',
    quality_status TINYINT DEFAULT 1 COMMENT '质量状态（1：良好，2：轻微问题，3：严重问题）',
    loss_count INT DEFAULT 0 COMMENT '损耗次数',
    shelf_cycle_days INT COMMENT '已上架周期（天）',
    inspection_result TINYINT DEFAULT 1 COMMENT '巡检结果（1：正常，2：异常）',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_record_id (record_id),
    INDEX idx_product_id (product_id),
    INDEX idx_expiry_date (expiry_date),
    INDEX idx_record_product (record_id, product_id),
    CONSTRAINT fk_iri_record FOREIGN KEY (record_id) REFERENCES inspection_record(id),
    CONSTRAINT fk_iri_product FOREIGN KEY (product_id) REFERENCES product(id),
    CONSTRAINT chk_iri_shelf_status CHECK (shelf_life_status IN (1, 2, 3)),
    CONSTRAINT chk_iri_quality CHECK (quality_status IN (1, 2, 3)),
    CONSTRAINT chk_iri_loss CHECK (loss_count >= 0),
    CONSTRAINT chk_iri_result CHECK (inspection_result IN (1, 2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='巡检商品明细表';

-- 25. 临期下架记录表
CREATE TABLE IF NOT EXISTS expiry_removal (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    removal_no VARCHAR(50) NOT NULL COMMENT '下架单号',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    batch_no VARCHAR(50) COMMENT '批次号',
    production_date DATE COMMENT '生产日期',
    expiry_date DATE COMMENT '过期日期',
    stock_id BIGINT COMMENT '库存ID',
    removal_quantity INT DEFAULT 1 COMMENT '下架数量',
    purchase_price DECIMAL(10, 2) DEFAULT 0.00 COMMENT '采购单价',
    total_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '下架金额',
    removal_reason TEXT COMMENT '下架原因',
    removal_type TINYINT DEFAULT 1 COMMENT '下架类型（1：临期下架，2：过期下架，3：质量问题下架）',
    disposal_method TINYINT DEFAULT 0 COMMENT '处理方式（0：待处理，1：退回供应商，2：报损，3：捐赠）',
    status TINYINT DEFAULT 1 COMMENT '状态（0：待处理，1：已处理）',
    operator_id BIGINT COMMENT '操作人ID',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_product_id (product_id),
    INDEX idx_expiry_date (expiry_date),
    INDEX idx_status (status),
    UNIQUE KEY uk_removal_no (removal_no),
    CONSTRAINT fk_er_product FOREIGN KEY (product_id) REFERENCES product(id),
    CONSTRAINT fk_er_stock FOREIGN KEY (stock_id) REFERENCES stock(id),
    CONSTRAINT chk_er_quantity CHECK (removal_quantity > 0),
    CONSTRAINT chk_er_price CHECK (purchase_price >= 0),
    CONSTRAINT chk_er_type CHECK (removal_type IN (1, 2, 3)),
    CONSTRAINT chk_er_disposal CHECK (disposal_method IN (0, 1, 2, 3)),
    CONSTRAINT chk_er_status CHECK (status IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='临期下架记录表';

-- ==================== 待办提醒模块 ====================

-- 26. 待办提醒表
CREATE TABLE IF NOT EXISTS todo_notification (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    notification_no VARCHAR(50) NOT NULL COMMENT '提醒编号',
    notification_type TINYINT NOT NULL COMMENT '提醒类型（1：临期商品预警，2：库存短缺提醒，3：审批待办，4：采购到库通知，5：退货处理提醒，6：预算预警，7：巡检提醒）',
    notification_level TINYINT DEFAULT 1 COMMENT '提醒级别（1：一般，2：重要，3：紧急）',
    title VARCHAR(200) NOT NULL COMMENT '提醒标题',
    content TEXT COMMENT '提醒内容',
    reference_type TINYINT COMMENT '关联类型（1：商品，2：采购申请，3：销售订单，4：退货申请，5：预算，6：巡检计划，7：库存）',
    reference_id BIGINT COMMENT '关联业务ID',
    reference_no VARCHAR(50) COMMENT '关联业务编号',
    target_user_id BIGINT COMMENT '目标用户ID（为空表示所有人可见）',
    is_read TINYINT DEFAULT 0 COMMENT '是否已读（0：未读，1：已读）',
    read_time DATETIME COMMENT '读取时间',
    status TINYINT DEFAULT 0 COMMENT '状态（0：待处理，1：已处理，2：已忽略）',
    handle_time DATETIME COMMENT '处理时间',
    handle_remark TEXT COMMENT '处理备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_notification_type (notification_type),
    INDEX idx_target_user_id (target_user_id),
    INDEX idx_is_read (is_read),
    INDEX idx_create_time (create_time),
    INDEX idx_user_read (target_user_id, is_read),
    INDEX idx_type_create (notification_type, create_time),
    UNIQUE KEY uk_notification_no (notification_no),
    CONSTRAINT chk_tn_type CHECK (notification_type IN (1, 2, 3, 4, 5, 6, 7)),
    CONSTRAINT chk_tn_level CHECK (notification_level IN (1, 2, 3)),
    CONSTRAINT chk_tn_read CHECK (is_read IN (0, 1)),
    CONSTRAINT chk_tn_status CHECK (status IN (0, 1, 2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='待办提醒表';

-- ==================== 基础数据模块 ====================

-- 27. 供应商表
CREATE TABLE IF NOT EXISTS supplier (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    supplier_code VARCHAR(50) NOT NULL COMMENT '供应商编码',
    supplier_name VARCHAR(200) NOT NULL COMMENT '供应商名称',
    contact_person VARCHAR(100) COMMENT '联系人',
    contact_phone VARCHAR(20) COMMENT '联系电话',
    address VARCHAR(500) COMMENT '地址',
    email VARCHAR(100) COMMENT '邮箱',
    bank_name VARCHAR(200) COMMENT '开户银行',
    bank_account VARCHAR(50) COMMENT '银行账号',
    tax_number VARCHAR(50) COMMENT '税号',
    status TINYINT DEFAULT 1 COMMENT '状态（0：禁用，1：启用）',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    UNIQUE KEY uk_supplier_code (supplier_code),
    CONSTRAINT chk_sup_status CHECK (status IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='供应商表';

-- 28. 字典类型表
CREATE TABLE IF NOT EXISTS dict_type (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    dict_type VARCHAR(100) NOT NULL COMMENT '字典类型',
    dict_name VARCHAR(100) NOT NULL COMMENT '字典名称',
    status TINYINT DEFAULT 1 COMMENT '状态（0：禁用，1：启用）',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    UNIQUE KEY uk_dict_type (dict_type),
    CONSTRAINT chk_dt_status CHECK (status IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='字典类型表';

-- 29. 字典数据表
CREATE TABLE IF NOT EXISTS dict_data (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    dict_type VARCHAR(100) NOT NULL COMMENT '字典类型',
    dict_code VARCHAR(50) NOT NULL COMMENT '字典编码',
    dict_value VARCHAR(200) NOT NULL COMMENT '字典值',
    sort_order INT DEFAULT 0 COMMENT '排序',
    status TINYINT DEFAULT 1 COMMENT '状态（0：禁用，1：启用）',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_dict_type (dict_type),
    UNIQUE KEY uk_dict_type_code (dict_type, dict_code),
    CONSTRAINT chk_dd_status CHECK (status IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='字典数据表';
