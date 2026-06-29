-- CampusRunner 支付方式功能迁移脚本
-- 在 Navicat 中执行以下 SQL，给 orders 表添加 pay_method 字段

ALTER TABLE `orders` ADD COLUMN `pay_method` TINYINT DEFAULT 2 COMMENT '1余额扣费 2微信支付 3支付宝支付' AFTER `cancel_reason`;

-- 给已有订单设置默认支付方式为微信支付
UPDATE `orders` SET `pay_method` = 2 WHERE `pay_method` IS NULL;
