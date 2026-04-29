package com.supermarket.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.supermarket.common.PageResult;
import com.supermarket.common.Result;
import com.supermarket.entity.Shelf;
import com.supermarket.service.ShelfService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@Api(tags = "货架管理")
@RestController
@RequestMapping("/shelf")
public class ShelfController {

    @Autowired
    private ShelfService shelfService;

    @ApiOperation("分页查询货架列表")
    @GetMapping("/page")
    public Result<PageResult<Shelf>> page(
            @ApiParam("当前页") @RequestParam(defaultValue = "1") long current,
            @ApiParam("每页数量") @RequestParam(defaultValue = "10") long size,
            Shelf query) {
        Page<Shelf> page = new Page<>(current, size);
        Page<Shelf> result = shelfService.queryPage(page, query);
        return Result.success(PageResult.of(result.getRecords(), result.getTotal(), result.getSize(), result.getCurrent()));
    }

    @ApiOperation("获取可用货架列表")
    @GetMapping("/available")
    public Result<List<Shelf>> availableList() {
        List<Shelf> list = shelfService.availableList();
        return Result.success(list);
    }

    @ApiOperation("根据ID获取货架详情")
    @GetMapping("/{id}")
    public Result<Shelf> getById(@PathVariable Long id) {
        Shelf shelf = shelfService.getById(id);
        return Result.success(shelf);
    }

    @ApiOperation("新增货架")
    @PostMapping
    public Result<Boolean> add(@RequestBody Shelf shelf) {
        boolean result = shelfService.addShelf(shelf);
        return Result.success(result);
    }

    @ApiOperation("更新货架")
    @PutMapping
    public Result<Boolean> update(@RequestBody Shelf shelf) {
        boolean result = shelfService.updateShelf(shelf);
        return Result.success(result);
    }

    @ApiOperation("删除货架")
    @DeleteMapping("/{id}")
    public Result<Boolean> delete(@PathVariable Long id) {
        boolean result = shelfService.deleteShelf(id);
        return Result.success(result);
    }

    @ApiOperation("批量删除货架")
    @DeleteMapping("/batch")
    public Result<Boolean> batchDelete(@RequestBody List<Long> ids) {
        for (Long id : ids) {
            shelfService.deleteShelf(id);
        }
        return Result.success(true);
    }
}
