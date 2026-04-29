package com.supermarket.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.supermarket.entity.Stock;

import java.util.List;

public interface StockService extends IService<Stock> {

    Page<Stock> queryPage(Page<Stock> page, Stock query);

    Stock getByProductAndBatch(Long productId, String batchNo);

    List<Stock> getByProductId(Long productId);

    boolean addStock(Long productId, Long shelfId, Integer quantity, java.math.BigDecimal purchasePrice,
                      String batchNo, java.time.LocalDate productionDate, java.time.LocalDate expiryDate,
                      Long operatorId, String operatorName);

    boolean deductStock(Long productId, String batchNo, Integer quantity, Long operatorId, String operatorName);

    void updateWarningStatus();

    List<Stock> getExpiringSoon(int days);

    List<Stock> getLowStock();

    List<Stock> getExpired();
}
