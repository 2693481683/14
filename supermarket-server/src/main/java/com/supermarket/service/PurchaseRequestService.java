package com.supermarket.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.supermarket.entity.PurchaseRequest;

import java.util.List;

public interface PurchaseRequestService extends IService<PurchaseRequest> {

    Page<PurchaseRequest> queryPage(Page<PurchaseRequest> page, PurchaseRequest query);

    PurchaseRequest getDetailById(Long id);

    boolean createRequest(PurchaseRequest request);

    boolean submitRequest(Long id);

    boolean approveRequest(Long id, Integer approvalLevel, Boolean approved, String remark);

    boolean rejectRequest(Long id, String remark);

    boolean updateRequest(PurchaseRequest request);

    boolean deleteRequest(Long id);

    boolean checkBudgetWarning(Long categoryId, Integer year, Integer month, java.math.BigDecimal amount);

    List<PurchaseRequest> getPendingApprovals();
}
