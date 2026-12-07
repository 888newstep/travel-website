-- ============================================================
-- 旅游网站数据库 - 完整初始化脚本
-- 修正：表名匹配实体、UNIQUE约束、补全ui_dictionary
-- 20 张表（合并 route_collection + travel_note_collection → user_collection）
-- ============================================================

-- 强制使用 utf8mb4 连接字符集（防止中文在 latin1/gbk 客户端导入时双重编码乱码）
SET NAMES utf8mb4;

-- 删除旧数据库（如需要）
-- DROP DATABASE IF EXISTS travel_website;

CREATE DATABASE IF NOT EXISTS travel_website
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE travel_website;

-- ============================================================
-- 0. RabbitMQ 消息状态表
-- ============================================================
CREATE TABLE IF NOT EXISTS `mq_message_status` (
    id                 BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '消息状态记录ID',
    message_id         VARCHAR(64) NOT NULL COMMENT 'RabbitMQ 关联号，业务幂等键候选',
    message_type       VARCHAR(64) NOT NULL COMMENT '消息类型',
    exchange_name      VARCHAR(255) NOT NULL COMMENT '交换机名称',
    routing_key        VARCHAR(255) NOT NULL COMMENT '路由键',
    payload_json       LONGTEXT NOT NULL COMMENT '可补偿消息载荷',
    status             VARCHAR(20) NOT NULL COMMENT 'PENDING/DISPATCHED/CONFIRMED/RETURNED/FAILED/RETRYING',
    retry_count        INT NOT NULL DEFAULT 0 COMMENT '补偿重试次数',
    last_error         VARCHAR(1000) COMMENT '最近一次投递错误',
    next_attempt_time  TIMESTAMP NULL COMMENT '下次补偿时间',
    dispatched_at      TIMESTAMP NULL COMMENT '本地发送调用接受时间',
    confirmed_at       TIMESTAMP NULL COMMENT 'broker publisher confirm 时间',
    created_at         TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at         TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    UNIQUE KEY uk_mq_message_id (message_id),
    INDEX idx_mq_status_next_attempt (status, next_attempt_time),
    INDEX idx_mq_created_at (created_at)
) COMMENT='RabbitMQ 消息投递状态表' ENGINE=InnoDB;

-- ============================================================
-- 1. 用户表
-- ============================================================
CREATE TABLE IF NOT EXISTS `user` (
    id          INT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
    username    VARCHAR(50)  UNIQUE NOT NULL COMMENT '用户名',
    email       VARCHAR(100) UNIQUE COMMENT '邮箱（手机号注册时可为空）',
    password    VARCHAR(255) NOT NULL COMMENT '密码',
    avatar      VARCHAR(200) COMMENT '头像URL',
    phone       VARCHAR(20)  COMMENT '手机号',
    user_type   INT NOT NULL DEFAULT 1 COMMENT '用户类型(1:普通用户,9:管理员)',
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_username (username),
    INDEX idx_email (email),
    UNIQUE KEY uk_user_phone (phone)
) COMMENT='用户表' ENGINE=InnoDB;

-- ============================================================
-- 2. 城市表
-- ============================================================
CREATE TABLE IF NOT EXISTS `city` (
    id           INT PRIMARY KEY AUTO_INCREMENT COMMENT '城市ID',
    name         VARCHAR(50) NOT NULL COMMENT '城市名称',
    country      VARCHAR(50) COMMENT '国家',
    province     VARCHAR(50) COMMENT '省份',
    latitude     DECIMAL(10, 8) COMMENT '纬度',
    longitude    DECIMAL(11, 8) COMMENT '经度',
    description  TEXT COMMENT '城市简介',
    cover_image  VARCHAR(200) COMMENT '封面图URL',
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    INDEX idx_name (name),
    INDEX idx_country (country),
    INDEX idx_province (province)
) COMMENT='城市表' ENGINE=InnoDB;

-- ============================================================
-- 3. 景点表
-- ============================================================
CREATE TABLE IF NOT EXISTS `attraction` (
    id             INT PRIMARY KEY AUTO_INCREMENT COMMENT '景点ID',
    name           VARCHAR(100) NOT NULL COMMENT '景点名称',
    city_id        INT NOT NULL COMMENT '城市ID',
    address        VARCHAR(200) COMMENT '地址',
    description    TEXT COMMENT '景点描述',
    ticket_price   DECIMAL(10, 2) DEFAULT 0 COMMENT '门票价格',
    opening_hours  VARCHAR(100) COMMENT '开放时间',
    latitude       DECIMAL(10, 8) COMMENT '纬度',
    longitude      DECIMAL(11, 8) COMMENT '经度',
    images         TEXT COMMENT '图片(JSON数组)',
    rating         DECIMAL(3, 2) DEFAULT 0 COMMENT '综合评分',
    view_count     INT DEFAULT 0 COMMENT '浏览数',
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (city_id) REFERENCES city(id) ON DELETE CASCADE,
    INDEX idx_city (city_id),
    INDEX idx_rating (rating DESC),
    INDEX idx_name (name),
    INDEX idx_city_rating_id (city_id, rating DESC, id DESC),
    INDEX idx_rating_id (rating DESC, id DESC)
) COMMENT='景点表' ENGINE=InnoDB;

-- ============================================================
-- 4. 路线表
-- ============================================================
CREATE TABLE IF NOT EXISTS `route` (
    id            INT PRIMARY KEY AUTO_INCREMENT COMMENT '路线ID',
    title         VARCHAR(100) NOT NULL COMMENT '路线标题',
    description   TEXT COMMENT '路线描述',
    city_id       INT NOT NULL COMMENT '城市ID',
    duration_days INT DEFAULT 1 COMMENT '天数',
    difficulty    VARCHAR(20) DEFAULT '中等' COMMENT '难度',
    cover_image   VARCHAR(200) COMMENT '封面图URL',
    user_id       INT COMMENT '创建用户ID',
    view_count    INT DEFAULT 0 COMMENT '浏览数',
    like_count    INT DEFAULT 0 COMMENT '点赞数',
    is_public     BOOLEAN DEFAULT FALSE COMMENT '是否公开',
    status        VARCHAR(20) NOT NULL DEFAULT 'DRAFT' COMMENT '路线状态: DRAFT/PUBLISHED/ARCHIVED',
    version       INT NOT NULL DEFAULT 0 COMMENT '乐观锁版本',
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (city_id) REFERENCES city(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE SET NULL,
    INDEX idx_city (city_id),
    INDEX idx_user (user_id),
    INDEX idx_public (is_public),
    INDEX idx_views (view_count DESC),
    INDEX idx_status_public_city (status, is_public, city_id)
) COMMENT='路线表' ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `route_visit` (
    id             BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '访问明细ID',
    route_id       INT NOT NULL COMMENT '路线ID',
    user_id        INT NULL COMMENT '已认证用户ID，匿名访问为空',
    visitor_hash   CHAR(64) NOT NULL COMMENT '加盐SHA-256访问者标识',
    visitor_type   VARCHAR(20) NOT NULL COMMENT 'AUTHENTICATED/ANONYMOUS',
    visit_date     DATE NOT NULL COMMENT '访问日期',
    visited_at     DATETIME(3) NOT NULL COMMENT '访问时间',
    FOREIGN KEY (route_id) REFERENCES route(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE SET NULL,
    INDEX idx_route_visit_date (route_id, visit_date),
    INDEX idx_route_visitor_date (route_id, visitor_hash, visit_date),
    INDEX idx_route_visit_user_time (user_id, visited_at)
) COMMENT='路线访问明细' ENGINE=InnoDB;

-- ============================================================
-- 5. 路线-景点关联表 (注意：@TableName("route_attractions"))
-- ============================================================
CREATE TABLE IF NOT EXISTS `route_attractions` (
    id             INT PRIMARY KEY AUTO_INCREMENT COMMENT '关联ID',
    route_id       INT NOT NULL COMMENT '路线ID',
    attraction_id  INT NOT NULL COMMENT '景点ID',
    day_number     INT NOT NULL DEFAULT 1 COMMENT '第几天',
    visit_order    INT NOT NULL COMMENT '游览顺序',
    notes          TEXT COMMENT '备注',
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    FOREIGN KEY (route_id) REFERENCES route(id) ON DELETE CASCADE,
    FOREIGN KEY (attraction_id) REFERENCES attraction(id) ON DELETE CASCADE,
    UNIQUE KEY uk_route_attraction (route_id, attraction_id),
    UNIQUE KEY uk_route_day_visit_order (route_id, day_number, visit_order),
    INDEX idx_route (route_id),
    INDEX idx_attraction (attraction_id),
    INDEX idx_day (route_id, day_number)
) COMMENT='路线-景点关联表' ENGINE=InnoDB;

-- ============================================================
-- 6. 交通工具表
-- ============================================================
CREATE TABLE IF NOT EXISTS `transport` (
    id             INT PRIMARY KEY AUTO_INCREMENT COMMENT '交通工具ID',
    name           VARCHAR(100) NOT NULL COMMENT '交通工具名称',
    type           ENUM('walking','bus','subway','taxi','car','train','bicycle','boat','plane') NOT NULL COMMENT '类型',
    icon_url       VARCHAR(500) COMMENT '图标URL',
    avg_speed_kmh  DECIMAL(5, 2) COMMENT '平均速度(km/h)',
    cost_per_km    DECIMAL(6, 2) COMMENT '每公里费用',
    co2_emission   DECIMAL(6, 3) COMMENT '每公里碳排放(kg)',
    description    TEXT COMMENT '描述',
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_type (type),
    INDEX idx_name (name)
) COMMENT='交通工具表' ENGINE=InnoDB;

-- ============================================================
-- 7. 路线交通关联表 (无对应实体，由Mapper直接操作)
-- ============================================================
CREATE TABLE IF NOT EXISTS `route_transport` (
    id                  INT PRIMARY KEY AUTO_INCREMENT COMMENT '路线交通ID',
    route_id            INT NOT NULL COMMENT '路线ID',
    from_attraction_id  INT NOT NULL COMMENT '出发景点ID',
    to_attraction_id    INT NOT NULL COMMENT '到达景点ID',
    transport_id        INT NOT NULL COMMENT '交通工具ID',
    transport_order     INT NOT NULL COMMENT '交通顺序',
    estimated_duration  INT COMMENT '预计用时(分钟)',
    distance            DECIMAL(6, 2) COMMENT '距离(公里)',
    instructions        TEXT COMMENT '交通指示',
    cost_estimate       DECIMAL(8, 2) COMMENT '费用预估',
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    FOREIGN KEY (route_id) REFERENCES route(id) ON DELETE CASCADE,
    FOREIGN KEY (from_attraction_id) REFERENCES attraction(id) ON DELETE CASCADE,
    FOREIGN KEY (to_attraction_id) REFERENCES attraction(id) ON DELETE CASCADE,
    FOREIGN KEY (transport_id) REFERENCES transport(id) ON DELETE CASCADE,
    UNIQUE KEY uk_route_transport_order (route_id, transport_order),
    INDEX idx_route (route_id),
    INDEX idx_transport (transport_id)
) COMMENT='路线交通关联表' ENGINE=InnoDB;

-- ============================================================
-- 8. 餐厅表
-- ============================================================
CREATE TABLE IF NOT EXISTS `restaurant` (
    id             INT PRIMARY KEY AUTO_INCREMENT COMMENT '餐厅ID',
    name           VARCHAR(100) NOT NULL COMMENT '餐厅名称',
    city_id        INT NOT NULL COMMENT '城市ID',
    address        VARCHAR(200) COMMENT '地址',
    latitude       DECIMAL(10, 8) COMMENT '纬度',
    longitude      DECIMAL(11, 8) COMMENT '经度',
    rating         DECIMAL(3, 2) DEFAULT 0 COMMENT '评分',
    price_level    VARCHAR(20) COMMENT '价格等级',
    average_cost   DECIMAL(10, 2) COMMENT '人均消费',
    cuisine_type   VARCHAR(50) COMMENT '菜系类型',
    feature        VARCHAR(200) COMMENT '特色',
    phone          VARCHAR(20) COMMENT '联系电话',
    opening_hours  VARCHAR(100) COMMENT '营业时间',
    image_url      VARCHAR(200) COMMENT '图片URL',
    description    TEXT COMMENT '描述',
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (city_id) REFERENCES city(id) ON DELETE CASCADE,
    INDEX idx_city (city_id),
    INDEX idx_rating (rating DESC),
    INDEX idx_cuisine (cuisine_type),
    INDEX idx_price (price_level)
) COMMENT='餐厅表' ENGINE=InnoDB;

-- ============================================================
-- 9. 游记表
-- ============================================================
CREATE TABLE IF NOT EXISTS `travel_note` (
    id              INT PRIMARY KEY AUTO_INCREMENT COMMENT '游记ID',
    user_id         INT NOT NULL COMMENT '用户ID',
    title           VARCHAR(200) NOT NULL COMMENT '标题',
    content         TEXT COMMENT '内容',
    cover_image     VARCHAR(200) COMMENT '封面图URL',
    images          TEXT COMMENT '图片(JSON数组)',
    city_id         INT COMMENT '城市ID',
    views_count     INT DEFAULT 0 COMMENT '浏览数',
    likes_count     INT DEFAULT 0 COMMENT '点赞数',
    comments_count  INT DEFAULT 0 COMMENT '评论数',
    is_public       BOOLEAN DEFAULT TRUE COMMENT '是否公开',
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE CASCADE,
    FOREIGN KEY (city_id) REFERENCES city(id) ON DELETE SET NULL,
    INDEX idx_user (user_id),
    INDEX idx_city (city_id),
    INDEX idx_views (views_count DESC),
    INDEX idx_likes (likes_count DESC),
    INDEX idx_public (is_public)
) COMMENT='游记表' ENGINE=InnoDB;

-- ============================================================
-- 10. 游记标签表 (注意：@TableName("travel_note_tags"))
-- ============================================================
CREATE TABLE IF NOT EXISTS `travel_note_tags` (
    id         INT PRIMARY KEY AUTO_INCREMENT COMMENT '标签ID',
    note_id    INT NOT NULL COMMENT '游记ID',
    tag_name   VARCHAR(50) NOT NULL COMMENT '标签名称',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    FOREIGN KEY (note_id) REFERENCES travel_note(id) ON DELETE CASCADE,
    UNIQUE KEY uk_note_tag (note_id, tag_name),
    INDEX idx_note (note_id),
    INDEX idx_tag (tag_name)
) COMMENT='游记标签表' ENGINE=InnoDB;

-- ============================================================
-- 11. 用户收藏表 (合并 route_collection + travel_note_collection)
--     item_type: 'route' / 'travel_note' / 'route_comment'
-- ============================================================
CREATE TABLE IF NOT EXISTS `user_collection` (
    id              INT PRIMARY KEY AUTO_INCREMENT COMMENT '收藏ID',
    user_id         INT NOT NULL COMMENT '用户ID',
    item_id         INT NOT NULL COMMENT '被收藏项ID',
    item_type       VARCHAR(20) NOT NULL COMMENT '类型: route/travel_note/route_comment',
    collection_type VARCHAR(20) DEFAULT 'collect' COMMENT '收藏方式: collect/like',
    notes           TEXT COMMENT '收藏备注',
    category        VARCHAR(50) COMMENT '分类',
    is_public       BOOLEAN DEFAULT FALSE COMMENT '是否公开',
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
    FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE CASCADE,
    UNIQUE KEY uk_user_item_action (user_id, item_id, item_type, collection_type),
    INDEX idx_user (user_id),
    INDEX idx_item (item_id, item_type),
    INDEX idx_category (category)
) COMMENT='用户行为表(收藏+点赞)' ENGINE=InnoDB;

-- ============================================================
-- 12. 路线评论表 (合并 route_rating + route_feedback)
-- ============================================================
CREATE TABLE IF NOT EXISTS `route_comment` (
    id                     INT PRIMARY KEY AUTO_INCREMENT COMMENT '评论ID',
    route_id               INT NOT NULL COMMENT '路线ID',
    user_id                INT NOT NULL COMMENT '用户ID',
    rating                 DECIMAL(3,2) DEFAULT NULL COMMENT '综合评分(1-5)',
    content                TEXT COMMENT '评论内容',
    images                 TEXT COMMENT '图片(JSON数组)',
    likes_count            INT NOT NULL DEFAULT 0 COMMENT '点赞数',
    is_anonymous           BOOLEAN DEFAULT FALSE COMMENT '是否匿名',
    is_published           BOOLEAN DEFAULT TRUE COMMENT '是否发布',
    reply_to               INT COMMENT '回复评论ID',
    comfort_rating         INT COMMENT '舒适度评分(1-5)',
    transport_rating       INT COMMENT '交通便利性评分(1-5)',
    dining_rating          INT COMMENT '餐饮体验评分(1-5)',
    feedback_type          VARCHAR(30) COMMENT '反馈类型',
    tags                   VARCHAR(500) COMMENT '标签(JSON数组)',
    improvement_suggestions TEXT COMMENT '改进建议(JSON)',
    created_at             TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at             TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (route_id) REFERENCES route(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE CASCADE,
    FOREIGN KEY (reply_to) REFERENCES route_comment(id) ON DELETE SET NULL,
    INDEX idx_route (route_id),
    INDEX idx_user (user_id),
    INDEX idx_rating (rating DESC),
    INDEX idx_feedback_type (feedback_type),
    INDEX idx_reply_to (reply_to),
    INDEX idx_route_published_reply_created (route_id, is_published, reply_to, created_at),
    INDEX idx_user_published_created (user_id, is_published, created_at)
) COMMENT='路线评论表(合并评分+反馈)' ENGINE=InnoDB;

-- ============================================================
-- 12.5 景点点评表
-- ============================================================
CREATE TABLE IF NOT EXISTS `attraction_review` (
    id              INT PRIMARY KEY AUTO_INCREMENT COMMENT '点评ID',
    attraction_id   INT NOT NULL COMMENT '景点ID',
    user_id         INT NOT NULL COMMENT '用户ID',
    rating          TINYINT NOT NULL DEFAULT 5 COMMENT '评分(1-5)',
    content         TEXT COMMENT '点评内容',
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_attraction (attraction_id),
    INDEX idx_user (user_id),
    INDEX idx_rating (rating DESC),
    UNIQUE KEY uk_attraction_user (attraction_id, user_id)
) COMMENT='景点点评表' ENGINE=InnoDB;
-- ============================================================
-- 13. 路线分享表
-- ============================================================
CREATE TABLE IF NOT EXISTS `route_share` (
    id                 INT PRIMARY KEY AUTO_INCREMENT COMMENT '分享ID',
    route_id           INT NULL COMMENT '路线ID，路线分享以外的类型可为空',
    user_id            INT NOT NULL COMMENT '分享用户ID',
    share_code         VARCHAR(32) NOT NULL COMMENT '分享码',
    share_title        VARCHAR(100) COMMENT '分享标题',
    share_description  TEXT COMMENT '分享描述',
    share_count        INT DEFAULT 0 COMMENT '分享次数',
    visit_count        INT DEFAULT 0 COMMENT '访问次数',
    expire_time        TIMESTAMP NULL COMMENT '过期时间',
    is_active          BOOLEAN DEFAULT TRUE COMMENT '是否有效',
    password           VARCHAR(50) COMMENT '访问密码',
    file_name          VARCHAR(255) COMMENT '文件名',
    item_id            INT COMMENT '通用项目ID',
    item_type          VARCHAR(30) COMMENT '通用项目类型',
    created_at         TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    FOREIGN KEY (route_id) REFERENCES route(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE CASCADE,
    UNIQUE KEY uk_share_code (share_code),
    INDEX idx_route (route_id),
    INDEX idx_user (user_id),
    INDEX idx_active (is_active)
) COMMENT='路线分享表' ENGINE=InnoDB;

-- ============================================================
-- 14. 通知表
-- ============================================================
CREATE TABLE IF NOT EXISTS `notification` (
    id           INT PRIMARY KEY AUTO_INCREMENT COMMENT '通知ID',
    user_id      INT NOT NULL COMMENT '用户ID',
    type         VARCHAR(30) NOT NULL COMMENT '通知类型',
    title        VARCHAR(100) NOT NULL COMMENT '标题',
    content      TEXT COMMENT '内容',
    is_read      BOOLEAN DEFAULT FALSE COMMENT '是否已读',
    redirect_url VARCHAR(500) COMMENT '跳转URL',
    source_message_id VARCHAR(100) NULL COMMENT 'RabbitMQ source message id',
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE CASCADE,
    INDEX idx_user_read (user_id, is_read),
    INDEX idx_type (type),
    UNIQUE KEY uk_notification_source_message (source_message_id)
) COMMENT='通知表' ENGINE=InnoDB;

-- ============================================================
-- 15. 用户反馈表
-- ============================================================
CREATE TABLE IF NOT EXISTS `feedback` (
    id            INT PRIMARY KEY AUTO_INCREMENT COMMENT '反馈ID',
    user_id       INT COMMENT '用户ID',
    type          VARCHAR(30) NOT NULL COMMENT '反馈类型',
    content       TEXT NOT NULL COMMENT '反馈内容',
    contact_info  VARCHAR(100) COMMENT '联系方式',
    status        VARCHAR(20) DEFAULT 'pending' COMMENT '状态',
    reply_content TEXT COMMENT '回复内容',
    reply_time    TIMESTAMP NULL COMMENT '回复时间',
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE SET NULL,
    INDEX idx_user (user_id),
    INDEX idx_status (status),
    INDEX idx_type (type)
) COMMENT='用户反馈表' ENGINE=InnoDB;

-- ============================================================
-- 16. 资源文件表 (合并 file_share + file_version + file_category)
-- ============================================================
CREATE TABLE IF NOT EXISTS `resource_file` (
    id                INT PRIMARY KEY AUTO_INCREMENT COMMENT '资源文件ID',
    file_id           VARCHAR(36) COMMENT '文件UUID',
    file_name         VARCHAR(255) NOT NULL COMMENT '原始文件名',
    file_path         VARCHAR(500) COMMENT '文件存储路径',
    file_size         BIGINT COMMENT '文件大小(字节)',
    file_type         VARCHAR(50) COMMENT '文件类型/扩展名',
    upload_time       TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
    upload_user_id    INT COMMENT '上传用户ID',
    description       TEXT COMMENT '文件描述',
    status            INT DEFAULT 1 COMMENT '状态(1:正常,0:禁用)',
    route_id          INT COMMENT '关联路线ID',
    tags              VARCHAR(500) COMMENT '标签',
    preview_url       VARCHAR(500) COMMENT '预览URL',
    download_count    INT DEFAULT 0 COMMENT '下载次数',
    comment_count     INT DEFAULT 0 COMMENT '评论次数',
    rating            DECIMAL(3, 2) DEFAULT 0 COMMENT '评分',
    view_count        INT DEFAULT 0 COMMENT '浏览次数',
    file_category     VARCHAR(100) COMMENT '文件分类',
    version           INT DEFAULT 1 COMMENT '当前版本号',
    parent_file_id    INT COMMENT '父文件ID(版本追溯)',
    share_url         VARCHAR(500) COMMENT '分享URL',
    share_expire_time TIMESTAMP NULL COMMENT '分享过期时间',
    last_access_time  TIMESTAMP NULL COMMENT '最后访问时间',
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (upload_user_id) REFERENCES user(id) ON DELETE SET NULL,
    FOREIGN KEY (route_id) REFERENCES route(id) ON DELETE SET NULL,
    FOREIGN KEY (parent_file_id) REFERENCES resource_file(id) ON DELETE SET NULL,
    INDEX idx_upload_user (upload_user_id),
    INDEX idx_file_name (file_name),
    INDEX idx_file_type (file_type),
    INDEX idx_status (status),
    INDEX idx_route (route_id),
    INDEX idx_category (file_category),
    INDEX idx_parent (parent_file_id),
    INDEX idx_download_count (download_count DESC),
    INDEX idx_rating (rating DESC),
    INDEX idx_view_count (view_count DESC),
    INDEX idx_share_url (share_url)
) COMMENT='资源文件表(合并分类+版本+分享)' ENGINE=InnoDB;

-- ============================================================
-- 17. 文件标签表
-- ============================================================
CREATE TABLE IF NOT EXISTS `file_tag` (
    id          INT PRIMARY KEY AUTO_INCREMENT COMMENT '标签ID',
    tag_name    VARCHAR(100) NOT NULL COMMENT '标签名称',
    tag_type    VARCHAR(50) COMMENT '标签类型',
    file_id     INT NOT NULL COMMENT '文件ID',
    user_id     INT COMMENT '创建用户ID',
    usage_count INT DEFAULT 0 COMMENT '使用次数',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (file_id) REFERENCES resource_file(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE SET NULL,
    INDEX idx_file (file_id),
    INDEX idx_tag_name (tag_name),
    INDEX idx_tag_type (tag_type),
    INDEX idx_usage (usage_count DESC)
) COMMENT='文件标签表' ENGINE=InnoDB;

-- ============================================================
-- 18. 文件评论表
-- ============================================================
CREATE TABLE IF NOT EXISTS `file_comment` (
    id          INT PRIMARY KEY AUTO_INCREMENT COMMENT '评论ID',
    file_id     INT NOT NULL COMMENT '文件ID',
    user_id     INT COMMENT '评论用户ID',
    user_name   VARCHAR(100) COMMENT '用户名',
    content     TEXT NOT NULL COMMENT '评论内容',
    rating      INT COMMENT '评分(1-5)',
    parent_id   INT COMMENT '父评论ID(回复)',
    likes       INT DEFAULT 0 COMMENT '点赞数',
    status      INT DEFAULT 1 COMMENT '状态(1:正常,0:禁用)',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (file_id) REFERENCES resource_file(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE SET NULL,
    FOREIGN KEY (parent_id) REFERENCES file_comment(id) ON DELETE SET NULL,
    INDEX idx_file (file_id),
    INDEX idx_user (user_id),
    INDEX idx_parent (parent_id),
    INDEX idx_rating (rating),
    INDEX idx_likes (likes),
    INDEX idx_status (status)
) COMMENT='文件评论表' ENGINE=InnoDB;

-- ============================================================
-- 19. 景点实时状态表 (修复: 增加UNIQUE约束防止重复)
-- ============================================================
CREATE TABLE IF NOT EXISTS `attraction_realtime_status` (
    id             INT PRIMARY KEY AUTO_INCREMENT COMMENT 'ID',
    attraction_id  INT NOT NULL COMMENT '景点ID',
    weather        VARCHAR(50) COMMENT '天气',
    temperature    INT COMMENT '温度(℃)',
    crowd_count    INT COMMENT '实时人数',
    crowd_level    INT COMMENT '拥挤等级(1-5)',
    update_time    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    deleted        TINYINT DEFAULT 0 COMMENT '删除标记',
    FOREIGN KEY (attraction_id) REFERENCES attraction(id) ON DELETE CASCADE,
    UNIQUE KEY uk_attraction (attraction_id),
    INDEX idx_crowd_level (crowd_level),
    INDEX idx_update_time (update_time)
) COMMENT='景点实时状态表' ENGINE=InnoDB;

-- ============================================================
-- 20. UI字典表 (补全：之前SQL中遗漏，但实体/mapper均存在)
-- ============================================================
CREATE TABLE IF NOT EXISTS `ui_dictionary` (
    id         INT PRIMARY KEY AUTO_INCREMENT COMMENT '字典ID',
    dict_type  VARCHAR(50)  NOT NULL COMMENT '字典类型',
    dict_key   VARCHAR(100) NOT NULL COMMENT '字典键',
    dict_value VARCHAR(500) COMMENT '字典值',
    dict_label VARCHAR(100) COMMENT '字典标签',
    sort_order INT DEFAULT 0 COMMENT '排序',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    UNIQUE KEY uk_type_key (dict_type, dict_key),
    INDEX idx_dict_type (dict_type)
) COMMENT='UI字典表' ENGINE=InnoDB;


-- ============================================================
-- 插入初始数据
-- ============================================================

-- -------------------------------------------------------
-- 城市 (15条)
-- -------------------------------------------------------
INSERT INTO city (name, country, province, latitude, longitude, description, cover_image) VALUES
('北京', '中国', '北京', 39.9042, 116.4074, '中国首都，历史文化名城',                 'https://picsum.photos/seed/cityimg-beijing/800/500'),
('上海', '中国', '上海', 31.2304, 121.4737, '中国经济中心，国际化大都市',             'https://picsum.photos/seed/cityimg-shanghai/800/500'),
('广州', '中国', '广东', 23.1291, 113.2644, '华南地区经济中心，美食之都',             'https://picsum.photos/seed/cityimg-guangzhou/800/500'),
('深圳', '中国', '广东', 22.5431, 114.0579, '中国改革开放前沿，科技创新城市',         'https://picsum.photos/seed/cityimg-shenzhen/800/500'),
('成都', '中国', '四川', 30.5728, 104.0668, '西南地区中心城市，休闲文化之都',         'https://picsum.photos/seed/cityimg-chengdu/800/500'),
('西安', '中国', '陕西', 34.3416, 108.9398, '十三朝古都，历史文化名城',               'https://picsum.photos/seed/cityimg-xian/800/500'),
('杭州', '中国', '浙江', 30.2741, 120.1551, '江南水乡，风景秀丽',                     'https://picsum.photos/seed/cityimg-hangzhou/800/500'),
('重庆', '中国', '重庆', 29.5630, 106.5516, '山城，火锅文化之都',                     'https://picsum.photos/seed/cityimg-chongqing/800/500'),
('苏州', '中国', '江苏', 31.2989, 120.5853, '园林城市，江南水乡',                     'https://picsum.photos/seed/cityimg-suzhou/800/500'),
('南京', '中国', '江苏', 32.0603, 118.7969, '六朝古都，人文荟萃',                     'https://picsum.photos/seed/cityimg-nanjing/800/500'),
('武汉', '中国', '湖北', 30.5928, 114.3055, '九省通衢，樱花之城',                     'https://picsum.photos/seed/cityimg-wuhan/800/500'),
('长沙', '中国', '湖南', 28.2282, 112.9388, '娱乐之都，美食天堂',                     'https://picsum.photos/seed/cityimg-changsha/800/500'),
('厦门', '中国', '福建', 24.4798, 118.0894, '海上花园，文艺清新',                     'https://picsum.photos/seed/cityimg-xiamen/800/500'),
('青岛', '中国', '山东', 36.0671, 120.3826, '帆船之都，啤酒之城',                     'https://picsum.photos/seed/cityimg-qingdao/800/500'),
('昆明', '中国', '云南', 25.0389, 102.7183, '春城花都，四季如春',                     'https://picsum.photos/seed/cityimg-kunming/800/500');

-- -------------------------------------------------------
-- 用户 (15条, 密码列为 BCrypt 哈希示例值)
-- -------------------------------------------------------
INSERT INTO `user` (username, email, password, avatar, phone) VALUES
('zhangsan',    'zhangsan@example.com',    '$2a$10$JL77.aW4Cm17w2DTn8hozut4F/U3zouGqD4XUUNy2XgR6Cu6jG7Bm', 'https://picsum.photos/seed/avatar-1/200/200',  '13800138001'),
('lisi',        'lisi@example.com',        '$2a$10$yOBX0TAHFrczMPIMu4RL2.c62qYmdI3YgVJMfNnDvZ54RXY4Ooh5q', 'https://picsum.photos/seed/avatar-2/200/200',  '13800138002'),
('wangwu',      'wangwu@example.com',      '$2a$10$67/c/Hg0.YC7xEJX2KfRbem6Fiktn0OHH1rtnvLDb66AZsjnbI8Jm', 'https://picsum.photos/seed/avatar-3/200/200',  '13800138003'),
('zhaoliu',     'zhaoliu@example.com',     '$2a$10$3K/F9lWZxs8csoOQId00Ru5nkGNCarZzqPVeEDNxHKsrnDzrGXvfi', 'https://picsum.photos/seed/avatar-4/200/200',  '13800138004'),
('sunqi',       'sunqi@example.com',       '$2a$10$CwYKWocvl7ZOrMP.4bAYpOLg9ZPmeRC7uoxOSPZ02vmyLtmgN1rtW', 'https://picsum.photos/seed/avatar-5/200/200',  '13800138005'),
('zhouba',      'zhouba@example.com',      '$2a$10$FdTTD8lsdbFUfwrAD1m/q.D.f.8p0BK8GigagBkRZAn0qNV.cRhXa', 'https://picsum.photos/seed/avatar-6/200/200',  '13800138006'),
('wujiu',       'wujiu@example.com',       '$2a$10$I.nutD/sVdFCzwChgkofY.vRgiC.VhmychiHx.K06eRxaV.P/Z21.', 'https://picsum.photos/seed/avatar-7/200/200',  '13800138007'),
('zhengshi',    'zhengshi@example.com',    '$2a$10$E5z0QgnDEcQzq15QCzfUleUAfAREt234pS0k4cmE3zJId4TpzJfGC', 'https://picsum.photos/seed/avatar-8/200/200',  '13800138008'),
('chenshiyi',   'chenshiyi@example.com',   '$2a$10$2y7fXBk5V0ZCWu3AK1OvSuuEdAn8HjnJexhJmS8prhpA4sUSpkZCi', 'https://picsum.photos/seed/avatar-9/200/200',  '13800138009'),
('liuqian',     'liuqian@example.com',     '$2a$10$ekn/U8OP.H2H3FWP1X8cCe.XZDPzlJVVVmJ670JmMCl5Uz4JUU0Cy', 'https://picsum.photos/seed/avatar-10/200/200', '13800138010'),
('huangyi',     'huangyi@example.com',     '$2a$10$Lu.GnomXrNl3uLRReufCaeZjZCbha2zh3pzziLcN2TqtSD23s408O', 'https://picsum.photos/seed/avatar-11/200/200', '13800138011'),
('xulei',       'xulei@example.com',       '$2a$10$4lP0at/I8ro8PqFn5iySyu52ubxlC2XxY/kwW.RY1NSqcbn/Ljxmu', 'https://picsum.photos/seed/avatar-12/200/200', '13800138012'),
('mayun',       'mayun@example.com',       '$2a$10$6aCKgOlighaUdHeCUEt4hOQ5fy.KkQ.fQJuSZaEEsnLx.uu/V0wZu', 'https://picsum.photos/seed/avatar-13/200/200', '13800138013'),
('linfen',      'linfen@example.com',      '$2a$10$BdBh0WqZ/IM1pTXR6R5URO2OL.pugQpmNv6GRwaGuJWNokGGeUrJO', 'https://picsum.photos/seed/avatar-14/200/200', '13800138014'),
('guoxia',      'guoxia@example.com',      '$2a$10$1jHY2Gus82LoopnsgdcLNO98VG1CbXx2bmiVQAY8c9brRrIldsIIK', 'https://picsum.photos/seed/avatar-15/200/200', '13800138015');

-- -------------------------------------------------------
-- 景点 (20条)
-- -------------------------------------------------------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count) VALUES
('故宫博物院',      1,  '北京市东城区景山前街4号',            '明清皇家宫殿，世界文化遗产',           60.00,  '8:30-17:00（周一闭馆）',  39.916527, 116.390189, '["https://picsum.photos/seed/attracimg-gugong1/800/500","https://picsum.photos/seed/attracimg-gugong2/800/500"]',                    4.9, 125800),
('八达岭长城',      1,  '北京市延庆区军都山关沟古道北口',      '万里长城的精华段',                     40.00,  '7:30-17:30',              40.357494, 115.992817, '["https://picsum.photos/seed/attracimg-greatwall1/800/500","https://picsum.photos/seed/attracimg-greatwall2/800/500"]',              4.8,  98600),
('天坛公园',        1,  '北京市东城区天坛内东里7号',            '明清两代皇帝祭天的场所',               15.00,  '6:00-21:00',              39.883355, 116.407281, '["https://picsum.photos/seed/attracimg-tiantan1/800/500","https://picsum.photos/seed/attracimg-tiantan2/800/500"]',                  4.7,  65400),
('上海迪士尼乐园',  2,  '上海市浦东新区川沙新镇申迪北路753号', '魔法主题乐园',                         435.00, '9:00-21:30',              31.144258, 121.657004, '["https://picsum.photos/seed/attracimg-disney1/800/500","https://picsum.photos/seed/attracimg-disney2/800/500"]',                    4.7, 156200),
('外滩',            2,  '上海市黄浦区中山东一路',               '上海城市象征，万国建筑博览群',          0.00,   '全天开放',                31.230454, 121.490170, '["https://picsum.photos/seed/attracimg-thebund1/800/500","https://picsum.photos/seed/attracimg-thebund2/800/500"]',                  4.8, 210500),
('广州塔',          3,  '广州市海珠区阅江西路222号',            '中国第一高塔，小蛮腰',                 150.00, '9:30-22:30',              23.114157, 113.318985, '["https://picsum.photos/seed/attracimg-guangzhouta1/800/500","https://picsum.photos/seed/attracimg-guangzhouta2/800/500"]',          4.7,  89300),
('宽窄巷子',        5,  '成都市青羊区金河路口宽窄巷子',         '明清民居建筑群，成都特色',              0.00,   '全天开放',                30.579414, 104.064853, '["https://picsum.photos/seed/attracimg-kuanzhai1/800/500","https://picsum.photos/seed/attracimg-kuanzhai2/800/500"]',                4.6,  76500),
('都江堰',          5,  '成都市都江堰市公园路',                 '世界文化遗产，千年水利工程',           80.00,  '8:00-18:00',              30.571230, 103.361888, '["https://picsum.photos/seed/attracimg-dujiangyan1/800/500","https://picsum.photos/seed/attracimg-dujiangyan2/800/500"]',            4.8,  54300),
('兵马俑博物馆',    6,  '西安市临潼区秦陵北路',                 '世界第八大奇迹',                       120.00, '8:30-18:00',              34.387522, 109.276605, '["https://picsum.photos/seed/attracimg-bingmayong1/800/500","https://picsum.photos/seed/attracimg-bingmayong2/800/500"]',            4.9, 132700),
('大雁塔',          6,  '西安市雁塔区雁塔南路',                 '唐代佛教建筑艺术的杰作',               50.00,  '8:00-17:30',              34.219790, 108.959542, '["https://picsum.photos/seed/attracimg-dayanta1/800/500","https://picsum.photos/seed/attracimg-dayanta2/800/500"]',                  4.7,  98700),
('西湖',            7,  '杭州市西湖区西湖风景区',                '中国十大风景名胜之一',                 0.00,   '全天开放',                30.259068, 120.145617, '["https://picsum.photos/seed/attracimg-xihu1/800/500","https://picsum.photos/seed/attracimg-xihu2/800/500"]',                        4.9, 235800),
('灵隐寺',          7,  '杭州市西湖区法云弄1号',                '江南著名古刹，佛教圣地',               45.00,  '7:00-18:15',              30.243420, 120.099284, '["https://picsum.photos/seed/attracimg-lingyinsi1/800/500","https://picsum.photos/seed/attracimg-lingyinsi2/800/500"]',              4.8,  87600),
('洪崖洞',          8,  '重庆市渝中区嘉陵江滨江路88号',          '吊脚楼建筑群，夜景绝美',                0.00,   '11:00-23:00',             29.564740, 106.501402, '["https://picsum.photos/seed/attracimg-hongyadong1/800/500","https://picsum.photos/seed/attracimg-hongyadong2/800/500"]',            4.8, 187600),
('拙政园',          9,  '苏州市姑苏区东北街178号',              '中国四大名园之一',                     80.00,  '7:30-17:30',              31.323270, 120.629720, '["https://picsum.photos/seed/attracimg-zhuozhengyuan1/800/500","https://picsum.photos/seed/attracimg-zhuozhengyuan2/800/500"]',      4.8,  76500),
('中山陵',          10, '南京市玄武区中山门外石象路7号',        '孙中山先生陵寝，气势恢宏',              0.00,   '8:30-17:00（周一闭馆）',  32.064470, 118.848140, '["https://picsum.photos/seed/attracimg-zhongshanling1/800/500","https://picsum.photos/seed/attracimg-zhongshanling2/800/500"]',      4.8, 112400),
('黄鹤楼',          11, '武汉市武昌区蛇山西山坡特1号',          '天下江山第一楼',                       70.00,  '8:00-18:00',              30.543876, 114.296993, '["https://picsum.photos/seed/attracimg-huanghelou1/800/500","https://picsum.photos/seed/attracimg-huanghelou2/800/500"]',            4.7,  98700),
('岳麓山',          12, '长沙市岳麓区登高路58号',               '南岳七十二峰之一，千年学府',            0.00,   '6:00-23:00',              28.207680, 112.934390, '["https://picsum.photos/seed/attracimg-yuelushan1/800/500","https://picsum.photos/seed/attracimg-yuelushan2/800/500"]',              4.6,  65400),
('鼓浪屿',          13, '厦门市思明区鼓浪屿',                   '海上花园，钢琴之岛',                   35.00,  '全天开放',                24.447780, 118.066230, '["https://picsum.photos/seed/attracimg-gulangyu1/800/500","https://picsum.photos/seed/attracimg-gulangyu2/800/500"]',                4.8, 143200),
('崂山',            14, '青岛市崂山区梅岭路29号',               '海上第一名山，道教名山',               90.00,  '7:00-17:30',              36.188123, 120.629318, '["https://picsum.photos/seed/attracimg-laoshan1/800/500","https://picsum.photos/seed/attracimg-laoshan2/800/500"]',                  4.6,  76500),
('石林',            15, '昆明市石林彝族自治县',                 '世界自然遗产，喀斯特地貌奇观',         175.00, '7:30-18:00',              24.823490, 103.323724, '["https://picsum.photos/seed/attracimg-shilin1/800/500","https://picsum.photos/seed/attracimg-shilin2/800/500"]',                    4.5,  54300);

-- -------------------------------------------------------
-- 交通工具 (9条)
-- -------------------------------------------------------
INSERT INTO transport (name, type, icon_url, avg_speed_kmh, cost_per_km, co2_emission, description) VALUES
('步行',   'walking', 'https://transportimg.com/walking.png',  5.00,  0.00, 0.000, '环保无成本，适合短距离出行'),
('公交',   'bus',     'https://transportimg.com/bus.png',      25.00, 2.00, 0.120, '覆盖广，性价比高'),
('地铁',   'subway',  'https://transportimg.com/subway.png',   40.00, 3.00, 0.080, '快速准时，不受拥堵影响'),
('出租车', 'taxi',    'https://transportimg.com/taxi.png',     35.00, 2.50, 0.150, '灵活便捷，适合多人同行'),
('自驾车', 'car',     'https://transportimg.com/car.png',      50.00, 1.80, 0.180, '自由度高，适合远途出行'),
('高铁',   'train',   'https://transportimg.com/train.png',    180.00,0.50, 0.050, '高速舒适，跨城首选'),
('自行车', 'bicycle', 'https://transportimg.com/bicycle.png',  12.00, 0.00, 0.000, '健康环保，适合短途游览'),
('游船',   'boat',    'https://transportimg.com/boat.png',     15.00, 5.00, 0.030, '观光休闲，适合水景景点'),
('飞机',   'plane',   'https://transportimg.com/plane.png',    800.00,3.00, 0.250, '长途快速，跨区域出行');

-- -------------------------------------------------------
-- 路线 (15条)
-- -------------------------------------------------------
INSERT INTO route (title, description, city_id, duration_days, difficulty, cover_image, user_id, view_count, like_count, is_public) VALUES
('北京经典3日游',     '涵盖故宫、长城等核心景点，感受古都魅力',         1,  3, '简单', 'https://picsum.photos/seed/routeimg-beijing3d/800/500',     1,  5620, 1258, TRUE),
('北京深度5日游',     '故宫+长城+天坛+颐和园，全方位体验京城文化',     1,  5, '中等', 'https://picsum.photos/seed/routeimg-beijing5d/800/500',     10, 3450,  678, TRUE),
('上海亲子2日游',     '迪士尼+外滩，适合家庭出行',                      2,  2, '简单', 'https://picsum.photos/seed/routeimg-shanghai2d/800/500',    2,  4890,  987, TRUE),
('广州美食3日游',     '早茶+景点，品味岭南文化',                        3,  3, '简单', 'https://picsum.photos/seed/routeimg-guangzhou3d/800/500',   3,  3250,  765, TRUE),
('成都休闲4日游',     '慢游宽窄巷子、都江堰，体验巴适生活',             5,  4, '中等', 'https://picsum.photos/seed/routeimg-chengdu4d/800/500',     4,  6120, 1342, TRUE),
('西安历史5日游',     '深度探访十三朝古都，穿越千年时光',               6,  5, '中等', 'https://picsum.photos/seed/routeimg-xian5d/800/500',        5,  5980, 1123, TRUE),
('西安经典3日游',     '兵马俑+大雁塔+回民街，经典不容错过',            6,  3, '简单', 'https://picsum.photos/seed/routeimg-xian3d/800/500',        11, 2780,  534, TRUE),
('杭州诗意2日游',     '西湖+灵隐寺，感受江南韵味',                     7,  2, '简单', 'https://picsum.photos/seed/routeimg-hangzhou2d/800/500',    6,  7350, 1890, TRUE),
('重庆山城3日游',     '洪崖洞+磁器口，体验立体城市',                   8,  3, '中等', 'https://picsum.photos/seed/routeimg-chongqing3d/800/500',   7,  4560,  876, TRUE),
('苏州园林2日游',     '拙政园+平江路，品味园林艺术',                   9,  2, '简单', 'https://picsum.photos/seed/routeimg-suzhou2d/800/500',      8,  3890,  654, TRUE),
('深圳科技1日游',     '腾讯滨海大厦+华强北，感受科技魅力',             4,  1, '简单', 'https://picsum.photos/seed/routeimg-shenzhen1d/800/500',    9,  2980,  432, TRUE),
('南京民国2日游',     '中山陵+总统府+夫子庙，感受民国风情',             10, 2, '简单', 'https://picsum.photos/seed/routeimg-nanjing2d/800/500',     12, 1980,  345, TRUE),
('武汉江湖3日游',     '黄鹤楼+东湖+户部巷，品江湖之城',                 11, 3, '中等', 'https://picsum.photos/seed/routeimg-wuhan3d/800/500',       13, 1650,  278, TRUE),
('厦门鼓浪屿2日游',   '鼓浪屿+环岛路+曾厝垵，文艺清新之旅',            13, 2, '简单', 'https://picsum.photos/seed/routeimg-xiamen2d/800/500',      14, 3240,  567, TRUE),
('青岛海滨3日游',     '崂山+栈桥+啤酒博物馆，山海之间',                 14, 3, '中等', 'https://picsum.photos/seed/routeimg-qingdao3d/800/500',     15, 2120,  398, TRUE);

-- -------------------------------------------------------
UPDATE route SET status = 'PUBLISHED' WHERE is_public = TRUE;

-- 路线-景点关联（139 条，由 deploy/scripts/gen_route_schedule_seed.py 生成）
-- 策略：按「天数 × 2」取城市高分景点，带地理聚类分天，天内最近邻排序
-- -------------------------------------------------------
INSERT INTO route_attractions (route_id, attraction_id, day_number, visit_order, notes) VALUES
(1, 2, 1, 1, NULL),
(1, 1, 2, 1, NULL),
(1, 22, 2, 2, NULL),
(1, 3, 2, 3, NULL),
(1, 21, 2, 4, NULL),
(1, 26, 3, 1, NULL),
(2, 2, 1, 1, NULL),
(2, 21, 2, 1, NULL),
(2, 23, 2, 2, NULL),
(2, 1, 3, 1, NULL),
(2, 22, 3, 2, NULL),
(2, 24, 3, 3, NULL),
(2, 25, 3, 4, NULL),
(2, 3, 4, 1, NULL),
(2, 26, 5, 1, NULL),
(3, 5, 1, 1, NULL),
(3, 27, 1, 2, NULL),
(3, 29, 1, 3, NULL),
(3, 4, 2, 1, NULL),
(4, 34, 1, 1, NULL),
(4, 36, 1, 2, NULL),
(4, 33, 1, 3, NULL),
(4, 6, 2, 1, NULL),
(4, 35, 2, 2, NULL),
(4, 38, 3, 1, NULL),
(5, 8, 1, 1, NULL),
(5, 49, 1, 2, NULL),
(5, 46, 2, 1, NULL),
(5, 47, 2, 2, NULL),
(5, 48, 2, 3, NULL),
(5, 7, 3, 1, NULL),
(5, 45, 4, 1, NULL),
(6, 53, 1, 1, NULL),
(6, 50, 2, 1, NULL),
(6, 52, 3, 1, NULL),
(6, 10, 3, 2, NULL),
(6, 54, 4, 1, NULL),
(6, 9, 5, 1, NULL),
(6, 51, 5, 2, NULL),
(7, 50, 1, 1, NULL),
(7, 52, 2, 1, NULL),
(7, 10, 2, 2, NULL),
(7, 54, 2, 3, NULL),
(7, 9, 3, 1, NULL),
(7, 51, 3, 2, NULL),
(8, 55, 1, 1, NULL),
(8, 11, 2, 1, NULL),
(8, 12, 2, 2, NULL),
(8, 56, 2, 3, NULL),
(9, 60, 1, 1, NULL),
(9, 13, 2, 1, NULL),
(9, 64, 2, 2, NULL),
(9, 63, 2, 3, NULL),
(9, 61, 2, 4, NULL),
(9, 62, 3, 1, NULL),
(10, 65, 1, 1, NULL),
(10, 69, 2, 1, NULL),
(10, 14, 2, 2, NULL),
(10, 67, 2, 3, NULL),
(11, 40, 1, 1, NULL),
(11, 43, 1, 2, NULL),
(12, 70, 1, 1, NULL),
(12, 71, 2, 1, NULL),
(12, 72, 2, 2, NULL),
(12, 15, 2, 3, NULL),
(13, 16, 1, 1, NULL),
(13, 78, 1, 2, NULL),
(13, 80, 2, 1, NULL),
(13, 79, 3, 1, NULL),
(13, 77, 3, 2, NULL),
(13, 76, 3, 3, NULL),
(14, 18, 1, 1, NULL),
(14, 86, 1, 2, NULL),
(14, 87, 1, 3, NULL),
(14, 89, 2, 1, NULL),
(15, 95, 1, 1, NULL),
(15, 92, 2, 1, NULL),
(15, 93, 2, 2, NULL),
(15, 94, 2, 3, NULL),
(15, 91, 2, 4, NULL),
(15, 19, 3, 1, NULL),
(16, 2, 1, 1, NULL),
(16, 21, 1, 2, NULL),
(16, 1, 2, 1, NULL),
(16, 26, 2, 2, NULL),
(17, 5, 1, 1, NULL),
(17, 27, 1, 2, NULL),
(17, 29, 1, 3, NULL),
(17, 4, 2, 1, NULL),
(18, 6, 1, 1, NULL),
(18, 35, 1, 2, NULL),
(18, 34, 1, 3, NULL),
(18, 38, 2, 1, NULL),
(19, 40, 1, 1, NULL),
(19, 41, 1, 2, NULL),
(19, 43, 1, 3, NULL),
(19, 42, 2, 1, NULL),
(20, 8, 1, 1, NULL),
(20, 49, 1, 2, NULL),
(20, 45, 2, 1, NULL),
(20, 7, 2, 2, NULL),
(21, 50, 1, 1, NULL),
(21, 52, 2, 1, NULL),
(21, 10, 2, 2, NULL),
(21, 54, 2, 3, NULL),
(21, 9, 3, 1, NULL),
(21, 51, 3, 2, NULL),
(22, 55, 1, 1, NULL),
(22, 11, 2, 1, NULL),
(22, 12, 2, 2, NULL),
(22, 56, 2, 3, NULL),
(23, 13, 1, 1, NULL),
(23, 60, 1, 2, NULL),
(23, 61, 1, 3, NULL),
(23, 62, 2, 1, NULL),
(24, 70, 1, 1, NULL),
(24, 71, 2, 1, NULL),
(24, 72, 2, 2, NULL),
(24, 15, 2, 3, NULL),
(25, 16, 1, 1, NULL),
(25, 79, 2, 1, NULL),
(25, 77, 2, 2, NULL),
(25, 76, 2, 3, NULL),
(26, 17, 1, 1, NULL),
(26, 81, 1, 2, NULL),
(26, 83, 2, 1, NULL),
(26, 82, 2, 2, NULL),
(27, 18, 1, 1, NULL),
(27, 86, 1, 2, NULL),
(27, 87, 1, 3, NULL),
(27, 89, 2, 1, NULL),
(28, 92, 1, 1, NULL),
(28, 93, 1, 2, NULL),
(28, 91, 1, 3, NULL),
(28, 19, 2, 1, NULL),
(29, 98, 1, 1, NULL),
(29, 99, 1, 2, NULL),
(29, 96, 1, 3, NULL),
(29, 20, 2, 1, NULL);

-- -------------------------------------------------------
-- 路线交通数据不写入固定种子，运行时通过高德 API 获取
-- -------------------------------------------------------

-- -------------------------------------------------------
-- 景点实时状态 (20条，每个attraction_id仅一条)
-- -------------------------------------------------------
INSERT INTO attraction_realtime_status (attraction_id, weather, temperature, crowd_count, crowd_level) VALUES
(1,  '晴',    25, 5000,  3),
(2,  '多云',  23, 3000,  2),
(3,  '阴',    21, 1800,  1),
(4,  '晴',    28, 8000,  4),
(5,  '晴',    26, 12000, 5),
(6,  '多云',  30, 2000,  2),
(7,  '阴',    24, 1500,  1),
(8,  '小雨',  22, 1200,  1),
(9,  '晴',    27, 4000,  3),
(10, '晴',    28, 3200,  3),
(11, '小雨',  22, 6000,  4),
(12, '阴',    20, 2500,  2),
(13, '晴',    25, 7000,  4),
(14, '多云',  24, 3100,  3),
(15, '晴',    26, 4500,  3),
(16, '多云',  27, 2800,  2),
(17, '阴',    23, 1600,  1),
(18, '晴',    28, 8500,  5),
(19, '多云',  25, 3500,  3),
(20, '晴',    22, 2000,  2);

-- -------------------------------------------------------
-- 游记 (10条)
-- -------------------------------------------------------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public) VALUES
(1,  '北京三日游攻略',      '第一天：故宫博物院深度游，感受皇家气派...',          'https://picsum.photos/seed/travelimg-note1/800/500',  1,  3200, 256, 0, TRUE),
(2,  '上海迪士尼亲子游',    '带娃游玩迪士尼的完整攻略，从早到晚不踩坑...',        'https://picsum.photos/seed/travelimg-note2/800/500',  2,  5600, 432, 0, TRUE),
(3,  '广州美食探店记',      '在广州吃遍老字号，从早茶到夜宵...',                  'https://picsum.photos/seed/travelimg-note3/800/500',  3,  2100, 189, 0, TRUE),
(4,  '成都慢生活体验',      '在成都感受巴适生活，火锅茶馆一个都不能少...',        'https://picsum.photos/seed/travelimg-note4/800/500',  5,  4500, 378, 0, TRUE),
(5,  '西安历史之旅',        '十三朝古都的深度探索，穿越千年时光...',              'https://picsum.photos/seed/travelimg-note5/800/500',  6,  3800, 312, 0, TRUE),
(6,  '杭州西湖骑行记',      '环西湖骑行30公里，每一帧都是画...',                  'https://picsum.photos/seed/travelimg-note6/800/500',  7,  5200, 456, 0, TRUE),
(7,  '重庆火锅地图',        '三天吃了八家火锅，这份重庆火锅地图请收好...',        'https://picsum.photos/seed/travelimg-note7/800/500',  8,  6800, 589, 0, TRUE),
(10, '南京梧桐大道',        '秋天的南京是最美的，梧桐大道走九遍...',              'https://picsum.photos/seed/travelimg-note8/800/500',  10, 1900, 234, 0, TRUE),
(12, '武汉樱花季',          '三月武汉，樱花如雪，东湖磨山最美赏樱地...',          'https://picsum.photos/seed/travelimg-note9/800/500',  11, 4300, 567, 0, TRUE),
(14, '厦门文艺打卡',        '鼓浪屿+沙坡尾+猫街，厦门三天文艺之旅...',           'https://picsum.photos/seed/travelimg-note10/800/500', 13, 3600, 389, 0, TRUE);

-- -------------------------------------------------------
-- 游记标签 (30条)
-- -------------------------------------------------------
INSERT INTO travel_note_tags (note_id, tag_name) VALUES
(1, '北京'), (1, '故宫'), (1, '历史文化'),
(2, '上海'), (2, '亲子'), (2, '迪士尼'),
(3, '广州'), (3, '美食'), (3, '探店'),
(4, '成都'), (4, '慢生活'), (4, '火锅'),
(5, '西安'), (5, '历史'), (5, '兵马俑'),
(6, '杭州'), (6, '西湖'), (6, '骑行'),
(7, '重庆'), (7, '火锅'), (7, '美食'),
(8, '南京'), (8, '梧桐'), (8, '秋天'),
(9, '武汉'), (9, '樱花'), (9, '东湖'),
(10,'厦门'), (10,'鼓浪屿'), (10,'文艺');

-- -------------------------------------------------------
-- 用户收藏 (15条)
-- -------------------------------------------------------
INSERT INTO user_collection (user_id, item_id, item_type, collection_type, notes, category, is_public) VALUES
(2,  1,  'route',       'collect', '北京游备用',         '国内游',   FALSE),
(3,  2,  'route',       'collect', '亲子游首选',         '亲子',     TRUE),
(1,  5,  'route',       'collect', '成都慢生活',         '休闲',     FALSE),
(2,  6,  'route',       'collect', '历史文化深度游',     '国内游',   TRUE),
(3,  8,  'route',       'collect', '文艺小清新路线',     '休闲',     FALSE),
(4,  1,  'travel_note', 'collect', '收藏攻略备用',       NULL,       FALSE),
(5,  2,  'travel_note', 'collect', '迪士尼攻略不错',     NULL,       TRUE),
(6,  4,  'travel_note', 'collect', '计划去成都',         NULL,       FALSE),
(7,  7,  'travel_note', 'collect', '火锅爱好者必看',     NULL,       TRUE),
(10, 10, 'travel_note', 'collect', '厦门旅游参考',       NULL,       FALSE),
(11, 14, 'route',       'collect', '厦门必去',           '国内游',   TRUE),
(13, 15, 'route',       'collect', '青岛啤酒节攻略',     '休闲',     TRUE),
(5,  12, 'route',       'collect', '南京文化之旅',       '国内游',   FALSE),
(9,  13, 'route',       'collect', '武汉江湖游',         '国内游',   FALSE),
(8,  9,  'route',       'collect', '重庆山城攻略',       '休闲',     TRUE);

-- -------------------------------------------------------
-- 路线评论 (15条)
-- -------------------------------------------------------
INSERT INTO route_comment (route_id, user_id, rating, content, likes_count, feedback_type) VALUES
(1,  2,  4.5, '路线规划很合理，故宫和长城都是必去景点！',                 12, 'rating'),
(1,  3,  5.0, '北京必玩路线，推荐给第一次来北京的朋友',                   8,  'rating'),
(1,  4,  NULL,'建议增加颐和园的行程，也很值得去',                          3,  'suggestion'),
(2,  4,  4.8, '带娃去迪士尼太开心了，外滩夜景也很美',                     15, 'rating'),
(2,  5,  NULL,'迪士尼排队太久，建议买快速通行证',                          2,  'suggestion'),
(3,  5,  4.0, '广州美食确实名不虚传，早茶一定要体验',                     6,  'rating'),
(4,  6,  4.6, '成都的慢生活太舒服了，火锅超级好吃',                       10, 'rating'),
(5,  7,  4.9, '兵马俑太震撼了，一定要请导游讲解',                         18, 'rating'),
(6,  8,  4.7, '西湖美景如画，灵隐寺素斋很好吃',                           9,  'rating'),
(7,  9,  4.5, '山城夜景绝了，火锅吃到停不下来',                           11, 'rating'),
(8,  10, 4.3, '拙政园太美了，苏州园林甲天下',                             7,  'rating'),
(9,  11, 3.5, '重庆的路确实魔幻，导航完全失灵',                           5,  'rating'),
(10, 12, 4.2, '中山陵很壮观，梧桐大道特别美',                             6,  'rating'),
(11, 13, 4.6, '黄鹤楼登高望远，长江大桥尽收眼底',                         8,  'rating'),
(12, 14, 4.8, '鼓浪屿太适合拍照了，文艺气息满满',                         14, 'rating');

-- -------------------------------------------------------
-- 通知 (8条)
-- -------------------------------------------------------
INSERT INTO notification (user_id, type, title, content, is_read) VALUES
(1,  'system',     '欢迎加入旅行社区',     '欢迎来到旅行社区，开始你的旅行规划吧！',              FALSE),
(2,  'comment',    '你的游记收到新评论',   '用户张三评论了你的游记《上海迪士尼亲子游》',          FALSE),
(3,  'like',       '你的路线被点赞',       '你的路线《广州美食3日游》被用户李四点赞',             FALSE),
(1,  'collection', '你的游记被收藏',       '你的游记《北京三日游攻略》被收藏了',                 TRUE),
(4,  'system',     '行程提醒',             '你收藏的成都休闲4日游有新的优惠活动',                FALSE),
(5,  'comment',    '评论被回复',           '用户王五回复了你在路线《北京经典3日游》的评论',      TRUE),
(6,  'like',       '游记获赞破百',         '恭喜！你的游记《杭州西湖骑行记》点赞数突破100',      FALSE),
(7,  'system',     '社区活动通知',         '暑期旅行日记征集活动开始了，快来参与吧！',            FALSE);

-- -------------------------------------------------------
-- 餐厅 (18条)
-- -------------------------------------------------------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description) VALUES
('全聚德烤鸭店(前门店)',   1,  '北京市东城区前门大街32号',          39.8985, 116.3962, 4.6, 'high',   200.00, '北京菜', '老字号烤鸭',  '010-67011379', '11:00-21:00',              'https://picsum.photos/seed/restaurantimg-quanjude/800/500',       '百年老字号，北京烤鸭的代表'),
('大董烤鸭店(工体店)',     1,  '北京市朝阳区工人体育场东路',        39.9321, 116.4508, 4.8, 'high',   350.00, '北京菜', '意境菜',      '010-65511808', '11:00-22:00',              'https://picsum.photos/seed/restaurantimg-dadong/800/500',         '新派北京菜，烤鸭酥而不腻'),
('南翔馒头店',             2,  '上海市黄浦区豫园路85号',            31.2272, 121.4925, 4.5, 'medium', 80.00,  '上海菜', '小笼包',      '021-63554206', '7:00-20:30',               'https://picsum.photos/seed/restaurantimg-nanxiang/800/500',       '上海小笼包的代表，百年老店'),
('绿波廊',                 2,  '上海市黄浦区豫园路115号',           31.2275, 121.4920, 4.4, 'medium', 120.00, '上海菜', '本帮菜',      '021-63280602', '11:00-14:00,17:00-21:00',  'https://picsum.photos/seed/restaurantimg-lvbolang/800/500',       '豫园内的老字号，接待过众多外国元首'),
('广州酒家(文昌总店)',     3,  '广州市荔湾区文昌南路2号',          23.1175, 113.2462, 4.7, 'medium', 100.00, '粤菜',   '早茶点心',    '020-81380388', '7:00-22:00',               'https://picsum.photos/seed/restaurantimg-guangzhoujiujia/800/500','广州老字号，早茶文化代表'),
('点都德(聚福楼店)',       3,  '广州市越秀区惠福东路470号',         23.1250, 113.2680, 4.6, 'low',    60.00,  '粤菜',   '新派早茶',    '020-83190707', '8:00-22:00',               'https://picsum.photos/seed/restaurantimg-diandude/800/500',       '新派早茶，年轻人喜爱的粤式点心'),
('小龙坎火锅(春熙路店)',   5,  '成都市锦江区春熙路东段1号',         30.6578, 104.0820, 4.6, 'medium', 100.00, '川菜',   '重庆火锅',    '028-86666188', '11:00-次日2:00',           'https://picsum.photos/seed/restaurantimg-xiaolongkan/800/500',    '正宗重庆老火锅，麻辣鲜香'),
('蜀九香火锅(玉林店)',     5,  '成都市武侯区玉林南路15号',          30.6270, 104.0485, 4.5, 'medium', 90.00,  '川菜',   '成都火锅',    '028-85561388', '10:00-23:00',              'https://picsum.photos/seed/restaurantimg-shujiuxiang/800/500',    '成都本地人最爱的火锅品牌之一'),
('德发长饺子馆',           6,  '西安市碑林区钟楼广场西侧',          34.2610, 108.9420, 4.4, 'low',    50.00,  '西北菜', '饺子宴',      '029-87214060', '10:00-21:00',              'https://picsum.photos/seed/restaurantimg-defachang/800/500',      '中华老字号，饺子宴种类繁多'),
('楼外楼(孤山路店)',       7,  '杭州市西湖区孤山路30号',            30.2525, 120.1410, 4.5, 'medium', 120.00, '浙菜',   '西湖醋鱼',    '0571-87969023','10:00-21:00',              'https://picsum.photos/seed/restaurantimg-louwailou/800/500',      '西湖边的百年老店，正宗杭帮菜'),
('南京大牌档(夫子庙店)',   10, '南京市秦淮区夫子庙大石坝街48号',   32.0215, 118.7885, 4.5, 'medium', 80.00,  '苏菜',   '金陵小吃',    '025-52261777', '11:00-21:30',              'https://picsum.photos/seed/restaurantimg-nanjingdapaidang/800/500','金陵风味小吃汇集，民国风情浓郁'),
('蔡林记(户部巷店)',       11, '武汉市武昌区户部巷内',              30.5472, 114.2947, 4.3, 'low',    25.00,  '鄂菜',   '热干面',      '027-88877888', '6:00-21:00',               'https://picsum.photos/seed/restaurantimg-cailinji/800/500',       '武汉热干面鼻祖，百年老字号'),
('炊烟时代(步行街店)',     12, '长沙市天心区黄兴南路步行街内',      28.1920, 112.9730, 4.6, 'medium', 70.00,  '湘菜',   '小炒黄牛肉',  '0731-85115888','11:00-21:30',              'https://picsum.photos/seed/restaurantimg-chuiyanshidai/800/500',  '长沙人气湘菜馆，排队两小时也值得'),
('临家闽南菜(环岛路店)',   13, '厦门市思明区环岛路书法广场旁',      24.4350, 118.0980, 4.5, 'medium', 90.00,  '闽菜',   '姜母鸭',      '0592-2089876', '11:00-21:00',              'https://picsum.photos/seed/restaurantimg-linjia/800/500',         '正宗闽南风味，海景餐厅'),
('船歌鱼水饺(麦岛路店)',   14, '青岛市市南区麦岛路1号',             36.0650, 120.4250, 4.6, 'medium', 85.00,  '鲁菜',   '鱼水饺',      '0532-83881234','10:00-21:00',              'https://picsum.photos/seed/restaurantimg-chuangge/800/500',       '青岛特色鱼水饺，鲜到掉眉毛'),
('翠湖宾馆中餐厅',         15, '昆明市五华区翠湖南路6号',           25.0430, 102.7040, 4.4, 'high',   150.00, '滇菜',   '过桥米线',    '0871-65158888','11:00-14:00,17:00-21:00',  'https://picsum.photos/seed/restaurantimg-cuihu/800/500',          '正宗云南过桥米线，汤鲜味美'),
('厉家菜(金宝街店)',       1,  '北京市东城区金宝街68号',            39.9162, 116.4215, 4.9, 'high',   500.00, '北京菜', '宫廷菜',      '010-65228888', '11:30-14:00,17:30-21:30',  'https://picsum.photos/seed/restaurantimg-lijiacai/800/500',       '传奇宫廷菜，需提前一周预约'),
('桂满陇(西湖银泰店)',     7,  '杭州市上城区延安路98号西湖银泰城',  30.2460, 120.1660, 4.4, 'medium', 90.00,  '浙菜',   '杭帮菜',      '0571-87068866','11:00-14:00,17:00-21:00',  'https://picsum.photos/seed/restaurantimg-guimanlong/800/500',     '新派杭帮菜，环境古色古香');

-- -------------------------------------------------------
-- 反馈 (6条)
-- -------------------------------------------------------
INSERT INTO feedback (user_id, type, content, contact_info, status) VALUES
(1,  'suggestion', '希望增加更多城市的路线推荐',                   'zhangsan@example.com',  'resolved'),
(2,  'bug',        '路线收藏功能偶尔出现重复收藏',                 'lisi@example.com',      'processing'),
(3,  'complaint',  '景点信息更新不及时',                           'wangwu@example.com',    'pending'),
(5,  'suggestion', '建议增加景点实时拥挤度的推送通知',             'sunqi@example.com',     'pending'),
(7,  'bug',        'iOS端游记图片上传后显示方向错误',               'wujiu@example.com',     'resolved'),
(11, 'complaint',  '路线分享链接在微信中无法直接打开',             'huangyi@example.com',   'processing');

-- -------------------------------------------------------
-- 路线分享 (6条)
-- -------------------------------------------------------
INSERT INTO route_share (route_id, user_id, share_code, share_title, share_description, share_count, visit_count, is_active) VALUES
(1,  1,  'abc123def456', '北京经典3日游',   '超实用的北京旅游攻略',             25, 168, TRUE),
(2,  2,  'xyz789uvw012', '上海亲子2日游',   '带娃玩转上海迪士尼',               18,  95, TRUE),
(5,  4,  'qwe456rty789', '成都休闲4日游',   '巴适得板的成都慢生活',             32, 210, TRUE),
(8,  6,  'asd987fgh654', '杭州诗意2日游',   '西湖+灵隐寺，江南最美路线',        15,  78, TRUE),
(11, 12, 'zxc321vbn890', '武汉江湖3日游',   '黄鹤楼+东湖，江城韵味十足',         8,  42, TRUE),
(14, 14, 'poi098mkl765', '厦门鼓浪屿2日游', '文艺小清新必打卡路线',             22, 156, TRUE);

-- -------------------------------------------------------
-- 资源文件 (6条)
-- -------------------------------------------------------
INSERT INTO resource_file (file_name, file_path, file_size, file_type, upload_user_id, description, status, download_count, comment_count, rating, view_count, file_category, version) VALUES
('北京旅游攻略.pdf',       '/files/beijing-guide.pdf',    2048576, 'pdf',  1,  '北京3日游详细攻略',              1, 125, 8,  4.5, 520, '攻略文档', 1),
('上海迪士尼地图.jpg',    '/files/disney-map.jpg',       1048576, 'jpg',  2,  '上海迪士尼乐园高清地图',         1, 256, 12, 4.8, 890, '地图',     1),
('成都美食推荐.xlsx',     '/files/chengdu-food.xlsx',    512000,  'xlsx', 4,  '成都火锅及小吃推荐清单',         1,  89, 5,  4.3, 340, '攻略文档', 1),
('西安兵马俑导览图.pdf',  '/files/xian-terracotta.pdf',  3145728, 'pdf',  5,  '兵马俑博物馆官方导览及历史介绍',   1, 198, 15, 4.7, 670, '攻略文档', 1),
('南京赏秋路线图.jpg',    '/files/nanjing-autumn.jpg',   2097152, 'jpg',  10, '南京秋季梧桐大道及赏秋路线',      1,  67, 3,  4.6, 230, '地图',     1),
('重庆火锅排行榜.xlsx',   '/files/chongqing-hotpot.xlsx',256000,  'xlsx', 7,  '重庆本地人推荐的火锅店排行榜',   1, 156, 9,  4.8, 450, '攻略文档', 1);

-- -------------------------------------------------------
-- 文件标签 (12条)
-- -------------------------------------------------------
INSERT INTO file_tag (tag_name, tag_type, file_id, user_id, usage_count) VALUES
('攻略',   'category', 1, 1,  15),
('北京',   'location', 1, 1,  10),
('地图',   'category', 2, 2,  8),
('上海',   'location', 2, 2,  12),
('美食',   'category', 3, 4,  6),
('成都',   'location', 3, 4,  9),
('历史',   'category', 4, 5,  11),
('西安',   'location', 4, 5,  14),
('秋天',   'theme',    5, 10, 6),
('南京',   'location', 5, 10, 8),
('火锅',   'category', 6, 7,  18),
('重庆',   'location', 6, 7,  20);

-- -------------------------------------------------------
-- 文件评论 (8条)
-- -------------------------------------------------------
INSERT INTO file_comment (file_id, user_id, user_name, content, rating, likes, status) VALUES
(1, 2,  'lisi',     '攻略很详细，非常实用！',               5, 12, 1),
(1, 3,  'wangwu',   '建议增加住宿推荐部分',                 4,  5, 1),
(2, 1,  'zhangsan', '地图清晰度很高，帮了大忙',             5,  8, 1),
(3, 2,  'lisi',     '火锅推荐很地道，收藏了',               5,  3, 1),
(4, 8,  'zhengshi', '兵马俑资料非常详细，涨知识了',         5,  7, 1),
(4, 6,  'zhouba',   '如果能加入秦始皇陵的介绍就更好了',     4,  2, 1),
(5, 11, 'huangyi',  '南京秋天真的太美了，照片拍得好',       5,  4, 1),
(6, 9,  'chenshiyi','去了其中三家，确实不踩雷，强推！',     5, 6,  1);

-- -------------------------------------------------------
-- UI字典 (18条)
-- -------------------------------------------------------
INSERT INTO ui_dictionary (dict_type, dict_key, dict_value, dict_label, sort_order) VALUES
('difficulty',     'easy',      '简单',     '简单',       1),
('difficulty',     'medium',    '中等',     '中等',       2),
('difficulty',     'hard',      '困难',     '困难',       3),
('feedback_type',  'rating',    '评分',     '评分',       1),
('feedback_type',  'suggestion','建议',     '建议',       2),
('feedback_type',  'complaint', '投诉',     '投诉',       3),
('notify_type',    'system',    '系统',     '系统通知',   1),
('notify_type',    'comment',   '评论',     '评论通知',   2),
('notify_type',    'like',      '点赞',     '点赞通知',   3),
('notify_type',    'collection','收藏',     '收藏通知',   4),
('crowd_level',    '1',         '空闲',     '人少',       1),
('crowd_level',    '2',         '较少',     '较少',       2),
('crowd_level',    '3',         '适中',     '适中',       3),
('crowd_level',    '4',         '较多',     '拥挤',       4),
('crowd_level',    '5',         '饱和',     '爆满',       5),
('price_level',    'low',       '实惠',     '人均<80',    1),
('price_level',    'medium',    '中等',     '人均80-200', 2),
('price_level',    'high',      '高端',     '人均>200',   3);

-- 各城市餐厅（多城演示数据，幂等：已存在同名同城记录则跳过）
-- 各城市餐厅种子数据（演示用）
-- 由 scripts/gen_restaurant_seed.py 生成，请勿手工修改
-- 名称取自各城市有代表性的餐厅；门牌号与电话为演示占位；坐标为城市中心附近的合理分布


-- ---------- 北京 (city_id=1) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '四季民福烤鸭店(故宫店)', 1, '东城区南池子大街11号', 39.912200, 116.402400, 4.8, 'medium', 160.00, '北京菜', '故宫角楼景观', '010-60001000', '10:30-22:00', NULL, '故宫东华门外的烤鸭名店，靠窗可望角楼') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 1 AND name = '四季民福烤鸭店(故宫店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '姚记炒肝店(鼓楼店)', 1, '东城区鼓楼东大街311号', 39.924200, 116.399400, 4.3, 'low', 30.00, '北京菜', '炒肝卤煮', '010-60371017', '6:30-21:00', NULL, '老北京早饭标配，炒肝配包子的地道吃法') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 1 AND name = '姚记炒肝店(鼓楼店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '紫光园(牛街店)', 1, '西城区牛街西里二区3号楼', 39.894200, 116.357400, 4.5, 'low', 60.00, '清真', '清真家常', '010-60741034', '6:00-21:30', NULL, '牛街清真老字号，糖火烧和酱牛肉必点') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 1 AND name = '紫光园(牛街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '护国寺小吃(护国寺总店)', 1, '西城区护国寺大街93号', 39.914200, 116.377400, 4.2, 'low', 25.00, '小吃', '京味小吃', '010-61111051', '6:00-21:00', NULL, '豆汁焦圈豌豆黄，一次尝遍京味小食') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 1 AND name = '护国寺小吃(护国寺总店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '南锣肥猫烤鱼(南锣鼓巷店)', 1, '东城区南锣鼓巷115号', 39.922200, 116.404400, 4.4, 'medium', 90.00, '川菜', '烤鱼', '010-61481068', '11:00-次日1:00', NULL, '胡同里的深夜烤鱼，麻辣鲜香够味') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 1 AND name = '南锣肥猫烤鱼(南锣鼓巷店)');

-- ---------- 上海 (city_id=2) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '老正兴菜馆(福州路店)', 2, '黄浦区福州路556号', 31.230400, 121.476700, 4.5, 'medium', 140.00, '上海菜', '本帮浓油赤酱', '021-61851085', '11:00-14:00,17:00-21:00', NULL, '百年本帮老店，油爆虾和红烧肉是招牌') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 2 AND name = '老正兴菜馆(福州路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '兰心餐厅', 2, '黄浦区进贤路130号', 31.225400, 121.463700, 4.4, 'low', 70.00, '上海菜', '弄堂本帮菜', '021-62221102', '11:00-14:00,17:00-21:00', NULL, '进贤路上的小馆子，红烧肉要排队') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 2 AND name = '兰心餐厅');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '小杨生煎(吴江路店)', 2, '静安区吴江路269号', 31.234400, 121.465700, 4.3, 'low', 30.00, '小吃', '生煎', '021-62591119', '7:00-21:30', NULL, '皮薄汁多的上海生煎代表') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 2 AND name = '小杨生煎(吴江路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '人和馆(新天地店)', 2, '黄浦区马当路245号', 31.226400, 121.475700, 4.6, 'high', 220.00, '上海菜', '精致本帮', '021-62961136', '11:00-22:00', NULL, '把本帮菜做出精致感，适合带长辈') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 2 AND name = '人和馆(新天地店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT 'Seesaw Coffee(愚园路店)', 2, '静安区愚园路433号', 31.238400, 121.453700, 4.5, 'medium', 55.00, '咖啡', '精品咖啡', '021-63331153', '8:00-22:00', NULL, '老洋房里的精品咖啡，适合歇脚') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 2 AND name = 'Seesaw Coffee(愚园路店)');

-- ---------- 广州 (city_id=3) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '陶陶居(第十甫路总店)', 3, '荔湾区第十甫路20号', 23.123100, 113.244400, 4.6, 'medium', 110.00, '粤菜', '百年茶楼', '020-63701170', '7:00-22:00', NULL, '西关老茶楼，早茶点心一绝') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 3 AND name = '陶陶居(第十甫路总店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '炳胜品味(天河店)', 3, '天河区体育东路138号', 23.139100, 113.284400, 4.7, 'medium', 150.00, '粤菜', '顺德菜', '020-64071187', '11:00-14:30,17:00-22:00', NULL, '顺德菜代表，鱼生和烧鹅都稳') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 3 AND name = '炳胜品味(天河店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '银记肠粉店(文明路店)', 3, '越秀区文明路132号', 23.126100, 113.266400, 4.4, 'low', 25.00, '小吃', '布拉肠粉', '020-64441204', '6:30-21:00', NULL, '广州人从小吃到大的布拉肠粉') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 3 AND name = '银记肠粉店(文明路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '大鸽饭(客村店)', 3, '海珠区新港中路356号', 23.099100, 113.279400, 4.5, 'medium', 90.00, '粤菜', '红烧乳鸽', '020-64811221', '11:00-22:00', NULL, '一只红烧乳鸽撑起一家店') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 3 AND name = '大鸽饭(客村店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '潮汕牛肉火锅(岗顶店)', 3, '天河区天河路598号', 23.143100, 113.288400, 4.6, 'medium', 120.00, '潮汕菜', '手打牛肉丸', '020-65181238', '11:00-次日2:00', NULL, '当天现宰黄牛肉，八秒涮熟') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 3 AND name = '潮汕牛肉火锅(岗顶店)');

-- ---------- 深圳 (city_id=4) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '潮乐园(福田店)', 4, '福田区福华三路168号', 22.543100, 114.062900, 4.5, 'medium', 130.00, '潮汕菜', '潮汕打冷', '0755-65551255', '11:00-22:00', NULL, '深圳潮汕菜的稳定选择，卤味出色') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 4 AND name = '潮乐园(福田店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '农耕记(车公庙店)', 4, '福田区泰然九路21号', 22.549100, 114.047900, 4.4, 'medium', 110.00, '湘菜', '湖南土菜', '0755-65921272', '11:00-22:00', NULL, '湖南土菜，剁椒鱼头份量实在') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 4 AND name = '农耕记(车公庙店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '八合里海记牛肉店(南山店)', 4, '南山区海德三道88号', 22.513100, 114.037900, 4.6, 'medium', 140.00, '潮汕菜', '鲜切牛肉', '0755-66291289', '11:00-次日1:00', NULL, '深圳排队王，吊龙和匙柄最抢手') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 4 AND name = '八合里海记牛肉店(南山店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '乐记海鲜(蛇口店)', 4, '南山区望海路1168号', 22.498100, 114.017900, 4.5, 'high', 260.00, '海鲜', '海鲜加工', '0755-66661306', '11:00-22:30', NULL, '靠海吃海，自选海鲜现加工') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 4 AND name = '乐记海鲜(蛇口店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '木屋烧烤(华强北店)', 4, '福田区华强北路1002号', 22.547100, 114.067900, 4.2, 'low', 70.00, '小吃', '烧烤', '0755-67031323', '17:00-次日3:00', NULL, '深圳人的深夜食堂，烤生蚝必点') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 4 AND name = '木屋烧烤(华强北店)');

-- ---------- 成都 (city_id=5) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '陈麻婆豆腐(青羊正街店)', 5, '青羊区青羊正街155号', 30.567800, 104.036800, 4.6, 'low', 60.00, '川菜', '麻婆豆腐', '028-67401340', '10:30-21:00', NULL, '麻婆豆腐的发源老店，麻辣烫香酥嫩') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 5 AND name = '陈麻婆豆腐(青羊正街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '马旺子川小馆(宽窄巷子店)', 5, '青羊区长顺上街127号', 30.572800, 104.046800, 4.5, 'medium', 110.00, '川菜', '新派川菜', '028-67771357', '11:00-21:30', NULL, '把家常川菜做精细，人均不高') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 5 AND name = '马旺子川小馆(宽窄巷子店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '巴蜀大将火锅(春熙路店)', 5, '锦江区暑袜北二街45号', 30.580800, 104.064800, 4.6, 'medium', 120.00, '火锅', '牛油锅底', '028-68141374', '11:00-次日3:00', NULL, '牛油锅底醇厚，毛肚鸭肠新鲜') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 5 AND name = '巴蜀大将火锅(春熙路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '甘记肥肠粉(总店)', 5, '锦江区东大街下东大街段', 30.576800, 104.072800, 4.4, 'low', 20.00, '小吃', '肥肠粉', '028-68511391', '7:00-21:00', NULL, '一碗肥肠粉配锅盔，成都早饭标准配置') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 5 AND name = '甘记肥肠粉(总店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '麻辣空间(天府三街店)', 5, '高新区天府三街69号', 30.512800, 104.096800, 4.5, 'medium', 130.00, '火锅', '清油锅底', '028-68881408', '11:00-次日2:00', NULL, '清油锅底不上火，适合怕辣的朋友') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 5 AND name = '麻辣空间(天府三街店)');

-- ---------- 西安 (city_id=6) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '西安饭庄(东大街店)', 6, '碑林区东大街298号', 34.345600, 108.943800, 4.5, 'medium', 90.00, '陕菜', '陕菜宴席', '029-69251425', '10:30-21:00', NULL, '陕菜正规军，葫芦鸡和温拌腰丝经典') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 6 AND name = '西安饭庄(东大街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '子午路张记肉夹馍', 6, '雁塔区子午大道北段', 34.311600, 108.959800, 4.6, 'low', 20.00, '小吃', '腊汁肉夹馍', '029-69621442', '7:00-22:00', NULL, '白吉馍现打现烤，腊汁肉肥瘦相间') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 6 AND name = '子午路张记肉夹馍');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '老孙家泡馍(骡马市店)', 6, '碑林区东大街骡马市1号', 34.344600, 108.942800, 4.4, 'low', 55.00, '陕菜', '牛羊肉泡馍', '029-69991459', '9:00-21:00', NULL, '自己掰馍才是正经吃法') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 6 AND name = '老孙家泡馍(骡马市店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '魏家凉皮(钟楼店)', 6, '碑林区南大街18号', 34.343600, 108.941800, 4.1, 'low', 25.00, '小吃', '凉皮', '029-70361476', '8:00-22:00', NULL, '陕西连锁凉皮，麻酱和油泼各来一碗') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 6 AND name = '魏家凉皮(钟楼店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '醉长安(大唐不夜城店)', 6, '雁塔区慈恩路大唐不夜城', 34.321600, 108.969800, 4.4, 'medium', 130.00, '陕菜', '唐风陕菜', '029-70731493', '11:00-23:00', NULL, '唐风装修，适合游客体验陕菜') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 6 AND name = '醉长安(大唐不夜城店)');

-- ---------- 杭州 (city_id=7) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '外婆家(湖滨店)', 7, '上城区延安路258号', 30.278100, 120.153100, 4.4, 'low', 75.00, '浙菜', '杭帮家常', '0571-71101510', '10:30-21:00', NULL, '杭帮菜性价比之王，茶香鸡必点') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 7 AND name = '外婆家(湖滨店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '绿茶餐厅(龙井路店)', 7, '西湖区龙井路83号', 30.284100, 120.115100, 4.3, 'medium', 95.00, '浙菜', '面包诱惑', '0571-71471527', '10:30-21:30', NULL, '西湖边的网红杭帮菜，排队要趁早') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 7 AND name = '绿茶餐厅(龙井路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '知味观(仁和路总店)', 7, '上城区仁和路83号', 30.278100, 120.155100, 4.5, 'medium', 100.00, '浙菜', '百年老字号', '0571-71841544', '7:00-21:00', NULL, '虾爆鳝面和猫耳朵，杭州人的老味道') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 7 AND name = '知味观(仁和路总店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '奎元馆(解放路店)', 7, '上城区解放路154号', 30.276100, 120.157100, 4.4, 'low', 40.00, '小吃', '虾爆鳝面', '0571-72211561', '6:30-21:00', NULL, '百年面馆，虾爆鳝面汤头鲜') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 7 AND name = '奎元馆(解放路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '湖畔居茶楼(湖滨店)', 7, '上城区湖滨路27号', 30.280100, 120.154100, 4.4, 'medium', 90.00, '茶饮', '西湖龙井', '0571-72581578', '9:00-22:00', NULL, '临湖喝茶，一壶龙井坐一下午') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 7 AND name = '湖畔居茶楼(湖滨店)');

-- ---------- 重庆 (city_id=8) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '珮姐老火锅(较场口店)', 8, '渝中区民生路23号', 29.569000, 106.547600, 4.7, 'medium', 130.00, '火锅', '老火锅', '023-72951595', '11:00-次日4:00', NULL, '重庆排队最狠的火锅之一，九宫格必点') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 8 AND name = '珮姐老火锅(较场口店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '周师兄火锅(观音桥店)', 8, '江北区建新北路8号', 29.573000, 106.561600, 4.6, 'medium', 120.00, '火锅', '鲜货火锅', '023-73321612', '11:00-次日3:00', NULL, '鲜毛肚现切，锅底辣得痛快') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 8 AND name = '周师兄火锅(观音桥店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '山城小汤圆(解放碑店)', 8, '渝中区八一路好吃街', 29.567000, 106.551600, 4.3, 'low', 15.00, '小吃', '小汤圆', '023-73691629', '9:00-22:00', NULL, '吃完火锅来一碗，解辣神器') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 8 AND name = '山城小汤圆(解放碑店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '陶然居(大坪店)', 8, '渝中区大坪正街', 29.533000, 106.531600, 4.4, 'medium', 100.00, '重庆菜', '江湖菜', '023-74061646', '11:00-21:30', NULL, '重庆江湖菜代表，辣子鸡分量惊人') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 8 AND name = '陶然居(大坪店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '朝天门火锅(南滨路店)', 8, '南岸区南滨路东段', 29.553000, 106.557600, 4.5, 'high', 180.00, '火锅', '江景火锅', '023-74431663', '11:00-次日2:00', NULL, '江边吃火锅看夜景，价格贵在视野') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 8 AND name = '朝天门火锅(南滨路店)');

-- ---------- 苏州 (city_id=9) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '松鹤楼(观前街店)', 9, '姑苏区观前街141号', 31.302900, 120.587300, 4.5, 'medium', 140.00, '苏菜', '松鼠鳜鱼', '0512-74801680', '10:30-21:00', NULL, '苏帮菜代表，松鼠鳜鱼酸甜适口') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 9 AND name = '松鹤楼(观前街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '得月楼(太监弄店)', 9, '姑苏区太监弄27号', 31.303900, 120.586300, 4.6, 'high', 200.00, '苏菜', '苏帮宴席', '0512-75171697', '11:00-14:00,17:00-21:00', NULL, '老字号苏帮菜，适合正式聚餐') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 9 AND name = '得月楼(太监弄店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '同得兴(十全街店)', 9, '姑苏区十全街624号', 31.301900, 120.591300, 4.5, 'low', 40.00, '小吃', '苏式汤面', '0512-75541714', '6:00-13:30', NULL, '一碗焖肉面，苏州人的早饭仪式感') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 9 AND name = '同得兴(十全街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '朱鸿兴(观前店)', 9, '姑苏区观前街75号', 31.300900, 120.587300, 4.3, 'low', 35.00, '小吃', '苏式面', '0512-75911731', '6:00-20:00', NULL, '老字号面馆，枫镇大面夏天限定') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 9 AND name = '朱鸿兴(观前店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '黄天源(观前街店)', 9, '姑苏区观前街86号', 31.301900, 120.586300, 4.3, 'low', 30.00, '甜品', '苏式糕点', '0512-76281748', '8:00-21:00', NULL, '糕团老铺，薄荷糕和梅花糕都好') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 9 AND name = '黄天源(观前街店)');

-- ---------- 南京 (city_id=10) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '南京大牌档(德基广场店)', 10, '秦淮区中山南路1号德基广场', 32.060300, 118.794900, 4.5, 'medium', 100.00, '淮扬菜', '金陵菜', '025-76651765', '10:30-22:00', NULL, '盐水鸭、狮子头、糖芋苗一次吃齐') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 10 AND name = '南京大牌档(德基广场店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '马祥兴菜馆(云南北路店)', 10, '鼓楼区云南北路32号', 32.070300, 118.786900, 4.4, 'medium', 120.00, '淮扬菜', '百年清真', '025-77021782', '10:30-21:00', NULL, '百年清真老店，美人肝和蛋烧卖是绝活') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 10 AND name = '马祥兴菜馆(云南北路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '李记清真馆(明瓦廊店)', 10, '秦淮区明瓦廊18号', 32.052300, 118.796900, 4.6, 'low', 30.00, '小吃', '牛肉锅贴', '025-77391799', '6:30-21:00', NULL, '锅贴底脆汁多，配一碗牛肉汤') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 10 AND name = '李记清真馆(明瓦廊店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '小潘记鸭血粉丝汤', 10, '秦淮区夫子庙贡院街', 32.030300, 118.790900, 4.4, 'low', 22.00, '小吃', '鸭血粉丝', '025-77761816', '8:00-22:00', NULL, '南京人的深夜慰藉，鸭血嫩滑') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 10 AND name = '小潘记鸭血粉丝汤');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '金陵饭店梅苑', 10, '鼓楼区汉中路2号', 32.066300, 118.794900, 4.6, 'high', 280.00, '淮扬菜', '精致淮扬', '025-78131833', '11:00-14:00,17:00-21:30', NULL, '金陵饭店的老牌中餐厅，淮扬菜做得规矩') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 10 AND name = '金陵饭店梅苑');

-- ---------- 武汉 (city_id=11) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '户部巷蔡林记(户部巷店)', 11, '武昌区户部巷8号', 30.586800, 114.311500, 4.3, 'low', 20.00, '小吃', '热干面', '027-78501850', '6:00-21:00', NULL, '热干面配芝麻酱，武汉过早的标配') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 11 AND name = '户部巷蔡林记(户部巷店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '湖锦酒楼(汉口店)', 11, '江汉区新华路238号', 30.602800, 114.295500, 4.5, 'medium', 130.00, '湖北菜', '鄂菜', '027-78871867', '11:00-14:00,17:00-21:00', NULL, '排骨藕汤和武昌鱼，湖北宴客首选') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 11 AND name = '湖锦酒楼(汉口店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '老通城(吉庆街店)', 11, '江岸区吉庆街', 30.600800, 114.311500, 4.4, 'low', 45.00, '小吃', '豆皮', '027-79241884', '7:00-21:00', NULL, '三鲜豆皮外层焦脆，内里软糯') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 11 AND name = '老通城(吉庆街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '艳阳天(解放大道店)', 11, '江汉区解放大道684号', 30.606800, 114.291500, 4.3, 'medium', 110.00, '湖北菜', '鄂菜家常', '027-79611901', '10:30-21:00', NULL, '武汉本地人常去的鄂菜馆，分量足') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 11 AND name = '艳阳天(解放大道店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '四季美汤包(户部巷店)', 11, '武昌区户部巷25号', 30.586800, 114.312500, 4.2, 'low', 30.00, '小吃', '汤包', '027-79981918', '7:00-20:00', NULL, '汤包皮薄汤足，先咬破吸汤再吃') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 11 AND name = '四季美汤包(户部巷店)');

-- ---------- 长沙 (city_id=12) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '费大厨辣椒炒肉(五一广场店)', 12, '芙蓉区五一大道', 28.230200, 112.938800, 4.6, 'medium', 85.00, '湘菜', '辣椒炒肉', '0731-80351935', '11:00-21:30', NULL, '一道辣椒炒肉打天下，下饭神器') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 12 AND name = '费大厨辣椒炒肉(五一广场店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '文和友老长沙龙虾馆(海信广场店)', 12, '天心区湘江中路二段36号', 28.220200, 112.932800, 4.4, 'high', 180.00, '湘菜', '口味虾', '0731-80721952', '11:00-次日2:00', NULL, '复古老长沙场景，口味虾是招牌') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 12 AND name = '文和友老长沙龙虾馆(海信广场店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '炊烟时代(坡子街店)', 12, '天心区坡子街', 28.222200, 112.940800, 4.5, 'medium', 95.00, '湘菜', '小炒黄牛肉', '0731-81091969', '11:00-22:00', NULL, '小炒黄牛肉嫩到入口即化') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 12 AND name = '炊烟时代(坡子街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '黑色经典臭豆腐(坡子街店)', 12, '天心区坡子街111号', 28.222200, 112.941800, 4.3, 'low', 15.00, '小吃', '臭豆腐', '0731-81461986', '10:00-23:00', NULL, '外酥里嫩，长沙街头必吃') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 12 AND name = '黑色经典臭豆腐(坡子街店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '大龙燚火锅(解放西路店)', 12, '芙蓉区解放西路', 28.229200, 112.942800, 4.4, 'medium', 120.00, '火锅', '川渝火锅', '0731-81832003', '11:00-次日3:00', NULL, '长沙夜宵圈的火锅老面孔') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 12 AND name = '大龙燚火锅(解放西路店)');

-- ---------- 厦门 (city_id=13) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '黄则和花生汤(中山路店)', 13, '思明区中山路22号', 24.473800, 118.089400, 4.3, 'low', 18.00, '小吃', '花生汤', '0592-82202020', '8:00-22:00', NULL, '一碗花生汤配一根油条，闽南早饭') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 13 AND name = '黄则和花生汤(中山路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '阿杰五香(八市店)', 13, '思明区营平路', 24.471800, 118.087400, 4.4, 'low', 40.00, '闽菜', '五香卷', '0592-82572037', '9:00-20:00', NULL, '八市里的五香卷，现炸最香') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 13 AND name = '阿杰五香(八市店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '宴遇(中华城店)', 13, '思明区思明南路中华城', 24.476800, 118.091400, 4.5, 'medium', 140.00, '闽菜', '闽南菜', '0592-82942054', '11:00-21:30', NULL, '把闽南菜做出精细感，环境也好') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 13 AND name = '宴遇(中华城店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '沙茶面(乌糖沙茶面)', 13, '思明区局口街', 24.474800, 118.090400, 4.5, 'low', 25.00, '小吃', '沙茶面', '0592-83312071', '8:00-21:00', NULL, '沙茶汤头浓，加料自由搭配') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 13 AND name = '沙茶面(乌糖沙茶面)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '鹭江宾馆观海餐厅', 13, '思明区鹭江道54号', 24.475800, 118.086400, 4.4, 'high', 220.00, '闽菜', '海景闽菜', '0592-83682088', '11:00-14:00,17:00-21:00', NULL, '对面就是鼓浪屿，海景配闽菜') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 13 AND name = '鹭江宾馆观海餐厅');

-- ---------- 青岛 (city_id=14) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '春和楼(中山路店)', 14, '市南区中山路146号', 36.067100, 120.376600, 4.4, 'medium', 110.00, '鲁菜', '百年鲁菜', '0532-84052105', '10:30-21:00', NULL, '青岛老字号鲁菜，葱烧海参做得好') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 14 AND name = '春和楼(中山路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '双合园(台东店)', 14, '市北区台东三路', 36.077100, 120.390600, 4.3, 'low', 70.00, '鲁菜', '家常鲁菜', '0532-84422122', '10:00-21:00', NULL, '本地人聚餐的鲁菜馆，量大实惠') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 14 AND name = '双合园(台东店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '船歌鱼水饺(云霄路店)', 14, '市南区云霄路18号', 36.069100, 120.372600, 4.6, 'medium', 130.00, '海鲜', '鲅鱼水饺', '0532-84792139', '11:00-21:30', NULL, '鲅鱼水饺和辣炒蛤蜊，青岛味道') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 14 AND name = '船歌鱼水饺(云霄路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '开海红岛海鲜(崂山店)', 14, '崂山区香港东路', 36.087100, 120.412600, 4.5, 'medium', 150.00, '海鲜', '海鲜现做', '0532-85162156', '11:00-22:00', NULL, '海鲜按斤称，蒸炒都有') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 14 AND name = '开海红岛海鲜(崂山店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '劈柴院豆腐脑', 14, '市南区江宁路劈柴院', 36.067100, 120.377600, 4.1, 'low', 15.00, '小吃', '豆腐脑', '0532-85532173', '6:30-20:00', NULL, '老城区早点摊，豆腐脑咸口') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 14 AND name = '劈柴院豆腐脑');

-- ---------- 昆明 (city_id=15) ----------
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '建新园(东风西路店)', 15, '五华区东风西路', 25.040900, 102.714300, 4.4, 'low', 35.00, '云南菜', '过桥米线', '0871-85902190', '7:00-21:00', NULL, '过桥米线老字号，汤头滚烫') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 15 AND name = '建新园(东风西路店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '福照楼(翠湖店)', 15, '五华区翠湖南路', 25.044900, 102.716300, 4.6, 'medium', 110.00, '云南菜', '汽锅鸡', '0871-86272207', '11:00-21:00', NULL, '汽锅鸡原汤清甜，云南菜代表') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 15 AND name = '福照楼(翠湖店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '老滇山寨(南亚店)', 15, '西山区滇池路南亚风情第壹城', 25.018900, 102.738300, 4.5, 'medium', 120.00, '云南菜', '云南山野菜', '0871-86642224', '11:00-22:00', NULL, '野生菌和山茅野菜，季节性强') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 15 AND name = '老滇山寨(南亚店)');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '文山荷鲜居', 15, '五华区文林街', 25.046900, 102.719300, 4.3, 'low', 30.00, '小吃', '小锅米线', '0871-87012241', '7:00-20:00', NULL, '小锅米线现煮，酸辣开胃') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 15 AND name = '文山荷鲜居');
INSERT INTO restaurant (name, city_id, address, latitude, longitude, rating, price_level, average_cost, cuisine_type, feature, phone, opening_hours, image_url, description)
SELECT * FROM (SELECT '咖啡厂牌·光宗三号', 15, '五华区钱局街', 25.043900, 102.718300, 4.5, 'medium', 45.00, '咖啡', '云南豆', '0871-87382258', '9:30-22:00', NULL, '云南本地咖啡豆，产地优势明显') AS tmp
WHERE NOT EXISTS (SELECT 1 FROM restaurant WHERE city_id = 15 AND name = '咖啡厂牌·光宗三号');

-- 合计 75 家

-- 各城市景点（多城演示数据，幂等）
-- 各城市景点 + 景点点评种子数据（演示用）
-- 名称/地址/票价/开放时间按公开常识填写；点评为演示文案


-- ---------- 北京 (city_id=1) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '颐和园', 1, '北京市海淀区新建宫门路19号', '清代皇家园林，昆明湖与万寿山构成经典山水格局', 30.00, '6:30-18:00', 39.999982, 116.275497, '["https://picsum.photos/seed/attr-1-0a/800/500","https://picsum.photos/seed/attr-1-0b/800/500"]', 4.8, 98200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 1 AND name = '颐和园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '天安门广场', 1, '北京市东城区东长安街', '世界最大的城市广场，看升旗要提前查时间', 0.00, '5:00-22:00', 39.905500, 116.397700, '["https://picsum.photos/seed/attr-1-1a/800/500","https://picsum.photos/seed/attr-1-1b/800/500"]', 4.7, 156000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 1 AND name = '天安门广场');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '圆明园遗址公园', 1, '北京市海淀区清华西路28号', '西洋楼残柱是近代史最直观的一课', 10.00, '7:00-19:30', 40.008200, 116.298000, '["https://picsum.photos/seed/attr-1-2a/800/500","https://picsum.photos/seed/attr-1-2b/800/500"]', 4.6, 62400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 1 AND name = '圆明园遗址公园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '什刹海', 1, '北京市西城区羊房胡同', '前海后海连成一片，胡同与酒吧混杂的老城肌理', 0.00, '全天开放', 39.940100, 116.386900, '["https://picsum.photos/seed/attr-1-3a/800/500","https://picsum.photos/seed/attr-1-3b/800/500"]', 4.5, 71300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 1 AND name = '什刹海');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '雍和宫', 1, '北京市东城区雍和宫大街12号', '北京规模最大的藏传佛教寺院，香火极旺', 25.00, '9:00-16:00', 39.947000, 116.417000, '["https://picsum.photos/seed/attr-1-4a/800/500","https://picsum.photos/seed/attr-1-4b/800/500"]', 4.7, 58900) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 1 AND name = '雍和宫');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '慕田峪长城', 1, '北京市怀柔区渤海镇慕田峪村', '比八达岭人少，植被覆盖率高，适合慢走', 45.00, '7:30-17:30', 40.431900, 116.570100, '["https://picsum.photos/seed/attr-1-5a/800/500","https://picsum.photos/seed/attr-1-5b/800/500"]', 4.8, 83200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 1 AND name = '慕田峪长城');

-- ---------- 上海 (city_id=2) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '东方明珠广播电视塔', 2, '上海市浦东新区世纪大道1号', '陆家嘴地标，259米观光层可俯瞰外滩全景', 199.00, '8:30-21:30', 31.239700, 121.499800, '["https://picsum.photos/seed/attr-2-0a/800/500","https://picsum.photos/seed/attr-2-0b/800/500"]', 4.6, 134000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 2 AND name = '东方明珠广播电视塔');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '豫园', 2, '上海市黄浦区福佑路168号', '明代江南园林，紧邻城隍庙小吃街', 40.00, '8:45-16:45', 31.227200, 121.492500, '["https://picsum.photos/seed/attr-2-1a/800/500","https://picsum.photos/seed/attr-2-1b/800/500"]', 4.4, 87600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 2 AND name = '豫园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '上海博物馆', 2, '上海市黄浦区人民大道201号', '青铜器与陶瓷馆是镇馆强项，免费但要预约', 0.00, '9:00-17:00（周一闭馆）', 31.228600, 121.475400, '["https://picsum.photos/seed/attr-2-2a/800/500","https://picsum.photos/seed/attr-2-2b/800/500"]', 4.8, 71200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 2 AND name = '上海博物馆');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '田子坊', 2, '上海市黄浦区泰康路210弄', '石库门弄堂改造的创意街区，适合傍晚逛', 0.00, '全天开放', 31.208100, 121.469300, '["https://picsum.photos/seed/attr-2-3a/800/500","https://picsum.photos/seed/attr-2-3b/800/500"]', 4.2, 64300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 2 AND name = '田子坊');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '武康路', 2, '上海市徐汇区武康路', '梧桐树下的老洋房街区，秋天最好看', 0.00, '全天开放', 31.204800, 121.437200, '["https://picsum.photos/seed/attr-2-4a/800/500","https://picsum.photos/seed/attr-2-4b/800/500"]', 4.6, 92800) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 2 AND name = '武康路');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '上海科技馆', 2, '上海市浦东新区世纪大道2000号', '亲子首选，机器人世界与地壳探秘展区人气高', 45.00, '9:00-17:15（周一闭馆）', 31.217900, 121.541800, '["https://picsum.photos/seed/attr-2-5a/800/500","https://picsum.photos/seed/attr-2-5b/800/500"]', 4.5, 55100) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 2 AND name = '上海科技馆');

-- ---------- 广州 (city_id=3) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '沙面岛', 3, '广州市荔湾区沙面大街', '欧陆风情建筑群，适合散步拍照', 0.00, '全天开放', 23.106600, 113.242600, '["https://picsum.photos/seed/attr-3-0a/800/500","https://picsum.photos/seed/attr-3-0b/800/500"]', 4.5, 68200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 3 AND name = '沙面岛');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '陈家祠', 3, '广州市荔湾区中山七路恩龙里34号', '岭南建筑装饰工艺集大成，木雕砖雕值得细看', 10.00, '8:30-17:30', 23.129000, 113.243500, '["https://picsum.photos/seed/attr-3-1a/800/500","https://picsum.photos/seed/attr-3-1b/800/500"]', 4.7, 59400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 3 AND name = '陈家祠');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '白云山', 3, '广州市白云区广园中路801号', '市区内的天然氧吧，摩星岭可俯瞰全城', 5.00, '6:00-21:00', 23.183300, 113.296100, '["https://picsum.photos/seed/attr-3-2a/800/500","https://picsum.photos/seed/attr-3-2b/800/500"]', 4.6, 76300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 3 AND name = '白云山');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '越秀公园', 3, '广州市越秀区解放北路988号', '五羊石像与镇海楼都在园内，适合半日游', 0.00, '6:00-21:30', 23.137200, 113.262800, '["https://picsum.photos/seed/attr-3-3a/800/500","https://picsum.photos/seed/attr-3-3b/800/500"]', 4.4, 51800) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 3 AND name = '越秀公园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '上下九步行街', 3, '广州市荔湾区上下九路', '骑楼老街，小吃和百货混在一起', 0.00, '全天开放', 23.118900, 113.246800, '["https://picsum.photos/seed/attr-3-4a/800/500","https://picsum.photos/seed/attr-3-4b/800/500"]', 4.2, 62700) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 3 AND name = '上下九步行街');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '长隆野生动物世界', 3, '广州市番禺区迎宾路', '国内规模靠前的野生动物园，建议留一整天', 250.00, '9:30-18:00', 23.004200, 113.323600, '["https://picsum.photos/seed/attr-3-5a/800/500","https://picsum.photos/seed/attr-3-5b/800/500"]', 4.7, 118000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 3 AND name = '长隆野生动物世界');

-- ---------- 深圳 (city_id=4) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '世界之窗', 4, '深圳市南山区深南大道9037号', '微缩景观主题公园，适合带孩子', 220.00, '9:00-21:30', 22.539500, 113.973900, '["https://picsum.photos/seed/attr-4-0a/800/500","https://picsum.photos/seed/attr-4-0b/800/500"]', 4.3, 89700) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 4 AND name = '世界之窗');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '深圳湾公园', 4, '深圳市南山区滨海大道', '15公里海岸线，骑行和看日落的好去处', 0.00, '全天开放', 22.508400, 113.938900, '["https://picsum.photos/seed/attr-4-1a/800/500","https://picsum.photos/seed/attr-4-1b/800/500"]', 4.6, 105000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 4 AND name = '深圳湾公园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '华侨城创意文化园', 4, '深圳市南山区恩平街', '旧厂房改造的艺术区，展览和小店密集', 0.00, '全天开放', 22.545300, 113.989200, '["https://picsum.photos/seed/attr-4-2a/800/500","https://picsum.photos/seed/attr-4-2b/800/500"]', 4.4, 47100) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 4 AND name = '华侨城创意文化园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '大鹏所城', 4, '深圳市龙岗区大鹏街道鹏城村', '明清海防军事城堡，深圳简称鹏城的由来', 20.00, '8:30-17:30', 22.597200, 114.463800, '["https://picsum.photos/seed/attr-4-3a/800/500","https://picsum.photos/seed/attr-4-3b/800/500"]', 4.5, 38600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 4 AND name = '大鹏所城');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '莲花山公园', 4, '深圳市福田区红荔路6030号', '山顶广场看市民中心与平安大厦天际线', 0.00, '6:00-23:00', 22.556000, 114.057300, '["https://picsum.photos/seed/attr-4-4a/800/500","https://picsum.photos/seed/attr-4-4b/800/500"]', 4.6, 73400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 4 AND name = '莲花山公园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '东部华侨城', 4, '深圳市盐田区大梅沙', '山海之间的度假区，茶溪谷与大侠谷分开售票', 280.00, '9:00-18:00', 22.617100, 114.304900, '["https://picsum.photos/seed/attr-4-5a/800/500","https://picsum.photos/seed/attr-4-5b/800/500"]', 4.2, 52300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 4 AND name = '东部华侨城');

-- ---------- 成都 (city_id=5) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '成都大熊猫繁育研究基地', 5, '成都市成华区熊猫大道1375号', '早上8点前到，熊猫最活跃的时候', 55.00, '7:30-18:00', 30.732700, 104.146700, '["https://picsum.photos/seed/attr-5-0a/800/500","https://picsum.photos/seed/attr-5-0b/800/500"]', 4.8, 172000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 5 AND name = '成都大熊猫繁育研究基地');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '武侯祠', 5, '成都市武侯区武侯祠大街231号', '三国文化核心，与锦里一墙之隔', 50.00, '8:00-20:00', 30.646900, 104.045900, '["https://picsum.photos/seed/attr-5-1a/800/500","https://picsum.photos/seed/attr-5-1b/800/500"]', 4.6, 84300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 5 AND name = '武侯祠');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '锦里古街', 5, '成都市武侯区武侯祠大街231号附1号', '仿古商业街，小吃集中但人多', 0.00, '全天开放', 30.645800, 104.047000, '["https://picsum.photos/seed/attr-5-2a/800/500","https://picsum.photos/seed/attr-5-2b/800/500"]', 4.4, 112000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 5 AND name = '锦里古街');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '杜甫草堂', 5, '成都市青羊区青华路37号', '诗圣故居，园林比想象中清幽', 50.00, '8:00-19:00', 30.660000, 104.028500, '["https://picsum.photos/seed/attr-5-3a/800/500","https://picsum.photos/seed/attr-5-3b/800/500"]', 4.6, 59700) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 5 AND name = '杜甫草堂');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '青城山', 5, '成都市都江堰市青城山镇', '道教名山，前山宗教建筑、后山自然风光', 90.00, '8:00-17:00', 30.902700, 103.568300, '["https://picsum.photos/seed/attr-5-4a/800/500","https://picsum.photos/seed/attr-5-4b/800/500"]', 4.7, 88200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 5 AND name = '青城山');

-- ---------- 西安 (city_id=6) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '西安城墙', 6, '西安市碑林区南大街2号', '完整保存的明城墙，骑车绕一圈约2小时', 54.00, '8:00-22:00', 34.259500, 108.942100, '["https://picsum.photos/seed/attr-6-0a/800/500","https://picsum.photos/seed/attr-6-0b/800/500"]', 4.7, 93600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 6 AND name = '西安城墙');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '华清宫', 6, '西安市临潼区华清路38号', '唐代皇家温泉，晚上的长恨歌演出值得看', 120.00, '7:00-18:00', 34.363900, 109.215600, '["https://picsum.photos/seed/attr-6-1a/800/500","https://picsum.photos/seed/attr-6-1b/800/500"]', 4.5, 67400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 6 AND name = '华清宫');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '陕西历史博物馆', 6, '西安市雁塔区小寨东路91号', '国宝级文物密度极高，必须提前预约', 0.00, '8:30-18:00（周一闭馆）', 34.222300, 108.951800, '["https://picsum.photos/seed/attr-6-2a/800/500","https://picsum.photos/seed/attr-6-2b/800/500"]', 4.9, 128000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 6 AND name = '陕西历史博物馆');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '回民街', 6, '西安市莲湖区北院门', '吃比逛更重要，认得门脸再进店', 0.00, '全天开放', 34.266700, 108.939400, '["https://picsum.photos/seed/attr-6-3a/800/500","https://picsum.photos/seed/attr-6-3b/800/500"]', 4.2, 143000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 6 AND name = '回民街');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '大唐不夜城', 6, '西安市雁塔区慈恩路', '夜游首选，不倒翁小姐姐和不夜城灯光是看点', 0.00, '全天开放', 34.216700, 108.964200, '["https://picsum.photos/seed/attr-6-4a/800/500","https://picsum.photos/seed/attr-6-4b/800/500"]', 4.6, 156000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 6 AND name = '大唐不夜城');

-- ---------- 杭州 (city_id=7) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '千岛湖', 7, '杭州市淳安县千岛湖镇', '人工湖形成的水上迷宫，适合两天一夜', 130.00, '8:00-16:30', 29.605100, 119.042000, '["https://picsum.photos/seed/attr-7-0a/800/500","https://picsum.photos/seed/attr-7-0b/800/500"]', 4.7, 74200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 7 AND name = '千岛湖');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '西溪国家湿地公园', 7, '杭州市西湖区天目山路518号', '城市里的湿地，摇橹船是正确打开方式', 80.00, '7:30-17:30', 30.264900, 120.070700, '["https://picsum.photos/seed/attr-7-1a/800/500","https://picsum.photos/seed/attr-7-1b/800/500"]', 4.5, 61800) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 7 AND name = '西溪国家湿地公园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '京杭大运河(杭州段)', 7, '杭州市拱墅区运河广场', '夜游运河看拱宸桥，比白天有味道', 0.00, '全天开放', 30.319800, 120.143900, '["https://picsum.photos/seed/attr-7-2a/800/500","https://picsum.photos/seed/attr-7-2b/800/500"]', 4.4, 38900) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 7 AND name = '京杭大运河(杭州段)');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '雷峰塔', 7, '杭州市西湖区南山路15号', '登塔看西湖全景，黄昏时分最好', 40.00, '8:00-20:00', 30.231500, 120.148900, '["https://picsum.photos/seed/attr-7-3a/800/500","https://picsum.photos/seed/attr-7-3b/800/500"]', 4.4, 82600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 7 AND name = '雷峰塔');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '宋城', 7, '杭州市西湖区之江路148号', '宋城千古情演出是核心，单买景区含演出', 320.00, '9:00-21:00', 30.172000, 120.092300, '["https://picsum.photos/seed/attr-7-4a/800/500","https://picsum.photos/seed/attr-7-4b/800/500"]', 4.5, 95700) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 7 AND name = '宋城');

-- ---------- 重庆 (city_id=8) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '磁器口古镇', 8, '重庆市沙坪坝区磁器口正街', '老码头古镇，麻花和陈麻花是两回事', 0.00, '全天开放', 29.577200, 106.449800, '["https://picsum.photos/seed/attr-8-0a/800/500","https://picsum.photos/seed/attr-8-0b/800/500"]', 4.4, 98300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 8 AND name = '磁器口古镇');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '长江索道', 8, '重庆市渝中区新华路151号', '横跨长江的空中巴士，排队时间要留够', 30.00, '7:00-22:00', 29.558300, 106.580300, '["https://picsum.photos/seed/attr-8-1a/800/500","https://picsum.photos/seed/attr-8-1b/800/500"]', 4.5, 112000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 8 AND name = '长江索道');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '武隆天生三桥', 8, '重庆市武隆区仙女山镇', '喀斯特天生桥群，变形金刚取景地', 95.00, '8:30-16:30', 29.453100, 107.802400, '["https://picsum.photos/seed/attr-8-2a/800/500","https://picsum.photos/seed/attr-8-2b/800/500"]', 4.8, 76800) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 8 AND name = '武隆天生三桥');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '李子坝轻轨站', 8, '重庆市渝中区李子坝正街', '轻轨穿楼的最佳机位在对面观景平台', 0.00, '全天开放', 29.554000, 106.531200, '["https://picsum.photos/seed/attr-8-3a/800/500","https://picsum.photos/seed/attr-8-3b/800/500"]', 4.3, 134000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 8 AND name = '李子坝轻轨站');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '鹅岭二厂', 8, '重庆市渝中区鹅岭正街1号', '旧印刷厂改造文创园，天台看两江', 0.00, '全天开放', 29.551600, 106.525400, '["https://picsum.photos/seed/attr-8-4a/800/500","https://picsum.photos/seed/attr-8-4b/800/500"]', 4.4, 45200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 8 AND name = '鹅岭二厂');

-- ---------- 苏州 (city_id=9) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '留园', 9, '苏州市姑苏区留园路338号', '中国四大名园之一，建筑空间处理精巧', 55.00, '7:30-17:00', 31.322200, 120.588900, '["https://picsum.photos/seed/attr-9-0a/800/500","https://picsum.photos/seed/attr-9-0b/800/500"]', 4.7, 59600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 9 AND name = '留园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '虎丘', 9, '苏州市姑苏区虎丘山门内8号', '吴中第一名胜，斜塔是标志', 70.00, '7:30-17:30', 31.336800, 120.574800, '["https://picsum.photos/seed/attr-9-1a/800/500","https://picsum.photos/seed/attr-9-1b/800/500"]', 4.5, 62400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 9 AND name = '虎丘');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '平江路历史街区', 9, '苏州市姑苏区平江路', '沿河老街，适合慢慢走和小坐', 0.00, '全天开放', 31.314700, 120.626800, '["https://picsum.photos/seed/attr-9-2a/800/500","https://picsum.photos/seed/attr-9-2b/800/500"]', 4.6, 87300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 9 AND name = '平江路历史街区');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '同里古镇', 9, '苏州市吴江区同里镇', '水乡古镇里商业化程度较低的一个', 100.00, '7:30-17:15', 31.155800, 120.716100, '["https://picsum.photos/seed/attr-9-3a/800/500","https://picsum.photos/seed/attr-9-3b/800/500"]', 4.5, 48100) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 9 AND name = '同里古镇');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '苏州博物馆', 9, '苏州市姑苏区东北街204号', '贝聿铭设计，建筑本身比展品更吸引人', 0.00, '9:00-17:00（周一闭馆）', 31.324100, 120.629000, '["https://picsum.photos/seed/attr-9-4a/800/500","https://picsum.photos/seed/attr-9-4b/800/500"]', 4.9, 96400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 9 AND name = '苏州博物馆');

-- ---------- 南京 (city_id=10) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '夫子庙-秦淮河', 10, '南京市秦淮区贡院街', '夜游秦淮河是南京标配，画舫从夫子庙码头出发', 0.00, '全天开放', 32.020600, 118.787000, '["https://picsum.photos/seed/attr-10-0a/800/500","https://picsum.photos/seed/attr-10-0b/800/500"]', 4.6, 118000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 10 AND name = '夫子庙-秦淮河');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '南京博物院', 10, '南京市玄武区中山东路321号', '民国馆复刻街景，值得留三小时', 0.00, '9:00-17:00（周一闭馆）', 32.043200, 118.823100, '["https://picsum.photos/seed/attr-10-1a/800/500","https://picsum.photos/seed/attr-10-1b/800/500"]', 4.9, 107000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 10 AND name = '南京博物院');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '明孝陵', 10, '南京市玄武区紫金山南麓独龙阜', '朱元璋陵寝，神道的秋天最好看', 70.00, '6:30-18:00', 32.058400, 118.834000, '["https://picsum.photos/seed/attr-10-2a/800/500","https://picsum.photos/seed/attr-10-2b/800/500"]', 4.7, 68900) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 10 AND name = '明孝陵');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '总统府', 10, '南京市玄武区长江路292号', '从太平天国到民国的近代史现场', 35.00, '8:30-18:00', 32.045200, 118.790200, '["https://picsum.photos/seed/attr-10-3a/800/500","https://picsum.photos/seed/attr-10-3b/800/500"]', 4.6, 72400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 10 AND name = '总统府');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '玄武湖公园', 10, '南京市玄武区玄武巷1号', '城墙内的城市湖泊，环湖一圈约10公里', 0.00, '6:00-22:00', 32.074900, 118.795200, '["https://picsum.photos/seed/attr-10-4a/800/500","https://picsum.photos/seed/attr-10-4b/800/500"]', 4.6, 81500) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 10 AND name = '玄武湖公园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '雨花台风景区', 10, '南京市雨花台区雨花路215号', '革命纪念地兼园林，雨花石是特产', 0.00, '6:00-18:00', 31.997900, 118.781700, '["https://picsum.photos/seed/attr-10-5a/800/500","https://picsum.photos/seed/attr-10-5b/800/500"]', 4.5, 46300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 10 AND name = '雨花台风景区');

-- ---------- 武汉 (city_id=11) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '东湖', 11, '武汉市武昌区沿湖大道16号', '中国最大的城中湖，绿道骑车很舒服', 0.00, '全天开放', 30.556800, 114.410600, '["https://picsum.photos/seed/attr-11-0a/800/500","https://picsum.photos/seed/attr-11-0b/800/500"]', 4.6, 89200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 11 AND name = '东湖');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '武汉大学', 11, '武汉市武昌区珞珈山街道八一路299号', '樱花季需预约，老斋舍是建筑精华', 0.00, '8:00-18:00', 30.538000, 114.361600, '["https://picsum.photos/seed/attr-11-1a/800/500","https://picsum.photos/seed/attr-11-1b/800/500"]', 4.7, 123000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 11 AND name = '武汉大学');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '户部巷', 11, '武汉市武昌区户部巷', '过早一条街，热干面豆皮汤包全都有', 0.00, '全天开放', 30.547900, 114.305400, '["https://picsum.photos/seed/attr-11-2a/800/500","https://picsum.photos/seed/attr-11-2b/800/500"]', 4.2, 96700) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 11 AND name = '户部巷');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '湖北省博物馆', 11, '武汉市武昌区东湖路160号', '越王勾践剑和曾侯乙编钟在此', 0.00, '9:00-17:00（周一闭馆）', 30.562500, 114.371600, '["https://picsum.photos/seed/attr-11-3a/800/500","https://picsum.photos/seed/attr-11-3b/800/500"]', 4.8, 78400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 11 AND name = '湖北省博物馆');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '汉口江滩', 11, '武汉市江岸区沿江大道', '长江边的城市公园，夜景开阔', 0.00, '全天开放', 30.592100, 114.298700, '["https://picsum.photos/seed/attr-11-4a/800/500","https://picsum.photos/seed/attr-11-4b/800/500"]', 4.5, 61200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 11 AND name = '汉口江滩');

-- ---------- 长沙 (city_id=12) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '橘子洲头', 12, '长沙市岳麓区橘子洲头2号', '青年毛泽东雕像与湘江风光带', 0.00, '全天开放', 28.194100, 112.961000, '["https://picsum.photos/seed/attr-12-0a/800/500","https://picsum.photos/seed/attr-12-0b/800/500"]', 4.6, 105000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 12 AND name = '橘子洲头');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '太平老街', 12, '长沙市天心区太平街', '保留最完整的老街，小吃密集', 0.00, '全天开放', 28.195800, 112.972400, '["https://picsum.photos/seed/attr-12-1a/800/500","https://picsum.photos/seed/attr-12-1b/800/500"]', 4.3, 87600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 12 AND name = '太平老街');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '湖南省博物馆', 12, '长沙市开福区东风路50号', '马王堆汉墓陈列是绝对主角', 0.00, '9:00-17:00（周一闭馆）', 28.214600, 112.993400, '["https://picsum.photos/seed/attr-12-2a/800/500","https://picsum.photos/seed/attr-12-2b/800/500"]', 4.8, 92300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 12 AND name = '湖南省博物馆');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '长沙世界之窗', 12, '长沙市开福区三一大道485号', '游乐项目多，适合带小朋友', 200.00, '9:00-21:00', 28.227600, 113.033800, '["https://picsum.photos/seed/attr-12-3a/800/500","https://picsum.photos/seed/attr-12-3b/800/500"]', 4.2, 45600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 12 AND name = '长沙世界之窗');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '超级文和友', 12, '长沙市天心区湘江中路二段36号', '复刻老长沙的商业场景，排队更值得体验', 0.00, '11:00-次日2:00', 28.193800, 112.966800, '["https://picsum.photos/seed/attr-12-4a/800/500","https://picsum.photos/seed/attr-12-4b/800/500"]', 4.3, 78200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 12 AND name = '超级文和友');

-- ---------- 厦门 (city_id=13) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '厦门大学', 13, '厦门市思明区思明南路422号', '中国最美校园之一，进校要提前预约', 0.00, '12:00-14:00,17:00后', 24.436700, 118.096800, '["https://picsum.photos/seed/attr-13-0a/800/500","https://picsum.photos/seed/attr-13-0b/800/500"]', 4.7, 118000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 13 AND name = '厦门大学');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '南普陀寺', 13, '厦门市思明区思明南路515号', '闽南佛教名刹，素饼是必买', 0.00, '4:00-18:00', 24.442100, 118.098700, '["https://picsum.photos/seed/attr-13-1a/800/500","https://picsum.photos/seed/attr-13-1b/800/500"]', 4.6, 76300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 13 AND name = '南普陀寺');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '曾厝垵', 13, '厦门市思明区曾厝垵社', '文艺渔村，民宿和小吃街混在一起', 0.00, '全天开放', 24.430200, 118.122000, '["https://picsum.photos/seed/attr-13-2a/800/500","https://picsum.photos/seed/attr-13-2b/800/500"]', 4.1, 95400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 13 AND name = '曾厝垵');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '环岛路', 13, '厦门市思明区环岛路', '海边骑行道，看日出从会展中心出发', 0.00, '全天开放', 24.447300, 118.138900, '["https://picsum.photos/seed/attr-13-3a/800/500","https://picsum.photos/seed/attr-13-3b/800/500"]', 4.7, 89300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 13 AND name = '环岛路');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '胡里山炮台', 13, '厦门市思明区曾厝垵路2号', '克虏伯大炮是镇台之宝', 25.00, '7:30-18:00', 24.434900, 118.108700, '["https://picsum.photos/seed/attr-13-4a/800/500","https://picsum.photos/seed/attr-13-4b/800/500"]', 4.4, 38700) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 13 AND name = '胡里山炮台');

-- ---------- 青岛 (city_id=14) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '栈桥', 14, '青岛市市南区太平路12号', '青岛的标志，退潮时能走到回澜阁', 0.00, '全天开放', 36.060100, 120.320300, '["https://picsum.photos/seed/attr-14-0a/800/500","https://picsum.photos/seed/attr-14-0b/800/500"]', 4.5, 103000) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 14 AND name = '栈桥');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '八大关', 14, '青岛市市南区八大关', '八条以关隘命名的路，各国建筑汇集', 0.00, '全天开放', 36.053700, 120.346900, '["https://picsum.photos/seed/attr-14-1a/800/500","https://picsum.photos/seed/attr-14-1b/800/500"]', 4.6, 81200) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 14 AND name = '八大关');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '青岛啤酒博物馆', 14, '青岛市市北区登州路56号', '原厂房改造，门票含两杯原浆', 60.00, '8:30-17:30', 36.072100, 120.360200, '["https://picsum.photos/seed/attr-14-2a/800/500","https://picsum.photos/seed/attr-14-2b/800/500"]', 4.6, 74500) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 14 AND name = '青岛啤酒博物馆');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '五四广场', 14, '青岛市市南区东海西路', '五月的风雕塑与浮山湾夜景', 0.00, '全天开放', 36.062900, 120.384500, '["https://picsum.photos/seed/attr-14-3a/800/500","https://picsum.photos/seed/attr-14-3b/800/500"]', 4.5, 66800) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 14 AND name = '五四广场');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '金沙滩', 14, '青岛市黄岛区金沙滩路', '沙质细软，夏天人多', 0.00, '全天开放', 35.964100, 120.212400, '["https://picsum.photos/seed/attr-14-4a/800/500","https://picsum.photos/seed/attr-14-4b/800/500"]', 4.4, 57300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 14 AND name = '金沙滩');

-- ---------- 昆明 (city_id=15) ----------
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '滇池', 15, '昆明市西山区滇池路', '冬天来喂海鸥，夏季看湖景', 0.00, '全天开放', 24.868700, 102.741200, '["https://picsum.photos/seed/attr-15-0a/800/500","https://picsum.photos/seed/attr-15-0b/800/500"]', 4.5, 78300) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 15 AND name = '滇池');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '云南民族村', 15, '昆明市西山区滇池路1310号', '25个少数民族村寨浓缩在一处', 90.00, '8:30-18:00', 24.956800, 102.741900, '["https://picsum.photos/seed/attr-15-1a/800/500","https://picsum.photos/seed/attr-15-1b/800/500"]', 4.4, 49600) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 15 AND name = '云南民族村');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '西山龙门', 15, '昆明市西山区西山风景区', '悬崖石刻栈道，俯瞰滇池全景', 40.00, '8:00-17:00', 24.961200, 102.702300, '["https://picsum.photos/seed/attr-15-2a/800/500","https://picsum.photos/seed/attr-15-2b/800/500"]', 4.6, 52100) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 15 AND name = '西山龙门');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '翠湖公园', 15, '昆明市五华区翠湖南路67号', '城中湖，冬天红嘴鸥会过来', 0.00, '6:30-22:00', 25.048600, 102.712300, '["https://picsum.photos/seed/attr-15-3a/800/500","https://picsum.photos/seed/attr-15-3b/800/500"]', 4.5, 63400) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 15 AND name = '翠湖公园');
INSERT INTO attraction (name, city_id, address, description, ticket_price, opening_hours, latitude, longitude, images, rating, view_count)
SELECT * FROM (SELECT '金马碧鸡坊', 15, '昆明市五华区三市街与金碧路交叉口', '昆明老城地标，夜景比白天好看', 0.00, '全天开放', 25.038900, 102.713400, '["https://picsum.photos/seed/attr-15-4a/800/500","https://picsum.photos/seed/attr-15-4b/800/500"]', 4.2, 41800) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM attraction WHERE city_id = 15 AND name = '金马碧鸡坊');

-- ---------- 景点点评（给每个景点配 2-3 条） ----------

INSERT INTO attraction_review (attraction_id, user_id, rating, content)
SELECT a.id, u.uid, u.rating, u.content
FROM attraction a
JOIN (
  SELECT 1 AS uid, 5 AS rating, '整体体验超出预期，动线规划合理，建议早点去避开人流。' AS content
  UNION ALL SELECT 2, 5, '值得专程来一趟，细节做得很扎实，拍照也很出片。'
  UNION ALL SELECT 3, 4, '风景没得说，就是节假日人比较多，建议错峰。'
  UNION ALL SELECT 4, 4, '性价比不错，配套的餐饮和卫生间都比较方便。'
  UNION ALL SELECT 5, 5, '讲解牌写得认真，逛下来能学到不少东西。'
  UNION ALL SELECT 6, 4, '环境安静，适合慢慢走，两三个小时差不多。'
  UNION ALL SELECT 7, 4, '交通方便，地铁出来走几分钟就到，指示牌清楚。'
  UNION ALL SELECT 8, 5, '第二次来了，依然觉得值得，每次都有新发现。'
  UNION ALL SELECT 9, 3, '地方不错，但门票偏贵，商业化痕迹有点重。'
  UNION ALL SELECT 10, 4, '适合带孩子来，科普性做得比较好。'
) u ON (a.id + u.uid) % 5 = 0
WHERE NOT EXISTS (
  SELECT 1 FROM attraction_review r WHERE r.attraction_id = a.id AND r.user_id = u.uid
);

-- 景点合计 80 个（新增）

-- 各城市游记与路线（多城演示数据，幂等）
-- 补充游记与路线种子数据（演示用）
-- 正文为演示文案，作者取现有演示用户


-- ---------- 北京 (city_id=1) ----------
INSERT INTO travel_note (user_id, title, content, cover_image, city_id, views_count, likes_count, comments_count, is_public)

-- 第二批点评（幂等）
-- 第二批点评：再补 1-2 条/景点，让详情页不至于只有两条
SET NAMES utf8mb4;
INSERT INTO attraction_review (attraction_id, user_id, rating, content)
SELECT a.id, u.uid, u.rating, u.content
FROM attraction a
JOIN (
  SELECT 11 AS uid, 5 AS rating, '来过好几次了，每次都能发现之前没注意的细节。' AS content
  UNION ALL SELECT 12, 4, '建议避开节假日，平时来体验好很多。'
  UNION ALL SELECT 13, 5, '值得慢慢逛，赶时间的话会错过不少东西。'
  UNION ALL SELECT 14, 4, '周边配套成熟，吃饭和停车都方便。'
  UNION ALL SELECT 15, 4, '现场比照片更好看，不虚此行。'
) u ON (a.id * 3 + u.uid) % 7 = 0
WHERE NOT EXISTS (
  SELECT 1 FROM attraction_review r WHERE r.attraction_id = a.id AND r.user_id = u.uid
);
