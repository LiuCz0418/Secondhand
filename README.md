# 二手商品交易平台

一个基于 Spring Boot + UniApp 开发的二手商品交易平台，支持微信小程序。

## 技术栈

- **后端**: Spring Boot 2.7.18 + Spring Data JPA + Spring Security + JWT + MySQL 8.0
- **前端**: UniApp (Vue 3) + Vite，支持编译为微信小程序
- **数据库**: MySQL 8.0

## 环境要求

- **JDK**: 11 或更高版本
- **Maven**: 3.6+（用于构建后端）
- **Node.js**: 16+（用于构建前端）
- **MySQL**: 8.0
- **微信开发者工具**（用于预览小程序）

## 快速开始

### 1. 安装环境

#### Windows 用户：

1. **安装 JDK 11+**
   - 下载地址：https://adoptium.net/
   - 安装后配置环境变量 `JAVA_HOME`

2. **安装 Maven**
   - 下载地址：https://maven.apache.org/download.cgi
   - 解压后配置环境变量 `MAVEN_HOME`

3. **安装 Node.js**
   - 下载地址：https://nodejs.org/ （推荐 LTS 版本）
   - 安装时勾选 "Add to PATH"

4. **安装 MySQL 8.0**
   - 下载地址：https://dev.mysql.com/downloads/mysql/
   - 安装时设置 root 密码为 `123456`（或修改配置文件）

5. **安装微信开发者工具**
   - 下载地址：https://developers.weixin.qq.com/miniprogram/dev/devtools/download.html

### 2. 初始化数据库

打开 MySQL 客户端（如 MySQL Workbench 或命令行），执行：

```sql
-- 创建数据库
CREATE DATABASE IF NOT EXISTS es DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 使用数据库
USE es;
```

然后导入项目中的 SQL 文件：

```bash
# 方式1：命令行导入（推荐）
mysql -u root -p es < database/schema.sql

# 方式2：使用 MySQL Workbench 等工具打开 schema.sql 文件执行

# 方式3：修复图片路径（如果外部图片加载失败）
mysql -u root -p es < database/fix_images_local.sql
```

### 3. 启动后端服务

```bash
# 进入后端目录
cd backend

# 编译并运行（使用 Maven Wrapper，无需全局安装 Maven）
./mvnw spring-boot:run

# Windows 用户使用：
mvnw.cmd spring-boot:run

# 或者使用本地 Maven（如果已安装）
mvn spring-boot:run
```

启动成功后，访问 http://localhost:8080 可以看到服务已运行。

**常见问题**：
- 如果提示 `No plugin found for prefix 'spring-boot'`，请确保在 `backend` 目录下执行命令
- 如果数据库连接失败，请检查 `application.yml` 中的数据库配置

### 4. 启动前端（微信小程序）

```bash
# 进入前端目录
cd frontend

# 安装依赖
npm install

# 编译为微信小程序
npm run dev:mp-weixin
```

编译完成后：

1. 打开**微信开发者工具**
2. 选择 "导入项目"
3. 选择 `frontend/dist/build/mp-weixin` 目录
4. 输入你的小程序 AppID（或选择测试号）
5. 点击确定，即可预览小程序

## 项目结构

```
es/
├── backend/              # 后端 Spring Boot 项目
│   ├── src/main/java/    # Java 源代码
│   ├── src/main/resources/
│   │   └── application.yml  # 配置文件
│   └── pom.xml           # Maven 配置
├── frontend/             # 前端 UniApp 项目
│   ├── src/              # 源代码
│   │   ├── pages/        # 页面
│   │   ├── api/          # API 接口
│   │   └── utils/        # 工具函数
│   └── package.json      # NPM 配置
├── database/             # 数据库文件
│   └── schema.sql        # 数据库表结构
└── README.md             # 本文件
```

## 默认账号

数据库中已预置测试账号：

| 用户名 | 密码 | 说明 |
|--------|------|------|
| test_user1 | 123456 | 测试用户1 |
| test_user2 | 123456 | 测试用户2 |

## API 接口文档

启动后端服务后，访问 Swagger UI：

```
http://localhost:8080/swagger-ui/index.html
```

## 配置说明

### 后端配置 (backend/src/main/resources/application.yml)

```yaml
# 数据库配置
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/es?useSSL=false&serverTimezone=Asia/Shanghai
    username: root
    password: 123456  # 修改为你的数据库密码

# 文件上传路径
upload:
  path: C:/Users/xzc/Desktop/wx/es/backend/uploads  # 修改为你的路径
```

### 前端配置 (frontend/src/utils/request.js)

```javascript
// API 基础地址
const BASE_URL = 'http://localhost:8080'
// 如果使用手机预览，需要改为电脑的局域网 IP，如：
// const BASE_URL = 'http://192.168.1.100:8080'
```

## 常见问题

### Q: 后端启动失败，提示数据库连接错误？
A: 请检查：
1. MySQL 服务是否已启动
2. `application.yml` 中的数据库用户名和密码是否正确
3. 数据库 `es` 是否已创建

### Q: 微信小程序无法连接后端？
A: 请检查：
1. 手机和电脑是否在同一 WiFi 下
2. 在小程序"我的"->"设置"中配置正确的服务器 IP 地址
3. 电脑防火墙是否允许 8080 端口

### Q: 真机调试时提示网络连接失败？
A: 真机调试时需要配置服务器 IP：
1. 在电脑上打开命令提示符，执行 `ipconfig` 查看本机 IP（通常是 192.168.x.x）
2. 在小程序中进入"我的"->"设置"
3. 输入电脑的 IP 地址，点击保存
4. 重新编译小程序（Ctrl+R 或点击编译按钮）
5. 确保手机和电脑连接同一个 WiFi

### Q: 图片加载失败？
A: 请检查：
1. `application.yml` 中的 `upload.path` 路径是否存在
2. 该路径是否有写入权限
3. 如果是外部图片 403 错误，执行 `mysql -u root -p es < database/fix_images_local.sql` 将图片改为本地图片

## 功能特性

- [x] 用户注册/登录
- [x] 商品发布/编辑/删除
- [x] 商品分类浏览
- [x] 商品搜索
- [x] 订单管理（创建、支付、发货、收货）
- [x] 即时通讯（买家与卖家聊天）
- [x] 商品评价
- [x] 个人中心

## 开发团队

如有问题，欢迎提交 Issue 或联系开发者。
