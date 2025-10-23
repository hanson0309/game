# 🌐 云同步功能部署指南

## 📋 功能说明

实现跨设备云同步功能，玩家可以：
- ✅ 使用用户名+密码注册账号
- ✅ 在任何设备上登录账号
- ✅ 游戏数据自动同步到云端
- ✅ 跨设备继续游戏进度

---

## 🚀 部署步骤

### 1. 安装依赖

```bash
cd server
npm install
```

这会自动安装 `bcryptjs` 用于密码加密。

### 2. 启动服务器

```bash
npm start
```

服务器会在 `http://localhost:3000` 启动。

### 3. 测试API

#### 注册账号
```bash
curl -X POST http://localhost:3000/api/account/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "123456",
    "playerName": "测试玩家"
  }'
```

#### 登录账号
```bash
curl -X POST http://localhost:3000/api/account/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "123456"
  }'
```

---

## 📡 API 接口文档

### 1. 注册账号

**接口**: `POST /api/account/register`

**请求参数**:
```json
{
  "username": "用户名（4-20个字符，字母数字下划线）",
  "password": "密码（6-50个字符）",
  "playerName": "游戏角色名"
}
```

**成功响应**:
```json
{
  "success": true,
  "message": "注册成功",
  "account": {
    "accountId": "账号ID",
    "username": "用户名"
  },
  "player": {
    "playerId": "玩家ID",
    "name": "角色名",
    "level": 1,
    "power": 0,
    "guildId": null
  }
}
```

### 2. 登录账号

**接口**: `POST /api/account/login`

**请求参数**:
```json
{
  "username": "用户名",
  "password": "密码"
}
```

**成功响应**:
```json
{
  "success": true,
  "message": "登录成功",
  "account": {
    "accountId": "账号ID",
    "username": "用户名"
  },
  "player": {
    "playerId": "玩家ID",
    "name": "角色名",
    "level": 当前等级,
    "power": 当前战力,
    "guildId": "工会ID或null"
  }
}
```

### 3. 修改密码

**接口**: `POST /api/account/change-password`

**请求参数**:
```json
{
  "username": "用户名",
  "oldPassword": "旧密码",
  "newPassword": "新密码"
}
```

---

## 🗄️ 数据库结构

### accounts 集合
```javascript
{
  accountId: String,      // 账号ID
  username: String,       // 用户名（唯一）
  password: String,       // 加密后的密码
  playerId: String,       // 关联的玩家ID
  createdAt: Date,        // 创建时间
  lastLoginAt: Date,      // 最后登录时间
}
```

### players 集合（新增字段）
```javascript
{
  playerId: String,       // 玩家ID
  accountId: String,      // 关联的账号ID（新增）
  name: String,           // 角色名
  level: Number,          // 等级
  power: Number,          // 战力
  guildId: String,        // 工会ID
  createdAt: Date,        // 创建时间
  lastLoginAt: Date,      // 最后登录时间
}
```

---

## 🔐 安全特性

1. **密码加密**: 使用 bcrypt 加密，不存储明文密码
2. **用户名验证**: 4-20个字符，仅限字母数字下划线
3. **密码强度**: 最少6个字符
4. **防止重复注册**: 检查用户名唯一性

---

## 🌍 部署到云端

### 方案1: Render.com（推荐，免费）

1. 注册 [Render.com](https://render.com)
2. 创建新的 Web Service
3. 连接你的 GitHub 仓库
4. 设置环境变量：
   - `MONGODB_URI`: 你的 MongoDB 连接字符串
   - `NODE_ENV`: production
5. 部署完成后会获得一个公网URL，例如：
   `https://your-app.onrender.com`

### 方案2: Railway.app（简单）

1. 注册 [Railway.app](https://railway.app)
2. 创建新项目
3. 从 GitHub 导入
4. 设置环境变量
5. 自动部署

### 方案3: Heroku（需要信用卡）

1. 注册 [Heroku](https://heroku.com)
2. 安装 Heroku CLI
3. 部署命令：
```bash
heroku create your-app-name
git push heroku main
heroku config:set MONGODB_URI=your_mongodb_uri
```

---

## 📱 客户端集成

### 1. 修改 API 地址

在 `lib/services/api_service.dart` 中：

```dart
class ApiService {
  // 开发环境
  // static const String baseUrl = 'http://localhost:3000/api';
  
  // 生产环境（替换为你的云端地址）
  static const String baseUrl = 'https://your-app.onrender.com/api';
  
  // ...
}
```

### 2. 添加登录注册页面

创建 `lib/screens/login_screen.dart`：
- 用户名输入框
- 密码输入框
- 登录按钮
- 注册按钮

### 3. 修改启动流程

在 `SplashScreen` 中：
1. 检查本地是否有账号信息
2. 如果有，自动登录
3. 如果没有，跳转到登录页面

---

## 🧪 测试清单

- [ ] 注册新账号
- [ ] 使用错误密码登录（应该失败）
- [ ] 使用正确密码登录（应该成功）
- [ ] 在设备A登录并游戏
- [ ] 在设备B登录同一账号
- [ ] 验证数据是否同步
- [ ] 修改密码
- [ ] 使用新密码登录

---

## 🔧 故障排查

### 问题1: 无法连接服务器
- 检查服务器是否启动
- 检查 API 地址是否正确
- 检查网络连接

### 问题2: 登录失败
- 检查用户名密码是否正确
- 查看服务器日志
- 检查数据库连接

### 问题3: 数据不同步
- 确认已调用同步API
- 检查 playerId 是否正确
- 查看服务器日志

---

## 📞 支持

如有问题，请查看：
- 服务器日志: `npm start` 的输出
- 客户端日志: Flutter DevTools
- MongoDB 数据: MongoDB Compass

---

## 🎉 完成！

现在你的游戏支持云同步了！玩家可以在任何设备上登录并继续游戏。
