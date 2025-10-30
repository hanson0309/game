# 世界BOSS系统 - 功能说明

## 📋 功能概述

世界BOSS系统是一个**全地图玩家共同攻打大型BOSS**的多人协作功能。所有在线玩家可以实时看到BOSS血量变化、伤害排行榜，并根据贡献获得奖励。

## ✨ 核心特性

### 1. 实时多人协作
- 使用Socket.IO实现实时同步
- 所有玩家攻击立即广播给其他玩家
- BOSS血量实时更新
- 支持无限玩家同时参与

### 2. 伤害排行榜
- 实时显示前10名玩家
- 显示每位玩家的：
  - 总伤害
  - 攻击次数
  - 平均伤害
  - 玩家等级

### 3. 奖励系统
- **排名奖励**：
  - 第1名：2倍基础奖励
  - 第2名：1.5倍基础奖励
  - 第3名：1.3倍基础奖励
- **贡献奖励**：根据伤害占比额外获得最多50%奖励
- **物品掉落**：排名越高掉落物品越多

### 4. 预定义BOSS
- **远古神龙** (Lv.50)：100万血量
- **魔界之主** (Lv.60)：150万血量
- **不死火凤** (Lv.70)：200万血量

## 🎮 使用方法

### 玩家端
1. 点击主界面右上角**更多菜单**（三个点）
2. 选择**世界BOSS**（红色图标）
3. 进入后可以看到：
   - BOSS信息和血量
   - 伤害排行榜
   - 参与人数
4. 点击**攻击**按钮攻击BOSS
5. 可开启**自动攻击**（右上角播放按钮）

### 服务器端
服务器会自动：
- 启动时初始化世界BOSS
- BOSS被击败后30秒自动刷新新BOSS
- 保存战斗历史到数据库

## 📁 文件结构

### 前端 (Flutter/Dart)
```
lib/
├── models/
│   └── world_boss.dart              # BOSS数据模型
├── screens/
│   └── world_boss_screen.dart       # BOSS战斗界面
└── services/
    └── socket_service.dart          # Socket.IO客户端（已扩展）
```

### 后端 (Node.js)
```
server/
├── controllers/
│   └── worldBossController.js       # BOSS业务逻辑
├── routes/
│   └── worldBossRoutes.js           # BOSS API路由
└── socket/
    └── socketHandler.js             # Socket.IO事件处理（已扩展）
```

## 🔌 API接口

### REST API
- `GET /api/world-boss/current` - 获取当前BOSS状态
- `GET /api/world-boss/history` - 获取BOSS战斗历史

### Socket.IO事件

#### 客户端发送
- `join_world_boss` - 加入世界BOSS战斗
  ```javascript
  {
    playerId: string,
    playerName: string,
    level: number
  }
  ```

- `attack_world_boss` - 攻击BOSS
  ```javascript
  {
    damage: number
  }
  ```

- `leave_world_boss` - 离开战斗

#### 服务器广播
- `boss_state_update` - BOSS状态更新
  ```javascript
  {
    battle: {
      battleId: string,
      boss: { ... },
      damageRecords: [ ... ],
      isActive: boolean
    }
  }
  ```

- `player_attack_boss` - 玩家攻击通知
  ```javascript
  {
    playerId: string,
    playerName: string,
    damage: number
  }
  ```

- `boss_defeated` - BOSS被击败
  ```javascript
  {
    rewards: {
      exp: number,
      spiritStones: number,
      items: string[]
    },
    topDamagers: [ ... ]
  }
  ```

## 🗄️ 数据库集合

### world_bosses
```javascript
{
  battleId: string,           // 战斗ID
  boss: {
    bossId: string,
    name: string,
    level: number,
    maxHealth: number,
    currentHealth: number,
    attack: number,
    defense: number,
    rewards: { ... }
  },
  damageRecords: [
    {
      playerId: string,
      playerName: string,
      level: number,
      totalDamage: number,
      hitCount: number,
      lastHitTime: Date
    }
  ],
  startTime: Date,
  endTime: Date,
  isActive: boolean
}
```

## 🎨 UI特性

- **动画效果**：
  - BOSS受击震动
  - 伤害数字漂浮
  - 血量条平滑过渡
  
- **视觉反馈**：
  - 前三名玩家高亮显示
  - 金银铜奖杯图标
  - 实时伤害排名更新

## 🚀 启动说明

1. **启动服务器**：
   ```bash
   cd server
   npm install
   npm start
   ```

2. **运行Flutter应用**：
   ```bash
   flutter pub get
   flutter run
   ```

3. **生成代码**（如果修改了模型）：
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

## 🔧 配置

### 服务器配置
在 `server/.env` 中配置：
```env
MONGODB_URI=your_mongodb_connection_string
PORT=3000
```

### BOSS刷新时间
在 `worldBossController.js` 中修改：
```javascript
setTimeout(async () => {
  await spawnNewBoss();
}, 30000); // 30秒后刷新，可修改此值
```

## 🐛 调试

### 查看日志
- 前端：Flutter DevTools Console
- 后端：服务器控制台

### 常见问题

1. **Socket未连接**
   - 检查服务器是否启动
   - 确认网络连接
   - 查看Socket.IO连接日志

2. **BOSS不刷新**
   - 检查MongoDB连接
   - 查看服务器日志
   - 手动调用 `initializeWorldBoss()`

3. **伤害不同步**
   - 确认Socket.IO事件监听正常
   - 检查网络延迟
   - 查看广播日志

## 📝 扩展建议

### 可添加的功能
1. **BOSS技能系统**：定时释放技能攻击玩家
2. **复活机制**：玩家死亡后可复活继续战斗
3. **公会奖励**：同工会玩家额外奖励
4. **限时BOSS**：特定时间刷新的稀有BOSS
5. **BOSS阶段**：血量降低触发不同阶段
6. **战斗日志**：记录重要战斗事件
7. **观战模式**：允许玩家观战不参与

## 📊 性能优化

- 使用Socket.IO房间机制减少广播范围
- 伤害记录批量更新数据库
- 前端使用防抖减少请求频率
- 服务器端缓存当前BOSS状态

## 🎉 总结

世界BOSS系统为游戏增加了：
- ✅ 多人协作玩法
- ✅ 实时竞技体验
- ✅ 社交互动机制
- ✅ 长期游戏目标

祝你游戏愉快！🎮
