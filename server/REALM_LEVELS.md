# 修为等级系统

## 📊 修为等级对照表

| 等级 | 境界名称 | 说明 |
|------|---------|------|
| 0 | 凡人 | 初始境界 |
| 1 | 练气期 | 开始修炼 |
| 2 | 筑基期 | 筑基修行 |
| 3 | 金丹期 | 凝结金丹 |
| 4 | 元婴期 | 元婴出窍 |
| 5 | 化神期 | 化神通天 |
| 6 | 炼虚期 | 炼虚合道 |
| 7 | 合体期 | 合体大成 |
| 8 | 大乘期 | 大乘境界 |
| 9 | 渡劫期 | 渡劫飞升 |
| 10 | 真仙 | 仙人境界 |
| 11 | 金仙 | 金仙大能 |
| 12 | 大罗金仙 | 大罗境界 |
| 13 | 准圣 | 准圣之境 |
| 14 | 圣人 | 圣人之道 |

## 💾 数据存储

### 客户端
- 定义在 `lib/services/api_service.dart`
- 常量数组：`ApiService.realmLevels`

### 服务器端
- 玩家数据包含两个字段：
  - `realm`: String - 境界名称（如"练气期"）
  - `realmLevel`: Number - 境界数值（如 1）

## 🔄 转换逻辑

### 境界名称 → 数值
```dart
int _realmToLevel(String realm) {
  final index = realmLevels.indexOf(realm);
  return index >= 0 ? index : 0;
}
```

### 使用场景
1. **排行榜排序** - 使用 `realmLevel` 数值进行排序
2. **境界比较** - 比较玩家修为高低
3. **数据统计** - 统计各境界玩家数量
4. **显示** - 使用 `realm` 字符串显示给玩家

## 📝 API 字段

### 玩家注册/更新
```json
{
  "name": "玩家名",
  "level": 10,
  "realm": "练气期",
  "realmLevel": 1,
  "power": 1000
}
```

### 排行榜排序
```javascript
// 按修为等级排序
players.sort((a, b) => b.realmLevel - a.realmLevel);

// 如果修为相同，按战力排序
players.sort((a, b) => {
  if (a.realmLevel !== b.realmLevel) {
    return b.realmLevel - a.realmLevel;
  }
  return b.power - a.power;
});
```

## 🎯 优势

1. **性能优化** - 数值比较比字符串比较快
2. **排序方便** - 直接用数值排序
3. **扩展性好** - 添加新境界只需在数组末尾添加
4. **兼容性强** - 保留境界名称，方便显示和调试
