-- 超市管理系统数据库初始化脚本
-- 数据库: supermarket_management
-- 字符集: utf8mb4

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
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_parent_id (parent_id),
    UNIQUE KEY uk_category_code (category_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品分类表';

-- 2. 商品基础信息表
CREATE TABLE IF NOT EXISTS product (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    product_code VARCHAR(50) NOT NULL COMMENT '商品编码',
    product_name VARCHAR(200) NOT NULL COMMENT '商品名称',
    category_id BIGINT NOT NULL COMMENT '商品分类ID',
    category_name VARCHAR(100) COMMENT '商品分类名称',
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
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_category_id (category_id),
    UNIQUE KEY uk_product_code (product_code),
    UNIQUE KEY uk_barcode (barcode)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品基础信息表';

-- 3. 货架信息表
CREATE TABLE IF NOT EXISTS shelf (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    shelf_code VARCHAR(50) NOT NULL COMMENT '货架编码',
    shelf_name VARCHAR(100) NOT NULL COMMENT '货架名称',
    location VARCHAR(200) COMMENT '货架位置（如：A区-第1排）',
    capacity INT COMMENT '货架容量',
    status TINYINT DEFAULT 1 COMMENT '状态（0：禁用，1：启用）',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    UNIQUE KEY uk_shelf_code (shelf_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='货架信息表';

-- 4. 商品货架陈列表
CREATE TABLE IF NOT EXISTS product_shelf (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    product_name VARCHAR(200) COMMENT '商品名称',
    shelf_id BIGINT NOT NULL COMMENT '货架ID',
    shelf_name VARCHAR(100) COMMENT '货架名称',
    display_quantity INT DEFAULT 0 COMMENT '陈列数量',
    display_position VARCHAR(100) COMMENT '陈列位置（如：第2层）',
    last_display_time DATETIME COMMENT '最后陈列时间',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_product_id (product_id),
    INDEX idx_shelf_id (shelf_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品货架陈列表';

-- ==================== 采购管理模块 ====================

-- 5. 采购申请表
CREATE TABLE IF NOT EXISTS purchase_request (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    request_no VARCHAR(50) NOT NULL COMMENT '采购申请单号',
    category_id BIGINT COMMENT '商品分类ID',
    category_name VARCHAR(100) COMMENT '商品分类名称',
    request_reason TEXT COMMENT '申请原因',
    total_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '申请总金额',
    budget_year INT COMMENT '预算年度',
    budget_month INT COMMENT '预算月度',
    budget_remaining DECIMAL(12, 2) COMMENT '预算剩余金额',
    status TINYINT DEFAULT 0 COMMENT '状态（0：草稿，1：待审批，2：审批通过，3：审批驳回，4：已入库）',
    applicant_id BIGINT COMMENT '申请人ID',
    applicant_name VARCHAR(100) COMMENT '申请人姓名',
    approver_id BIGINT COMMENT '审批人ID',
    approver_name VARCHAR(100) COMMENT '审批人姓名',
    approve_remark TEXT COMMENT '审批备注',
    approve_time DATETIME COMMENT '审批时间',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_status (status),
    UNIQUE KEY uk_request_no (request_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='采购申请表';

-- 6. 采购申请明细表
CREATE TABLE IF NOT EXISTS purchase_request_item (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    request_id BIGINT NOT NULL COMMENT '采购申请单ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    product_code VARCHAR(50) COMMENT '商品编码',
    product_name VARCHAR(200) COMMENT '商品名称',
    unit VARCHAR(20) COMMENT '单位',
    purchase_price DECIMAL(10, 2) DEFAULT 0.00 COMMENT '采购单价',
    request_quantity INT DEFAULT 1 COMMENT '申请数量',
    total_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '小计金额',
    received_quantity INT DEFAULT 0 COMMENT '已入库数量',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_request_id (request_id),
    INDEX idx_product_id (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='采购申请明细表';

-- 7. 采购审批记录表
CREATE TABLE IF NOT EXISTS purchase_approval (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    request_id BIGINT NOT NULL COMMENT '采购申请单ID',
    approval_level TINYINT DEFAULT 1 COMMENT '审批级别（1：一级审批，2：二级审批等）',
    approver_id BIGINT COMMENT '审批人ID',
    approver_name VARCHAR(100) COMMENT '审批人姓名',
    approval_status TINYINT DEFAULT 0 COMMENT '审批状态（0：待审批，1：通过，2：驳回）',
    approval_remark TEXT COMMENT '审批备注',
    approval_time DATETIME COMMENT '审批时间',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_request_id (request_id)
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
    operator_name VARCHAR(100) COMMENT '操作人姓名',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_request_id (request_id),
    UNIQUE KEY uk_stock_in_no (stock_in_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='入库记录表';

-- 9. 入库明细表
CREATE TABLE IF NOT EXISTS stock_in_item (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    stock_in_id BIGINT NOT NULL COMMENT '入库单ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    product_code VARCHAR(50) COMMENT '商品编码',
    product_name VARCHAR(200) COMMENT '商品名称',
    unit VARCHAR(20) COMMENT '单位',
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
    INDEX idx_expiry_date (expiry_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='入库明细表';

-- ==================== 库存管理模块 ====================

-- 10. 库存表
CREATE TABLE IF NOT EXISTS stock (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    product_code VARCHAR(50) COMMENT '商品编码',
    product_name VARCHAR(200) COMMENT '商品名称',
    category_id BIGINT COMMENT '商品分类ID',
    unit VARCHAR(20) COMMENT '单位',
    batch_no VARCHAR(50) COMMENT '批次号',
    production_date DATE COMMENT '生产日期',
    expiry_date DATE COMMENT '过期日期',
    total_quantity INT DEFAULT 0 COMMENT '库存总数量',
    shelf_id BIGINT COMMENT '货架ID',
    shelf_name VARCHAR(100) COMMENT '货架名称',
    purchase_price DECIMAL(10, 2) DEFAULT 0.00 COMMENT '采购单价',
    total_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '库存总金额',
    warning_status TINYINT DEFAULT 0 COMMENT '预警状态（0：正常，1：库存不足，2：临期，3：已过期）',
    last_stock_time DATETIME COMMENT '最后库存变动时间',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_product_id (product_id),
    INDEX idx_expiry_date (expiry_date),
    INDEX idx_warning_status (warning_status),
    INDEX idx_batch_no (batch_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='库存表';

-- 11. 库存变更记录表
CREATE TABLE IF NOT EXISTS stock_record (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    record_no VARCHAR(50) NOT NULL COMMENT '记录编号',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    product_code VARCHAR(50) COMMENT '商品编码',
    product_name VARCHAR(200) COMMENT '商品名称',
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
    operator_name VARCHAR(100) COMMENT '操作人姓名',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_product_id (product_id),
    INDEX idx_record_type (record_type),
    INDEX idx_create_time (create_time),
    UNIQUE KEY uk_record_no (record_no)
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
    operator_name VARCHAR(100) COMMENT '盘点人姓名',
    check_remark TEXT COMMENT '盘点备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_status (status),
    UNIQUE KEY uk_check_no (check_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='盘点主表';

-- 13. 盘点明细表
CREATE TABLE IF NOT EXISTS stock_check_item (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    check_id BIGINT NOT NULL COMMENT '盘点单ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    product_code VARCHAR(50) COMMENT '商品编码',
    product_name VARCHAR(200) COMMENT '商品名称',
    batch_no VARCHAR(50) COMMENT '批次号',
    unit VARCHAR(20) COMMENT '单位',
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
    INDEX idx_product_id (product_id)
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
    UNIQUE KEY uk_report_no (report_no)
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
    cashier_name VARCHAR(100) COMMENT '收银员姓名',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_status (status),
    INDEX idx_create_time (create_time),
    UNIQUE KEY uk_order_no (order_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='销售订单主表';

-- 16. 销售订单明细表
CREATE TABLE IF NOT EXISTS sales_order_item (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    order_id BIGINT NOT NULL COMMENT '订单ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    product_code VARCHAR(50) COMMENT '商品编码',
    product_name VARCHAR(200) COMMENT '商品名称',
    unit VARCHAR(20) COMMENT '单位',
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
    INDEX idx_product_id (product_id)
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
    applicant_name VARCHAR(100) COMMENT '申请人姓名',
    approver_id BIGINT COMMENT '审批人ID',
    approver_name VARCHAR(100) COMMENT '审批人姓名',
    approve_remark TEXT COMMENT '审批备注',
    approve_time DATETIME COMMENT '审批时间',
    refund_time DATETIME COMMENT '退款时间',
    refund_method TINYINT COMMENT '退款方式（1：原路退回，2：现金，3：会员余额）',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_order_id (order_id),
    INDEX idx_status (status),
    UNIQUE KEY uk_return_no (return_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='退货申请表';

-- 18. 退货明细表
CREATE TABLE IF NOT EXISTS sales_return_item (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    return_id BIGINT NOT NULL COMMENT '退货单ID',
    order_item_id BIGINT COMMENT '原订单明细ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    product_code VARCHAR(50) COMMENT '商品编码',
    product_name VARCHAR(200) COMMENT '商品名称',
    unit VARCHAR(20) COMMENT '单位',
    sale_price DECIMAL(10, 2) DEFAULT 0.00 COMMENT '原销售单价',
    return_quantity INT DEFAULT 1 COMMENT '退货数量',
    return_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '退货金额',
    batch_no VARCHAR(50) COMMENT '批次号',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_return_id (return_id),
    INDEX idx_product_id (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='退货明细表';

-- ==================== 预算管理模块 ====================

-- 19. 预算配置表
CREATE TABLE IF NOT EXISTS budget_config (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    config_code VARCHAR(50) NOT NULL COMMENT '配置编码',
    category_id BIGINT NOT NULL COMMENT '商品分类ID',
    category_name VARCHAR(100) COMMENT '商品分类名称',
    budget_year INT NOT NULL COMMENT '预算年度',
    budget_month INT DEFAULT 0 COMMENT '预算月度（0：年度预算，1-12：月度预算）',
    budget_type TINYINT DEFAULT 1 COMMENT '预算类型（1：年度预算，2：月度预算）',
    budget_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '预算金额',
    used_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '已使用金额',
    remaining_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '剩余金额',
    warning_threshold DECIMAL(5, 2) DEFAULT 90.00 COMMENT '预警阈值（百分比，如90表示90%）',
    status TINYINT DEFAULT 1 COMMENT '状态（0：禁用，1：启用）',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_category_id (category_id),
    INDEX idx_budget_year (budget_year),
    UNIQUE KEY uk_config_code (config_code),
    UNIQUE KEY uk_category_year_month (category_id, budget_year, budget_month)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预算配置表';

-- 20. 预算使用记录表
CREATE TABLE IF NOT EXISTS budget_record (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    record_no VARCHAR(50) NOT NULL COMMENT '记录编号',
    budget_config_id BIGINT NOT NULL COMMENT '预算配置ID',
    category_id BIGINT COMMENT '商品分类ID',
    category_name VARCHAR(100) COMMENT '商品分类名称',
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
    operator_name VARCHAR(100) COMMENT '操作人姓名',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_budget_config_id (budget_config_id),
    INDEX idx_record_type (record_type),
    UNIQUE KEY uk_record_no (record_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预算使用记录表';

-- 21. 预算预警记录表
CREATE TABLE IF NOT EXISTS budget_warning (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    warning_no VARCHAR(50) NOT NULL COMMENT '预警编号',
    budget_config_id BIGINT NOT NULL COMMENT '预算配置ID',
    category_id BIGINT COMMENT '商品分类ID',
    category_name VARCHAR(100) COMMENT '商品分类名称',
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
    handler_name VARCHAR(100) COMMENT '处理人姓名',
    handle_remark TEXT COMMENT '处理备注',
    handle_time DATETIME COMMENT '处理时间',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_budget_config_id (budget_config_id),
    INDEX idx_status (status),
    UNIQUE KEY uk_warning_no (warning_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预算预警记录表';

-- ==================== 巡检管理模块 ====================

-- 22. 巡检计划表
CREATE TABLE IF NOT EXISTS inspection_plan (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    plan_code VARCHAR(50) NOT NULL COMMENT '计划编码',
    plan_name VARCHAR(200) NOT NULL COMMENT '计划名称',
    category_id BIGINT NOT NULL COMMENT '商品分类ID',
    category_name VARCHAR(100) COMMENT '商品分类名称',
    inspection_type TINYINT DEFAULT 1 COMMENT '巡检类型（1：日常巡检，2：周度巡检，3：月度巡检）',
    cycle_days INT DEFAULT 1 COMMENT '巡检周期（天）',
    next_inspection_date DATE COMMENT '下次巡检日期',
    inspection_items TEXT COMMENT '巡检项目（JSON格式存储多项检查内容）',
    responsible_person_id BIGINT COMMENT '负责人ID',
    responsible_person_name VARCHAR(100) COMMENT '负责人姓名',
    status TINYINT DEFAULT 1 COMMENT '状态（0：禁用，1：启用）',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_category_id (category_id),
    INDEX idx_next_inspection_date (next_inspection_date),
    UNIQUE KEY uk_plan_code (plan_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='巡检计划表';

-- 23. 巡检记录表
CREATE TABLE IF NOT EXISTS inspection_record (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    record_no VARCHAR(50) NOT NULL COMMENT '记录编号',
    plan_id BIGINT COMMENT '关联巡检计划ID',
    category_id BIGINT COMMENT '商品分类ID',
    category_name VARCHAR(100) COMMENT '商品分类名称',
    inspection_date DATE COMMENT '巡检日期',
    product_count INT DEFAULT 0 COMMENT '巡检商品总数',
    normal_count INT DEFAULT 0 COMMENT '正常数量',
    abnormal_count INT DEFAULT 0 COMMENT '异常数量',
    inspection_result TINYINT DEFAULT 1 COMMENT '巡检结果（1：正常，2：存在异常）',
    inspector_id BIGINT COMMENT '巡检人ID',
    inspector_name VARCHAR(100) COMMENT '巡检人姓名',
    inspection_remark TEXT COMMENT '巡检备注',
    next_inspection_date DATE COMMENT '下次巡检日期',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_plan_id (plan_id),
    INDEX idx_inspection_date (inspection_date),
    UNIQUE KEY uk_record_no (record_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='巡检记录表';

-- 24. 巡检商品明细表
CREATE TABLE IF NOT EXISTS inspection_record_item (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    record_id BIGINT NOT NULL COMMENT '巡检记录ID',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    product_code VARCHAR(50) COMMENT '商品编码',
    product_name VARCHAR(200) COMMENT '商品名称',
    unit VARCHAR(20) COMMENT '单位',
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
    INDEX idx_expiry_date (expiry_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='巡检商品明细表';

-- 25. 临期下架记录表
CREATE TABLE IF NOT EXISTS expiry_removal (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    removal_no VARCHAR(50) NOT NULL COMMENT '下架单号',
    product_id BIGINT NOT NULL COMMENT '商品ID',
    product_code VARCHAR(50) COMMENT '商品编码',
    product_name VARCHAR(200) COMMENT '商品名称',
    batch_no VARCHAR(50) COMMENT '批次号',
    production_date DATE COMMENT '生产日期',
    expiry_date DATE COMMENT '过期日期',
    stock_id BIGINT COMMENT '库存ID',
    removal_quantity INT DEFAULT 1 COMMENT '下架数量',
    unit VARCHAR(20) COMMENT '单位',
    purchase_price DECIMAL(10, 2) DEFAULT 0.00 COMMENT '采购单价',
    total_amount DECIMAL(12, 2) DEFAULT 0.00 COMMENT '下架金额',
    removal_reason TEXT COMMENT '下架原因',
    removal_type TINYINT DEFAULT 1 COMMENT '下架类型（1：临期下架，2：过期下架，3：质量问题下架）',
    disposal_method TINYINT DEFAULT 0 COMMENT '处理方式（0：待处理，1：退回供应商，2：报损，3：捐赠）',
    status TINYINT DEFAULT 1 COMMENT '状态（0：待处理，1：已处理）',
    operator_id BIGINT COMMENT '操作人ID',
    operator_name VARCHAR(100) COMMENT '操作人姓名',
    remark TEXT COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '逻辑删除（0：未删除，1：已删除）',
    INDEX idx_product_id (product_id),
    INDEX idx_expiry_date (expiry_date),
    UNIQUE KEY uk_removal_no (removal_no)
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
    target_user_name VARCHAR(100) COMMENT '目标用户姓名',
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
    UNIQUE KEY uk_notification_no (notification_no)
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
    UNIQUE KEY uk_supplier_code (supplier_code)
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
    UNIQUE KEY uk_dict_type (dict_type)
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
    UNIQUE KEY uk_dict_type_code (dict_type, dict_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='字典数据表';

-- ==================== 初始化数据 ====================

-- 插入商品分类数据
INSERT INTO product_category (category_code, category_name, parent_id, category_level, sort_order, status) VALUES
('FOOD', '食品类', 0, 1, 1, 1),
('DAILY', '日用品类', 0, 1, 2, 1),
('FRESH', '生鲜类', 0, 1, 3, 1),
('SNACK', '休闲零食', 1, 2, 1, 1),
('DRINK', '饮料酒水', 1, 2, 2, 1),
('CLEAN', '清洁用品', 2, 2, 1, 1),
('TOILET', '洗护用品', 2, 2, 2, 1),
('VEGETABLE', '蔬菜', 3, 2, 1, 1),
('FRUIT', '水果', 3, 2, 2, 1),
('MEAT', '肉类', 3, 2, 3, 1);

-- 插入货架数据
INSERT INTO shelf (shelf_code, shelf_name, location, capacity, status) VALUES
('S001', 'A区1号货架', 'A区-第1排-第1列', 100, 1),
('S002', 'A区2号货架', 'A区-第1排-第2列', 100, 1),
('S003', 'A区3号货架', 'A区-第1排-第3列', 100, 1),
('S004', 'B区1号货架', 'B区-第1排-第1列', 80, 1),
('S005', 'B区2号货架', 'B区-第1排-第2列', 80, 1),
('S006', 'C区1号货架', 'C区-第1排-第1列', 120, 1),
('S007', 'C区2号货架', 'C区-第1排-第2列', 120, 1);

-- 插入供应商数据
INSERT INTO supplier (supplier_code, supplier_name, contact_person, contact_phone, address, status) VALUES
('SUP001', '北京市食品供应商有限公司', '张三', '13800138001', '北京市朝阳区食品工业园1号', 1),
('SUP002', '上海日用品贸易有限公司', '李四', '13800138002', '上海市浦东新区日用品市场2号', 1),
('SUP003', '广州生鲜配送有限公司', '王五', '13800138003', '广州市天河区生鲜批发市场3号', 1),
('SUP004', '深圳饮料供应商', '赵六', '13800138004', '深圳市南山区饮料工业园4号', 1);

-- 插入字典类型数据
INSERT INTO dict_type (dict_type, dict_name, status, remark) VALUES
('product_status', '商品状态', 1, '商品的上架/下架状态'),
('purchase_request_status', '采购申请状态', 1, '采购申请单的审批状态'),
('stock_warning_status', '库存预警状态', 1, '库存的预警状态'),
('sales_order_status', '销售订单状态', 1, '销售订单的状态'),
('notification_type', '提醒类型', 1, '待办提醒的类型');

-- 插入字典数据
INSERT INTO dict_data (dict_type, dict_code, dict_value, sort_order, status) VALUES
('product_status', '0', '下架', 1, 1),
('product_status', '1', '上架', 2, 1),
('product_status', '2', '禁用', 3, 1),
('purchase_request_status', '0', '草稿', 1, 1),
('purchase_request_status', '1', '待审批', 2, 1),
('purchase_request_status', '2', '审批通过', 3, 1),
('purchase_request_status', '3', '审批驳回', 4, 1),
('purchase_request_status', '4', '已入库', 5, 1),
('stock_warning_status', '0', '正常', 1, 1),
('stock_warning_status', '1', '库存不足', 2, 1),
('stock_warning_status', '2', '临期', 3, 1),
('stock_warning_status', '3', '已过期', 4, 1),
('notification_type', '1', '临期商品预警', 1, 1),
('notification_type', '2', '库存短缺提醒', 2, 1),
('notification_type', '3', '审批待办', 3, 1),
('notification_type', '4', '采购到库通知', 4, 1),
('notification_type', '5', '退货处理提醒', 5, 1),
('notification_type', '6', '预算预警', 6, 1),
('notification_type', '7', '巡检提醒', 7, 1);
