package com.supermarket.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("shelf")
@ApiModel(description = "货架实体")
public class Shelf extends BaseEntity {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty("货架编码")
    private String shelfCode;

    @ApiModelProperty("货架名称")
    private String shelfName;

    @ApiModelProperty("货架位置")
    private String location;

    @ApiModelProperty("货架容量")
    private Integer capacity;

    @ApiModelProperty("状态")
    private Integer status;
}
