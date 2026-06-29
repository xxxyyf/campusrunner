package com.campusrunner.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 用户实体
 */
@Data
@TableName("users")
public class User {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String openid;
    private String nickname;
    private String avatarUrl;
    private String phone;
    private String realName;
    private String studentId;

    /** 0普通用户 1跑腿员 2管理员 */
    private Integer role;

    /** 0未认证 1审核中 2已认证 3已驳回 */
    private Integer verifyStatus;

    private BigDecimal balance;

    /** 1正常 0封禁 */
    private Integer status;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;
}
