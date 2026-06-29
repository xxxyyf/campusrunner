package com.campusrunner.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campusrunner.dto.LoginDTO;
import com.campusrunner.entity.User;
import com.campusrunner.mapper.UserMapper;
import com.campusrunner.service.UserService;
import com.campusrunner.service.WxService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;

@Service
@Slf4j
@RequiredArgsConstructor
public class UserServiceImpl extends ServiceImpl<UserMapper, User> implements UserService {

    private final WxService wxService;

    @Override
    public User loginOrRegister(LoginDTO dto) {
        String openid;

        if (StringUtils.hasText(dto.getOpenid())) {
            openid = dto.getOpenid();
            log.info("开发调试模式登录: openid={}", openid);
        } else if (StringUtils.hasText(dto.getCode())) {
            openid = wxService.code2Session(dto.getCode());
            log.info("微信一键登录: code换取openid成功, openid={}", openid);
        } else {
            throw new RuntimeException("登录参数错误：缺少code或openid");
        }

        User user = getByOpenid(openid);
        if (user == null) {
            user = new User();
            user.setOpenid(openid);
            user.setNickname(StringUtils.hasText(dto.getNickname()) ? dto.getNickname() : "校园用户");
            user.setAvatarUrl(StringUtils.hasText(dto.getAvatarUrl()) ? dto.getAvatarUrl() : "");
            user.setRole(0);
            user.setVerifyStatus(0);
            user.setBalance(BigDecimal.ZERO);
            user.setStatus(1);
            save(user);
            log.info("新用户注册: openid={}, nickname={}", openid, user.getNickname());
        } else {
            if (StringUtils.hasText(dto.getNickname())) {
                user.setNickname(dto.getNickname());
            }
            if (StringUtils.hasText(dto.getAvatarUrl())) {
                user.setAvatarUrl(dto.getAvatarUrl());
            }
            updateById(user);
        }

        return user;
    }

    @Override
    public User getByOpenid(String openid) {
        return getOne(new LambdaQueryWrapper<User>().eq(User::getOpenid, openid));
    }

    @Override
    public void bindPhone(Long userId, String phone) {
        User user = getById(userId);
        if (user != null) {
            user.setPhone(phone);
            updateById(user);
        }
    }
}
