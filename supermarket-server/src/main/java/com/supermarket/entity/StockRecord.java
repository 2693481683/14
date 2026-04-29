package com.supermarket.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("stock_record")
@ApiModel(description = "库存变更记录实体")
public class StockRecord extends BaseEntity {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty("记录编号")
    private String recordNo;

    @ApiModelProperty("商品ID")
    private Long productId;

    @ApiModelProperty("商品编码")
    private String productCode;

    @ApiModelProperty("商品名称")
    private String productName;

    @ApiModelProperty("批次号")
    private String batchNo;

    @ApiModelProperty("记录类型（1：入库，2：出库，3：销售，4：退货，5：盘点，6：临期下架，7：损耗）")
    private Integer recordType;

    @ApiModelProperty("变更数量（正数增加，负数减少）")
    private Integer changeQuantity;

    @ApiModelProperty("变更前数量")
    private Integer beforeQuantity;

    @ApiModelProperty("变更后数量")
    private Integer afterQuantity;

    @ApiModelProperty("采购单价")
    private BigDecimal purchasePrice;

    @ApiModelProperty("变更金额")
    private BigDecimal changeAmount;

    @ApiModelProperty("关联单据ID")
    private Long referenceId;

    @ApiModelProperty("关联单据编号")
    private String referenceNo;

    @ApiModelProperty("操作人ID")
    private Long operatorId;

    @ApiModelProperty("操作人姓名")
    private String operatorName;

    @ApiModelProperty("备注")
    private String remark;
}
