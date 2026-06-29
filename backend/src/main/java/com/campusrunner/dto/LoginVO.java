package com.campusrunner.dto;

import lombok.Data;

/** 登录响应 */
@Data
public class LoginVO {
    private String token;
    private Long userId;
    private String nickname;
    private String avatarUrl;
    private Integer role;
    private Integer verifyStatus;
    private String phone;
}
