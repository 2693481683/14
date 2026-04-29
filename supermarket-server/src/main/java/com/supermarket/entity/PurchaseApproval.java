package com.supermarket.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("purchase_approval")
@ApiModel(description = "采购审批记录实体")
public class PurchaseApproval extends BaseEntity {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty("采购申请单ID")
    private Long requestId;

    @ApiModelProperty("审批级别")
    private Integer approvalLevel;

    @ApiModelProperty("审批人ID")
    private Long approverId;

    @ApiModelProperty("审批人姓名")
    private String approverName;

    @ApiModelProperty("审批状态（0：待审批，1：通过，2：驳回）")
    private Integer approvalStatus;

    @ApiModelProperty("审批备注")
    private String approvalRemark;

    @ApiModelProperty("审批时间")
    private LocalDateTime approvalTime;
}
