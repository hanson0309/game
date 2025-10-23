# 任务和成就系统云端集成完成

## ✅ 已完成的工作

### 🔧 后端 API（Server）

#### 1. **创建的文件**
- `server/routes/taskRoutes.js` - 任务路由
- `server/routes/achievementRoutes.js` - 成就路由
- `server/controllers/taskController.js` - 任务控制器
- `server/controllers/achievementController.js` - 成就控制器
- `server/TASK_ACHIEVEMENT_API.md` - API 文档

#### 2. **修改的文件**
- `server/server.js` - 注册新路由

#### 3. **API 端点**

**任务系统：**
- `GET /api/tasks/:playerId` - 获取玩家任务
- `POST /api/tasks/:playerId/progress` - 更新任务进度
- `POST /api/tasks/:playerId/claim` - 领取任务奖励
- `POST /api/tasks/:playerId/activate` - 激活任务
- `POST /api/tasks/:playerId/refresh` - 刷新日常/周常任务

**成就系统：**
- `GET /api/achievements/:playerId` - 获取玩家成就
- `POST /api/achievements/:playerId/progress` - 更新成就进度
- `POST /api/achievements/:playerId/claim` - 领取成就奖励
- `POST /api/achievements/:playerId/check` - 检查成就完成状态

### 📱 前端 API 集成（Flutter）

#### 修改的文件
- `lib/services/api_service.dart` - 添加任务和成就 API 方法

#### 新增方法
```dart
// 任务系统
- getPlayerTasks(playerId)
- updateTaskProgress(playerId, tasks)
- claimTaskReward(playerId, taskId)

// 成就系统
- getPlayerAchievements(playerId)
- updateAchievementProgress(playerId, achievements)
- claimAchievementReward(playerId, achievementId)
```

## 🚀 云端地址

**生产环境：** `https://immortal-cultivation-game-zjwa.onrender.com`

## 📊 数据库集合

### player_tasks
```json
{
  "playerId": "玩家ID",
  "tasks": [
    {
      "taskId": "任务ID",
      "status": "active|completed|claimed",
      "progress": { "条件类型": 进度值 },
      "startTime": "开始时间",
      "activatedAt": "激活时间",
      "claimedAt": "领取时间"
    }
  ],
  "lastUpdated": "最后更新时间"
}
```

### player_achievements
```json
{
  "playerId": "玩家ID",
  "achievements": [
    {
      "id": "成就ID",
      "progress": 进度值,
      "unlocked": true/false,
      "claimed": true/false,
      "unlockedAt": "解锁时间",
      "claimedAt": "领取时间"
    }
  ],
  "lastUpdated": "最后更新时间"
}
```

## 📝 下一步需要做的

### 1. 修改 TaskService（任务服务）

需要在 `lib/services/task_service.dart` 中添加：

```dart
final ApiService _apiService = ApiService();

// 加载任务时从云端获取
Future<void> loadTasksFromCloud(String playerId) async {
  final data = await _apiService.getPlayerTasks(playerId);
  if (data != null && data['tasks'] != null) {
    // 解析并更新本地任务数据
    _playerTasks = parseTasksFromCloud(data['tasks']);
    notifyListeners();
  }
}

// 保存任务时同步到云端
Future<void> syncTasksToCloud(String playerId) async {
  final tasksData = _playerTasks.map((task) => task.toJson()).toList();
  await _apiService.updateTaskProgress(playerId, tasksData);
}

// 领取奖励时同步到云端
Future<void> claimRewardAndSync(String playerId, String taskId) async {
  // 本地领取
  claimReward(taskId);
  // 云端同步
  await _apiService.claimTaskReward(playerId, taskId);
}
```

### 2. 修改 AchievementService（成就服务）

需要在 `lib/services/achievement_service.dart` 中添加：

```dart
final ApiService _apiService = ApiService();

// 加载成就时从云端获取
Future<void> loadAchievementsFromCloud(String playerId) async {
  final data = await _apiService.getPlayerAchievements(playerId);
  if (data != null && data['achievements'] != null) {
    // 解析并更新本地成就数据
    _playerAchievements = parseAchievementsFromCloud(data['achievements']);
    notifyListeners();
  }
}

// 保存成就时同步到云端
Future<void> syncAchievementsToCloud(String playerId) async {
  final achievementsData = _playerAchievements.map((a) => a.toJson()).toList();
  await _apiService.updateAchievementProgress(playerId, achievementsData);
}

// 领取奖励时同步到云端
Future<void> claimRewardAndSync(String playerId, String achievementId) async {
  // 本地领取
  claimReward(achievementId);
  // 云端同步
  await _apiService.claimAchievementReward(playerId, achievementId);
}
```

### 3. 在 GameProvider 中集成

在玩家登录/注册时：
```dart
// 登录成功后
final playerId = await ApiService().getCloudPlayerId();
if (playerId != null) {
  // 加载任务
  await _taskService?.loadTasksFromCloud(playerId);
  // 加载成就
  await _achievementService?.loadAchievementsFromCloud(playerId);
}
```

定期同步（例如每30秒）：
```dart
Timer.periodic(Duration(seconds: 30), (timer) async {
  final playerId = await ApiService().getCloudPlayerId();
  if (playerId != null) {
    await _taskService?.syncTasksToCloud(playerId);
    await _achievementService?.syncAchievementsToCloud(playerId);
  }
});
```

### 4. 测试流程

1. **启动云端服务器**（已在 Render 上运行）
2. **测试 API 连接**
   ```dart
   final connected = await ApiService().testConnection();
   print('服务器连接: $connected');
   ```

3. **测试任务同步**
   - 完成一个任务
   - 检查云端数据库是否更新
   - 重新登录，验证任务数据是否恢复

4. **测试成就同步**
   - 解锁一个成就
   - 检查云端数据库是否更新
   - 重新登录，验证成就数据是否恢复

## 🎯 优势

1. **数据持久化** - 任务和成就数据保存在云端，不会丢失
2. **跨设备同步** - 可以在不同设备上继续游戏进度
3. **防作弊** - 服务器端验证，防止客户端修改数据
4. **数据备份** - 云端自动备份，安全可靠

## 📚 相关文档

- API 详细文档：`server/TASK_ACHIEVEMENT_API.md`
- 服务器启动指南：`server/START_HERE.md`
- API 路由说明：`server/API_ROUTES.md`

## 🔧 故障排查

### 问题1：无法连接到服务器
- 检查网络连接
- 确认云端服务器是否运行
- 查看 `ApiService.baseUrl` 是否正确

### 问题2：数据没有同步
- 检查 `playerId` 是否正确
- 查看控制台日志
- 确认 API 调用是否成功

### 问题3：数据格式错误
- 检查 `toJson()` 方法是否正确
- 确认服务器返回的数据格式
- 查看服务器日志

---

**状态：** ✅ 后端 API 已完成，前端 API 集成已完成
**下一步：** 修改 TaskService 和 AchievementService 实现云端同步
