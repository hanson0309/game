# 任务和成就系统 API 文档

## 📋 任务系统 API

### 1. 获取玩家所有任务
```
GET /api/tasks/:playerId
```

**响应示例：**
```json
{
  "success": true,
  "data": {
    "playerId": "player123",
    "tasks": [
      {
        "taskId": "online_time_5min",
        "status": "active",
        "progress": {
          "online_time": 120
        },
        "startTime": "2025-10-23T10:00:00Z"
      }
    ],
    "lastUpdated": "2025-10-23T10:05:00Z"
  }
}
```

### 2. 更新任务进度
```
POST /api/tasks/:playerId/progress
```

**请求体：**
```json
{
  "tasks": [
    {
      "taskId": "online_time_5min",
      "status": "active",
      "progress": {
        "online_time": 300
      },
      "startTime": "2025-10-23T10:00:00Z"
    }
  ]
}
```

**响应示例：**
```json
{
  "success": true,
  "message": "任务进度已更新",
  "data": {
    "playerId": "player123",
    "modified": 1,
    "upserted": 0
  }
}
```

### 3. 领取任务奖励
```
POST /api/tasks/:playerId/claim
```

**请求体：**
```json
{
  "taskId": "online_time_5min"
}
```

**响应示例：**
```json
{
  "success": true,
  "message": "任务奖励已领取",
  "data": {
    "taskId": "online_time_5min",
    "status": "claimed"
  }
}
```

### 4. 激活任务
```
POST /api/tasks/:playerId/activate
```

**请求体：**
```json
{
  "taskId": "online_time_5min",
  "taskData": {
    "status": "active",
    "progress": {},
    "startTime": "2025-10-23T10:00:00Z"
  }
}
```

### 5. 刷新日常/周常任务
```
POST /api/tasks/:playerId/refresh
```

**请求体：**
```json
{
  "taskType": "daily"
}
```

## 🏆 成就系统 API

### 1. 获取玩家所有成就
```
GET /api/achievements/:playerId
```

**响应示例：**
```json
{
  "success": true,
  "data": {
    "playerId": "player123",
    "achievements": [
      {
        "id": "first_cultivation",
        "progress": 1,
        "unlocked": true,
        "claimed": false,
        "unlockedAt": "2025-10-23T10:00:00Z"
      }
    ],
    "lastUpdated": "2025-10-23T10:05:00Z"
  }
}
```

### 2. 更新成就进度
```
POST /api/achievements/:playerId/progress
```

**请求体：**
```json
{
  "achievements": [
    {
      "id": "first_cultivation",
      "progress": 1,
      "unlocked": true,
      "claimed": false,
      "unlockedAt": "2025-10-23T10:00:00Z"
    }
  ]
}
```

### 3. 领取成就奖励
```
POST /api/achievements/:playerId/claim
```

**请求体：**
```json
{
  "achievementId": "first_cultivation"
}
```

**响应示例：**
```json
{
  "success": true,
  "message": "成就奖励已领取",
  "data": {
    "achievementId": "first_cultivation",
    "claimed": true
  }
}
```

### 4. 检查成就完成状态
```
POST /api/achievements/:playerId/check
```

**请求体：**
```json
{
  "playerStats": {
    "level": 5,
    "cultivationCount": 100
  }
}
```

## 📊 数据库集合结构

### player_tasks 集合
```json
{
  "_id": ObjectId,
  "playerId": "player123",
  "tasks": [
    {
      "taskId": "online_time_5min",
      "status": "active|completed|claimed",
      "progress": {
        "online_time": 300
      },
      "startTime": "2025-10-23T10:00:00Z",
      "activatedAt": "2025-10-23T10:00:00Z",
      "claimedAt": "2025-10-23T10:10:00Z"
    }
  ],
  "lastUpdated": "2025-10-23T10:05:00Z"
}
```

### player_achievements 集合
```json
{
  "_id": ObjectId,
  "playerId": "player123",
  "achievements": [
    {
      "id": "first_cultivation",
      "progress": 1,
      "unlocked": true,
      "claimed": false,
      "unlockedAt": "2025-10-23T10:00:00Z",
      "claimedAt": null
    }
  ],
  "lastUpdated": "2025-10-23T10:05:00Z"
}
```

## 🔧 使用流程

### 任务系统流程
1. 玩家登录 → 调用 `GET /api/tasks/:playerId` 获取任务数据
2. 游戏中更新进度 → 定期调用 `POST /api/tasks/:playerId/progress` 同步
3. 任务完成 → 调用 `POST /api/tasks/:playerId/claim` 领取奖励
4. 每日/每周刷新 → 调用 `POST /api/tasks/:playerId/refresh` 重置任务

### 成就系统流程
1. 玩家登录 → 调用 `GET /api/achievements/:playerId` 获取成就数据
2. 游戏中更新进度 → 定期调用 `POST /api/achievements/:playerId/progress` 同步
3. 成就解锁 → 调用 `POST /api/achievements/:playerId/claim` 领取奖励

## 🚀 启动服务器

```bash
cd server
npm install
node server.js
```

服务器将在 `http://localhost:3000` 启动
