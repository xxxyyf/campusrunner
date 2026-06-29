package com.campusrunner.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.campusrunner.common.Result;
import com.campusrunner.entity.Certification;
import com.campusrunner.entity.Review;
import com.campusrunner.entity.User;
import com.campusrunner.mapper.CertificationMapper;
import com.campusrunner.service.OrderService;
import com.campusrunner.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import java.time.LocalDateTime;
import java.util.Map;

/**
 * 用户相关接口（个人信息、认证、地址）
 */
@RestController
@RequestMapping("/api/user")
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;
    private final CertificationMapper certificationMapper;

    /**
     * 更新个人信息
     */
    @PutMapping("/profile")
    public Result<Void> updateProfile(@RequestBody User user, HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        user.setId(userId);
        user.setOpenid(null);
        user.setRole(null);
        user.setBalance(null);
        user.setStatus(null);
        user.setVerifyStatus(null);
        userService.updateById(user);
        return Result.success();
    }

    /**
     * 提交实名认证
     */
    @PostMapping("/certification")
    public Result<Void> submitCertification(@RequestBody Certification cert, HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        User user = userService.getById(userId);

        // 检查是否已认证
        if (user.getVerifyStatus() == 2) {
            return Result.error("已经通过认证，无需重复提交");
        }

        cert.setUserId(userId);
        cert.setStatus(0); // 待审核
        cert.setSubmitTime(LocalDateTime.now());

        // 检查是否已有申请
        Certification existing = certificationMapper.selectOne(
                new LambdaQueryWrapper<Certification>().eq(Certification::getUserId, userId));
        if (existing != null) {
            cert.setId(existing.getId());
            certificationMapper.updateById(cert);
        } else {
            certificationMapper.insert(cert);
        }

        // 更新用户认证状态为审核中
        user.setVerifyStatus(1);
        userService.updateById(user);

        return Result.success();
    }

    /**
     * 查询认证状态
     */
    @GetMapping("/certification")
    public Result<Certification> getCertification(HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        Certification cert = certificationMapper.selectOne(
                new LambdaQueryWrapper<Certification>().eq(Certification::getUserId, userId));
        return Result.success(cert);
    }

    /**
     * 绑定手机号
     */
    @PostMapping("/phone")
    public Result<Void> bindPhone(@RequestBody Map<String, String> body, HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        userService.bindPhone(userId, body.get("phone"));
        return Result.success();
    }
}
