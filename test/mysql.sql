-- MySQL dump 10.13  Distrib 8.0.41, for Linux (x86_64)
--
-- Host: localhost   Database: nugget
-- ------------------------------------------------------
-- Server version	8.0.41


DROP DATABASE IF EXISTS nugget;
CREATE DATABASE IF NOT EXISTS nugget
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE nugget;


SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS `user`;
DROP TABLE IF EXISTS `merchant`;
DROP TABLE IF EXISTS `pet`;
DROP TABLE IF EXISTS `pet_image`;
DROP TABLE IF EXISTS `log`;
DROP TABLE IF EXISTS `order`;
DROP TABLE IF EXISTS `notification`;
DROP TABLE IF EXISTS `province`;
DROP TABLE IF EXISTS `city`;
DROP TABLE IF EXISTS `district`;
DROP TABLE IF EXISTS `town`;
SET FOREIGN_KEY_CHECKS = 1;


--
-- Table structure for table `user`
--

DROP TABLE IF EXISTS `user`;
CREATE TABLE `user` (
                      `id` CHAR(36) NOT NULL COMMENT '用户ID',
                      `username` varchar(100) NOT NULL COMMENT '用户名',
                      `password` varchar(255) NOT NULL COMMENT '加密密码',
                      `email` varchar(255) DEFAULT NULL COMMENT '邮箱',
                      `telephone` varchar(30) DEFAULT NULL COMMENT '手机号',
                      `role` ENUM('user','merchant','admin') DEFAULT 'user' COMMENT '用户角色：用户/商户/管理员',
                      `avatar` VARCHAR(255) DEFAULT NULL COMMENT '头像URL',
                      `status` ENUM('active','disabled') DEFAULT 'active' COMMENT '账号状态',
                      `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '注册时间',
                      `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '更新时间',
                      `deleted` TINYINT(1) DEFAULT 0 COMMENT '软删除标记',
                      PRIMARY KEY (`id`),
                      INDEX idx_username (`username`),
                      INDEX idx_email (`email`)
) ENGINE=InnoDB COMMENT='用户信息表';

INSERT INTO `user` (
  `id`,
  `username`,
  `password`,
  `email`,
  `country_code`,
  `telephone`,
  `role`
) VALUES
  ('ddf4acd5-a9e1-48aa-be8c-2f3ae7911803', 'admin', '$2b$12$ci3lB3HVR/ixYoCf3I9kw.wWSqjwX0OzPsxrEyvliZ6HYD7AMw8Em', 'sunsilently@outlook.com', '+86', '13312341234', 'admin');
--
-- Dumping data for table `user`
--

LOCK TABLES `user` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `merchant`
--

DROP TABLE IF EXISTS `merchant`;
CREATE TABLE `merchant` (
                          `id` CHAR(36) NOT NULL COMMENT '商家ID',
                          `name` VARCHAR(100) NOT NULL COMMENT '商家名称',
                          `contact_name` VARCHAR(100) DEFAULT NULL COMMENT '联系人姓名',
                          `telephone` VARCHAR(30) DEFAULT NULL COMMENT '联系电话',
                          `email` VARCHAR(100) DEFAULT NULL COMMENT '电子邮箱',
                          `province` TEXT DEFAULT NULL COMMENT '省份',
                          `city` TEXT DEFAULT NULL COMMENT '城市',
                          `district` TEXT DEFAULT NULL COMMENT '区/县',
                          `town` TEXT DEFAULT NULL COMMENT '城镇/街道',
                          `address` VARCHAR(255) DEFAULT NULL COMMENT '店铺地址',
                          `description` TEXT DEFAULT NULL COMMENT '商家简介',
                          `pet_count` INT DEFAULT 0 COMMENT '当前宠物库存数量',
                          `rating` DECIMAL(3,2) DEFAULT 5.00 COMMENT '商家评分（5分制）',
                          `status` ENUM('active','suspended') DEFAULT 'active' COMMENT '商家状态：启用/停用',
                          `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '创建时间',
                          `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '更新时间',
                          `deleted` TINYINT(1) DEFAULT 0 COMMENT '软删除标记',
                          PRIMARY KEY (`id`),
                          UNIQUE KEY `uni_merchant_name` (`name`),
                          INDEX `idx_merchant_name` (`name`),
                          INDEX idx_merchant_contact_name (`contact_name`)
) ENGINE=InnoDB COMMENT='商家信息表';

-- INSERT INTO `merchant` (`name`, `contact_name`, `telephone`, `email`, `pet_count`)
-- VALUES ('小动物之家', '张三', '13800001111', 'merchant@example.com', 10);

--
-- Dumping data for table `merchant`
--

LOCK TABLES `merchant` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `pet`
--

DROP TABLE IF EXISTS `pet`;
CREATE TABLE `pet` (
                     `id` CHAR(36) NOT NULL COMMENT '宠物ID',
                     `merchant_id` CHAR(36) NOT NULL COMMENT '所属商家ID',
                     `name` VARCHAR(100) NOT NULL COMMENT '宠物名称',
                     `species` VARCHAR(50) NOT NULL COMMENT '物种，例如 dog/cat/hamster',
                     `breed` VARCHAR(100) DEFAULT NULL COMMENT '品种，例如金丝熊、萨摩耶',
                     `age` DECIMAL(4,1) DEFAULT NULL COMMENT '年龄（单位：岁，可带小数）',
                     `gender` ENUM('male','female','unknown') DEFAULT 'unknown' COMMENT '性别',
                     `color` VARCHAR(50) DEFAULT NULL COMMENT '颜色描述',
                     `price` DECIMAL(10,2) DEFAULT 0.00 COMMENT '标价',
                     `status` ENUM('available','reserved','sold','disabled') DEFAULT 'available' COMMENT '状态：可售/预定/已售/下架',
                     `health_status` VARCHAR(255) DEFAULT NULL COMMENT '健康状态描述',
                     `vaccinated` TINYINT(1) DEFAULT 0 COMMENT '是否已接种疫苗',
--                       `images` JSON DEFAULT NULL COMMENT '图片URL列表（JSON数组）',
                     `description` TEXT DEFAULT NULL COMMENT '详细描述',
                     `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '创建时间',
                     `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '更新时间',
                     `deleted` TINYINT(1) DEFAULT 0 COMMENT '软删除标记',
                     PRIMARY KEY (`id`),
                     KEY `idx_merchant` (`merchant_id`),
                     KEY `idx_status` (`status`),
                     KEY `idx_species` (`species`),
                     CONSTRAINT `fk_pet_merchant_id` FOREIGN KEY (`merchant_id`) REFERENCES `merchant` (`id`),
                     INDEX `idx_pet_name` (`name`),
--                       INDEX `idx_pet_species` (`species`), -- 暂不考虑
                     INDEX `idx_pet_breed` (`breed`)
) ENGINE=InnoDB COMMENT='宠物信息表';

-- INSERT INTO `pet`
-- (`id`,  `merchant_id`, `name`, `species`, `breed`, `age`, `gender`, `color`, `price`, `status`, `vaccinated`, `images`, `description`)
-- VALUES
--   ('cdcdd843-ea66-459b-9dc0-7b2f00cd5c60', '5ef71bcc-aafd-4d06-b2bb-8b21b76a1c60', '小白', 'dog', '萨摩耶', 1.5, 'female', 'white', 3500.00, 'available', 1, '["/uploads/pet/samoyed1.jpg"]', '性格温顺、毛发柔软'),
--   ('b1407c96-88b3-44f7-8ecb-7bee14f46005', 'ad20e811-66e0-4e7e-8a19-2dd58cbadce9', '金豆', 'hamster', '金丝熊', 0.3, 'male', 'golden', 80.00, 'available', 0, '["/uploads/pet/hamster1.jpg"]', '活泼可爱'),
--   ('0b80dfad-eea6-463c-a2ca-07bcdc7e32f4', '0e07c82e-31d2-4092-8545-09a4027b973d', '喵喵', 'cat', '英短蓝猫', 1.0, 'female', 'gray', 1200.00, 'reserved', 1, '["/uploads/pet/cat1.jpg"]', '亲人温顺');

--
-- Dumping data for table `pet`
--

LOCK TABLES `pet` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `pet_image`
--

DROP TABLE IF EXISTS `pet_image`;
CREATE TABLE `pet_image` (
                           `id` CHAR(36) NOT NULL COMMENT '宠物图片id',
                           `filename` varchar(255) NOT NULL COMMENT '文件名',
                           `filepath` varchar(255) NOT NULL COMMENT '文件存储路径',
                           `destination` varchar(255) NOT NULL COMMENT '描述',
                           `pet_id` CHAR(36) NOT NULL COMMENT '宠物id',
                           `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '创建时间',
                           `deleted` TINYINT(1) DEFAULT 0 COMMENT '是否删除，1表示删除，0表示未删除',
                           `deleted_at` datetime(6) DEFAULT NULL COMMENT '删除时间',
                           PRIMARY KEY (`id`),
                           CONSTRAINT uk_pet_image_dest UNIQUE (`destination`),
                           CONSTRAINT fk_pet_image_pet_id FOREIGN KEY (`pet_id`) REFERENCES `pet` (`id`)
) ENGINE=InnoDB COMMENT='宠物图片表';

--
-- Dumping data for table `pet_image`
--

LOCK TABLES `pet_image` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `log`
--

DROP TABLE IF EXISTS `log`;
CREATE TABLE `log` (
                     `id` CHAR(36) NOT NULL COMMENT '日志编号',
                     `content` longtext NOT NULL COMMENT '日志内容',
                     `api` varchar(255) NOT NULL COMMENT '请求的api',
                     `method` varchar(10) NOT NULL COMMENT '请求方法',
                     `params` TEXT DEFAULT NULL COMMENT '请求参数',
                     `href` varchar(255) NOT NULL COMMENT '访问地址',
                     `ip` VARCHAR(50) NOT NULL COMMENT '用户ip',
                     `user_id` CHAR(36) NOT NULL COMMENT '用户id',
                     `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '创建时间',
                     PRIMARY KEY (`id`),
                     CONSTRAINT `fk_log_user_id` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`)
) ENGINE=InnoDB COMMENT='日志表';

--
-- Dumping data for table `log`
--

LOCK TABLES `log` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `order`
--

DROP TABLE IF EXISTS `order`;
CREATE TABLE `order` (
                       `id` CHAR(36) NOT NULL COMMENT '订单id',
                       `pet_id` CHAR(36) NOT NULL COMMENT '订单对应的宠物id',
                       `user_id` CHAR(36) NOT NULL COMMENT '订单对应的用户id',
                       `order_date` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '订单创建时间',
                       `status` ENUM('pending', 'paid', 'shipped', 'delivered', 'cancelled') DEFAULT 'pending' COMMENT '状态',
                       `total_price` DECIMAL(10, 2) NOT NULL COMMENT '总价',
                       `shipping_address` VARCHAR(255) NOT NULL COMMENT '地址',
                       PRIMARY KEY (`id`),
                       CONSTRAINT `fk_order_pet_id` FOREIGN KEY (`pet_id`) REFERENCES `pet`(id),
                       CONSTRAINT `fk_order_user_id` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`)
) ENGINE=InnoDB COMMENT='订单表';

--
-- Dumping data for table `order`
--

LOCK TABLES `order` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `notification`
--

DROP TABLE IF EXISTS `notification`;
CREATE TABLE `notification` (
                              `id` CHAR(36) NOT NULL,
                              `user_id` CHAR(36) NOT NULL COMMENT '通知到哪个用户',
                              `message` VARCHAR(255) NOT NULL COMMENT '消息内容',
                              `type` ENUM('info', 'warning', 'error', 'success') DEFAULT 'info' COMMENT '通知类型',
                              `read` TINYINT(1) DEFAULT 0 COMMENT '1是否已读，0是未读',
                              `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '创建时间',
                              PRIMARY KEY (`id`),
                              CONSTRAINT `fk_notification_user_id` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`)
) ENGINE=InnoDB COMMENT='通知表';

--
-- Dumping data for table `notification`
--

LOCK TABLES `notification` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `province`
--

DROP TABLE IF EXISTS `province`;
CREATE TABLE `province` (
                          `id` CHAR(6) NOT NULL COMMENT '省份编码',
                          `name` CHAR(36) NOT NULL COMMENT '名称',
                          PRIMARY KEY (`id`)
) ENGINE=InnoDB COMMENT='省份表';

--
-- Dumping data for table `province`
--

LOCK TABLES `province` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `city`
--

DROP TABLE IF EXISTS `city`;
CREATE TABLE `city` (
                      `id` CHAR(6) NOT NULL COMMENT '城市编码',
                      `name` CHAR(36) NOT NULL COMMENT '名称',
                      `province_id` CHAR(6) NOT NULL COMMENT '省份编码',
                      PRIMARY KEY (`id`),
                      CONSTRAINT `fk_province_id` FOREIGN KEY (`province_id`) REFERENCES `province` (`id`)
) ENGINE=InnoDB COMMENT='城市表';

--
-- Dumping data for table `city`
--

LOCK TABLES `city` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `district`
--

DROP TABLE IF EXISTS `district`;
CREATE TABLE `district` (
                          `id` CHAR(6) NOT NULL COMMENT '区/县编码',
                          `name` CHAR(36) NOT NULL COMMENT '名称',
                          `city_id` CHAR(6) NOT NULL COMMENT '城市编码',
                          PRIMARY KEY (`id`),
                          CONSTRAINT `fk_city_id` FOREIGN KEY (`city_id`) REFERENCES `city` (`id`)
) ENGINE=InnoDB COMMENT='区/县表';

--
-- Dumping data for table `district`
--

LOCK TABLES `district` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `town`
--

DROP TABLE IF EXISTS `town`;
CREATE TABLE `town` (
                      `id` CHAR(6) NOT NULL COMMENT '乡镇/街道编码',
                      `name` CHAR(36) NOT NULL COMMENT '名称',
                      `district_id` CHAR(6) NOT NULL COMMENT '城市编码',
                      PRIMARY KEY (`id`),
                      CONSTRAINT `fk_district_id` FOREIGN KEY (`district_id`) REFERENCES `district` (`id`)
) ENGINE=InnoDB COMMENT='城镇/街道表';

--
-- Dumping data for table `town`
--

LOCK TABLES `town` WRITE;
UNLOCK TABLES;
