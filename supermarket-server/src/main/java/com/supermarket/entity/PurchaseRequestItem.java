package com.supermarket.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("purchase_request_item")
@ApiModel(description = "采购申请明细表实体")
public class PurchaseRequestItem extends BaseEntity {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty("采购申请单ID")
    private Long requestId;

    @ApiModelProperty("商品ID")
    private Long productId;

    @ApiModelProperty("商品编码")
    private String productCode;

    @ApiModelProperty("商品名称")
    private String productName;

    @ApiModelProperty("单位")
    private String unit;

    @ApiModelProperty("采购单价")
    private BigDecimal purchasePrice;

    @ApiModelProperty("申请数量")
    private Integer requestQuantity;

    @ApiModelProperty("小计金额")
    private BigDecimal totalAmount;

    @ApiModelProperty("已入库数量")
    private Integer receivedQuantity;
}
