package com.supermarket.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.util.ArrayList;
import java.util.List;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("product_category")
@ApiModel(description = "商品分类实体")
public class ProductCategory extends BaseEntity {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty("分类编码")
    private String categoryCode;

    @ApiModelProperty("分类名称")
    private String categoryName;

    @ApiModelProperty("父分类ID")
    private Long parentId;

    @ApiModelProperty("分类层级")
    private Integer categoryLevel;

    @ApiModelProperty("排序")
    private Integer sortOrder;

    @ApiModelProperty("状态")
    private Integer status;

    @TableField(exist = false)
    private List<ProductCategory> children = new ArrayList<>();
}
