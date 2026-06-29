package com.campusrunner.controller;

import com.campusrunner.common.Result;
import com.campusrunner.dto.LoginDTO;
import com.campusrunner.dto.LoginVO;
import com.campusrunner.entity.User;
import com.campusrunner.service.UserService;
import com.campusrunner.utils.JwtUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;

/**
 * 认证接口 - 登录/注册
 */
@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
@Slf4j
public class AuthController {

    private final UserService userService;
    private final JwtUtil jwtUtil;

    /**
     * 微信一键登录（通过code换取openid）
     * MVP模式：直接用openid模拟登录
     */
    @PostMapping("/login")
    public Result<LoginVO> login(@RequestBody LoginDTO dto) {
        try {
            User user = userService.loginOrRegister(dto);
            String token = jwtUtil.generateToken(user.getId(), user.getRole());
            LoginVO vo = new LoginVO();
            vo.setToken(token);
            vo.setUserId(user.getId());
            vo.setNickname(user.getNickname());
            vo.setAvatarUrl(user.getAvatarUrl());
            vo.setRole(user.getRole());
            vo.setVerifyStatus(user.getVerifyStatus());
            vo.setPhone(user.getPhone());
            return Result.success(vo);
        } catch (Exception e) {
            log.error("登录失败", e);
            return Result.error("登录失败：" + e.getMessage());
        }
    }

    /**
     * 获取当前用户信息
     */
    @GetMapping("/me")
    public Result<User> me(HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        User user = userService.getById(userId);
        if (user != null) {
            user.setOpenid(null); // 不返回openid
        }
        return Result.success(user);
    }

    /**
     * 健康检查
     */
    @GetMapping("/health")
    public Result<String> health() {
        return Result.success("Campus Runner API is running!");
    }
}
