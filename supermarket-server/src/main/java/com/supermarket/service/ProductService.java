package com.supermarket.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.supermarket.entity.Product;

import java.util.List;

public interface ProductService extends IService<Product> {

    Page<Product> queryPage(Page<Product> page, Product query);

    boolean addProduct(Product product);

    boolean updateProduct(Product product);

    boolean deleteProduct(Long id);

    boolean batchDelete(List<Long> ids);

    boolean updateStatus(Long id, Integer status);

    Product getByBarcode(String barcode);

    Product getByProductCode(String productCode);

    boolean checkCodeUnique(String productCode, Long excludeId);

    boolean checkBarcodeUnique(String barcode, Long excludeId);
}
