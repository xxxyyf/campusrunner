package com.campusrunner.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campusrunner.dto.CreateOrderDTO;
import com.campusrunner.entity.Order;
import com.campusrunner.entity.User;
import com.campusrunner.mapper.OrderMapper;
import com.campusrunner.service.OrderService;
import com.campusrunner.service.UserService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.concurrent.atomic.AtomicLong;

@Service
@Slf4j
@RequiredArgsConstructor
public class OrderServiceImpl extends ServiceImpl<OrderMapper, Order> implements OrderService {

    private final UserService userService;
    private static final AtomicLong orderSeq = new AtomicLong(100);
    private static final BigDecimal PLATFORM_RATE = new BigDecimal("0.20");

    @Override
    @Transactional
    public Order createOrder(Long userId, CreateOrderDTO dto) {
        // 计算配送费
        double distance = calcDistance(
                dto.getPickupLat() != null ? dto.getPickupLat().doubleValue() : 29.53,
                dto.getPickupLng() != null ? dto.getPickupLng().doubleValue() : 106.57,
                dto.getDeliveryLat() != null ? dto.getDeliveryLat().doubleValue() : 29.53,
                dto.getDeliveryLng() != null ? dto.getDeliveryLng().doubleValue() : 106.57
        );
        BigDecimal deliveryFee = calculateDeliveryFee(dto.getServiceType(), dto.getPackageSize(), distance);

        BigDecimal goodsAmount = dto.getGoodsAmount() != null ? dto.getGoodsAmount() : BigDecimal.ZERO;
        BigDecimal payAmount = goodsAmount.add(deliveryFee);
        BigDecimal platformFee = deliveryFee.multiply(PLATFORM_RATE).setScale(2, RoundingMode.HALF_UP);
        BigDecimal runnerIncome = deliveryFee.subtract(platformFee);

        Order order = new Order();
        order.setOrderNo(generateOrderNo());
        order.setUserId(userId);
        order.setServiceType(dto.getServiceType());
        order.setPickupAddr(dto.getPickupAddr());
        order.setPickupLat(dto.getPickupLat() != null ? dto.getPickupLat() : new BigDecimal("29.5312"));
        order.setPickupLng(dto.getPickupLng() != null ? dto.getPickupLng() : new BigDecimal("106.5721"));
        order.setDeliveryAddr(dto.getDeliveryAddr());
        order.setDeliveryLat(dto.getDeliveryLat() != null ? dto.getDeliveryLat() : new BigDecimal("29.5305"));
        order.setDeliveryLng(dto.getDeliveryLng() != null ? dto.getDeliveryLng() : new BigDecimal("106.5720"));
        order.setPickupCode(dto.getPickupCode() != null ? dto.getPickupCode() : "");
        order.setPackageSize(dto.getPackageSize() != null ? dto.getPackageSize() : 2);
        order.setGoodsList(dto.getGoodsList());
        order.setStoreName(dto.getStoreName() != null ? dto.getStoreName() : "");
        order.setBudgetLimit(dto.getBudgetLimit());
        order.setFileType(dto.getFileType() != null ? dto.getFileType() : 0);
        order.setNeedReceipt(dto.getNeedReceipt() != null ? dto.getNeedReceipt() : 0);
        order.setUrgentLevel(dto.getUrgentLevel() != null ? dto.getUrgentLevel() : 1);
        order.setNote(dto.getNote() != null ? dto.getNote() : "");
        order.setExpectTime(dto.getExpectTime());
        order.setGoodsAmount(goodsAmount);
        order.setDeliveryFee(deliveryFee);
        order.setPayAmount(payAmount);
        order.setPlatformFee(platformFee);
        order.setRunnerIncome(runnerIncome);
        order.setStatus(0); // 待接单

        // ===== 支付方式处理 =====
        Integer payMethod = dto.getPayMethod() != null ? dto.getPayMethod() : 2; // 默认微信支付
        order.setPayMethod(payMethod);

        if (payMethod == 1) {
            // 余额扣费：检查余额并扣除
            User user = userService.getById(userId);
            if (user == null) {
                throw new RuntimeException("用户不存在");
            }
            BigDecimal balance = user.getBalance() != null ? user.getBalance() : BigDecimal.ZERO;
            if (balance.compareTo(payAmount) < 0) {
                throw new RuntimeException("余额不足，当前余额¥" + balance + "，需支付¥" + payAmount);
            }
            // 扣除余额
            user.setBalance(balance.subtract(payAmount));
            userService.updateById(user);
            order.setPayTxnId("balance_" + System.currentTimeMillis());
            log.info("余额扣费成功: userId={}, 扣除¥{}, 剩余¥{}", userId, payAmount, user.getBalance());
        } else if (payMethod == 2) {
            // 微信支付（模拟）
            order.setPayTxnId("wxpay_mock_" + System.currentTimeMillis());
            log.info("微信支付(模拟): userId={}, 金额¥{}", userId, payAmount);
        } else if (payMethod == 3) {
            // 支付宝支付（模拟）
            order.setPayTxnId("alipay_mock_" + System.currentTimeMillis());
            log.info("支付宝支付(模拟): userId={}, 金额¥{}", userId, payAmount);
        } else {
            throw new RuntimeException("不支持的支付方式: " + payMethod);
        }

        save(order);
        log.info("创建订单: orderNo={}, userId={}, serviceType={}", order.getOrderNo(), userId, dto.getServiceType());
        return order;
    }

    @Override
    @Transactional
    public void acceptOrder(Long orderId, Long runnerId) {
        Order order = getById(orderId);
        if (order == null || order.getStatus() != 0) {
            throw new RuntimeException("订单不存在或已被接单");
        }

        // 检查跑腿员认证状态
        User runner = userService.getById(runnerId);
        if (runner == null || runner.getVerifyStatus() != 2) {
            throw new RuntimeException("请先完成实名认证");
        }

        order.setRunnerId(runnerId);
        order.setStatus(1); // 已接单
        order.setAcceptTime(LocalDateTime.now());
        updateById(order);
        log.info("订单接单: orderId={}, runnerId={}", orderId, runnerId);
    }

    @Override
    @Transactional
    public void updateOrderStatus(Long orderId, Long runnerId, Integer newStatus, String photoUrl) {
        Order order = getById(orderId);
        if (order == null || !runnerId.equals(order.getRunnerId())) {
            throw new RuntimeException("订单不存在或无权操作");
        }

        order.setStatus(newStatus);
        if (newStatus == 2) { // 配送中
            order.setPickupTime(LocalDateTime.now());
            if (photoUrl != null) order.setPickupPhoto(photoUrl);
        } else if (newStatus == 3) { // 已送达
            order.setDeliveryTime(LocalDateTime.now());
            if (photoUrl != null) order.setDeliveryPhoto(photoUrl);
        }
        updateById(order);
    }

    @Override
    @Transactional
    public void confirmDelivery(Long orderId, Long userId) {
        Order order = getById(orderId);
        if (order == null || !userId.equals(order.getUserId())) {
            throw new RuntimeException("订单不存在或无权操作");
        }
        if (order.getStatus() != 3) {
            throw new RuntimeException("订单状态不正确");
        }

        order.setStatus(4); // 已完成
        order.setCompleteTime(LocalDateTime.now());
        updateById(order);

        // 结算：给跑腿员加收益
        User runner = userService.getById(order.getRunnerId());
        if (runner != null) {
            runner.setBalance(runner.getBalance().add(order.getRunnerIncome()));
            userService.updateById(runner);
        }
        log.info("订单完成: orderId={}, runnerIncome={}", orderId, order.getRunnerIncome());
    }

    @Override
    @Transactional
    public void cancelOrder(Long orderId, Long userId, String reason) {
        Order order = getById(orderId);
        if (order == null) {
            throw new RuntimeException("订单不存在");
        }

        // 跑腿员取消接单：把订单退回待接单状态
        if (order.getRunnerId() != null
                && userId.equals(order.getRunnerId())
                && order.getStatus() == 1) {
            order.setRunnerId(null);
            order.setStatus(0);
            order.setAcceptTime(null);
            updateById(order);
            log.info("跑腿员取消接单: orderId={}, runnerId={}", orderId, userId);
            return;
        }

        // 用户取消自己下的单
        if (!userId.equals(order.getUserId())) {
            throw new RuntimeException("订单不存在或无权取消");
        }
        if (order.getStatus() >= 2) {
            throw new RuntimeException("配送中订单不能取消");
        }

        // 已接单取消，补偿跑腿员1元
        if (order.getStatus() == 1 && order.getRunnerId() != null) {
            User runner = userService.getById(order.getRunnerId());
            if (runner != null) {
                runner.setBalance(runner.getBalance().add(new BigDecimal("1.00")));
                userService.updateById(runner);
            }
        }

        order.setStatus(5); // 已取消
        order.setCancelReason(reason != null ? reason : "用户取消");
        order.setCancelTime(LocalDateTime.now());
        updateById(order);
        log.info("订单取消: orderId={}, userId={}", orderId, userId);
    }

    @Override
    public BigDecimal calculateDeliveryFee(Integer serviceType, Integer packageSize, double distance) {
        BigDecimal base;
        // 基础价：按服务类型
        switch (serviceType) {
            case 1: // 取快递
                base = packageSize != null && packageSize == 3 ? new BigDecimal("6.0") :
                       packageSize != null && packageSize == 1 ? new BigDecimal("3.0") : new BigDecimal("4.0");
                break;
            case 2: // 代买代购
                base = new BigDecimal("5.0");
                break;
            case 3: // 文件传递
                base = new BigDecimal("4.0");
                break;
            case 4: // 食堂代打饭
                base = new BigDecimal("4.0");
                break;
            case 5: // 应急配送
                base = new BigDecimal("8.0");
                break;
            default:
                base = new BigDecimal("4.0");
        }

        // 距离附加费（每500m加0.5元）
        double extraKm = Math.max(0, distance - 0.5);
        BigDecimal distanceFee = new BigDecimal(extraKm * 1.0).setScale(1, RoundingMode.HALF_UP);
        return base.add(distanceFee).max(new BigDecimal("3.0")).min(new BigDecimal("15.0"));
    }

    @Override
    public List<Order> getTaskSquare(double lat, double lng) {
        // 获取待接单订单，按创建时间倒序
        return list(new LambdaQueryWrapper<Order>()
                .eq(Order::getStatus, 0)
                .orderByDesc(Order::getCreateTime));
    }

    /**
     * 定时任务：超时自动取消待接单订单（10分钟无人接单）
     */
    @Scheduled(fixedDelay = 60000) // 每分钟检查
    public void autoCancel() {
        List<Order> timeoutOrders = baseMapper.findTimeoutPendingOrders();
        for (Order order : timeoutOrders) {
            order.setStatus(5);
            order.setCancelReason("超时无人接单，系统自动取消");
            order.setCancelTime(LocalDateTime.now());
            updateById(order);
            log.info("自动取消超时订单: orderNo={}", order.getOrderNo());
        }
    }

    private String generateOrderNo() {
        String time = LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMddHHmmss"));
        long seq = orderSeq.incrementAndGet() % 10000;
        return String.format("CX%s%04d", time, seq);
    }

    private double calcDistance(double lat1, double lng1, double lat2, double lng2) {
        double R = 6371;
        double dLat = Math.toRadians(lat2 - lat1);
        double dLng = Math.toRadians(lng2 - lng1);
        double a = Math.sin(dLat/2) * Math.sin(dLat/2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(dLng/2) * Math.sin(dLng/2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
        return R * c; // km
    }
}
