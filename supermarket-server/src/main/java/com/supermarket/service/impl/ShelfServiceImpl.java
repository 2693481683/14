package com.supermarket.service.impl;

import cn.hutool.core.util.ObjectUtil;
import cn.hutool.core.util.StrUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.supermarket.constant.Constants;
import com.supermarket.entity.ProductShelf;
import com.supermarket.entity.Shelf;
import com.supermarket.exception.BusinessException;
import com.supermarket.mapper.ProductShelfMapper;
import com.supermarket.mapper.ShelfMapper;
import com.supermarket.service.ShelfService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class ShelfServiceImpl extends ServiceImpl<ShelfMapper, Shelf> implements ShelfService {

    @Autowired
    private ProductShelfMapper productShelfMapper;

    @Override
    public Page<Shelf> queryPage(Page<Shelf> page, Shelf query) {
        LambdaQueryWrapper<Shelf> wrapper = new LambdaQueryWrapper<>();
        wrapper.like(StrUtil.isNotBlank(query.getShelfCode()), Shelf::getShelfCode, query.getShelfCode())
                .like(StrUtil.isNotBlank(query.getShelfName()), Shelf::getShelfName, query.getShelfName())
                .like(StrUtil.isNotBlank(query.getLocation()), Shelf::getLocation, query.getLocation())
                .eq(ObjectUtil.isNotNull(query.getStatus()), Shelf::getStatus, query.getStatus())
                .orderByDesc(Shelf::getCreateTime);
        return this.page(page, wrapper);
    }

    @Override
    public List<Shelf> availableList() {
        return this.list(new LambdaQueryWrapper<Shelf>()
                .eq(Shelf::getStatus, Constants.STATUS_ENABLE)
                .orderByAsc(Shelf::getShelfCode));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean addShelf(Shelf shelf) {
        checkCodeUnique(shelf.getShelfCode(), null);
        return this.save(shelf);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean updateShelf(Shelf shelf) {
        Shelf exist = this.getById(shelf.getId());
        if (exist == null) {
            throw BusinessException.of("货架不存在");
        }
        checkCodeUnique(shelf.getShelfCode(), shelf.getId());
        return this.updateById(shelf);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean deleteShelf(Long id) {
        if (hasProducts(id)) {
            throw BusinessException.of("该货架上存在陈列商品，无法删除");
        }
        return this.removeById(id);
    }

    @Override
    public boolean hasProducts(Long id) {
        return productShelfMapper.selectCount(new LambdaQueryWrapper<ProductShelf>()
                .eq(ProductShelf::getShelfId, id)
                .gt(ProductShelf::getDisplayQuantity, 0)) > 0;
    }

    private void checkCodeUnique(String shelfCode, Long excludeId) {
        LambdaQueryWrapper<Shelf> wrapper = new LambdaQueryWrapper<Shelf>()
                .eq(Shelf::getShelfCode, shelfCode);
        if (excludeId != null) {
            wrapper.ne(Shelf::getId, excludeId);
        }
        if (this.count(wrapper) > 0) {
            throw BusinessException.of("货架编码已存在");
        }
    }
}
