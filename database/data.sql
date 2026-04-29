-- 超市管理系统初始化数据
-- 数据库: supermarket_management
-- 执行顺序: 先执行 schema.sql，再执行 data.sql

USE supermarket_management;

-- ==================== 商品分类数据 ====================

INSERT INTO product_category (id, category_code, category_name, parent_id, category_level, sort_order, status, version) VALUES
(1, 'FOOD', '食品类', 0, 1, 1, 1, 0),
(2, 'DAILY', '日用品类', 0, 1, 2, 1, 0),
(3, 'FRESH', '生鲜类', 0, 1, 3, 1, 0),
(4, 'SNACK', '休闲零食', 1, 2, 1, 1, 0),
(5, 'DRINK', '饮料酒水', 1, 2, 2, 1, 0),
(6, 'CLEAN', '清洁用品', 2, 2, 1, 1, 0),
(7, 'TOILET', '洗护用品', 2, 2, 2, 1, 0),
(8, 'VEGETABLE', '蔬菜', 3, 2, 1, 1, 0),
(9, 'FRUIT', '水果', 3, 2, 2, 1, 0),
(10, 'MEAT', '肉类', 3, 2, 3, 1, 0);

-- ==================== 货架数据 ====================

INSERT INTO shelf (id, shelf_code, shelf_name, location, capacity, status, version) VALUES
(1, 'S001', 'A区1号货架', 'A区-第1排-第1列', 100, 1, 0),
(2, 'S002', 'A区2号货架', 'A区-第1排-第2列', 100, 1, 0),
(3, 'S003', 'A区3号货架', 'A区-第1排-第3列', 100, 1, 0),
(4, 'S004', 'B区1号货架', 'B区-第1排-第1列', 80, 1, 0),
(5, 'S005', 'B区2号货架', 'B区-第1排-第2列', 80, 1, 0),
(6, 'S006', 'C区1号货架', 'C区-第1排-第1列', 120, 1, 0),
(7, 'S007', 'C区2号货架', 'C区-第1排-第2列', 120, 1, 0);

-- ==================== 供应商数据 ====================

INSERT INTO supplier (id, supplier_code, supplier_name, contact_person, contact_phone, address, email, status) VALUES
(1, 'SUP001', '北京市食品供应商有限公司', '张三', '13800138001', '北京市朝阳区食品工业园1号', 'zhangsan@food-sup.com', 1),
(2, 'SUP002', '上海日用品贸易有限公司', '李四', '13800138002', '上海市浦东新区日用品市场2号', 'lisi@daily-sup.com', 1),
(3, 'SUP003', '广州生鲜配送有限公司', '王五', '13800138003', '广州市天河区生鲜批发市场3号', 'wangwu@fresh-sup.com', 1),
(4, 'SUP004', '深圳饮料供应商', '赵六', '13800138004', '深圳市南山区饮料工业园4号', 'zhaoliu@drink-sup.com', 1);

-- ==================== 示例商品数据 ====================

INSERT INTO product (id, product_code, product_name, category_id, barcode, unit, purchase_price, sale_price, member_price, minimum_stock, maximum_stock, shelf_life_days, supplier, brand, status, version) VALUES
(1, 'PRD001', '可口可乐330ml', 5, '6901939621103', '罐', 2.00, 3.50, 3.00, 50, 500, 365, '深圳饮料供应商', '可口可乐', 1, 0),
(2, 'PRD002', '农夫山泉550ml', 5, '6921168509256', '瓶', 1.20, 2.00, 1.80, 100, 1000, 730, '深圳饮料供应商', '农夫山泉', 1, 0),
(3, 'PRD003', '乐事薯片原味75g', 4, '6924743917110', '袋', 5.50, 8.90, 8.00, 30, 300, 180, '北京市食品供应商', '乐事', 1, 0),
(4, 'PRD004', '康师傅红烧牛肉面', 4, '6920152420189', '桶', 3.50, 5.50, 5.00, 50, 500, 180, '北京市食品供应商', '康师傅', 1, 0),
(5, 'PRD005', '立白洗衣液1kg', 6, '6902589114000', '瓶', 12.00, 19.90, 18.00, 20, 200, 730, '上海日用品贸易有限公司', '立白', 1, 0),
(6, 'PRD006', '海飞丝洗发水400ml', 7, '6903148044668', '瓶', 25.00, 45.00, 42.00, 15, 150, 1095, '上海日用品贸易有限公司', '海飞丝', 1, 0),
(7, 'PRD007', '西红柿500g', 8, NULL, '斤', 2.50, 4.98, 4.50, 20, 100, 7, '广州生鲜配送有限公司', '本地', 1, 0),
(8, 'PRD008', '苹果红富士', 9, NULL, '斤', 3.00, 6.98, 6.50, 30, 200, 14, '广州生鲜配送有限公司', '山东', 1, 0),
(9, 'PRD009', '五花肉500g', 10, NULL, '斤', 15.00, 28.80, 26.80, 10, 50, 3, '广州生鲜配送有限公司', '本地', 1, 0),
(10, 'PRD010', '牛奶纯牛奶250ml', 5, '6923644266684', '盒', 2.00, 3.50, 3.00, 60, 600, 180, '北京市食品供应商', '伊利', 1, 0);

-- ==================== 字典类型数据 ====================

INSERT INTO dict_type (id, dict_type, dict_name, status, remark) VALUES
(1, 'product_status', '商品状态', 1, '商品的上架/下架状态'),
(2, 'purchase_request_status', '采购申请状态', 1, '采购申请单的审批状态'),
(3, 'stock_warning_status', '库存预警状态', 1, '库存的预警状态'),
(4, 'sales_order_status', '销售订单状态', 1, '销售订单的状态'),
(5, 'notification_type', '提醒类型', 1, '待办提醒的类型'),
(6, 'stock_record_type', '库存记录类型', 1, '库存变更记录的类型'),
(7, 'payment_method', '支付方式', 1, '销售订单的支付方式');

-- ==================== 字典数据 ====================

INSERT INTO dict_data (id, dict_type, dict_code, dict_value, sort_order, status) VALUES
(1, 'product_status', '0', '下架', 1, 1),
(2, 'product_status', '1', '上架', 2, 1),
(3, 'product_status', '2', '禁用', 3, 1),
(4, 'purchase_request_status', '0', '草稿', 1, 1),
(5, 'purchase_request_status', '1', '待审批', 2, 1),
(6, 'purchase_request_status', '2', '审批通过', 3, 1),
(7, 'purchase_request_status', '3', '审批驳回', 4, 1),
(8, 'purchase_request_status', '4', '已入库', 5, 1),
(9, 'stock_warning_status', '0', '正常', 1, 1),
(10, 'stock_warning_status', '1', '库存不足', 2, 1),
(11, 'stock_warning_status', '2', '临期', 3, 1),
(12, 'stock_warning_status', '3', '已过期', 4, 1),
(13, 'notification_type', '1', '临期商品预警', 1, 1),
(14, 'notification_type', '2', '库存短缺提醒', 2, 1),
(15, 'notification_type', '3', '审批待办', 3, 1),
(16, 'notification_type', '4', '采购到库通知', 4, 1),
(17, 'notification_type', '5', '退货处理提醒', 5, 1),
(18, 'notification_type', '6', '预算预警', 6, 1),
(19, 'notification_type', '7', '巡检提醒', 7, 1),
(20, 'stock_record_type', '1', '入库', 1, 1),
(21, 'stock_record_type', '2', '出库', 2, 1),
(22, 'stock_record_type', '3', '销售', 3, 1),
(23, 'stock_record_type', '4', '退货', 4, 1),
(24, 'stock_record_type', '5', '盘点', 5, 1),
(25, 'stock_record_type', '6', '临期下架', 6, 1),
(26, 'stock_record_type', '7', '损耗', 7, 1),
(27, 'payment_method', '1', '现金', 1, 1),
(28, 'payment_method', '2', '微信支付', 2, 1),
(29, 'payment_method', '3', '支付宝', 3, 1),
(30, 'payment_method', '4', '银行卡', 4, 1),
(31, 'payment_method', '5', '会员余额', 5, 1);

-- ==================== 示例预算配置数据 (2026年度) ====================

INSERT INTO budget_config (id, config_code, category_id, budget_year, budget_month, budget_type, budget_amount, used_amount, remaining_amount, warning_threshold, status, version) VALUES
(1, 'BG2026001', 1, 2026, 0, 1, 500000.00, 0.00, 500000.00, 90.00, 1, 0),
(2, 'BG2026002', 2, 2026, 0, 1, 300000.00, 0.00, 300000.00, 90.00, 1, 0),
(3, 'BG2026003', 3, 2026, 0, 1, 400000.00, 0.00, 400000.00, 90.00, 1, 0),
(4, 'BG202604M', 1, 2026, 4, 2, 50000.00, 0.00, 50000.00, 85.00, 1, 0),
(5, 'BG202605M', 1, 2026, 5, 2, 50000.00, 0.00, 50000.00, 85.00, 1, 0);

-- ==================== 示例库存数据 ====================

INSERT INTO stock (id, product_id, category_id, batch_no, production_date, expiry_date, total_quantity, shelf_id, purchase_price, total_amount, warning_status, last_stock_time, version) VALUES
(1, 1, 1, 'B20260401001', '2026-04-01', '2027-04-01', 200, 1, 2.00, 400.00, 0, NOW(), 0),
(2, 2, 1, 'B20260415001', '2026-04-15', '2028-04-15', 300, 1, 1.20, 360.00, 0, NOW(), 0),
(3, 3, 1, 'B20260320001', '2026-03-20', '2026-09-16', 50, 2, 5.50, 275.00, 0, NOW(), 0),
(4, 4, 1, 'B20260405001', '2026-04-05', '2026-10-02', 80, 2, 3.50, 280.00, 0, NOW(), 0),
(5, 5, 2, 'B20260310001', '2026-03-10', '2028-03-10', 60, 4, 12.00, 720.00, 0, NOW(), 0),
(6, 6, 2, 'B20260220001', '2026-02-20', '2029-02-20', 40, 4, 25.00, 1000.00, 0, NOW(), 0),
(7, 10, 1, 'B20260420001', '2026-04-20', '2026-10-17', 100, 3, 2.00, 200.00, 0, NOW(), 0);

-- ==================== 示例商品货架陈列数据 ====================

INSERT INTO product_shelf (id, product_id, shelf_id, display_quantity, display_position, last_display_time) VALUES
(1, 1, 1, 50, '第1层', NOW()),
(2, 2, 1, 80, '第2层', NOW()),
(3, 3, 2, 30, '第1层', NOW()),
(4, 4, 2, 50, '第2层', NOW()),
(5, 5, 4, 20, '第1层', NOW()),
(6, 6, 4, 15, '第2层', NOW()),
(7, 10, 3, 40, '第1层', NOW());

-- ==================== 示例巡检计划数据 ====================

INSERT INTO inspection_plan (id, plan_code, plan_name, category_id, inspection_type, cycle_days, next_inspection_date, inspection_items, responsible_person_id, status) VALUES
(1, 'IP001', '生鲜类日常巡检', 3, 1, 1, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '["检查新鲜度", "检查保质期", "检查储存条件"]', NULL, 1),
(2, 'IP002', '食品类周度巡检', 1, 2, 7, DATE_ADD(CURDATE(), INTERVAL 7 DAY), '["检查保质期", "检查包装完好", "检查摆放规范"]', NULL, 1),
(3, 'IP003', '日用品类月度巡检', 2, 3, 30, DATE_ADD(CURDATE(), INTERVAL 30 DAY), '["检查保质期", "检查库存数量", "检查陈列情况"]', NULL, 1);
