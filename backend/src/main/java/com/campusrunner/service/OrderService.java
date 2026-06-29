package com.campusrunner.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.campusrunner.dto.CreateOrderDTO;
import com.campusrunner.entity.Order;
import java.math.BigDecimal;
import java.util.List;

public interface OrderService extends IService<Order> {

    /**
     * 创建订单（用户发布任务）
     */
    Order createOrder(Long userId, CreateOrderDTO dto);

    /**
     * 跑腿员接单
     */
    void acceptOrder(Long orderId, Long runnerId);

    /**
     * 操作订单状态（取件/配送/送达）
     */
    void updateOrderStatus(Long orderId, Long runnerId, Integer newStatus, String photoUrl);

    /**
     * 用户确认收货
     */
    void confirmDelivery(Long orderId, Long userId);

    /**
     * 用户取消订单
     */
    void cancelOrder(Long orderId, Long userId, String reason);

    /**
     * 计算配送费
     */
    BigDecimal calculateDeliveryFee(Integer serviceType, Integer packageSize, double distance);

    /**
     * 获取任务广场列表（跑腿员端）
     */
    List<Order> getTaskSquare(double lat, double lng);
}
