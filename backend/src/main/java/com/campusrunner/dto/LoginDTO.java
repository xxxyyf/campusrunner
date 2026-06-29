package com.campusrunner.dto;

import lombok.Data;

/** 登录请求 */
@Data
public class LoginDTO {
    /** 微信code（换取openid用） */
    private String code;
    /** MVP模式：直接传openid模拟登录 */
    private String openid;
    /** 用户昵称 */
    private String nickname;
    /** 用户头像 */
    private String avatarUrl;
}
