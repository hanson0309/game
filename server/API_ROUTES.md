# 🌐 API 路由文档

## 基础地址
```
http://localhost:3000
```

## 📋 完整 API 列表

### 玩家相关 (`/api/player`)

| 方法 | 路径 | 完整URL | 说明 |
|------|------|---------|------|
| POST | `/register` | `http://localhost:3000/api/player/register` | 注册/登录玩家 |
| GET | `/:playerId` | `http://localhost:3000/api/player/{playerId}` | 获取玩家信息 |
| PUT | `/:playerId` | `http://localhost:3000/api/player/{playerId}` | 更新玩家信息 |

### 工会相关 (`/api/guild`)

| 方法 | 路径 | 完整URL | 说明 |
|------|------|---------|------|
| POST | `/create` | `http://localhost:3000/api/guild/create` | 创建工会 |
| GET | `/search` | `http://localhost:3000/api/guild/search` | 搜索工会 |
| GET | `/ranking` | `http://localhost:3000/api/guild/ranking` | 工会排行榜 |
| GET | `/:guildId` | `http://localhost:3000/api/guild/{guildId}` | 获取工会详情 |
| POST | `/:guildId/join` | `http://localhost:3000/api/guild/{guildId}/join` | 加入工会 |
| POST | `/:guildId/leave` | `http://localhost:3000/api/guild/{guildId}/leave` | 退出工会 |
| POST | `/:guildId/kick` | `http://localhost:3000/api/guild/{guildId}/kick` | 踢出成员 |
| POST | `/:guildId/promote` | `http://localhost:3000/api/guild/{guildId}/promote` | 任命长老 |
| POST | `/:guildId/demote` | `http://localhost:3000/api/guild/{guildId}/demote` | 撤销长老 |
| PUT | `/:guildId/announcement` | `http://localhost:3000/api/guild/{guildId}/announcement` | 修改公告 |
| POST | `/:guildId/donate` | `http://localhost:3000/api/guild/{guildId}/donate` | 捐献灵石 |
| GET | `/:guildId/treasury` | `http://localhost:3000/api/guild/{guildId}/treasury` | 获取仓库 |
| POST | `/:guildId/chat/send` | `http://localhost:3000/api/guild/{guildId}/chat/send` | 发送消息 |
| GET | `/:guildId/chat/messages` | `http://localhost:3000/api/guild/{guildId}/chat/messages` | 获取聊天记录 |
| GET | `/:guildId/contribution-ranking` | `http://localhost:3000/api/guild/{guildId}/contribution-ranking` | 贡献度排行 |

## 🧪 测试 API

### 1. 测试服务器健康检查

```bash
curl http://localhost:3000
```

**预期响应：**
```json
{
  "success": true,
  "message": "修仙之路游戏服务器运行中 🎮",
  "version": "1.0.0",
  "timestamp": "2025-10-23T01:00:00.000Z",
  "endpoints": {
    "player": "/api/player",
    "guild": "/api/guild"
  }
}
```

### 2. 测试玩家注册

```bash
curl -X POST http://localhost:3000/api/player/register \
  -H "Content-Type: application/json" \
  -d '{"name":"测试玩家","deviceId":"test_device_123"}'
```

**预期响应：**
```json
{
  "success": true,
  "message": "注册成功",
  "player": {
    "playerId": "xxx-xxx-xxx",
    "name": "测试玩家",
    "level": 1,
    "power": 0,
    "guildId": null
  }
}
```

## 📝 客户端配置

确保 `lib/services/api_service.dart` 中的 `baseUrl` 设置正确：

```dart
static const String baseUrl = 'http://localhost:3000';
```

## ✅ 路由验证

所有路由已验证匹配：
- ✅ 服务器路由配置正确
- ✅ 客户端API调用路径正确
- ✅ CORS 已配置允许所有来源
- ✅ JSON 解析中间件已配置
