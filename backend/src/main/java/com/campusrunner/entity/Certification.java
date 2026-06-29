package com.campusrunner.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 跑腿员认证实体
 */
@Data
@TableName("certifications")
public class Certification {

    @TableId(type = IdType.AUTO)
    private Long id;

    private Long userId;
    private String realName;
    private String studentId;
    private String phone;
    private String frontPhoto;
    private String backPhoto;

    /** 0待审核 1通过 2驳回 */
    private Integer status;

    private String rejectReason;
    private Long auditorId;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime submitTime;

    private LocalDateTime auditTime;
}
