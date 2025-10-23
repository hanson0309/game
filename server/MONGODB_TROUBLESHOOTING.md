# MongoDB Atlas 连接故障排查

## ❌ 错误：bad auth : authentication failed

### 🔍 问题原因

1. **用户名或密码错误**
2. **数据库用户未创建**
3. **IP 白名单未配置**
4. **连接字符串格式错误**

## ✅ 解决步骤

### 1. 检查 MongoDB Atlas 用户

登录 [MongoDB Atlas](https://cloud.mongodb.com/)：

1. 选择你的项目
2. 点击左侧 **Database Access**
3. 检查是否有用户 `xiuxian_admin`
4. 如果没有，点击 **Add New Database User** 创建

**创建用户设置：**
- Authentication Method: Password
- Username: `xiuxian_admin`
- Password: `hanson040309`（或你自己的密码）
- Database User Privileges: **Atlas admin** 或 **Read and write to any database**

### 2. 配置 IP 白名单

在 MongoDB Atlas 中：

1. 点击左侧 **Network Access**
2. 点击 **Add IP Address**
3. 选择 **Allow Access from Anywhere** (0.0.0.0/0)
   - 或添加 Render 的 IP 地址
4. 点击 **Confirm**

### 3. 更新连接字符串

确保 `.env` 文件中的连接字符串格式正确：

```env
MONGODB_URI=mongodb+srv://用户名:密码@集群地址/数据库名?参数
```

**正确示例：**
```env
MONGODB_URI=mongodb+srv://xiuxian_admin:hanson040309@xiuxian-cluster.fiyqng2.mongodb.net/xiuxian_game?retryWrites=true&w=majority&appName=xiuxian-cluster
```

**注意事项：**
- ✅ 包含数据库名 `/xiuxian_game`
- ✅ 密码中的特殊字符需要 URL 编码
- ✅ 使用 `mongodb+srv://` 协议

### 4. 密码特殊字符处理

如果密码包含特殊字符，需要 URL 编码：

| 字符 | 编码 |
|------|------|
| @ | %40 |
| : | %3A |
| / | %2F |
| ? | %3F |
| # | %23 |
| [ | %5B |
| ] | %5D |
| & | %26 |

**示例：**
- 原密码：`pass@word`
- 编码后：`pass%40word`

### 5. 测试连接

#### 方法1：使用测试脚本

```bash
cd server
node test-connection.js
```

#### 方法2：使用 MongoDB Compass

1. 下载 [MongoDB Compass](https://www.mongodb.com/products/compass)
2. 粘贴连接字符串
3. 点击 Connect
4. 如果连接成功，说明配置正确

### 6. 在 Render 上配置环境变量

如果部署在 Render：

1. 进入 Render Dashboard
2. 选择你的服务
3. 点击 **Environment**
4. 添加环境变量：
   - Key: `MONGODB_URI`
   - Value: 你的完整连接字符串
5. 点击 **Save Changes**
6. 服务会自动重启

## 🔧 常见问题

### Q1: 用户创建了但还是认证失败？
**A:** 等待1-2分钟，MongoDB Atlas 需要时间同步用户权限。

### Q2: IP 白名单配置了还是连接不上？
**A:** 确保选择了 "Allow Access from Anywhere" (0.0.0.0/0)。

### Q3: 连接字符串复制错了？
**A:** 从 MongoDB Atlas 重新获取：
1. 点击 **Connect**
2. 选择 **Connect your application**
3. 复制连接字符串
4. 替换 `<password>` 为实际密码
5. 添加数据库名 `/xiuxian_game`

### Q4: 本地可以连接，Render 上不行？
**A:** 检查 Render 的环境变量是否正确配置。

## 📝 快速修复清单

- [ ] MongoDB Atlas 用户已创建
- [ ] 用户名和密码正确
- [ ] IP 白名单已配置 (0.0.0.0/0)
- [ ] 连接字符串包含数据库名
- [ ] 密码特殊字符已编码
- [ ] `.env` 文件已更新
- [ ] Render 环境变量已配置
- [ ] 等待1-2分钟让配置生效

## 🚀 验证连接

更新配置后，重启服务器：

```bash
cd server
node server.js
```

如果看到：
```
✅ MongoDB Atlas 连接成功！
📦 数据库名称: xiuxian_game
```

说明连接成功！

---

**需要帮助？** 检查 MongoDB Atlas 的 [官方文档](https://www.mongodb.com/docs/atlas/)
