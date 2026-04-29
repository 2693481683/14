package com.supermarket.service.impl;

import cn.hutool.core.util.ObjectUtil;
import cn.hutool.core.util.StrUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.supermarket.constant.Constants;
import com.supermarket.entity.Product;
import com.supermarket.exception.BusinessException;
import com.supermarket.mapper.ProductMapper;
import com.supermarket.service.ProductService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class ProductServiceImpl extends ServiceImpl<ProductMapper, Product> implements ProductService {

    @Override
    public Page<Product> queryPage(Page<Product> page, Product query) {
        LambdaQueryWrapper<Product> wrapper = new LambdaQueryWrapper<>();
        wrapper.like(StrUtil.isNotBlank(query.getProductCode()), Product::getProductCode, query.getProductCode())
                .like(StrUtil.isNotBlank(query.getProductName()), Product::getProductName, query.getProductName())
                .like(StrUtil.isNotBlank(query.getBarcode()), Product::getBarcode, query.getBarcode())
                .eq(ObjectUtil.isNotNull(query.getCategoryId()), Product::getCategoryId, query.getCategoryId())
                .eq(ObjectUtil.isNotNull(query.getStatus()), Product::getStatus, query.getStatus())
                .like(StrUtil.isNotBlank(query.getSupplier()), Product::getSupplier, query.getSupplier())
                .like(StrUtil.isNotBlank(query.getBrand()), Product::getBrand, query.getBrand())
                .orderByDesc(Product::getCreateTime);
        return this.page(page, wrapper);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean addProduct(Product product) {
        checkCodeUnique(product.getProductCode(), null);
        if (StrUtil.isNotBlank(product.getBarcode())) {
            checkBarcodeUnique(product.getBarcode(), null);
        }
        return this.save(product);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean updateProduct(Product product) {
        Product exist = this.getById(product.getId());
        if (exist == null) {
            throw BusinessException.of("商品不存在");
        }
        checkCodeUnique(product.getProductCode(), product.getId());
        if (StrUtil.isNotBlank(product.getBarcode())) {
            checkBarcodeUnique(product.getBarcode(), product.getId());
        }
        return this.updateById(product);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean deleteProduct(Long id) {
        return this.removeById(id);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean batchDelete(List<Long> ids) {
        return this.removeByIds(ids);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean updateStatus(Long id, Integer status) {
        Product product = new Product();
        product.setId(id);
        product.setStatus(status);
        return this.updateById(product);
    }

    @Override
    public Product getByBarcode(String barcode) {
        return this.getOne(new LambdaQueryWrapper<Product>()
                .eq(Product::getBarcode, barcode)
                .eq(Product::getStatus, Constants.ProductStatus.ON_SHELF)
                .last("LIMIT 1"));
    }

    @Override
    public Product getByProductCode(String productCode) {
        return this.getOne(new LambdaQueryWrapper<Product>()
                .eq(Product::getProductCode, productCode)
                .last("LIMIT 1"));
    }

    @Override
    public boolean checkCodeUnique(String productCode, Long excludeId) {
        LambdaQueryWrapper<Product> wrapper = new LambdaQueryWrapper<Product>()
                .eq(Product::getProductCode, productCode);
        if (excludeId != null) {
            wrapper.ne(Product::getId, excludeId);
        }
        return this.count(wrapper) == 0;
    }

    @Override
    public boolean checkBarcodeUnique(String barcode, Long excludeId) {
        if (StrUtil.isBlank(barcode)) {
            return true;
        }
        LambdaQueryWrapper<Product> wrapper = new LambdaQueryWrapper<Product>()
                .eq(Product::getBarcode, barcode);
        if (excludeId != null) {
            wrapper.ne(Product::getId, excludeId);
        }
        long count = this.count(wrapper);
        if (count > 0) {
            throw BusinessException.of("条形码已存在");
        }
        return true;
    }
}
