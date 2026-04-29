package com.supermarket.service.impl;

import cn.hutool.core.util.ObjectUtil;
import cn.hutool.core.util.StrUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.supermarket.constant.Constants;
import com.supermarket.entity.Product;
import com.supermarket.entity.ProductCategory;
import com.supermarket.exception.BusinessException;
import com.supermarket.mapper.ProductCategoryMapper;
import com.supermarket.mapper.ProductMapper;
import com.supermarket.service.ProductCategoryService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class ProductCategoryServiceImpl extends ServiceImpl<ProductCategoryMapper, ProductCategory> implements ProductCategoryService {

    @Autowired
    private ProductMapper productMapper;

    @Override
    public Page<ProductCategory> queryPage(Page<ProductCategory> page, ProductCategory query) {
        LambdaQueryWrapper<ProductCategory> wrapper = new LambdaQueryWrapper<>();
        wrapper.like(StrUtil.isNotBlank(query.getCategoryCode()), ProductCategory::getCategoryCode, query.getCategoryCode())
                .like(StrUtil.isNotBlank(query.getCategoryName()), ProductCategory::getCategoryName, query.getCategoryName())
                .eq(ObjectUtil.isNotNull(query.getParentId()), ProductCategory::getParentId, query.getParentId())
                .eq(ObjectUtil.isNotNull(query.getStatus()), ProductCategory::getStatus, query.getStatus())
                .orderByAsc(ProductCategory::getSortOrder)
                .orderByDesc(ProductCategory::getCreateTime);
        return this.page(page, wrapper);
    }

    @Override
    public List<ProductCategory> treeList() {
        List<ProductCategory> allCategories = this.list(new LambdaQueryWrapper<ProductCategory>()
                .eq(ProductCategory::getStatus, Constants.STATUS_ENABLE)
                .orderByAsc(ProductCategory::getSortOrder));

        Map<Long, List<ProductCategory>> parentMap = allCategories.stream()
                .collect(Collectors.groupingBy(ProductCategory::getParentId));

        List<ProductCategory> roots = parentMap.getOrDefault(0L, new ArrayList<>());
        buildTree(roots, parentMap);

        return roots;
    }

    private void buildTree(List<ProductCategory> parents, Map<Long, List<ProductCategory>> parentMap) {
        for (ProductCategory parent : parents) {
            List<ProductCategory> children = parentMap.getOrDefault(parent.getId(), new ArrayList<>());
            if (!children.isEmpty()) {
                parent.setChildren(children);
                buildTree(children, parentMap);
            }
        }
    }

    @Override
    public List<ProductCategory> getChildren(Long parentId) {
        return this.list(new LambdaQueryWrapper<ProductCategory>()
                .eq(ProductCategory::getParentId, parentId)
                .eq(ProductCategory::getStatus, Constants.STATUS_ENABLE)
                .orderByAsc(ProductCategory::getSortOrder));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean addCategory(ProductCategory category) {
        checkCodeUnique(category.getCategoryCode(), null);
        if (category.getParentId() == null) {
            category.setParentId(0L);
            category.setCategoryLevel(1);
        } else {
            ProductCategory parent = this.getById(category.getParentId());
            if (parent == null) {
                throw BusinessException.of("父分类不存在");
            }
            category.setCategoryLevel(parent.getCategoryLevel() + 1);
        }
        return this.save(category);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean updateCategory(ProductCategory category) {
        ProductCategory exist = this.getById(category.getId());
        if (exist == null) {
            throw BusinessException.of("分类不存在");
        }
        checkCodeUnique(category.getCategoryCode(), category.getId());
        return this.updateById(category);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean deleteCategory(Long id) {
        if (hasChildren(id)) {
            throw BusinessException.of("该分类下存在子分类，无法删除");
        }
        if (hasProducts(id)) {
            throw BusinessException.of("该分类下存在商品，无法删除");
        }
        return this.removeById(id);
    }

    @Override
    public boolean hasChildren(Long id) {
        return this.count(new LambdaQueryWrapper<ProductCategory>()
                .eq(ProductCategory::getParentId, id)) > 0;
    }

    @Override
    public boolean hasProducts(Long id) {
        return productMapper.selectCount(new LambdaQueryWrapper<Product>()
                .eq(Product::getCategoryId, id)) > 0;
    }

    private void checkCodeUnique(String categoryCode, Long excludeId) {
        LambdaQueryWrapper<ProductCategory> wrapper = new LambdaQueryWrapper<ProductCategory>()
                .eq(ProductCategory::getCategoryCode, categoryCode);
        if (excludeId != null) {
            wrapper.ne(ProductCategory::getId, excludeId);
        }
        if (this.count(wrapper) > 0) {
            throw BusinessException.of("分类编码已存在");
        }
    }
}
