package com.supermarket.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("stock")
@ApiModel(description = "库存实体")
public class Stock extends BaseEntity {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty("商品ID")
    private Long productId;

    @ApiModelProperty("商品编码")
    private String productCode;

    @ApiModelProperty("商品名称")
    private String productName;

    @ApiModelProperty("商品分类ID")
    private Long categoryId;

    @ApiModelProperty("单位")
    private String unit;

    @ApiModelProperty("批次号")
    private String batchNo;

    @ApiModelProperty("生产日期")
    private LocalDate productionDate;

    @ApiModelProperty("过期日期")
    private LocalDate expiryDate;

    @ApiModelProperty("库存总数量")
    private Integer totalQuantity;

    @ApiModelProperty("货架ID")
    private Long shelfId;

    @ApiModelProperty("货架名称")
    private String shelfName;

    @ApiModelProperty("采购单价")
    private BigDecimal purchasePrice;

    @ApiModelProperty("库存总金额")
    private BigDecimal totalAmount;

    @ApiModelProperty("预警状态（0：正常，1：库存不足，2：临期，3：已过期）")
    private Integer warningStatus;

    @ApiModelProperty("最后库存变动时间")
    private LocalDateTime lastStockTime;
}
