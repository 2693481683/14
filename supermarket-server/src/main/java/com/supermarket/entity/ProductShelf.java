package com.supermarket.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("product_shelf")
@ApiModel(description = "商品货架陈列实体")
public class ProductShelf extends BaseEntity {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty("商品ID")
    private Long productId;

    @ApiModelProperty("商品名称")
    private String productName;

    @ApiModelProperty("货架ID")
    private Long shelfId;

    @ApiModelProperty("货架名称")
    private String shelfName;

    @ApiModelProperty("陈列数量")
    private Integer displayQuantity;

    @ApiModelProperty("陈列位置")
    private String displayPosition;

    @ApiModelProperty("最后陈列时间")
    private LocalDateTime lastDisplayTime;
}
