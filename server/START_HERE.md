# 🚀 快速启动指南

## 第一步：安装依赖

打开终端，进入 server 目录：

```bash
cd server
npm install
```

## 第二步：配置 MongoDB Atlas 连接

1. 打开 MongoDB Atlas 网站
2. 找到你的集群连接字符串
3. 编辑 `server/.env` 文件
4. 将连接字符串粘贴到 `MONGODB_URI` 中

**连接字符串格式示例：**
```
mongodb+srv://你的用户名:你的密码@xiuxian-cluster.xxxxx.mongodb.net/xiuxian_game?retryWrites=true&w=majority
```

## 第三步：启动服务器

```bash
npm start
```

看到以下信息表示启动成功：

```
🚀 ================================
🎮 修仙之路游戏服务器已启动！
🌐 本地地址: http://localhost:3000
🌐 局域网地址: http://172.20.10.14:3000
📦 环境: development
🗄️  数据库: MongoDB Atlas
🚀 ================================
```

## 第四步：测试连接

在浏览器中打开：
```
http://localhost:3000
```

应该看到服务器响应！

## 🎮 启动 Flutter 客户端

在另一个终端中，回到项目根目录：

```bash
cd ..
flutter run -d chrome
```

现在游戏应该可以连接到服务器了！

## 📝 常见问题

### 1. 无法连接到 MongoDB

**解决方法：**
- 检查 `.env` 中的连接字符串是否正确
- 确保 MongoDB Atlas 白名单中添加了你的 IP（或使用 0.0.0.0/0 允许所有IP）
- 检查用户名和密码是否正确

### 2. 客户端连接超时

**解决方法：**
- 确保服务器已启动
- 检查 `lib/services/api_service.dart` 中的 `baseUrl` 是否正确
- 如果在手机上测试，确保手机和电脑在同一WiFi下

### 3. 端口被占用

**解决方法：**
- 修改 `.env` 中的 `PORT` 为其他端口（如 3001）
- 同时修改客户端的 `baseUrl`

## 🎉 完成！

现在你的修仙之路游戏服务器已经运行起来了！
