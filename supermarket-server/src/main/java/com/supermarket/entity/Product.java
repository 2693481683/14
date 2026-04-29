package com.supermarket.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("product")
@ApiModel(description = "商品实体")
public class Product extends BaseEntity {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty("商品编码")
    private String productCode;

    @ApiModelProperty("商品名称")
    private String productName;

    @ApiModelProperty("商品分类ID")
    private Long categoryId;

    @ApiModelProperty("商品分类名称")
    private String categoryName;

    @ApiModelProperty("条形码")
    private String barcode;

    @ApiModelProperty("单位")
    private String unit;

    @ApiModelProperty("采购价")
    private BigDecimal purchasePrice;

    @ApiModelProperty("销售价")
    private BigDecimal salePrice;

    @ApiModelProperty("会员价")
    private BigDecimal memberPrice;

    @ApiModelProperty("最低库存")
    private Integer minimumStock;

    @ApiModelProperty("最高库存")
    private Integer maximumStock;

    @ApiModelProperty("保质期（天）")
    private Integer shelfLifeDays;

    @ApiModelProperty("商品描述")
    private String description;

    @ApiModelProperty("商品图片URL")
    private String imageUrl;

    @ApiModelProperty("供应商")
    private String supplier;

    @ApiModelProperty("品牌")
    private String brand;

    @ApiModelProperty("状态（0：下架，1：上架，2：禁用）")
    private Integer status;
}
