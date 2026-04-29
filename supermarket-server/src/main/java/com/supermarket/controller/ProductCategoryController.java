package com.supermarket.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.supermarket.common.PageResult;
import com.supermarket.common.Result;
import com.supermarket.entity.ProductCategory;
import com.supermarket.service.ProductCategoryService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@Api(tags = "商品分类管理")
@RestController
@RequestMapping("/category")
public class ProductCategoryController {

    @Autowired
    private ProductCategoryService categoryService;

    @ApiOperation("分页查询分类列表")
    @GetMapping("/page")
    public Result<PageResult<ProductCategory>> page(
            @ApiParam("当前页") @RequestParam(defaultValue = "1") long current,
            @ApiParam("每页数量") @RequestParam(defaultValue = "10") long size,
            ProductCategory query) {
        Page<ProductCategory> page = new Page<>(current, size);
        Page<ProductCategory> result = categoryService.queryPage(page, query);
        return Result.success(PageResult.of(result.getRecords(), result.getTotal(), result.getSize(), result.getCurrent()));
    }

    @ApiOperation("获取分类树形结构")
    @GetMapping("/tree")
    public Result<List<ProductCategory>> tree() {
        List<ProductCategory> tree = categoryService.treeList();
        return Result.success(tree);
    }

    @ApiOperation("获取子分类列表")
    @GetMapping("/children/{parentId}")
    public Result<List<ProductCategory>> children(@PathVariable Long parentId) {
        List<ProductCategory> children = categoryService.getChildren(parentId);
        return Result.success(children);
    }

    @ApiOperation("根据ID获取分类详情")
    @GetMapping("/{id}")
    public Result<ProductCategory> getById(@PathVariable Long id) {
        ProductCategory category = categoryService.getById(id);
        return Result.success(category);
    }

    @ApiOperation("新增分类")
    @PostMapping
    public Result<Boolean> add(@RequestBody ProductCategory category) {
        boolean result = categoryService.addCategory(category);
        return Result.success(result);
    }

    @ApiOperation("更新分类")
    @PutMapping
    public Result<Boolean> update(@RequestBody ProductCategory category) {
        boolean result = categoryService.updateCategory(category);
        return Result.success(result);
    }

    @ApiOperation("删除分类")
    @DeleteMapping("/{id}")
    public Result<Boolean> delete(@PathVariable Long id) {
        boolean result = categoryService.deleteCategory(id);
        return Result.success(result);
    }

    @ApiOperation("批量删除分类")
    @DeleteMapping("/batch")
    public Result<Boolean> batchDelete(@RequestBody List<Long> ids) {
        for (Long id : ids) {
            categoryService.deleteCategory(id);
        }
        return Result.success(true);
    }
}
