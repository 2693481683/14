package com.supermarket.service.impl;

import cn.hutool.core.util.ObjectUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.supermarket.entity.Product;
import com.supermarket.entity.ProductShelf;
import com.supermarket.entity.Shelf;
import com.supermarket.exception.BusinessException;
import com.supermarket.mapper.ProductMapper;
import com.supermarket.mapper.ProductShelfMapper;
import com.supermarket.mapper.ShelfMapper;
import com.supermarket.service.ProductShelfService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class ProductShelfServiceImpl extends ServiceImpl<ProductShelfMapper, ProductShelf> implements ProductShelfService {

    @Autowired
    private ProductMapper productMapper;

    @Autowired
    private ShelfMapper shelfMapper;

    @Override
    public Page<ProductShelf> queryPage(Page<ProductShelf> page, ProductShelf query) {
        LambdaQueryWrapper<ProductShelf> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(ObjectUtil.isNotNull(query.getProductId()), ProductShelf::getProductId, query.getProductId())
                .eq(ObjectUtil.isNotNull(query.getShelfId()), ProductShelf::getShelfId, query.getShelfId())
                .orderByDesc(ProductShelf::getLastDisplayTime);
        return this.page(page, wrapper);
    }

    @Override
    public List<ProductShelf> getByProductId(Long productId) {
        return this.list(new LambdaQueryWrapper<ProductShelf>()
                .eq(ProductShelf::getProductId, productId)
                .gt(ProductShelf::getDisplayQuantity, 0)
                .orderByDesc(ProductShelf::getLastDisplayTime));
    }

    @Override
    public List<ProductShelf> getByShelfId(Long shelfId) {
        return this.list(new LambdaQueryWrapper<ProductShelf>()
                .eq(ProductShelf::getShelfId, shelfId)
                .gt(ProductShelf::getDisplayQuantity, 0)
                .orderByDesc(ProductShelf::getLastDisplayTime));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean displayProduct(Long productId, Long shelfId, Integer quantity, String position) {
        Product product = productMapper.selectById(productId);
        if (product == null) {
            throw BusinessException.of("商品不存在");
        }

        Shelf shelf = shelfMapper.selectById(shelfId);
        if (shelf == null) {
            throw BusinessException.of("货架不存在");
        }

        ProductShelf exist = getByProductAndShelf(productId, shelfId);
        if (exist != null) {
            exist.setDisplayQuantity(exist.getDisplayQuantity() + quantity);
            exist.setLastDisplayTime(LocalDateTime.now());
            if (position != null) {
                exist.setDisplayPosition(position);
            }
            return this.updateById(exist);
        } else {
            ProductShelf productShelf = new ProductShelf();
            productShelf.setProductId(productId);
            productShelf.setProductName(product.getProductName());
            productShelf.setShelfId(shelfId);
            productShelf.setShelfName(shelf.getShelfName());
            productShelf.setDisplayQuantity(quantity);
            productShelf.setDisplayPosition(position);
            productShelf.setLastDisplayTime(LocalDateTime.now());
            return this.save(productShelf);
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean removeDisplay(Long id) {
        ProductShelf productShelf = this.getById(id);
        if (productShelf == null) {
            throw BusinessException.of("陈列记录不存在");
        }
        return this.removeById(id);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean adjustDisplayQuantity(Long id, Integer quantity) {
        ProductShelf productShelf = this.getById(id);
        if (productShelf == null) {
            throw BusinessException.of("陈列记录不存在");
        }
        productShelf.setDisplayQuantity(quantity);
        return this.updateById(productShelf);
    }

    @Override
    public ProductShelf getByProductAndShelf(Long productId, Long shelfId) {
        return this.getOne(new LambdaQueryWrapper<ProductShelf>()
                .eq(ProductShelf::getProductId, productId)
                .eq(ProductShelf::getShelfId, shelfId)
                .last("LIMIT 1"));
    }
}
