package com.supermarket.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;
import java.time.LocalDate;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("stock_in_item")
@ApiModel(description = "入库明细表实体")
public class StockInItem extends BaseEntity {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty("入库单ID")
    private Long stockInId;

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

    @ApiModelProperty("入库数量")
    private Integer quantity;

    @ApiModelProperty("生产日期")
    private LocalDate productionDate;

    @ApiModelProperty("过期日期")
    private LocalDate expiryDate;

    @ApiModelProperty("批次号")
    private String batchNo;

    @ApiModelProperty("入库货架ID")
    private Long shelfId;

    @ApiModelProperty("小计金额")
    private BigDecimal totalAmount;
}
