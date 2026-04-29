package com.supermarket.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.supermarket.common.PageResult;
import com.supermarket.common.Result;
import com.supermarket.entity.ProductShelf;
import com.supermarket.service.ProductShelfService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@Api(tags = "商品货架陈列管理")
@RestController
@RequestMapping("/product-shelf")
public class ProductShelfController {

    @Autowired
    private ProductShelfService productShelfService;

    @ApiOperation("分页查询陈列列表")
    @GetMapping("/page")
    public Result<PageResult<ProductShelf>> page(
            @ApiParam("当前页") @RequestParam(defaultValue = "1") long current,
            @ApiParam("每页数量") @RequestParam(defaultValue = "10") long size,
            ProductShelf query) {
        Page<ProductShelf> page = new Page<>(current, size);
        Page<ProductShelf> result = productShelfService.queryPage(page, query);
        return Result.success(PageResult.of(result.getRecords(), result.getTotal(), result.getSize(), result.getCurrent()));
    }

    @ApiOperation("根据商品ID获取陈列信息")
    @GetMapping("/product/{productId}")
    public Result<List<ProductShelf>> getByProductId(@PathVariable Long productId) {
        List<ProductShelf> list = productShelfService.getByProductId(productId);
        return Result.success(list);
    }

    @ApiOperation("根据货架ID获取陈列信息")
    @GetMapping("/shelf/{shelfId}")
    public Result<List<ProductShelf>> getByShelfId(@PathVariable Long shelfId) {
        List<ProductShelf> list = productShelfService.getByShelfId(shelfId);
        return Result.success(list);
    }

    @ApiOperation("根据ID获取陈列详情")
    @GetMapping("/{id}")
    public Result<ProductShelf> getById(@PathVariable Long id) {
        ProductShelf productShelf = productShelfService.getById(id);
        return Result.success(productShelf);
    }

    @ApiOperation("商品上架陈列")
    @PostMapping("/display")
    public Result<Boolean> display(
            @RequestParam Long productId,
            @RequestParam Long shelfId,
            @RequestParam Integer quantity,
            @RequestParam(required = false) String position) {
        boolean result = productShelfService.displayProduct(productId, shelfId, quantity, position);
        return Result.success(result);
    }

    @ApiOperation("移除陈列")
    @DeleteMapping("/{id}")
    public Result<Boolean> remove(@PathVariable Long id) {
        boolean result = productShelfService.removeDisplay(id);
        return Result.success(result);
    }

    @ApiOperation("调整陈列数量")
    @PutMapping("/quantity/{id}")
    public Result<Boolean> adjustQuantity(
            @PathVariable Long id,
            @RequestParam Integer quantity) {
        boolean result = productShelfService.adjustDisplayQuantity(id, quantity);
        return Result.success(result);
    }
}
