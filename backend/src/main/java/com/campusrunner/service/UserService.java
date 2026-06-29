package com.campusrunner.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.campusrunner.dto.LoginDTO;
import com.campusrunner.entity.User;

public interface UserService extends IService<User> {

    /**
     * 微信登录或注册
     */
    User loginOrRegister(LoginDTO dto);

    /**
     * 根据openid查询用户
     */
    User getByOpenid(String openid);

    /**
     * 绑定手机号
     */
    void bindPhone(Long userId, String phone);
}
