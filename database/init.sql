-- ============================================================
-- 校园跑腿（Campus Runner）数据库初始化脚本
-- 重庆理工大学 · 2026年6月
-- ============================================================

CREATE DATABASE IF NOT EXISTS campus_runner DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE campus_runner;

-- ============================================================
-- 1. 用户表
-- ============================================================
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id`            BIGINT AUTO_INCREMENT PRIMARY KEY,
  `openid`        VARCHAR(64)     NOT NULL UNIQUE COMMENT '微信OpenID',
  `nickname`      VARCHAR(50)     NOT NULL DEFAULT '' COMMENT '昵称',
  `avatar_url`    VARCHAR(255)    DEFAULT '' COMMENT '头像URL',
  `phone`         VARCHAR(11)     DEFAULT '' COMMENT '手机号',
  `real_name`     VARCHAR(20)     DEFAULT '' COMMENT '真实姓名（跑腿员必填）',
  `student_id`    VARCHAR(20)     DEFAULT '' COMMENT '学号',
  `role`          TINYINT         NOT NULL DEFAULT 0 COMMENT '0普通用户 1跑腿员 2管理员',
  `verify_status` TINYINT         NOT NULL DEFAULT 0 COMMENT '0未认证 1审核中 2已认证 3已驳回',
  `balance`       DECIMAL(10,2)   NOT NULL DEFAULT 0.00 COMMENT '账户余额',
  `status`        TINYINT         NOT NULL DEFAULT 1 COMMENT '1正常 0封禁',
  `create_time`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time`   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_openid` (`openid`),
  INDEX `idx_phone` (`phone`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- ============================================================
-- 2. 地址表
-- ============================================================
DROP TABLE IF EXISTS `addresses`;
CREATE TABLE `addresses` (
  `id`         BIGINT AUTO_INCREMENT PRIMARY KEY,
  `user_id`    BIGINT         NOT NULL,
  `label`      VARCHAR(30)    NOT NULL COMMENT '标签：宿舍/教学楼/图书馆等',
  `address`    VARCHAR(200)   NOT NULL COMMENT '详细地址',
  `lat`        DECIMAL(10,7)  NOT NULL DEFAULT 0 COMMENT '纬度',
  `lng`        DECIMAL(10,7)  NOT NULL DEFAULT 0 COMMENT '经度',
  `is_default` TINYINT        NOT NULL DEFAULT 0 COMMENT '0否 1是',
  `create_time` DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='常用地址表';

-- ============================================================
-- 3. 订单表
-- ============================================================
DROP TABLE IF EXISTS `orders`;
CREATE TABLE `orders` (
  `id`              BIGINT AUTO_INCREMENT PRIMARY KEY,
  `order_no`        VARCHAR(20)     NOT NULL UNIQUE COMMENT '订单编号 CXPT2026XXXXXX',
  `user_id`         BIGINT          NOT NULL COMMENT '下单用户ID',
  `runner_id`       BIGINT          DEFAULT NULL COMMENT '接单跑腿员ID',
  `service_type`    TINYINT         NOT NULL COMMENT '1取快递 2代买代购 3文件传递 4食堂代打饭 5应急配送',
  -- 地址信息
  `pickup_addr`     VARCHAR(200)    NOT NULL COMMENT '取件地址',
  `pickup_lat`      DECIMAL(10,7)   DEFAULT 0,
  `pickup_lng`      DECIMAL(10,7)   DEFAULT 0,
  `delivery_addr`   VARCHAR(200)    NOT NULL COMMENT '送达地址',
  `delivery_lat`    DECIMAL(10,7)   DEFAULT 0,
  `delivery_lng`    DECIMAL(10,7)   DEFAULT 0,
  -- 品类特有字段
  `pickup_code`     VARCHAR(50)     DEFAULT '' COMMENT '取件码（取快递专用）',
  `package_size`    TINYINT         DEFAULT 2 COMMENT '1小 2中 3大（取快递）',
  `goods_list`      TEXT            COMMENT '商品列表JSON（代买代购）',
  `store_name`      VARCHAR(100)    DEFAULT '' COMMENT '指定商家',
  `budget_limit`    DECIMAL(8,2)    DEFAULT 0 COMMENT '预算上限',
  `file_type`       TINYINT         DEFAULT 0 COMMENT '1纸质 2证书 3U盘 4书籍 5其他（文件传递）',
  `need_receipt`    TINYINT         DEFAULT 0 COMMENT '0不需要 1需要签收',
  `urgent_level`    TINYINT         DEFAULT 1 COMMENT '1普通 2紧急',
  `note`            VARCHAR(500)    DEFAULT '' COMMENT '备注',
  `expect_time`     DATETIME        DEFAULT NULL COMMENT '期望送达时间',
  -- 金额
  `goods_amount`    DECIMAL(8,2)    NOT NULL DEFAULT 0.00 COMMENT '商品金额',
  `delivery_fee`    DECIMAL(8,2)    NOT NULL DEFAULT 0.00 COMMENT '配送费',
  `pay_amount`      DECIMAL(8,2)    NOT NULL DEFAULT 0.00 COMMENT '实付金额',
  `platform_fee`    DECIMAL(8,2)    NOT NULL DEFAULT 0.00 COMMENT '平台抽佣',
  `runner_income`   DECIMAL(8,2)    NOT NULL DEFAULT 0.00 COMMENT '跑腿员收益',
  -- 状态
  `status`          TINYINT         NOT NULL DEFAULT 0 COMMENT '0待接单 1已接单 2配送中 3已送达 4已完成 5已取消 6申诉中',
  `cancel_reason`   VARCHAR(200)    DEFAULT '' COMMENT '取消原因',
  -- 支付与凭证
  `pay_method`      TINYINT         DEFAULT 2 COMMENT '1余额扣费 2微信支付 3支付宝支付',
  `pay_txn_id`      VARCHAR(64)     DEFAULT '' COMMENT '支付流水号',
  `pickup_photo`    VARCHAR(255)    DEFAULT '' COMMENT '取件照片URL',
  `delivery_photo`  VARCHAR(255)    DEFAULT '' COMMENT '送达照片URL',
  `gps_track`       TEXT            COMMENT 'GPS轨迹JSON数组',
  -- 评价
  `rating`          TINYINT         DEFAULT NULL COMMENT '1-5星',
  -- 时间节点
  `create_time`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `accept_time`     DATETIME        DEFAULT NULL,
  `pickup_time`     DATETIME        DEFAULT NULL,
  `delivery_time`   DATETIME        DEFAULT NULL,
  `complete_time`   DATETIME        DEFAULT NULL,
  `cancel_time`     DATETIME        DEFAULT NULL,
  `update_time`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_user_id` (`user_id`),
  INDEX `idx_runner_id` (`runner_id`),
  INDEX `idx_status` (`status`),
  INDEX `idx_order_no` (`order_no`),
  INDEX `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单表';

-- ============================================================
-- 4. 评价表
-- ============================================================
DROP TABLE IF EXISTS `reviews`;
CREATE TABLE `reviews` (
  `id`          BIGINT AUTO_INCREMENT PRIMARY KEY,
  `order_id`    BIGINT      NOT NULL,
  `order_no`    VARCHAR(20) NOT NULL,
  `user_id`     BIGINT      NOT NULL COMMENT '评价者ID',
  `runner_id`   BIGINT      NOT NULL COMMENT '被评价跑腿员ID',
  `rating`      TINYINT     NOT NULL COMMENT '1-5星',
  `comment`     VARCHAR(500) DEFAULT '' COMMENT '文字评价',
  `create_time` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_order_id` (`order_id`),
  INDEX `idx_runner_id` (`runner_id`),
  INDEX `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评价表';

-- ============================================================
-- 5. 认证表
-- ============================================================
DROP TABLE IF EXISTS `certifications`;
CREATE TABLE `certifications` (
  `id`            BIGINT AUTO_INCREMENT PRIMARY KEY,
  `user_id`       BIGINT       NOT NULL,
  `real_name`     VARCHAR(20)  NOT NULL,
  `student_id`    VARCHAR(20)  NOT NULL,
  `phone`         VARCHAR(11)  NOT NULL,
  `front_photo`   VARCHAR(255) NOT NULL COMMENT '学生证正面照URL',
  `back_photo`    VARCHAR(255) NOT NULL COMMENT '学生证反面照URL',
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0待审核 1通过 2驳回',
  `reject_reason` VARCHAR(200) DEFAULT '' COMMENT '驳回原因',
  `auditor_id`    BIGINT       DEFAULT NULL COMMENT '审核人ID',
  `submit_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `audit_time`    DATETIME     DEFAULT NULL,
  INDEX `idx_user_id` (`user_id`),
  INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='跑腿员认证表';

-- ============================================================
-- 6. 消息表
-- ============================================================
DROP TABLE IF EXISTS `messages`;
CREATE TABLE `messages` (
  `id`          BIGINT AUTO_INCREMENT PRIMARY KEY,
  `user_id`     BIGINT      NOT NULL COMMENT '接收用户ID',
  `type`        TINYINT     NOT NULL DEFAULT 1 COMMENT '1订单通知 2系统通知 3优惠活动',
  `title`       VARCHAR(100) NOT NULL,
  `content`     VARCHAR(500) NOT NULL,
  `order_id`    BIGINT      DEFAULT NULL COMMENT '关联订单ID',
  `is_read`     TINYINT     NOT NULL DEFAULT 0,
  `create_time` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_user_id` (`user_id`),
  INDEX `idx_is_read` (`is_read`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='消息表';

-- ============================================================
-- 7. 聊天消息表
-- ============================================================
DROP TABLE IF EXISTS `chat_messages`;
CREATE TABLE `chat_messages` (
  `id`          BIGINT AUTO_INCREMENT PRIMARY KEY,
  `order_id`    BIGINT      NOT NULL COMMENT '关联订单ID',
  `sender_id`   BIGINT      NOT NULL COMMENT '发送者ID',
  `receiver_id` BIGINT      NOT NULL COMMENT '接收者ID',
  `msg_type`    TINYINT     NOT NULL DEFAULT 1 COMMENT '1文字 2图片',
  `content`     TEXT        NOT NULL COMMENT '消息内容',
  `create_time` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_order_id` (`order_id`),
  INDEX `idx_sender` (`sender_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='聊天消息表';

-- ============================================================
-- 8. 校园地点表
-- ============================================================
DROP TABLE IF EXISTS `campus_locations`;
CREATE TABLE `campus_locations` (
  `id`          BIGINT AUTO_INCREMENT PRIMARY KEY,
  `name`        VARCHAR(100) NOT NULL COMMENT '地点名称',
  `category`    VARCHAR(30)  NOT NULL COMMENT '分类：快递点/宿舍楼/教学楼/食堂/商业/公共设施',
  `description` VARCHAR(200) DEFAULT '',
  `lat`         DECIMAL(10,7) NOT NULL,
  `lng`         DECIMAL(10,7) NOT NULL,
  `is_active`   TINYINT      NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='校园地点表';

-- ============================================================
-- 9. 商品表
-- ============================================================
DROP TABLE IF EXISTS `products`;
CREATE TABLE `products` (
  `id`           BIGINT AUTO_INCREMENT PRIMARY KEY,
  `name`         VARCHAR(100) NOT NULL,
  `category`     VARCHAR(30)  NOT NULL COMMENT '主食/饮品/零食/水果/文具/日用品/药品/数码/运动',
  `store`        VARCHAR(100) DEFAULT '' COMMENT '购买地点',
  `price`        DECIMAL(8,2) NOT NULL,
  `note`         VARCHAR(200) DEFAULT '' COMMENT '备注',
  `buy_frequency` VARCHAR(10) DEFAULT '中' COMMENT '高/中/低',
  `is_active`    TINYINT      NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='代买商品表';

-- ============================================================
-- 样例数据：管理员账号
-- ============================================================
INSERT INTO `users` (openid, nickname, avatar_url, phone, real_name, role, verify_status, balance) VALUES
('admin_openid_001', '平台管理员', 'https://img.cqut.edu.cn/avatar/admin.png', '13800000000', '管理员', 2, 2, 0.00);

-- ============================================================
-- 样例数据：普通用户（40条）
-- ============================================================
INSERT INTO `users` (openid, nickname, avatar_url, phone, real_name, student_id, role, verify_status, balance, create_time) VALUES
('ox001_zhou_wen',    '周文',   'https://img.cqut.edu.cn/avatar/1.png',  '13888989137', '周文',   '20220101', 0, 0, 15.50, '2026-06-02 08:00:00'),
('ox002_zheng_yuxue', '郑雨雪', 'https://img.cqut.edu.cn/avatar/2.png',  '13869089352', '郑雨雪', '20250201', 0, 0, 8.00,  '2026-01-16 09:00:00'),
('ox003_yang_hua',    '杨华',   'https://img.cqut.edu.cn/avatar/3.png',  '13814726562', '杨华',   '20250301', 0, 0, 22.00, '2026-02-22 10:00:00'),
('ox004_xu_ran',      '徐然',   'https://img.cqut.edu.cn/avatar/4.png',  '13821226497', '徐然',   '20230401', 0, 0, 5.00,  '2026-02-04 11:00:00'),
('ox005_xu_jing',     '徐静',   'https://img.cqut.edu.cn/avatar/5.png',  '13834864545', '徐静',   '20230501', 0, 0, 30.00, '2026-01-15 12:00:00'),
('ox006_feng_tao',    '冯涛',   'https://img.cqut.edu.cn/avatar/6.png',  '13867509820', '冯涛',   '20250601', 0, 0, 12.00, '2026-05-12 13:00:00'),
('ox007_song_yuran',  '宋宇然', 'https://img.cqut.edu.cn/avatar/7.png',  '13884478090', '宋宇然', '20230701', 0, 0, 0.00,  '2026-06-24 14:00:00'),
('ox008_xiao_yangyong','萧洋勇','https://img.cqut.edu.cn/avatar/8.png',  '13827956912', '萧洋勇', '20250801', 0, 0, 45.00, '2026-04-11 15:00:00'),
('ox009_wu_jingsi',   '吴静思', 'https://img.cqut.edu.cn/avatar/9.png',  '13866474408', '吴静思', '20250901', 0, 0, 18.00, '2026-03-16 16:00:00'),
('ox010_zhang_jie',   '张杰',   'https://img.cqut.edu.cn/avatar/10.png', '13895837475', '张杰',   '20221001', 0, 0, 7.00,  '2026-02-23 17:00:00'),
('ox011_li_hua',      '李华',   'https://img.cqut.edu.cn/avatar/11.png', '13815296213', '李华',   '20231101', 0, 0, 25.00, '2026-04-10 08:30:00'),
('ox012_zhang_si',    '张思',   'https://img.cqut.edu.cn/avatar/12.png', '13817898967', '张思',   '20231201', 0, 0, 10.00, '2026-03-12 09:30:00'),
('ox013_yu_jieyan',   '于杰艳', 'https://img.cqut.edu.cn/avatar/13.png', '13830418519', '于杰艳', '20231301', 0, 0, 3.50,  '2026-02-20 10:30:00'),
('ox014_zhou_jun',    '周军',   'https://img.cqut.edu.cn/avatar/14.png', '13833653190', '周军',   '20251401', 0, 0, 20.00, '2026-05-21 11:30:00'),
('ox015_liu_fangjing','刘芳静', 'https://img.cqut.edu.cn/avatar/15.png', '13864158174', '刘芳静', '20231501', 0, 0, 60.00, '2026-01-20 12:30:00'),
('ox016_zhao_yang',   '赵洋',   'https://img.cqut.edu.cn/avatar/16.png', '13897821611', '赵洋',   '20251601', 0, 0, 14.00, '2026-04-06 13:30:00'),
('ox017_ma_huiwen',   '马慧文', 'https://img.cqut.edu.cn/avatar/17.png', '13840919516', '马慧文', '20251701', 0, 0, 9.00,  '2026-06-04 14:30:00'),
('ox018_zhou_jingran','周静然', 'https://img.cqut.edu.cn/avatar/18.png', '13812744659', '周静然', '20231801', 0, 0, 0.00,  '2026-06-24 15:30:00'),
('ox019_liang_jie',   '梁杰',   'https://img.cqut.edu.cn/avatar/19.png', '13834877177', '梁杰',   '20231901', 0, 0, 35.00, '2026-03-16 16:30:00'),
('ox020_xie_yangmeng','谢洋梦', 'https://img.cqut.edu.cn/avatar/20.png', '13892234105', '谢洋梦', '20252001', 0, 0, 11.00, '2026-01-28 17:30:00'),
('ox021_wu_jingwei',  '吴静伟', 'https://img.cqut.edu.cn/avatar/21.png', '13875889966', '吴静伟', '20232101', 0, 0, 50.00, '2026-06-18 08:00:00'),
('ox022_zhang_jing',  '张静',   'https://img.cqut.edu.cn/avatar/22.png', '13811805855', '张静',   '20222201', 0, 0, 28.00, '2026-06-18 09:00:00'),
('ox023_xiao_wei',    '萧伟',   'https://img.cqut.edu.cn/avatar/23.png', '13894602307', '萧伟',   '20252301', 0, 0, 4.00,  '2026-03-20 10:00:00'),
('ox024_wang_xinyan', '王鑫艳', 'https://img.cqut.edu.cn/avatar/24.png', '13852486128', '王鑫艳', '20232401', 0, 0, 16.00, '2026-05-11 11:00:00'),
('ox025_huang_fang',  '黄芳',   'https://img.cqut.edu.cn/avatar/25.png', '13845465725', '黄芳',   '20242501', 0, 0, 40.00, '2026-03-03 12:00:00'),
('ox026_song_wen',    '宋文',   'https://img.cqut.edu.cn/avatar/26.png', '13833457396', '宋文',   '20252601', 0, 0, 6.00,  '2026-04-12 13:00:00'),
('ox027_lin_na',      '林娜',   'https://img.cqut.edu.cn/avatar/27.png', '13883843148', '林娜',   '20242701', 0, 0, 80.00, '2026-02-22 14:00:00'),
('ox028_gao_hao',     '高浩',   'https://img.cqut.edu.cn/avatar/28.png', '13857513847', '高浩',   '20232801', 0, 0, 19.00, '2026-01-28 15:00:00'),
('ox029_dong_hao',    '董浩',   'https://img.cqut.edu.cn/avatar/29.png', '13837997749', '董浩',   '20232901', 0, 0, 2.00,  '2026-01-04 16:00:00'),
('ox030_xu_yong',     '徐勇',   'https://img.cqut.edu.cn/avatar/30.png', '13837376733', '徐勇',   '20233001', 0, 0, 55.00, '2026-04-24 17:00:00'),
('ox031_dong_minghua','董明华', 'https://img.cqut.edu.cn/avatar/31.png', '13829969677', '董明华', '20253101', 0, 0, 23.00, '2026-05-02 08:00:00'),
('ox032_ma_leijing',  '马磊静', 'https://img.cqut.edu.cn/avatar/32.png', '13880487414', '马磊静', '20253201', 0, 0, 13.00, '2026-03-12 09:00:00'),
('ox033_xiao_haomeng','萧浩梦', 'https://img.cqut.edu.cn/avatar/33.png', '13829732128', '萧浩梦', '20253301', 0, 0, 7.50,  '2026-03-11 10:00:00'),
('ox034_wu_xinming',  '吴欣明', 'https://img.cqut.edu.cn/avatar/34.png', '13810889625', '吴欣明', '20243401', 0, 0, 32.00, '2026-03-08 11:00:00'),
('ox035_feng_junwei', '冯军伟', 'https://img.cqut.edu.cn/avatar/35.png', '13860572976', '冯军伟', '20233501', 0, 0, 0.00,  '2026-06-25 09:00:00'),
('ox036_xiao_weichao','萧伟超', 'https://img.cqut.edu.cn/avatar/36.png', '13857796767', '萧伟超', '20223601', 0, 0, 17.00, '2026-01-02 12:00:00'),
('ox037_zheng_na',    '郑娜',   'https://img.cqut.edu.cn/avatar/37.png', '13873262915', '郑娜',   '20253701', 0, 0, 42.00, '2026-04-21 13:00:00'),
('ox038_xie_meng',    '谢梦',   'https://img.cqut.edu.cn/avatar/38.png', '13873173672', '谢梦',   '20223801', 0, 0, 8.50,  '2026-02-10 14:00:00'),
('ox039_zhang_nayu',  '张娜宇', 'https://img.cqut.edu.cn/avatar/39.png', '13830675153', '张娜宇', '20253901', 0, 0, 26.00, '2026-05-24 15:00:00'),
('ox040_hu_ming',     '胡明',   'https://img.cqut.edu.cn/avatar/40.png', '13832228791', '胡明',   '20234001', 0, 0, 38.00, '2026-06-16 16:00:00');

-- ============================================================
-- 样例数据：跑腿员（10条，已认证）
-- ============================================================
INSERT INTO `users` (openid, nickname, avatar_url, phone, real_name, student_id, role, verify_status, balance, create_time) VALUES
('ox041_ma_xinqiang',  '马鑫强', 'https://img.cqut.edu.cn/avatar/41.png', '13830784707', '马鑫强', '20220141', 1, 2, 293.80, '2026-06-15 10:00:00'),
('ox042_yang_yangxiu', '杨洋秀', 'https://img.cqut.edu.cn/avatar/42.png', '13873762762', '杨洋秀', '20230142', 1, 2, 41.60,  '2026-05-11 10:00:00'),
('ox043_feng_si',      '冯思',   'https://img.cqut.edu.cn/avatar/43.png', '13870726761', '冯思',   '20240143', 1, 2, 331.30, '2026-03-18 10:00:00'),
('ox044_han_yang',     '韩洋',   'https://img.cqut.edu.cn/avatar/44.png', '13878876581', '韩洋',   '20230144', 1, 2, 3.00,   '2026-06-16 10:00:00'),
('ox045_wang_hui',     '王慧',   'https://img.cqut.edu.cn/avatar/45.png', '13881982481', '王慧',   '20230145', 1, 2, 495.30, '2026-02-21 10:00:00'),
('ox046_xie_chenchen', '谢晨晨', 'https://img.cqut.edu.cn/avatar/46.png', '13816359361', '谢晨晨', '20230146', 1, 2, 512.30, '2026-04-22 10:00:00'),
('ox047_hu_xinxin',    '胡鑫欣', 'https://img.cqut.edu.cn/avatar/47.png', '13851641725', '胡鑫欣', '20220147', 1, 2, 472.30, '2026-02-13 10:00:00'),
('ox048_xiao_mengtao', '萧梦涛', 'https://img.cqut.edu.cn/avatar/48.png', '13830593239', '萧梦涛', '20250148', 1, 2, 263.90, '2026-02-05 10:00:00'),
('ox049_zhang_yu',     '张宇',   'https://img.cqut.edu.cn/avatar/49.png', '13894437733', '张宇',   '20230149', 1, 2, 585.10, '2026-03-10 10:00:00'),
('ox050_song_minlei',  '宋敏磊', 'https://img.cqut.edu.cn/avatar/50.png', '13886861573', '宋敏磊', '20230150', 1, 1, 83.90,  '2026-01-28 10:00:00');

-- ============================================================
-- 样例数据：认证记录
-- ============================================================
INSERT INTO `certifications` (user_id, real_name, student_id, phone, front_photo, back_photo, status, submit_time, audit_time) VALUES
(42, '马鑫强', '20220141', '13830784707', 'https://img.cqut.edu.cn/cert/41_front.jpg', 'https://img.cqut.edu.cn/cert/41_back.jpg', 1, '2026-06-14 10:00:00', '2026-06-15 09:00:00'),
(43, '杨洋秀', '20230142', '13873762762', 'https://img.cqut.edu.cn/cert/42_front.jpg', 'https://img.cqut.edu.cn/cert/42_back.jpg', 1, '2026-05-10 10:00:00', '2026-05-11 09:00:00'),
(44, '冯思',   '20240143', '13870726761', 'https://img.cqut.edu.cn/cert/43_front.jpg', 'https://img.cqut.edu.cn/cert/43_back.jpg', 1, '2026-03-17 10:00:00', '2026-03-18 09:00:00'),
(45, '韩洋',   '20230144', '13878876581', 'https://img.cqut.edu.cn/cert/44_front.jpg', 'https://img.cqut.edu.cn/cert/44_back.jpg', 1, '2026-06-15 10:00:00', '2026-06-16 09:00:00'),
(46, '王慧',   '20230145', '13881982481', 'https://img.cqut.edu.cn/cert/45_front.jpg', 'https://img.cqut.edu.cn/cert/45_back.jpg', 1, '2026-02-20 10:00:00', '2026-02-21 09:00:00'),
(47, '谢晨晨', '20230146', '13816359361', 'https://img.cqut.edu.cn/cert/46_front.jpg', 'https://img.cqut.edu.cn/cert/46_back.jpg', 1, '2026-04-21 10:00:00', '2026-04-22 09:00:00'),
(48, '胡鑫欣', '20220147', '13851641725', 'https://img.cqut.edu.cn/cert/47_front.jpg', 'https://img.cqut.edu.cn/cert/47_back.jpg', 1, '2026-02-12 10:00:00', '2026-02-13 09:00:00'),
(49, '萧梦涛', '20250148', '13830593239', 'https://img.cqut.edu.cn/cert/48_front.jpg', 'https://img.cqut.edu.cn/cert/48_back.jpg', 1, '2026-02-04 10:00:00', '2026-02-05 09:00:00'),
(50, '张宇',   '20230149', '13894437733', 'https://img.cqut.edu.cn/cert/49_front.jpg', 'https://img.cqut.edu.cn/cert/49_back.jpg', 1, '2026-03-09 10:00:00', '2026-03-10 09:00:00'),
(51, '宋敏磊', '20230150', '13886861573', 'https://img.cqut.edu.cn/cert/50_front.jpg', 'https://img.cqut.edu.cn/cert/50_back.jpg', 0, '2026-06-24 10:00:00', NULL);

-- ============================================================
-- 样例数据：常用地址
-- ============================================================
INSERT INTO `addresses` (user_id, label, address, lat, lng, is_default) VALUES
(2,  '宿舍', '梅轩C栋801号', 29.5312, 106.5728, 1),
(3,  '宿舍', '竹轩B栋312号', 29.5305, 106.5720, 1),
(4,  '宿舍', '兰轩A栋904号', 29.5325, 106.5740, 1),
(5,  '宿舍', '菊轩B栋303号', 29.5320, 106.5735, 1),
(6,  '宿舍', '梅轩A栋716号', 29.5310, 106.5725, 1),
(7,  '宿舍', '菊轩B栋713号', 29.5320, 106.5735, 1),
(11, '宿舍', '竹轩B栋815号', 29.5305, 106.5720, 1),
(11, '教学楼', '教学楼二栋201室', 29.5332, 106.5735, 0),
(25, '宿舍', '竹轩A栋306号', 29.5302, 106.5718, 1),
(25, '图书馆', '图书馆一楼自习室', 29.5330, 106.5720, 0);

-- ============================================================
-- 样例数据：订单（30条核心样例）
-- ============================================================
INSERT INTO `orders` (order_no, user_id, runner_id, service_type, pickup_addr, pickup_lat, pickup_lng, delivery_addr, delivery_lat, delivery_lng, pickup_code, package_size, delivery_fee, pay_amount, platform_fee, runner_income, status, pay_txn_id, pickup_photo, delivery_photo, rating, create_time, accept_time, pickup_time, delivery_time, complete_time) VALUES
('CXPT202600001', 2,  42, 3, '实训楼打印店',         29.5342, 106.5748, '图书馆服务台',   29.5332, 106.5722, '', 2, 5.00, 5.00, 1.00, 4.00, 4, 'wx_txn_001', 'https://img.cqut.edu.cn/orders/001_pickup.jpg', 'https://img.cqut.edu.cn/orders/001_delivery.jpg', 4, '2026-06-01 17:26:00', '2026-06-01 17:32:00', '2026-06-01 17:45:00', '2026-06-01 18:00:00', '2026-06-01 18:05:00'),
('CXPT202600002', 3,  43, 2, '申通快递（菊轩楼下）',  29.5318, 106.5730, '教学楼三栋',     29.5335, 106.5740, '', 2, 5.00, 17.50, 1.00, 4.00, 4, 'wx_txn_002', 'https://img.cqut.edu.cn/orders/002_pickup.jpg', 'https://img.cqut.edu.cn/orders/002_delivery.jpg', 5, '2026-04-27 10:11:00', '2026-04-27 10:18:00', '2026-04-27 10:35:00', '2026-04-27 10:50:00', '2026-04-27 11:00:00'),
('CXPT202600003', 4,  44, 1, '极兔快递（体育馆旁）',  29.5345, 106.5750, '梅轩C栋',        29.5315, 106.5728, '7-3-2046', 2, 4.00, 4.00, 0.80, 3.20, 2, 'wx_txn_003', 'https://img.cqut.edu.cn/orders/003_pickup.jpg', '', NULL, '2026-04-23 16:21:00', '2026-04-23 16:28:00', '2026-04-23 16:40:00', NULL, NULL),
('CXPT202600004', 5,  NULL, 1, '极兔快递（体育馆旁）', 29.5345, 106.5750, '教学楼二栋',    29.5332, 106.5735, '8-1-3310', 1, 3.50, 3.50, 0.70, 2.80, 5, 'wx_txn_004', '', '', NULL, '2026-05-09 23:35:00', NULL, NULL, NULL, NULL),
('CXPT202600005', 6,  42, 3, '教学楼打印店',          29.5328, 106.5730, '教学楼办公室',   29.5335, 106.5740, '', 1, 8.00, 8.00, 1.60, 6.40, 3, 'wx_txn_005', 'https://img.cqut.edu.cn/orders/005_pickup.jpg', 'https://img.cqut.edu.cn/orders/005_delivery.jpg', NULL, '2026-06-06 08:09:00', '2026-06-06 08:15:00', '2026-06-06 08:30:00', '2026-06-06 08:50:00', NULL),
('CXPT202600006', 7,  43, 2, '菜鸟驿站（一食堂旁）',  29.5312, 106.5721, '大学生活动中心', 29.5335, 106.5725, '', 2, 5.00, 20.40, 1.00, 4.00, 3, 'wx_txn_006', 'https://img.cqut.edu.cn/orders/006_pickup.jpg', 'https://img.cqut.edu.cn/orders/006_delivery.jpg', NULL, '2026-05-01 18:22:00', '2026-05-01 18:30:00', '2026-05-01 18:48:00', '2026-05-01 19:05:00', NULL),
('CXPT202600007', 8,  45, 1, '邮政快递（校门口）',    29.5298, 106.5705, '兰轩A栋',        29.5325, 106.5740, '5-2-8890', 2, 5.00, 5.00, 1.00, 4.00, 4, 'wx_txn_007', 'https://img.cqut.edu.cn/orders/007_pickup.jpg', 'https://img.cqut.edu.cn/orders/007_delivery.jpg', 5, '2026-05-22 12:02:00', '2026-05-22 12:10:00', '2026-05-22 12:25:00', '2026-05-22 12:45:00', '2026-05-22 12:50:00'),
('CXPT202600008', 9,  46, 3, '实训楼打印店',          29.5342, 106.5748, '教学楼办公室',   29.5335, 106.5740, '', 1, 6.00, 6.00, 1.20, 4.80, 4, 'wx_txn_008', 'https://img.cqut.edu.cn/orders/008_pickup.jpg', 'https://img.cqut.edu.cn/orders/008_delivery.jpg', 3, '2026-05-05 11:58:00', '2026-05-05 12:05:00', '2026-05-05 12:20:00', '2026-05-05 12:40:00', '2026-05-05 12:45:00'),
('CXPT202600009', 10, 47, 3, '行政楼文印室',          29.5325, 106.5715, '教学楼办公室',   29.5335, 106.5740, '', 1, 4.00, 4.00, 0.80, 3.20, 4, 'wx_txn_009', 'https://img.cqut.edu.cn/orders/009_pickup.jpg', 'https://img.cqut.edu.cn/orders/009_delivery.jpg', 5, '2026-05-30 19:58:00', '2026-05-30 20:05:00', '2026-05-30 20:18:00', '2026-05-30 20:35:00', '2026-05-30 20:40:00'),
('CXPT202600010', 11, 48, 1, '菜鸟驿站（图书馆负一楼）', 29.5325, 106.5735, '菊轩A栋', 29.5318, 106.5732, '3-7-6124', 3, 6.00, 6.00, 1.20, 4.80, 4, 'wx_txn_010', 'https://img.cqut.edu.cn/orders/010_pickup.jpg', 'https://img.cqut.edu.cn/orders/010_delivery.jpg', 5, '2026-06-01 22:58:00', '2026-06-01 23:05:00', '2026-06-01 23:20:00', '2026-06-01 23:40:00', '2026-06-01 23:45:00'),
('CXPT202600011', 12, 49, 1, '极兔快递（体育馆旁）',  29.5345, 106.5750, '大学生活动中心', 29.5335, 106.5725, '4-5-9977', 2, 5.00, 5.00, 1.00, 4.00, 1, 'wx_txn_011', '', '', NULL, '2026-06-06 16:28:00', '2026-06-06 16:35:00', NULL, NULL, NULL),
('CXPT202600012', 13, 42, 1, '申通快递（菊轩楼下）',  29.5318, 106.5730, '食堂',           29.5320, 106.5730, '2-8-4456', 1, 3.50, 3.50, 0.70, 2.80, 4, 'wx_txn_012', 'https://img.cqut.edu.cn/orders/012_pickup.jpg', 'https://img.cqut.edu.cn/orders/012_delivery.jpg', 4, '2026-06-11 12:32:00', '2026-06-11 12:38:00', '2026-06-11 12:50:00', '2026-06-11 13:05:00', '2026-06-11 13:10:00'),
('CXPT202600013', 14, NULL, 2, '邮政快递（校门口）',  29.5298, 106.5705, '兰轩A栋',        29.5325, 106.5740, '', 2, 5.00, 20.00, 1.00, 4.00, 0, 'wx_txn_013', '', '', NULL, '2026-06-07 08:50:00', NULL, NULL, NULL, NULL),
('CXPT202600014', 15, 43, 3, '行政楼文印室',          29.5325, 106.5715, '行政楼教务处',   29.5325, 106.5715, '', 1, 5.00, 5.00, 1.00, 4.00, 4, 'wx_txn_014', 'https://img.cqut.edu.cn/orders/014_pickup.jpg', 'https://img.cqut.edu.cn/orders/014_delivery.jpg', 5, '2026-04-04 21:14:00', '2026-04-04 21:20:00', '2026-04-04 21:35:00', '2026-04-04 21:50:00', '2026-04-04 21:55:00'),
('CXPT202600015', 16, 44, 1, '京东派（竹轩楼下）',    29.5308, 106.5715, '竹轩B栋',        29.5305, 106.5720, '6-1-7823', 2, 4.00, 4.00, 0.80, 3.20, 4, 'wx_txn_015', 'https://img.cqut.edu.cn/orders/015_pickup.jpg', 'https://img.cqut.edu.cn/orders/015_delivery.jpg', 5, '2026-05-25 16:54:00', '2026-05-25 17:00:00', '2026-05-25 17:12:00', '2026-05-25 17:25:00', '2026-05-25 17:30:00'),
('CXPT202600016', 17, 45, 3, '行政楼文印室',          29.5325, 106.5715, '图书馆服务台',   29.5332, 106.5722, '', 1, 6.00, 6.00, 1.20, 4.80, 4, 'wx_txn_016', 'https://img.cqut.edu.cn/orders/016_pickup.jpg', 'https://img.cqut.edu.cn/orders/016_delivery.jpg', 5, '2026-06-16 15:50:00', '2026-06-16 15:58:00', '2026-06-16 16:10:00', '2026-06-16 16:28:00', '2026-06-16 16:32:00'),
('CXPT202600017', 18, 46, 1, '邮政快递（校门口）',    29.5298, 106.5705, '食堂',           29.5320, 106.5730, '1-9-3344', 2, 5.00, 5.00, 1.00, 4.00, 2, 'wx_txn_017', 'https://img.cqut.edu.cn/orders/017_pickup.jpg', '', NULL, '2026-04-26 13:18:00', '2026-04-26 13:24:00', '2026-04-26 13:38:00', NULL, NULL),
('CXPT202600018', 19, NULL, 3, '实训楼打印店',        29.5342, 106.5748, '实训楼实验室',   29.5340, 106.5745, '', 1, 4.00, 4.00, 0.80, 3.20, 0, 'wx_txn_018', '', '', NULL, '2026-05-10 14:28:00', NULL, NULL, NULL, NULL),
('CXPT202600019', 20, 47, 1, '顺丰速运（行政楼旁）',  29.5332, 106.5740, '教学楼二栋',     29.5332, 106.5735, '9-4-5512', 3, 8.00, 8.00, 1.60, 6.40, 4, 'wx_txn_019', 'https://img.cqut.edu.cn/orders/019_pickup.jpg', 'https://img.cqut.edu.cn/orders/019_delivery.jpg', 4, '2026-05-03 09:48:00', '2026-05-03 09:55:00', '2026-05-03 10:10:00', '2026-05-03 10:30:00', '2026-05-03 10:35:00'),
('CXPT202600020', 21, 48, 3, '行政楼文印室',          29.5325, 106.5715, '教学楼办公室',   29.5335, 106.5740, '', 1, 7.00, 7.00, 1.40, 5.60, 4, 'wx_txn_020', 'https://img.cqut.edu.cn/orders/020_pickup.jpg', 'https://img.cqut.edu.cn/orders/020_delivery.jpg', 5, '2026-05-17 15:39:00', '2026-05-17 15:46:00', '2026-05-17 16:00:00', '2026-05-17 16:18:00', '2026-05-17 16:22:00'),
('CXPT202600021', 22, 49, 2, '菜鸟驿站（图书馆负一楼）', 29.5325, 106.5735, '教学楼三栋', 29.5335, 106.5740, '', 2, 5.00, 12.90, 1.00, 4.00, 4, 'wx_txn_021', 'https://img.cqut.edu.cn/orders/021_pickup.jpg', 'https://img.cqut.edu.cn/orders/021_delivery.jpg', 4, '2026-04-26 23:51:00', '2026-04-26 23:58:00', '2026-04-27 00:12:00', '2026-04-27 00:28:00', '2026-04-27 00:33:00'),
('CXPT202600022', 23, 42, 2, '顺丰速运（行政楼旁）',  29.5332, 106.5740, '兰轩A栋',        29.5325, 106.5740, '', 2, 5.00, 15.00, 1.00, 4.00, 2, 'wx_txn_022', 'https://img.cqut.edu.cn/orders/022_pickup.jpg', '', NULL, '2026-06-06 19:08:00', '2026-06-06 19:15:00', '2026-06-06 19:30:00', NULL, NULL),
('CXPT202600023', 24, NULL, 3, '实训楼打印店',        29.5342, 106.5748, '实训楼实验室',   29.5340, 106.5745, '', 1, 4.00, 4.00, 0.80, 3.20, 5, '', '', '', NULL, '2026-05-04 21:01:00', NULL, NULL, NULL, NULL),
('CXPT202600024', 25, 43, 3, '实训楼打印店',          29.5342, 106.5748, '实训楼实验室',   29.5340, 106.5745, '', 1, 5.00, 5.00, 1.00, 4.00, 4, 'wx_txn_024', 'https://img.cqut.edu.cn/orders/024_pickup.jpg', 'https://img.cqut.edu.cn/orders/024_delivery.jpg', 4, '2026-05-25 12:29:00', '2026-05-25 12:35:00', '2026-05-25 12:48:00', '2026-05-25 13:05:00', '2026-05-25 13:10:00'),
('CXPT202600025', 26, NULL, 3, '教学楼打印店',        29.5328, 106.5730, '教学楼办公室',   29.5335, 106.5740, '', 1, 4.00, 4.00, 0.80, 3.20, 0, 'wx_txn_025', '', '', NULL, '2026-05-05 15:00:00', NULL, NULL, NULL, NULL),
('CXPT202600026', 27, NULL, 1, '顺丰速运（行政楼旁）', 29.5332, 106.5740, '梅轩C栋',       29.5315, 106.5728, '3-2-5012', 2, 4.00, 4.00, 0.80, 3.20, 0, 'wx_txn_026', '', '', NULL, '2026-05-16 23:58:00', NULL, NULL, NULL, NULL),
('CXPT202600027', 28, 44, 3, '实训楼打印店',          29.5342, 106.5748, '实训楼实验室',   29.5340, 106.5745, '', 1, 4.00, 4.00, 0.80, 3.20, 1, 'wx_txn_027', '', '', NULL, '2026-05-02 08:20:00', '2026-05-02 08:26:00', NULL, NULL, NULL),
('CXPT202600028', 29, 45, 1, '邮政快递（校门口）',    29.5298, 106.5705, '图书馆',         29.5330, 106.5720, '7-5-2213', 2, 5.00, 5.00, 1.00, 4.00, 3, 'wx_txn_028', 'https://img.cqut.edu.cn/orders/028_pickup.jpg', 'https://img.cqut.edu.cn/orders/028_delivery.jpg', NULL, '2026-06-15 16:22:00', '2026-06-15 16:28:00', '2026-06-15 16:42:00', '2026-06-15 17:00:00', NULL),
('CXPT202600029', 30, 46, 3, '实训楼打印店',          29.5342, 106.5748, '实训楼实验室',   29.5340, 106.5745, '', 1, 5.00, 5.00, 1.00, 4.00, 4, 'wx_txn_029', 'https://img.cqut.edu.cn/orders/029_pickup.jpg', 'https://img.cqut.edu.cn/orders/029_delivery.jpg', 4, '2026-04-23 12:22:00', '2026-04-23 12:28:00', '2026-04-23 12:42:00', '2026-04-23 13:00:00', '2026-04-23 13:05:00'),
('CXPT202600030', 31, 47, 1, '邮政快递（校门口）',    29.5298, 106.5705, '食堂',           29.5320, 106.5730, '2-1-7788', 2, 5.00, 5.00, 1.00, 4.00, 1, 'wx_txn_030', '', '', NULL, '2026-06-07 08:48:00', '2026-06-07 08:55:00', NULL, NULL, NULL);

-- ============================================================
-- 样例数据：评价
-- ============================================================
INSERT INTO `reviews` (order_id, order_no, user_id, runner_id, rating, comment, create_time) VALUES
(1,  'CXPT202600001', 2,  42, 4, '很快！不到20分钟就送到了', '2026-06-01 18:10:00'),
(2,  'CXPT202600002', 3,  43, 5, '非常满意，下次还找他', '2026-04-27 11:05:00'),
(7,  'CXPT202600007', 8,  45, 5, '超级好评！已经第三次找他了', '2026-05-22 12:55:00'),
(8,  'CXPT202600008', 9,  46, 3, '小哥很热情，还帮忙带了瓶水', '2026-05-05 12:50:00'),
(9,  'CXPT202600009', 10, 47, 5, '外面下大雨还准时送到，五星必须的', '2026-05-30 20:45:00'),
(10, 'CXPT202600010', 11, 48, 5, '非常满意，下次还找他', '2026-06-01 23:50:00'),
(12, 'CXPT202600012', 13, 42, 4, '准时准点，非常靠谱', '2026-06-11 13:15:00'),
(14, 'CXPT202600014', 15, 43, 5, '文件送得很及时，帮了大忙', '2026-04-04 22:00:00'),
(15, 'CXPT202600015', 16, 44, 5, '速度很快，态度也好', '2026-05-25 17:35:00'),
(16, 'CXPT202600016', 17, 45, 5, '准时高效，推荐', '2026-06-16 16:35:00'),
(19, 'CXPT202600019', 20, 47, 4, '一般般，比预计晚了10分钟', '2026-05-03 10:40:00'),
(20, 'CXPT202600020', 21, 48, 5, '下雨天还准时送到，太感动了', '2026-05-17 16:25:00'),
(21, 'CXPT202600021', 22, 49, 4, '第一次用，体验不错，以后会常用', '2026-04-27 00:38:00'),
(24, 'CXPT202600024', 25, 43, 4, '速度还可以，态度一般', '2026-05-25 13:15:00'),
(29, 'CXPT202600029', 30, 46, 4, '准时准点，非常靠谱', '2026-04-23 13:10:00');

-- ============================================================
-- 样例数据：校园地点
-- ============================================================
INSERT INTO `campus_locations` (name, category, description, lat, lng) VALUES
('菜鸟驿站（一食堂旁）',      '快递点', '校园最大快递站点，日均入库2000+件', 29.5312, 106.5721),
('菜鸟驿站（图书馆负一楼）',  '快递点', '靠近教学区，上课顺路取件方便',     29.5325, 106.5735),
('京东派（竹轩楼下）',        '快递点', '京东自营快递，靠近竹轩宿舍区',     29.5308, 106.5715),
('顺丰速运（行政楼旁）',      '快递点', '顺丰速运自提柜',                    29.5332, 106.5740),
('韵达快递（梅轩楼下）',      '快递点', '韵达快递自提点',                    29.5315, 106.5728),
('邮政快递（校门口）',        '快递点', '邮政EMS，靠近校门',                 29.5298, 106.5705),
('极兔快递（体育馆旁）',      '快递点', '极兔快递自提柜，体育馆东侧',        29.5345, 106.5750),
('申通快递（菊轩楼下）',      '快递点', '申通快递代收点',                    29.5318, 106.5730),
('竹轩A栋',  '宿舍楼', '竹轩A栋宿舍，约800人', 29.5302, 106.5718),
('竹轩B栋',  '宿舍楼', '竹轩B栋宿舍',          29.5305, 106.5720),
('竹轩C栋',  '宿舍楼', '竹轩C栋宿舍',          29.5307, 106.5722),
('梅轩A栋',  '宿舍楼', '梅轩A栋宿舍',          29.5310, 106.5725),
('梅轩B栋',  '宿舍楼', '梅轩B栋宿舍',          29.5312, 106.5728),
('梅轩C栋',  '宿舍楼', '梅轩C栋宿舍',          29.5314, 106.5730),
('菊轩A栋',  '宿舍楼', '菊轩A栋宿舍',          29.5318, 106.5732),
('菊轩B栋',  '宿舍楼', '菊轩B栋宿舍',          29.5320, 106.5735),
('兰轩A栋',  '宿舍楼', '兰轩A栋宿舍',          29.5325, 106.5740),
('松轩A栋',  '宿舍楼', '松轩A栋宿舍',          29.5330, 106.5745),
('教学楼一栋', '教学楼', '一教',  29.5328, 106.5730),
('教学楼二栋', '教学楼', '二教',  29.5332, 106.5735),
('教学楼三栋', '教学楼', '三教',  29.5335, 106.5740),
('实训楼',     '教学楼', '工程实训楼', 29.5340, 106.5745),
('图书馆',     '公共设施', '重庆理工大学图书馆', 29.5330, 106.5720),
('行政楼',     '公共设施', '学校行政办公楼',     29.5325, 106.5715),
('体育馆',     '公共设施', '综合体育馆',         29.5345, 106.5750),
('一食堂',     '食堂', '第一食堂，多个窗口',    29.5315, 106.5722),
('二食堂',     '食堂', '第二食堂',              29.5320, 106.5730),
('三食堂',     '食堂', '第三食堂，重庆小面最正宗', 29.5328, 106.5738),
('大学生活动中心', '公共设施', '学生社团活动场所', 29.5335, 106.5725),
('校门口',     '出入口', '花溪校区正门',         29.5295, 106.5700),
('超市（一食堂旁）', '商业', '学生超市，商品齐全', 29.5318, 106.5725),
('罗森便利店', '商业', '24小时便利店',           29.5322, 106.5732),
('水果店（校门口）', '商业', '新鲜水果',          29.5300, 106.5705),
('奶茶店（食堂二楼）', '商业', '各类奶茶饮品',   29.5325, 106.5735),
('打印店（实训楼）', '商业', '打印装订复印',     29.5342, 106.5748),
('图书馆打印室', '公共设施', '图书馆一楼打印服务', 29.5332, 106.5722),
('校医院', '公共设施', '学生医疗服务',            29.5310, 106.5710),
('行政楼教务处', '公共设施', '教务处办公室',      29.5325, 106.5714),
('教学楼打印店', '商业', '教学楼附近打印店',       29.5330, 106.5733),
('行政楼文印室', '公共设施', '行政楼文件打印室',   29.5326, 106.5715);

-- ============================================================
-- 样例数据：代买商品
-- ============================================================
INSERT INTO `products` (name, category, store, price, note, buy_frequency) VALUES
('重庆小面',      '主食', '三食堂二楼',     12.00, '二两，微辣',         '高'),
('黄焖鸡米饭',    '主食', '二食堂',         16.00, '中份，多放土豆',     '高'),
('麻辣烫',        '主食', '一食堂',         18.00, '自选称重，素菜为主', '高'),
('蛋炒饭',        '主食', '三食堂',         10.00, '加蛋加火腿',         '高'),
('牛肉拉面',      '主食', '二食堂',         14.00, '大碗，多放香菜',     '高'),
('奶茶（珍珠）',  '饮品', '奶茶店',         12.00, '大杯，少糖，去冰',   '高'),
('冰红茶',        '饮品', '超市',            3.00, '500ml',              '高'),
('可口可乐',      '饮品', '超市',            3.00, '330ml罐装',          '高'),
('农夫山泉',      '饮品', '超市',            2.00, '550ml',              '高'),
('拿铁咖啡',      '饮品', '罗森便利店',     15.00, '大杯，热',           '中'),
('薯片（乐事原味）','零食','超市',           8.00, '大袋',               '高'),
('奥利奥饼干',    '零食', '超市',           10.00, '原味',               '高'),
('方便面（红烧牛肉）','零食','超市',         4.50, '桶装',               '高'),
('辣条（大面筋）','零食', '超市',            5.00, '大袋',               '高'),
('面包（全麦）',  '零食', '超市',            8.00, '全麦切片',           '高'),
('水果捞',        '水果', '水果店',         15.00, '多放芒果和西瓜',     '中'),
('香蕉',          '水果', '水果店',          8.00, '一把（约5根）',      '高'),
('苹果',          '水果', '水果店',         10.00, '红富士，3个',        '高'),
('葡萄',          '水果', '水果店',         18.00, '巨峰，一斤',         '中'),
('草莓',          '水果', '水果店',         25.00, '一盒，新鲜',         '低'),
('A4打印纸',      '文具', '打印店',          5.00, '一包500张',          '中'),
('黑色水笔',      '文具', '超市',            3.00, '0.5mm',              '低'),
('笔记本',        '文具', '超市',            6.00, 'A5横线',             '低'),
('透明胶带',      '文具', '超市',            2.00, '小卷',               '低'),
('洗发水（海飞丝）','日用品','超市',         35.00, '400ml',             '中'),
('沐浴露（舒肤佳）','日用品','超市',         25.00, '200ml',             '中'),
('牙膏（黑人）',  '日用品', '超市',          12.00, '120g',              '中'),
('洗衣液（蓝月亮）','日用品','超市',         20.00, '500g袋装',          '中'),
('抽纸（心相印）','日用品', '超市',           8.00, '3包装',             '高'),
('垃圾袋',        '日用品', '超市',           6.00, '中号50只',          '中'),
('创可贴',        '药品', '校医院',           5.00, '云南白药',           '低'),
('感冒灵',        '药品', '校医院',          15.00, '999感冒灵颗粒',      '低'),
('口罩',          '药品', '校医院',          10.00, '医用外科，10只装',   '中'),
('退烧贴',        '药品', '校医院',          18.00, '小林',               '低'),
('充电线（Type-C）','数码','超市',           15.00, '1米',                '低'),
('耳机（有线）',  '数码', '超市',            25.00, '3.5mm接口',          '低'),
('U盘（32GB）',   '数码', '打印店',          35.00, 'USB3.0',             '低'),
('鼠标垫',        '数码', '超市',            10.00, '大号',               '低'),
('雨伞',          '日用品', '超市',          30.00, '折叠',               '低'),
('保温杯',        '日用品', '超市',          40.00, '500ml不锈钢',        '低'),
('瑜伽垫',        '运动', '超市',            35.00, '加厚10mm',           '低'),
('跳绳',          '运动', '超市',            12.00, '计数款',             '低'),
('拖鞋',          '日用品', '超市',          15.00, '40/37码',            '低'),
('衣架',          '日用品', '超市',           8.00, '10个装',             '中'),
('毛巾',          '日用品', '超市',          12.00, '纯棉',               '中'),
('剪刀',          '文具', '超市',             8.00, '办公用',             '低'),
('订书机',        '文具', '超市',            15.00, '含订书钉',           '低'),
('台灯（充电款）','数码', '超市',            45.00, 'LED护眼',            '低'),
('小风扇（手持）','数码', '超市',            20.00, 'USB充电',            '中'),
('蚊香液',        '日用品', '超市',          15.00, '雷达',               '中');

-- ============================================================
-- 系统消息样例
-- ============================================================
INSERT INTO `messages` (user_id, type, title, content, order_id, is_read) VALUES
(2, 1, '订单已完成', '您的取快递订单（CXPT202600001）已完成，感谢使用校园跑腿！', 1, 1),
(3, 1, '跑腿员已接单', '您的代买代购订单（CXPT202600002）已被跑腿员接单，请耐心等待。', 2, 1),
(4, 1, '配送进行中', '跑腿员已取件，正在向您的位置配送，请保持手机畅通。', 3, 0),
(42, 1, '新订单通知', '有新的取快递任务等待接单，快去任务广场看看吧！', NULL, 0),
(5, 3, '新人优惠', '新用户专属：首单减¥2，快去发布第一个任务吧！', NULL, 0),
(6, 2, '系统通知', '平台服务升级，配送费计算规则已更新，详情请查看帮助中心。', NULL, 1);
