/*
 Navicat Premium Data Transfer

 Source Server         : localhost_3306
 Source Server Type    : MySQL
 Source Server Version : 80040 (8.0.40)
 Source Host           : localhost:3306
 Source Schema         : es

 Target Server Type    : MySQL
 Target Server Version : 80040 (8.0.40)
 File Encoding         : 65001

 Date: 07/03/2026 12:16:53
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for categories
-- ----------------------------
DROP TABLE IF EXISTS `categories`;
CREATE TABLE `categories`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '分类ID',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '分类名称',
  `icon` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '分类图标',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序顺序',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '商品分类表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of categories
-- ----------------------------
INSERT INTO `categories` VALUES (1, '电子产品', '/static/images/category/electronics.png', 1, '2026-02-28 16:11:52');
INSERT INTO `categories` VALUES (2, '手机数码', '/static/images/category/phone.png', 2, '2026-02-28 16:11:52');
INSERT INTO `categories` VALUES (3, '家居家具', '/static/images/category/furniture.png', 3, '2026-02-28 16:11:52');
INSERT INTO `categories` VALUES (4, '服饰鞋包', '/static/images/category/clothing.png', 4, '2026-02-28 16:11:52');
INSERT INTO `categories` VALUES (5, '母婴用品', '/static/images/category/baby.png', 5, '2026-02-28 16:11:52');
INSERT INTO `categories` VALUES (6, '图书文具', '/static/images/category/books.png', 6, '2026-02-28 16:11:52');
INSERT INTO `categories` VALUES (7, '运动户外', '/static/images/category/sports.png', 7, '2026-02-28 16:11:52');
INSERT INTO `categories` VALUES (8, '其他', '/static/images/category/other.png', 8, '2026-02-28 16:11:52');

-- ----------------------------
-- Table structure for favorites
-- ----------------------------
DROP TABLE IF EXISTS `favorites`;
CREATE TABLE `favorites`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `product_id` int NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_product`(`user_id` ASC, `product_id` ASC) USING BTREE,
  INDEX `product_id`(`product_id` ASC) USING BTREE,
  CONSTRAINT `favorites_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `favorites_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of favorites
-- ----------------------------

-- ----------------------------
-- Table structure for messages
-- ----------------------------
DROP TABLE IF EXISTS `messages`;
CREATE TABLE `messages`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '消息ID',
  `sender_id` int NOT NULL COMMENT '发送者ID',
  `receiver_id` int NOT NULL COMMENT '接收者ID',
  `product_id` int NULL DEFAULT NULL COMMENT '关联商品ID',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '消息内容',
  `message_type` tinyint NULL DEFAULT 1 COMMENT '消息类型：1-文字，2-图片，3-商品卡片',
  `is_read` tinyint NULL DEFAULT 0 COMMENT '是否已读：0-未读，1-已读',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `product_id`(`product_id` ASC) USING BTREE,
  INDEX `idx_sender`(`sender_id` ASC) USING BTREE,
  INDEX `idx_receiver`(`receiver_id` ASC) USING BTREE,
  INDEX `idx_conversation`(`sender_id` ASC, `receiver_id` ASC) USING BTREE,
  CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `messages_ibfk_2` FOREIGN KEY (`receiver_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `messages_ibfk_3` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '消息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of messages
-- ----------------------------
INSERT INTO `messages` VALUES (1, 13, 10, NULL, '卖这么贵？', 1, 1, '2026-02-28 16:56:47');
INSERT INTO `messages` VALUES (2, 10, 13, NULL, '管你爹', 1, 0, '2026-03-02 17:07:16');
INSERT INTO `messages` VALUES (3, 10, 13, NULL, '？', 1, 0, '2026-03-02 17:10:14');
INSERT INTO `messages` VALUES (4, 16, 10, 45, '发货', 1, 0, '2026-03-07 12:14:56');

-- ----------------------------
-- Table structure for orders
-- ----------------------------
DROP TABLE IF EXISTS `orders`;
CREATE TABLE `orders`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '订单ID',
  `order_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '订单编号',
  `product_id` int NOT NULL COMMENT '商品ID',
  `buyer_id` int NOT NULL COMMENT '买家ID',
  `seller_id` int NOT NULL COMMENT '卖家ID',
  `price` decimal(10, 2) NOT NULL COMMENT '成交价格',
  `status` enum('PENDING','PAID','SHIPPED','DELIVERED','COMPLETED','CANCELLED') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'PENDING' COMMENT '订单状态',
  `shipping_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '收货地址',
  `shipping_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '收货人姓名',
  `shipping_phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '收货人电话',
  `tracking_number` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '物流单号',
  `tracking_company` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '物流公司',
  `payment_time` timestamp NULL DEFAULT NULL COMMENT '支付时间',
  `ship_time` timestamp NULL DEFAULT NULL COMMENT '发货时间',
  `receive_time` timestamp NULL DEFAULT NULL COMMENT '收货时间',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `order_no`(`order_no` ASC) USING BTREE,
  INDEX `product_id`(`product_id` ASC) USING BTREE,
  INDEX `idx_order_no`(`order_no` ASC) USING BTREE,
  INDEX `idx_buyer`(`buyer_id` ASC) USING BTREE,
  INDEX `idx_seller`(`seller_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `orders_ibfk_2` FOREIGN KEY (`buyer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `orders_ibfk_3` FOREIGN KEY (`seller_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '订单表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of orders
-- ----------------------------
INSERT INTO `orders` VALUES (1, 'ORD177243655738196D2', 43, 10, 1, 1100.00, 'PAID', NULL, NULL, NULL, NULL, NULL, '2026-03-02 15:29:23', NULL, NULL, '2026-03-02 15:29:17', '2026-03-02 15:29:23');
INSERT INTO `orders` VALUES (2, 'ORD17724368535468EDE', 37, 1, 2, 9999.00, 'PAID', NULL, NULL, NULL, NULL, NULL, '2026-03-02 15:34:18', NULL, NULL, '2026-03-02 15:34:14', '2026-03-02 15:34:18');
INSERT INTO `orders` VALUES (3, 'ORD17728568832158858', 45, 16, 10, 2.00, 'COMPLETED', NULL, NULL, NULL, 'ES2026030712150700003', '', '2026-03-07 12:14:50', '2026-03-07 12:15:07', '2026-03-07 12:15:36', '2026-03-07 12:14:43', '2026-03-07 12:15:36');

-- ----------------------------
-- Table structure for product_images
-- ----------------------------
DROP TABLE IF EXISTS `product_images`;
CREATE TABLE `product_images`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '图片ID',
  `product_id` int NOT NULL COMMENT '商品ID',
  `image_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '图片URL',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序顺序',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_product`(`product_id` ASC) USING BTREE,
  CONSTRAINT `product_images_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '商品图片表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of product_images
-- ----------------------------
INSERT INTO `product_images` VALUES (3, 43, '/uploads/458c0179-04e7-4a41-bfd7-166bccbec59b.jpg', 0, '2026-03-02 14:32:07');
INSERT INTO `product_images` VALUES (4, 44, '/uploads/49443413-e813-4061-a3af-f543d5e14473.jpg', 0, '2026-03-02 15:38:50');
INSERT INTO `product_images` VALUES (5, 45, '/uploads/a720016e-16b1-47e4-96db-1ab4884af780.jpg', 0, '2026-03-02 17:08:41');

-- ----------------------------
-- Table structure for products
-- ----------------------------
DROP TABLE IF EXISTS `products`;
CREATE TABLE `products`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '商品ID',
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '商品名称',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '商品描述',
  `price` decimal(10, 2) NOT NULL COMMENT '商品价格',
  `original_price` decimal(10, 2) NULL DEFAULT NULL COMMENT '原价',
  `image_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '主图URL',
  `category_id` int NULL DEFAULT NULL COMMENT '分类ID',
  `seller_id` int NOT NULL COMMENT '卖家ID',
  `condition_level` tinyint NULL DEFAULT 9 COMMENT '成色等级（1-10）',
  `location` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '发布地点',
  `view_count` int NULL DEFAULT 0 COMMENT '浏览次数',
  `status` tinyint NULL DEFAULT 1 COMMENT '状态：0-下架，1-在售，2-已售',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_seller`(`seller_id` ASC) USING BTREE,
  INDEX `idx_category`(`category_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_created`(`created_at` ASC) USING BTREE,
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `products_ibfk_2` FOREIGN KEY (`seller_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 46 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '商品表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of products
-- ----------------------------
INSERT INTO `products` VALUES (1, 'iPhone 14 Pro Max 256G 暗紫色', '自用iPhone 14 Pro Max，购买于2023年3月，99新无任何划痕，电池健康96%，全原装无拆修，配件齐全带原装盒子', 6899.00, 9999.00, '/uploads/product_1.jpg', 1, 1, 9, NULL, 157, 1, '2026-02-26 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (2, 'AirPods Pro 2代 带MagSafe充电盒', '全新未拆封AirPods Pro第二代，支持主动降噪，原价1899，现1499转让', 1499.00, 1899.00, '/uploads/product_2.jpg', 1, 1, 9, NULL, 90, 1, '2026-02-23 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (3, 'iPad Pro 11寸 2022款 WiFi版 128G', '几乎全新iPad Pro，购入半年，主要用来看视频，屏幕完美无划痕，配Apple Pencil一代', 4599.00, 6999.00, '/uploads/product_3.jpg', 1, 2, 9, NULL, 234, 1, '2026-02-27 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (4, 'MacBook Air M2 午夜色 16G+512G', '2023年款MacBook Air M2，配置升级版16G内存+512G硬盘，电池循环次数仅58次', 8999.00, 12999.00, '/uploads/product_4.jpg', 1, 2, 9, NULL, 312, 1, '2026-02-25 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (5, '索尼WH-1000XM5 旗舰降噪耳机', '世界顶级降噪耳机，仅使用过几次，几乎全新，原包装配件齐全', 2199.00, 2999.00, '/uploads/product_5.jpg', 1, 1, 9, NULL, 78, 1, '2026-02-21 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (6, '华为Mate 60 Pro 雅川青 512G', '华为最新旗舰，稀缺货源，全新未激活，支持卫星通信', 7999.00, 8999.00, '/uploads/product_6.jpg', 2, 3, 9, NULL, 567, 1, '2026-02-27 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (7, '小米14 Ultra 白色 16+512', '徕卡影像旗舰，购入一个月，95新，送原装保护壳和钢化膜', 5499.00, 6999.00, '/uploads/product_7.jpg', 2, 3, 9, NULL, 189, 1, '2026-02-24 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (8, 'OPPO Find X7 Ultra 大漠银月', '影像旗舰手机，双潜望长焦，购入两个月，9成新', 4899.00, 6499.00, '/uploads/product_8.jpg', 2, 4, 9, NULL, 145, 1, '2026-02-22 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (9, '三星Galaxy S24 Ultra 钛黑 256G', '安卓机皇，S Pen手写笔，2K屏幕，原装配件齐全', 7299.00, 9699.00, '/uploads/product_9.jpg', 2, 4, 9, NULL, 223, 1, '2026-02-26 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (10, 'vivo X100 Pro 落日橙', '蔡司影像，天玑9300芯片，拍照神器，轻微使用痕迹', 3899.00, 5299.00, '/uploads/product_10.jpg', 2, 5, 9, NULL, 98, 1, '2026-02-20 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (11, '宜家马尔姆书桌 白色 140x65cm', '宜家经典书桌，搬家出，自提优先，桌面有轻微使用痕迹', 399.00, 999.00, '/uploads/product_11.jpg', 3, 1, 9, NULL, 67, 1, '2026-02-25 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (12, '人体工学椅 西昊M57 黑色', '久坐神器，原价1500+购入，使用一年，功能正常', 699.00, 1599.00, '/uploads/product_12.jpg', 3, 2, 9, NULL, 123, 1, '2026-02-23 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (13, '戴森V15吸尘器 国行正品', '戴森旗舰吸尘器，购入一年半，吸力依然强劲，配件齐全', 2999.00, 5990.00, '/uploads/product_13.jpg', 3, 3, 9, NULL, 89, 1, '2026-02-26 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (14, '小米空气净化器4 Pro', '除甲醛神器，搬家闲置，滤芯刚换，效果很好', 599.00, 1499.00, '/uploads/product_14.jpg', 3, 4, 9, NULL, 56, 1, '2026-02-19 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (15, '美的变频空调1.5匹 全新', '装修多买了一台，全新未拆封，有发票可延保', 2199.00, 3299.00, '/uploads/product_15.jpg', 3, 5, 9, NULL, 179, 1, '2026-02-27 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (16, 'Nike Air Jordan 1 黑红脚趾 US10', '经典AJ1配色，穿过3次，鞋底干净，原盒带鞋撑', 1299.00, 1699.00, '/uploads/product_16.jpg', 4, 1, 9, NULL, 236, 1, '2026-02-26 16:24:43', '2026-03-02 16:49:39');
INSERT INTO `products` VALUES (17, 'Lululemon Define外套 黑色 M码', '瑜伽外套，买大了穿了一次，吊牌还在，几乎全新', 599.00, 1080.00, '/uploads/product_17.jpg', 4, 2, 9, NULL, 156, 1, '2026-02-24 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (18, 'Coach托特包 黑色皮质 大号', '经典通勤包，购入一年，有轻微使用痕迹，容量超大', 899.00, 2800.00, '/uploads/product_18.jpg', 4, 3, 9, NULL, 89, 1, '2026-02-22 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (19, 'Adidas NMD R1 黑白 US9.5', '休闲跑鞋，穿过几次，9成新，舒适度很高', 399.00, 1099.00, '/uploads/product_19.jpg', 4, 4, 9, NULL, 67, 1, '2026-02-20 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (20, 'Champion卫衣 灰色刺绣款 L码', '美版Champion，面料厚实，洗过两次不缩水', 199.00, 599.00, '/uploads/product_20.jpg', 4, 5, 9, NULL, 45, 1, '2026-02-18 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (21, '考研英语历年真题详解 2024版', '考研必备，做完了出，有少量笔记标注，不影响使用', 35.00, 89.00, '/uploads/product_21.jpg', 5, 1, 9, NULL, 237, 1, '2026-02-27 16:24:43', '2026-03-02 16:17:58');
INSERT INTO `products` VALUES (22, '深入理解计算机系统 第3版', 'CSAPP神书，CS必读经典，九成新无笔记', 89.00, 169.00, '/uploads/product_22.jpg', 5, 2, 9, NULL, 189, 1, '2026-02-25 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (23, 'Python编程从入门到实践 第2版', '学Python首选，有少量笔记，送电子版代码', 39.00, 89.00, '/uploads/product_23.jpg', 5, 3, 9, NULL, 157, 1, '2026-02-23 16:24:43', '2026-03-02 15:51:12');
INSERT INTO `products` VALUES (24, '高等数学同济第七版 上下册', '考研数学基础教材，有笔记和答案标注', 25.00, 78.00, '/uploads/product_24.jpg', 5, 4, 9, NULL, 312, 1, '2026-02-26 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (25, '经济学原理 曼昆第8版 微观+宏观', '经典经济学入门，两本合售，九成新', 69.00, 178.00, '/uploads/product_25.jpg', 5, 5, 9, NULL, 98, 1, '2026-02-21 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (26, '迪卡侬山地自行车 26寸 21速', '通勤代步神器，骑了半年，变速正常，需要自提', 599.00, 1299.00, '/uploads/product_26.jpg', 6, 1, 9, NULL, 145, 1, '2026-02-24 16:24:43', '2026-03-02 15:23:52');
INSERT INTO `products` VALUES (27, '斯伯丁官方比赛篮球 7号', '手感很好，室内外通用，有轻微使用痕迹', 129.00, 299.00, '/uploads/product_27.jpg', 6, 2, 9, NULL, 78, 1, '2026-02-22 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (28, '李宁跑步机 家用折叠静音款', '疫情期间买的，使用次数不多，功能正常，需自提', 1299.00, 2999.00, '/uploads/product_28.jpg', 6, 3, 9, NULL, 67, 1, '2026-02-20 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (29, 'Wilson网球拍 初学者套装', '含2支球拍+3个球+拍包，打过几次，成色很新', 199.00, 399.00, '/uploads/product_29.jpg', 6, 4, 9, NULL, 45, 1, '2026-02-18 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (30, '迪卡侬瑜伽垫 6mm加厚防滑', '几乎全新，只用过两次，送瑜伽带', 49.00, 129.00, '/uploads/product_30.jpg', 6, 5, 9, NULL, 34, 1, '2026-02-16 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (31, 'Babycare婴儿推车 高景观双向', '宝宝大了用不上了，功能完好，可平躺可坐', 899.00, 2599.00, '/uploads/product_31.jpg', 7, 1, 9, NULL, 123, 1, '2026-02-26 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (32, '好孩子儿童安全座椅 0-7岁', '使用一年，无磕碰，isofix接口，正反向安装', 699.00, 1999.00, '/uploads/product_32.jpg', 7, 2, 9, NULL, 89, 1, '2026-02-23 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (33, '费雪宝宝爬行垫 XPE材质 2米', '环保无味，可折叠收纳，图案可爱', 129.00, 299.00, '/uploads/product_33.jpg', 7, 3, 9, NULL, 67, 1, '2026-02-21 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (34, '小白熊温奶器 恒温调奶器', '夜奶神器，24小时恒温，省心省力', 89.00, 259.00, '/uploads/product_34.jpg', 7, 4, 9, NULL, 45, 1, '2026-02-19 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (35, '乐高得宝系列 大颗粒积木桌', '含100+颗粒积木和游戏桌，开发智力好帮手', 299.00, 699.00, '/uploads/product_35.jpg', 7, 5, 9, NULL, 78, 1, '2026-02-17 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (36, 'Switch OLED版 日版 带健身环', '白色款Switch OLED，购入半年，轻度使用，送健身环和3款卡带', 2199.00, 3299.00, '/uploads/product_36.jpg', 8, 1, 9, NULL, 347, 1, '2026-02-27 16:24:43', '2026-03-02 17:04:37');
INSERT INTO `products` VALUES (37, '佳能EOS R7 相机套机', '微单新品，购入3个月，拍了2000张照片，原包装齐全', 9999.00, 12999.00, '/uploads/product_37.jpg', 8, 2, 9, NULL, 235, 2, '2026-02-25 16:24:43', '2026-03-02 15:34:18');
INSERT INTO `products` VALUES (38, '大疆Mini 3 Pro 带屏遥控器', '航拍无人机，续航46分钟，4K视频，带两块电池', 4999.00, 6788.00, '/uploads/product_38.jpg', 8, 3, 9, NULL, 189, 1, '2026-02-23 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (39, 'Kindle Paperwhite 5 电子书', '32G版本，有保护壳，屏幕完美无划痕', 699.00, 1199.00, '/uploads/product_39.jpg', 8, 4, 9, NULL, 156, 1, '2026-02-21 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (40, '雷蛇黑寡妇V3机械键盘 绿轴', '游戏键盘，RGB灯效，打字手感极佳', 599.00, 1099.00, '/uploads/product_40.jpg', 8, 5, 9, NULL, 123, 1, '2026-02-19 16:24:43', '2026-03-02 15:22:52');
INSERT INTO `products` VALUES (43, '欢迎捐款', '无', 1100.00, 10000.00, '/uploads/458c0179-04e7-4a41-bfd7-166bccbec59b.jpg', 8, 1, 9, '长沙', 2, 2, '2026-03-02 14:32:07', '2026-03-02 15:29:23');
INSERT INTO `products` VALUES (44, 'hhh', '无', 1.00, 11.00, '/uploads/49443413-e813-4061-a3af-f543d5e14473.jpg', 1, 1, 9, '长沙', 5, 1, '2026-03-02 15:38:50', '2026-03-02 17:07:02');
INSERT INTO `products` VALUES (45, '火鸡面', '无', 2.00, 5.00, '/uploads/a720016e-16b1-47e4-96db-1ab4884af780.jpg', 8, 10, 9, '长沙', 1, 2, '2026-03-02 17:08:41', '2026-03-07 12:14:50');

-- ----------------------------
-- Table structure for reviews
-- ----------------------------
DROP TABLE IF EXISTS `reviews`;
CREATE TABLE `reviews`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '评价ID',
  `product_id` int NOT NULL COMMENT '商品ID',
  `order_id` int NULL DEFAULT NULL COMMENT '订单ID',
  `user_id` int NOT NULL COMMENT '评价用户ID',
  `rating` int NOT NULL COMMENT '评分（1-5星）',
  `comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '评价内容',
  `images` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '评价图片（JSON数组）',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `service_score` int NULL DEFAULT NULL COMMENT '??????(1-5)',
  `desc_score` int NULL DEFAULT NULL COMMENT '???????(1-5)',
  `ship_score` int NULL DEFAULT NULL COMMENT '??????(1-5)',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `order_id`(`order_id` ASC) USING BTREE,
  INDEX `idx_product`(`product_id` ASC) USING BTREE,
  INDEX `idx_user`(`user_id` ASC) USING BTREE,
  CONSTRAINT `reviews_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `reviews_ibfk_2` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `reviews_ibfk_3` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `reviews_chk_1` CHECK (`rating` between 1 and 5)
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '评价表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of reviews
-- ----------------------------
INSERT INTO `reviews` VALUES (1, 2, NULL, 2, 5, '?????????????????????????', NULL, '2026-02-25 11:39:30', 5, 5, 5);
INSERT INTO `reviews` VALUES (2, 1, NULL, 2, 4, '???????????????????????', NULL, '2026-02-28 11:39:30', 5, 4, 3);
INSERT INTO `reviews` VALUES (3, 3, NULL, 1, 5, '?????????????????????', NULL, '2026-03-02 11:39:30', 5, 5, 4);
INSERT INTO `reviews` VALUES (4, 3, NULL, 3, 4, '???????????????????', NULL, '2026-03-04 11:39:30', 4, 4, 5);
INSERT INTO `reviews` VALUES (5, 4, NULL, 1, 5, '?????????????????????', NULL, '2026-03-05 11:39:30', 5, 5, 5);
INSERT INTO `reviews` VALUES (6, 45, 3, 16, 5, '', NULL, '2026-03-07 12:15:39', 5, 5, 5);

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '用户名',
  `password` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '密码（加密存储）',
  `nickname` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '昵称',
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '头像URL',
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '邮箱',
  `phone_number` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '手机号',
  `credit_score` int NULL DEFAULT 100 COMMENT '信用分（0-100）',
  `status` tinyint NULL DEFAULT 1 COMMENT '状态：0-禁用，1-正常',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `username`(`username` ASC) USING BTREE,
  INDEX `idx_username`(`username` ASC) USING BTREE,
  INDEX `idx_phone`(`phone_number` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 17 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` VALUES (1, 'test_user1', '$2a$10$zJH1gKQ0QL9/XjKQ27z8e.g/2M2nXRPf5duNoMWQ2RqywUltRizam', '测试用户1', 'https://api.dicebear.com/7.x/avataaars/svg?seed=testuser', 'user1@test.com', '13800138001', 98, 1, '2026-02-28 16:11:52', '2026-03-07 11:39:30');
INSERT INTO `users` VALUES (2, 'test_user2', '$2a$10$zJH1gKQ0QL9/XjKQ27z8e.g/2M2nXRPf5duNoMWQ2RqywUltRizam', '测试用户2', 'https://api.dicebear.com/7.x/avataaars/svg?seed=seller1', 'user2@test.com', '13800138002', 87, 1, '2026-02-28 16:11:52', '2026-03-07 11:39:30');
INSERT INTO `users` VALUES (3, 'xxx', '$2a$10$zJH1gKQ0QL9/XjKQ27z8e.g/2M2nXRPf5duNoMWQ2RqywUltRizam', 'xxx', 'https://api.dicebear.com/7.x/avataaars/svg?seed=seller2', NULL, NULL, 92, 1, '2026-02-28 16:18:16', '2026-03-07 11:39:30');
INSERT INTO `users` VALUES (4, 'seller2', '$2a$10$zJH1gKQ0QL9/XjKQ27z8e.g/2M2nXRPf5duNoMWQ2RqywUltRizam', '数码达人', 'https://api.dicebear.com/7.x/avataaars/svg?seed=seller3', 'seller2@test.com', '13800000002', 76, 1, '2026-02-28 16:24:43', '2026-03-07 11:39:30');
INSERT INTO `users` VALUES (5, 'seller3', '$2a$10$zJH1gKQ0QL9/XjKQ27z8e.g/2M2nXRPf5duNoMWQ2RqywUltRizam', '书虫小张', 'https://api.dicebear.com/7.x/avataaars/svg?seed=seller4', 'seller3@test.com', '13800000003', 85, 1, '2026-02-28 16:24:43', '2026-03-07 11:39:30');
INSERT INTO `users` VALUES (6, 'seller4', '$2a$10$zJH1gKQ0QL9/XjKQ27z8e.g/2M2nXRPf5duNoMWQ2RqywUltRizam', '运动健将', 'https://api.dicebear.com/7.x/avataaars/svg?seed=seller5', 'seller4@test.com', '13800000004', 94, 1, '2026-02-28 16:24:43', '2026-03-07 11:39:30');
INSERT INTO `users` VALUES (7, 'seller5', '$2a$10$zJH1gKQ0QL9/XjKQ27z8e.g/2M2nXRPf5duNoMWQ2RqywUltRizam', '时尚潮人', 'https://api.dicebear.com/7.x/avataaars/svg?seed=seller5', 'seller5@test.com', '13800000005', 68, 1, '2026-02-28 16:24:43', '2026-03-07 11:39:30');
INSERT INTO `users` VALUES (8, 'testuser123', '$2a$10$7XhtXl4FqVZXUoy8u7Rt3OcPHW6KTbOfEzr8Ymga08wTqP0IU/gzq', 'testuser123', '/static/images/avatar/default.png', NULL, NULL, 81, 1, '2026-02-28 16:43:01', '2026-03-07 11:39:30');
INSERT INTO `users` VALUES (9, 'newuser001', '$2a$10$N4JwL/q077H.GuqwoT7jQOy5wULUy0jgMqHm.7O3aaI3Od61pdNdi', 'newuser001', 'https://api.dicebear.com/7.x/avataaars/svg?seed=newuser001', NULL, NULL, 90, 1, '2026-02-28 16:44:50', '2026-03-07 11:39:30');
INSERT INTO `users` VALUES (10, 'hhh', '$2a$10$zJH1gKQ0QL9/XjKQ27z8e.g/2M2nXRPf5duNoMWQ2RqywUltRizam', 'hhh', 'https://api.dicebear.com/7.x/avataaars/svg?seed=hhh', NULL, NULL, 75, 1, '2026-02-28 16:46:51', '2026-03-07 12:15:39');
INSERT INTO `users` VALUES (11, 'tempuser', '$2a$10$zJH1gKQ0QL9/XjKQ27z8e.g/2M2nXRPf5duNoMWQ2RqywUltRizam', 'tempuser', 'https://api.dicebear.com/7.x/avataaars/svg?seed=tempuser', NULL, NULL, 84, 1, '2026-02-28 16:49:39', '2026-03-07 11:39:30');
INSERT INTO `users` VALUES (12, 'apitest888', '$2a$10$31H0Hiw945Cl8AB5JaCIYu1y7CvW7lgx9h9FMWiYKC7n8I4rlBgdW', 'apitest888', 'https://api.dicebear.com/7.x/avataaars/svg?seed=apitest888', NULL, NULL, 96, 1, '2026-02-28 16:53:26', '2026-03-07 11:39:30');
INSERT INTO `users` VALUES (13, '456888', '$2a$10$vxesOa9Sx6M4XOpSwdHZNuJroj2MKiTJ.RYran3lj4TwNKXNTiqDC', '456888', 'https://api.dicebear.com/7.x/avataaars/svg?seed=456888', NULL, NULL, 87, 1, '2026-02-28 16:56:31', '2026-03-07 11:39:30');
INSERT INTO `users` VALUES (14, 'hhh2', '$2a$10$YMPJ.H580ALFBve9JRzApuDJ.VYTAgfRAUkHgtLYXp/9RolBqm9YW', 'hhh2', 'https://api.dicebear.com/7.x/avataaars/svg?seed=hhh2', NULL, NULL, 89, 1, '2026-02-28 17:27:38', '2026-03-07 11:39:30');
INSERT INTO `users` VALUES (15, 'hhhhhh', '$2a$10$dJIWAxSgrEFWfVeM6EgS6.L0QCzMAu8BLOtu2ymqLfOXhIRQW2rl6', 'hhhhhh', 'https://api.dicebear.com/7.x/avataaars/svg?seed=hhhhhh', NULL, NULL, 84, 1, '2026-03-02 15:43:36', '2026-03-07 11:39:30');
INSERT INTO `users` VALUES (16, 'qwe', '$2a$10$YSVx/fnIaBCTraowhWRbsOGJh72rq2/fmt5DwHZLID.eC8A2UW3zO', 'qwe', 'https://api.dicebear.com/7.x/avataaars/svg?seed=qwe', NULL, NULL, 100, 1, '2026-03-07 12:14:34', '2026-03-07 12:14:34');

SET FOREIGN_KEY_CHECKS = 1;
