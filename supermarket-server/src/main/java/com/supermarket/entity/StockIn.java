package com.supermarket.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;
import java.util.List;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("stock_in")
@ApiModel(description = "入库记录实体")
public class StockIn extends BaseEntity {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty("入库单号")
    private String stockInNo;

    @ApiModelProperty("关联采购申请单ID")
    private Long requestId;

    @ApiModelProperty("入库类型（1：采购入库，2：退货入库，3：盘点入库）")
    private Integer stockInType;

    @ApiModelProperty("入库总数量")
    private Integer totalQuantity;

    @ApiModelProperty("入库总金额")
    private BigDecimal totalAmount;

    @ApiModelProperty("操作人ID")
    private Long operatorId;

    @ApiModelProperty("操作人姓名")
    private String operatorName;

    @ApiModelProperty("备注")
    private String remark;

    @TableField(exist = false)
    private List<StockInItem> items;
}
