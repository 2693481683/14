package com.supermarket.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.supermarket.entity.ProductShelf;

import java.util.List;

public interface ProductShelfService extends IService<ProductShelf> {

    Page<ProductShelf> queryPage(Page<ProductShelf> page, ProductShelf query);

    List<ProductShelf> getByProductId(Long productId);

    List<ProductShelf> getByShelfId(Long shelfId);

    boolean displayProduct(Long productId, Long shelfId, Integer quantity, String position);

    boolean removeDisplay(Long id);

    boolean adjustDisplayQuantity(Long id, Integer quantity);

    ProductShelf getByProductAndShelf(Long productId, Long shelfId);
}
