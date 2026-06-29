package com.campusrunner.dto;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 创建订单请求DTO
 */
@Data
public class CreateOrderDTO {

    /** 服务品类：1取快递 2代买代购 3文件传递 4食堂代打饭 5应急配送 */
    private Integer serviceType;

    // 地址
    private String pickupAddr;
    private BigDecimal pickupLat;
    private BigDecimal pickupLng;
    private String deliveryAddr;
    private BigDecimal deliveryLat;
    private BigDecimal deliveryLng;

    // 取快递专用
    private String pickupCode;
    private Integer packageSize;

    // 代买代购专用
    private String goodsList;  // JSON
    private String storeName;
    private BigDecimal budgetLimit;

    // 文件传递专用
    private Integer fileType;
    private Integer needReceipt;

    // 应急配送
    private Integer urgentLevel;

    // 通用
    private String note;
    private LocalDateTime expectTime;
    private BigDecimal goodsAmount;

    /** 前端预估的配送费（后端会重新计算确认） */
    private BigDecimal deliveryFee;

    /** 支付方式：1余额扣费 2微信支付 3支付宝支付 */
    private Integer payMethod;
}
