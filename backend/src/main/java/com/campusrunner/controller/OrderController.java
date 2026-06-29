package com.campusrunner.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.campusrunner.common.Result;
import com.campusrunner.dto.CreateOrderDTO;
import com.campusrunner.entity.Order;
import com.campusrunner.entity.User;
import com.campusrunner.service.OrderService;
import com.campusrunner.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

/**
 * 订单接口
 */
@RestController
@RequestMapping("/api/orders")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;
    private final UserService userService;

    /**
     * 发布任务（用户创建订单）
     */
    @PostMapping
    public Result<Order> createOrder(@RequestBody CreateOrderDTO dto, HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        Order order = orderService.createOrder(userId, dto);
        return Result.success(order);
    }

    /**
     * 预估配送费
     */
    @PostMapping("/estimate")
    public Result<BigDecimal> estimateFee(@RequestBody CreateOrderDTO dto) {
        BigDecimal fee = orderService.calculateDeliveryFee(
                dto.getServiceType(), dto.getPackageSize(), 0.8);
        return Result.success(fee);
    }

    /**
     * 任务广场（跑腿员）
     */
    @GetMapping("/square")
    public Result<List<Order>> getSquare(
            @RequestParam(defaultValue = "29.5312") double lat,
            @RequestParam(defaultValue = "106.5721") double lng,
            HttpServletRequest request) {
        List<Order> list = orderService.getTaskSquare(lat, lng);
        return Result.success(list);
    }

    /**
     * 我的订单列表（用户）
     */
    @GetMapping("/my")
    public Result<List<Order>> myOrders(
            @RequestParam(required = false) Integer status,
            HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        LambdaQueryWrapper<Order> qw = new LambdaQueryWrapper<Order>()
                .eq(Order::getUserId, userId)
                .orderByDesc(Order::getCreateTime);
        if (status != null) {
            qw.eq(Order::getStatus, status);
        }
        return Result.success(orderService.list(qw));
    }

    /**
     * 我的接单列表（跑腿员）
     */
    @GetMapping("/runner/list")
    public Result<List<Order>> runnerOrders(
            @RequestParam(required = false) Integer status,
            HttpServletRequest request) {
        Long runnerId = (Long) request.getAttribute("userId");
        LambdaQueryWrapper<Order> qw = new LambdaQueryWrapper<Order>()
                .eq(Order::getRunnerId, runnerId)
                .orderByDesc(Order::getCreateTime);
        if (status != null) {
            qw.eq(Order::getStatus, status);
        }
        return Result.success(orderService.list(qw));
    }

    /**
     * 订单详情
     */
    @GetMapping("/{id}")
    public Result<Order> detail(@PathVariable Long id) {
        Order order = orderService.getById(id);
        if (order != null) {
            if (order.getUserId() != null) {
                User user = userService.getById(order.getUserId());
                if (user != null) {
                    order.setUserNickname(user.getNickname());
                    order.setUserPhone(user.getPhone());
                    order.setUserAvatar(user.getAvatarUrl());
                }
            }
            if (order.getRunnerId() != null) {
                User runner = userService.getById(order.getRunnerId());
                if (runner != null) {
                    order.setRunnerNickname(runner.getNickname());
                }
            }
        }
        return Result.success(order);
    }

    /**
     * 接单（跑腿员）
     */
    @PostMapping("/{id}/accept")
    public Result<Void> accept(@PathVariable Long id, HttpServletRequest request) {
        Long runnerId = (Long) request.getAttribute("userId");
        orderService.acceptOrder(id, runnerId);
        return Result.success();
    }

    /**
     * 更新订单状态（跑腿员操作：取件/配送/送达）
     */
    @PutMapping("/{id}/status")
    public Result<Void> updateStatus(
            @PathVariable Long id,
            @RequestBody Map<String, Object> body,
            HttpServletRequest request) {
        Long runnerId = (Long) request.getAttribute("userId");
        Integer newStatus = (Integer) body.get("status");
        String photoUrl = (String) body.get("photoUrl");
        if (photoUrl == null) photoUrl = (String) body.get("pickupPhoto");
        if (photoUrl == null) photoUrl = (String) body.get("deliveryPhoto");
        orderService.updateOrderStatus(id, runnerId, newStatus, photoUrl);
        return Result.success();
    }

    /**
     * 确认收货（用户）
     */
    @PostMapping("/{id}/confirm")
    public Result<Void> confirm(@PathVariable Long id, HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        orderService.confirmDelivery(id, userId);
        return Result.success();
    }

    /**
     * 取消订单（用户）
     */
    @PostMapping("/{id}/cancel")
    public Result<Void> cancel(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, String> body,
            HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        String reason = body != null ? body.get("reason") : null;
        orderService.cancelOrder(id, userId, reason);
        return Result.success();
    }

    /**
     * 上报GPS位置（跑腿员）
     */
    @PostMapping("/{id}/location")
    public Result<Void> reportLocation(
            @PathVariable Long id,
            @RequestBody Map<String, Double> body,
            HttpServletRequest request) {
        // 简化版：记录最新位置到order的gps_track字段
        Order order = orderService.getById(id);
        if (order != null) {
            String track = String.format("{\"lat\":%.7f,\"lng\":%.7f,\"time\":%d}",
                    body.get("lat"), body.get("lng"), System.currentTimeMillis());
            order.setGpsTrack(track);
            orderService.updateById(order);
        }
        return Result.success();
    }
}
