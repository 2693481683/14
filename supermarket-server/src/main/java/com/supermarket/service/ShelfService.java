package com.supermarket.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.supermarket.entity.Shelf;

import java.util.List;

public interface ShelfService extends IService<Shelf> {

    Page<Shelf> queryPage(Page<Shelf> page, Shelf query);

    List<Shelf> availableList();

    boolean addShelf(Shelf shelf);

    boolean updateShelf(Shelf shelf);

    boolean deleteShelf(Long id);

    boolean hasProducts(Long id);
}
