package com.supermarket.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("purchase_request")
@ApiModel(description = "采购申请单实体")
public class PurchaseRequest extends BaseEntity {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty("采购申请单号")
    private String requestNo;

    @ApiModelProperty("商品分类ID")
    private Long categoryId;

    @ApiModelProperty("商品分类名称")
    private String categoryName;

    @ApiModelProperty("申请原因")
    private String requestReason;

    @ApiModelProperty("申请总金额")
    private BigDecimal totalAmount;

    @ApiModelProperty("预算年度")
    private Integer budgetYear;

    @ApiModelProperty("预算月度")
    private Integer budgetMonth;

    @ApiModelProperty("预算剩余金额")
    private BigDecimal budgetRemaining;

    @ApiModelProperty("状态（0：草稿，1：待审批，2：审批通过，3：审批驳回，4：已入库）")
    private Integer status;

    @ApiModelProperty("申请人ID")
    private Long applicantId;

    @ApiModelProperty("申请人姓名")
    private String applicantName;

    @ApiModelProperty("审批人ID")
    private Long approverId;

    @ApiModelProperty("审批人姓名")
    private String approverName;

    @ApiModelProperty("审批备注")
    private String approveRemark;

    @ApiModelProperty("审批时间")
    private LocalDateTime approveTime;

    @TableField(exist = false)
    private List<PurchaseRequestItem> items;
}
