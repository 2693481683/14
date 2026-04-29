package com.supermarket.util;

import cn.hutool.core.date.DateUtil;

import java.util.Date;
import java.util.concurrent.atomic.AtomicInteger;

public class NoGenerator {

    private static final String DATE_PATTERN = "yyyyMMddHHmmss";
    private static final AtomicInteger SEQUENCE = new AtomicInteger(1);

    public static String generate(String prefix) {
        String dateStr = DateUtil.format(new Date(), DATE_PATTERN);
        int seq = SEQUENCE.getAndIncrement();
        if (seq > 9999) {
            SEQUENCE.set(1);
            seq = 1;
        }
        return prefix + dateStr + String.format("%04d", seq);
    }

    public static String generatePurchaseRequestNo() {
        return generate("PO");
    }

    public static String generateStockInNo() {
        return generate("SI");
    }

    public static String generateOrderNo() {
        return generate("SO");
    }

    public static String generateReturnNo() {
        return generate("RT");
    }

    public static String generateCheckNo() {
        return generate("CK");
    }

    public static String generateNotificationNo() {
        return generate("NT");
    }

    public static String generateBudgetNo() {
        return generate("BG");
    }

    public static String generateInspectionNo() {
        return generate("IN");
    }

    public static String generateRemovalNo() {
        return generate("RM");
    }
}
