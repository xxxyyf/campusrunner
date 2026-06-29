package com.campusrunner.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 订单实体
 */
@Data
@TableName("orders")
public class Order {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String orderNo;
    private Long userId;
    private Long runnerId;

    /** 1取快递 2代买代购 3文件传递 4食堂代打饭 5应急配送 */
    private Integer serviceType;

    // 地址
    private String pickupAddr;
    private BigDecimal pickupLat;
    private BigDecimal pickupLng;
    private String deliveryAddr;
    private BigDecimal deliveryLat;
    private BigDecimal deliveryLng;

    // 品类特有字段
    private String pickupCode;
    private Integer packageSize;
    private String goodsList;
    private String storeName;
    private BigDecimal budgetLimit;
    private Integer fileType;
    private Integer needReceipt;
    private Integer urgentLevel;
    private String note;
    private LocalDateTime expectTime;

    // 金额
    private BigDecimal goodsAmount;
    private BigDecimal deliveryFee;
    private BigDecimal payAmount;
    private BigDecimal platformFee;
    private BigDecimal runnerIncome;

    /**
     * 0待接单 1已接单 2配送中 3已送达 4已完成 5已取消 6申诉中
     */
    private Integer status;
    private String cancelReason;

    /** 支付方式：1余额扣费 2微信支付 3支付宝支付 */
    private Integer payMethod;

    // 支付与凭证
    private String payTxnId;
    private String pickupPhoto;
    private String deliveryPhoto;
    private String gpsTrack;

    // 评价
    private Integer rating;

    // 时间节点
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
    private LocalDateTime acceptTime;
    private LocalDateTime pickupTime;
    private LocalDateTime deliveryTime;
    private LocalDateTime completeTime;
    private LocalDateTime cancelTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;

    // ===== 非数据库字段，仅用于响应 =====
    @TableField(exist = false)
    private String userNickname;

    @TableField(exist = false)
    private String userPhone;

    @TableField(exist = false)
    private String userAvatar;

    @TableField(exist = false)
    private String runnerNickname;
}
