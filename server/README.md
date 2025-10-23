# 修仙之路游戏服务器

## 📋 简介

这是修仙之路游戏的后端服务器，使用 Node.js + Express + MongoDB Atlas 构建。

## 🚀 快速开始

### 1. 安装依赖

```bash
cd server
npm install
```

### 2. 配置环境变量

复制 `.env.example` 到 `.env`，然后修改配置：

```bash
cp .env.example .env
```

编辑 `.env` 文件，填入你的 MongoDB Atlas 连接字符串：

```env
MONGODB_URI=mongodb+srv://你的用户名:你的密码@xiuxian-cluster.xxxxx.mongodb.net/xiuxian_game?retryWrites=true&w=majority
PORT=3000
NODE_ENV=development
```

### 3. 获取 MongoDB Atlas 连接字符串

1. 登录 [MongoDB Atlas](https://cloud.mongodb.com/)
2. 进入你的集群
3. 点击 "Connect" 按钮
4. 选择 "Connect your application"
5. 复制连接字符串
6. 替换 `<username>` 和 `<password>` 为你的数据库用户名和密码

### 4. 启动服务器

```bash
npm start
```

或使用 nodemon 开发模式（自动重启）：

```bash
npm run dev
```

## 📡 API 接口

### 玩家相关

- `POST /api/player/register` - 注册/登录玩家
- `GET /api/player/:playerId` - 获取玩家信息
- `PUT /api/player/:playerId` - 更新玩家信息

### 工会相关

- `POST /api/guild/create` - 创建工会
- `GET /api/guild/search` - 搜索工会
- `GET /api/guild/:guildId` - 获取工会详情
- `POST /api/guild/:guildId/join` - 加入工会
- `POST /api/guild/:guildId/leave` - 退出工会
- `POST /api/guild/:guildId/kick` - 踢出成员
- `POST /api/guild/:guildId/promote` - 任命长老
- `POST /api/guild/:guildId/demote` - 撤销长老
- `PUT /api/guild/:guildId/announcement` - 修改公告

### 工会仓库

- `POST /api/guild/:guildId/donate` - 捐献灵石
- `GET /api/guild/:guildId/treasury` - 获取仓库信息

### 工会聊天

- `POST /api/guild/:guildId/chat/send` - 发送消息
- `GET /api/guild/:guildId/chat/messages` - 获取聊天记录

### 排行榜

- `GET /api/guild/ranking` - 工会排行榜
- `GET /api/guild/:guildId/contribution-ranking` - 贡献度排行

## 🗄️ 数据库结构

### players 集合

```javascript
{
  playerId: String,      // 玩家ID (UUID)
  name: String,          // 玩家名
  deviceId: String,      // 设备ID
  level: Number,         // 等级
  power: Number,         // 战力
  guildId: String,       // 工会ID
  createdAt: Date,       // 创建时间
  lastLoginAt: Date,     // 最后登录时间
}
```

### guilds 集合

```javascript
{
  guildId: String,       // 工会ID (UUID)
  name: String,          // 工会名
  leaderId: String,      // 会长ID
  level: Number,         // 工会等级
  exp: Number,           // 工会经验
  members: [{            // 成员列表
    playerId: String,
    playerName: String,
    role: String,        // leader/elder/member
    contribution: Number,
    joinedAt: Date,
  }],
  announcement: String,  // 公告
  treasury: {            // 仓库
    spiritStones: Number,
  },
  stats: {               // 统计
    totalPower: Number,
    memberCount: Number,
  },
  chatMessages: [{       // 聊天记录
    messageId: String,
    playerId: String,
    playerName: String,
    message: String,
    timestamp: Date,
  }],
  createdAt: Date,
  updatedAt: Date,
}
```

## 🔧 开发说明

### 项目结构

```
server/
├── config/
│   └── database.js          # 数据库配置
├── controllers/
│   ├── playerController.js  # 玩家控制器
│   └── guildController.js   # 工会控制器
├── routes/
│   ├── playerRoutes.js      # 玩家路由
│   └── guildRoutes.js       # 工会路由
├── .env                     # 环境变量
├── .env.example             # 环境变量示例
├── .gitignore              # Git忽略文件
├── package.json            # 项目配置
├── server.js               # 服务器入口
└── README.md               # 说明文档
```

### 测试连接

启动服务器后，访问：

```
http://localhost:3000
```

应该看到：

```json
{
  "success": true,
  "message": "修仙之路游戏服务器运行中 🎮",
  "version": "1.0.0",
  "timestamp": "2025-10-23T00:00:00.000Z"
}
```

## 🌐 局域网访问

如果需要在手机上测试，确保：

1. 电脑和手机在同一WiFi下
2. 获取电脑的局域网IP地址（如 `172.20.10.14`）
3. 在Flutter客户端的 `api_service.dart` 中使用该IP
4. 服务器会自动监听 `0.0.0.0`，允许局域网访问

## 📝 注意事项

1. **MongoDB Atlas 白名单**: 确保在 MongoDB Atlas 中添加了你的IP地址到白名单
2. **连接字符串**: 确保 `.env` 中的连接字符串正确，包括用户名和密码
3. **数据库名称**: 确保使用 `xiuxian_game` 数据库
4. **CORS**: 服务器已配置允许所有来源（开发环境），生产环境需要限制

## 🐛 故障排除

### 无法连接到数据库

1. 检查 `.env` 中的 `MONGODB_URI` 是否正确
2. 检查 MongoDB Atlas 白名单设置
3. 检查网络连接

### 客户端无法连接

1. 检查服务器是否正常启动
2. 检查防火墙设置
3. 确认客户端使用的IP地址正确

## 📄 许可证

本项目仅供学习和交流使用。
