package com.supermarket.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.supermarket.entity.ProductCategory;

import java.util.List;

public interface ProductCategoryService extends IService<ProductCategory> {

    Page<ProductCategory> queryPage(Page<ProductCategory> page, ProductCategory query);

    List<ProductCategory> treeList();

    List<ProductCategory> getChildren(Long parentId);

    boolean addCategory(ProductCategory category);

    boolean updateCategory(ProductCategory category);

    boolean deleteCategory(Long id);

    boolean hasChildren(Long id);

    boolean hasProducts(Long id);
}
