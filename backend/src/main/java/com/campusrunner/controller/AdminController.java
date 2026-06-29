package com.campusrunner.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.campusrunner.common.Result;
import com.campusrunner.entity.Certification;
import com.campusrunner.entity.Order;
import com.campusrunner.entity.User;
import com.campusrunner.mapper.CertificationMapper;
import com.campusrunner.mapper.OrderMapper;
import com.campusrunner.service.OrderService;
import com.campusrunner.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

/**
 * 管理端接口
 */
@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
public class AdminController {

    private final OrderService orderService;
    private final UserService userService;
    private final CertificationMapper certificationMapper;
    private final OrderMapper orderMapper;

    /**
     * 运营仪表盘数据
     */
    @GetMapping("/dashboard")
    public Result<Map<String, Object>> dashboard(HttpServletRequest request) {
        // 鉴权：只有管理员可访问
        Integer role = (Integer) request.getAttribute("role");
        if (role == null || role != 2) {
            return Result.forbidden();
        }

        Map<String, Object> data = new HashMap<>();
        data.put("todayOrders", orderMapper.countTodayOrders());
        data.put("todayCompleted", orderMapper.countTodayCompletedOrders());
        data.put("totalUsers", userService.count(new LambdaQueryWrapper<User>().eq(User::getRole, 0)));
        data.put("totalRunners", userService.count(new LambdaQueryWrapper<User>().eq(User::getRole, 1)));
        data.put("pendingCerts", certificationMapper.selectCount(
                new LambdaQueryWrapper<Certification>().eq(Certification::getStatus, 0)));
        data.put("totalOrders", orderService.count());
        data.put("completedOrders", orderService.count(
                new LambdaQueryWrapper<Order>().eq(Order::getStatus, 4)));
        return Result.success(data);
    }

    /**
     * 订单管理列表
     */
    @GetMapping("/orders")
    public Result<Page<Order>> orders(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) Integer status,
            @RequestParam(required = false) Integer serviceType,
            @RequestParam(required = false) String orderNo,
            HttpServletRequest request) {
        Integer role = (Integer) request.getAttribute("role");
        if (role == null || role != 2) return Result.forbidden();

        Page<Order> pageObj = new Page<>(page, size);
        LambdaQueryWrapper<Order> qw = new LambdaQueryWrapper<Order>().orderByDesc(Order::getCreateTime);
        if (status != null) qw.eq(Order::getStatus, status);
        if (serviceType != null) qw.eq(Order::getServiceType, serviceType);
        if (orderNo != null && !orderNo.trim().isEmpty()) qw.like(Order::getOrderNo, orderNo.trim());
        orderService.page(pageObj, qw);

        // 填充用户昵称和跑腿员昵称
        for (Order order : pageObj.getRecords()) {
            if (order.getUserId() != null) {
                User u = userService.getById(order.getUserId());
                if (u != null) order.setUserNickname(u.getNickname());
            }
            if (order.getRunnerId() != null) {
                User r = userService.getById(order.getRunnerId());
                if (r != null) order.setRunnerNickname(r.getNickname());
            }
        }
        return Result.success(pageObj);
    }

    /**
     * 管理员修改订单状态
     */
    @PutMapping("/orders/{id}/status")
    public Result<Void> updateOrderStatus(
            @PathVariable Long id,
            @RequestBody Map<String, Integer> body,
            HttpServletRequest request) {
        Integer role = (Integer) request.getAttribute("role");
        if (role == null || role != 2) return Result.forbidden();

        Order order = orderService.getById(id);
        if (order != null) {
            order.setStatus(body.get("status"));
            orderService.updateById(order);
        }
        return Result.success();
    }

    /**
     * 用户管理列表
     */
    @GetMapping("/users")
    public Result<Page<User>> users(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) Integer role,
            HttpServletRequest request) {
        Integer reqRole = (Integer) request.getAttribute("role");
        if (reqRole == null || reqRole != 2) return Result.forbidden();

        Page<User> pageObj = new Page<>(page, size);
        LambdaQueryWrapper<User> qw = new LambdaQueryWrapper<User>().orderByDesc(User::getCreateTime);
        if (role != null) qw.eq(User::getRole, role);
        userService.page(pageObj, qw);
        return Result.success(pageObj);
    }

    /**
     * 封禁/解封用户
     */
    @PutMapping("/users/{id}/status")
    public Result<Void> banUser(
            @PathVariable Long id,
            @RequestBody Map<String, Integer> body,
            HttpServletRequest request) {
        Integer reqRole = (Integer) request.getAttribute("role");
        if (reqRole == null || reqRole != 2) return Result.forbidden();

        User user = userService.getById(id);
        if (user != null) {
            user.setStatus(body.get("status"));
            userService.updateById(user);
        }
        return Result.success();
    }

    /**
     * 待审核认证列表
     */
    @GetMapping("/certifications")
    public Result<?> certifications(
            @RequestParam(required = false) Integer status,
            HttpServletRequest request) {
        Integer reqRole = (Integer) request.getAttribute("role");
        if (reqRole == null || reqRole != 2) return Result.forbidden();

        LambdaQueryWrapper<Certification> qw = new LambdaQueryWrapper<Certification>()
                .orderByAsc(Certification::getSubmitTime);
        if (status != null) {
            qw.eq(Certification::getStatus, status);
        } else {
            qw.eq(Certification::getStatus, 0); // 默认返回待审核
        }
        return Result.success(certificationMapper.selectList(qw));
    }

    /**
     * 审核认证（通过/驳回）
     */
    @PutMapping("/certifications/{id}/audit")
    public Result<Void> auditCertification(
            @PathVariable Long id,
            @RequestBody Map<String, Object> body,
            HttpServletRequest request) {
        Integer reqRole = (Integer) request.getAttribute("role");
        if (reqRole == null || reqRole != 2) return Result.forbidden();

        Long auditorId = (Long) request.getAttribute("userId");
        Certification cert = certificationMapper.selectById(id);
        if (cert == null) return Result.error("认证记录不存在");

        Integer status = (Integer) body.get("status"); // 1通过 2驳回
        String rejectReason = (String) body.get("rejectReason");

        cert.setStatus(status);
        cert.setRejectReason(rejectReason != null ? rejectReason : "");
        cert.setAuditorId(auditorId);
        cert.setAuditTime(LocalDateTime.now());
        certificationMapper.updateById(cert);

        // 同步更新用户认证状态
        User user = userService.getById(cert.getUserId());
        if (user != null) {
            user.setVerifyStatus(status == 1 ? 2 : 3); // 2已认证 3已驳回
            if (status == 1) {
                user.setRole(1); // 升级为跑腿员角色
                user.setRealName(cert.getRealName());
                user.setStudentId(cert.getStudentId());
            }
            userService.updateById(user);
        }
        return Result.success();
    }

    @GetMapping("/disputes")
    public Result<Page<Map<String, Object>>> disputes(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int size,
            HttpServletRequest request) {
        Integer reqRole = (Integer) request.getAttribute("role");
        if (reqRole == null || reqRole != 2) return Result.forbidden();
        Page<Map<String, Object>> pageObj = new Page<>(page, size);
        pageObj.setRecords(new java.util.ArrayList<>());
        pageObj.setTotal(0);
        return Result.success(pageObj);
    }

    @PutMapping("/disputes/{id}/resolve")
    public Result<Void> resolveDispute(
            @PathVariable Long id,
            @RequestBody Map<String, Object> body,
            HttpServletRequest request) {
        Integer reqRole = (Integer) request.getAttribute("role");
        if (reqRole == null || reqRole != 2) return Result.forbidden();
        return Result.success();
    }
}
