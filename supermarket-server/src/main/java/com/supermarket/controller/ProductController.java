package com.supermarket.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.supermarket.common.PageResult;
import com.supermarket.common.Result;
import com.supermarket.entity.Product;
import com.supermarket.service.ProductService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@Api(tags = "商品管理")
@RestController
@RequestMapping("/product")
public class ProductController {

    @Autowired
    private ProductService productService;

    @ApiOperation("分页查询商品列表")
    @GetMapping("/page")
    public Result<PageResult<Product>> page(
            @ApiParam("当前页") @RequestParam(defaultValue = "1") long current,
            @ApiParam("每页数量") @RequestParam(defaultValue = "10") long size,
            Product query) {
        Page<Product> page = new Page<>(current, size);
        Page<Product> result = productService.queryPage(page, query);
        return Result.success(PageResult.of(result.getRecords(), result.getTotal(), result.getSize(), result.getCurrent()));
    }

    @ApiOperation("根据ID获取商品详情")
    @GetMapping("/{id}")
    public Result<Product> getById(@PathVariable Long id) {
        Product product = productService.getById(id);
        return Result.success(product);
    }

    @ApiOperation("根据条形码获取商品")
    @GetMapping("/barcode/{barcode}")
    public Result<Product> getByBarcode(@PathVariable String barcode) {
        Product product = productService.getByBarcode(barcode);
        return Result.success(product);
    }

    @ApiOperation("根据商品编码获取商品")
    @GetMapping("/code/{productCode}")
    public Result<Product> getByProductCode(@PathVariable String productCode) {
        Product product = productService.getByProductCode(productCode);
        return Result.success(product);
    }

    @ApiOperation("新增商品")
    @PostMapping
    public Result<Boolean> add(@RequestBody Product product) {
        boolean result = productService.addProduct(product);
        return Result.success(result);
    }

    @ApiOperation("更新商品")
    @PutMapping
    public Result<Boolean> update(@RequestBody Product product) {
        boolean result = productService.updateProduct(product);
        return Result.success(result);
    }

    @ApiOperation("删除商品")
    @DeleteMapping("/{id}")
    public Result<Boolean> delete(@PathVariable Long id) {
        boolean result = productService.deleteProduct(id);
        return Result.success(result);
    }

    @ApiOperation("批量删除商品")
    @DeleteMapping("/batch")
    public Result<Boolean> batchDelete(@RequestBody List<Long> ids) {
        boolean result = productService.batchDelete(ids);
        return Result.success(result);
    }

    @ApiOperation("更新商品状态")
    @PutMapping("/status/{id}/{status}")
    public Result<Boolean> updateStatus(@PathVariable Long id, @PathVariable Integer status) {
        boolean result = productService.updateStatus(id, status);
        return Result.success(result);
    }

    @ApiOperation("检查商品编码唯一性")
    @GetMapping("/check/code")
    public Result<Boolean> checkCodeUnique(
            @RequestParam String productCode,
            @RequestParam(required = false) Long excludeId) {
        boolean unique = productService.checkCodeUnique(productCode, excludeId);
        return Result.success(unique);
    }

    @ApiOperation("检查条形码唯一性")
    @GetMapping("/check/barcode")
    public Result<Boolean> checkBarcodeUnique(
            @RequestParam String barcode,
            @RequestParam(required = false) Long excludeId) {
        boolean unique = productService.checkBarcodeUnique(barcode, excludeId);
        return Result.success(unique);
    }
}
