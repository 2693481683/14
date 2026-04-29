package com.supermarket.constant;

public class Constants {

    public static final String SUCCESS = "success";
    public static final String FAIL = "fail";

    public static final Integer STATUS_ENABLE = 1;
    public static final Integer STATUS_DISABLE = 0;

    public static final Integer DELETED_NO = 0;
    public static final Integer DELETED_YES = 1;

    public static final Integer YES = 1;
    public static final Integer NO = 0;

    public static class ProductStatus {
        public static final Integer OFF_SHELF = 0;
        public static final Integer ON_SHELF = 1;
        public static final Integer DISABLED = 2;
    }

    public static class PurchaseRequestStatus {
        public static final Integer DRAFT = 0;
        public static final Integer PENDING_APPROVAL = 1;
        public static final Integer APPROVED = 2;
        public static final Integer REJECTED = 3;
        public static final Integer COMPLETED = 4;
    }

    public static class StockWarningStatus {
        public static final Integer NORMAL = 0;
        public static final Integer SHORTAGE = 1;
        public static final Integer EXPIRING_SOON = 2;
        public static final Integer EXPIRED = 3;
    }

    public static class StockRecordType {
        public static final Integer STOCK_IN = 1;
        public static final Integer STOCK_OUT = 2;
        public static final Integer SALE = 3;
        public static final Integer RETURN = 4;
        public static final Integer CHECK = 5;
        public static final Integer EXPIRY_REMOVAL = 6;
        public static final Integer LOSS = 7;
    }

    public static class SalesOrderStatus {
        public static final Integer PENDING_PAYMENT = 0;
        public static final Integer PAID = 1;
        public static final Integer SHIPPED = 2;
        public static final Integer COMPLETED = 3;
        public static final Integer CANCELLED = 4;
        public static final Integer RETURNED = 5;
    }

    public static class NotificationType {
        public static final Integer EXPIRY_WARNING = 1;
        public static final Integer STOCK_SHORTAGE = 2;
        public static final Integer APPROVAL_PENDING = 3;
        public static final Integer PURCHASE_ARRIVED = 4;
        public static final Integer RETURN_PENDING = 5;
        public static final Integer BUDGET_WARNING = 6;
        public static final Integer INSPECTION_REMINDER = 7;
    }

    public static class NotificationLevel {
        public static final Integer NORMAL = 1;
        public static final Integer IMPORTANT = 2;
        public static final Integer URGENT = 3;
    }

    public static class BudgetType {
        public static final Integer YEARLY = 1;
        public static final Integer MONTHLY = 2;
    }

    public static class RemovalType {
        public static final Integer EXPIRING_SOON = 1;
        public static final Integer EXPIRED = 2;
        public static final Integer QUALITY_ISSUE = 3;
    }

    public static class StockInType {
        public static final Integer PURCHASE = 1;
        public static final Integer RETURN = 2;
        public static final Integer CHECK = 3;
    }

    public static class CheckStatus {
        public static final Integer PENDING = 0;
        public static final Integer IN_PROGRESS = 1;
        public static final Integer PENDING_APPROVAL = 2;
        public static final Integer COMPLETED = 3;
        public static final Integer CANCELLED = 4;
    }

    public static class CheckType {
        public static final Integer FULL = 1;
        public static final Integer CATEGORY = 2;
        public static final Integer EXPIRING = 3;
    }

    public static class PaymentMethod {
        public static final Integer CASH = 1;
        public static final Integer WECHAT = 2;
        public static final Integer ALIPAY = 3;
        public static final Integer BANK_CARD = 4;
        public static final Integer MEMBER_BALANCE = 5;
    }
}
