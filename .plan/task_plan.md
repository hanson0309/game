# 修仙游戏图标系统完善计划

## 目标
完成游戏中所有图标的替换，从 Material Icons 替换为自定义图片，提升游戏视觉体验。

## 当前状态
- ✅ 境界图标：24/24 (100%)
- ✅ 装备图标：23/23 (100%)
- ✅ 属性图标：4/4 (100%)
- ✅ 消耗品图标：4/4 (100%)
- ✅ 材料图标：8/8 (100%)
- ✅ 商店图标：5/5 (100%)
- ✅ 技能图标：6/6 (100%)
- ✅ 主界面按钮：4个已替换（药堂、铁匠铺、经验丹、测试按钮）
- ⏳ UI图标：0/24 (0%)
- ⏳ 成就图标：17个可复用，4个需新增

## 阶段规划

### Phase 1: 准备成就图标 [pending]
**目标**: 准备4个新的成就图标
**文件**: `assets/achievements/`

需要的图标：
1. `cultivation_general.png` - 修炼通用图标（用于3个修炼成就）
2. `layers_general.png` - 层数通用图标（用于3个层数成就）
3. `item_usage.png` - 道具使用图标（可复用经验丹）
4. `default_achievement.png` - 通用成就图标（奖杯/勋章）

**输出**: 4个图标文件

---

### Phase 2: 集成成就图标到代码 [pending]
**目标**: 更新代码使用新的成就图标
**依赖**: Phase 1

任务：
1. 更新 `pubspec.yaml` 添加 `assets/achievements/` 路径
2. 在 `game_icons.dart` 中添加成就图标映射
3. 更新 `achievement.dart` 中的 `iconPath` 使用新路径
4. 测试成就界面显示

**输出**: 成就系统使用自定义图标

---

### Phase 3: 准备UI图标（菜单+导航） [pending]
**目标**: 准备11个UI图标
**文件**: `assets/ui/menu/` 和 `assets/ui/navigation/`

菜单图标（5个）：
1. `task.png` - 任务
2. `achievement.png` - 成就
3. `world_boss.png` - 世界Boss
4. `settings.png` - 设置
5. `cloud_test.png` - 云端测试

导航图标（6个）：
1. `cultivation.png` - 修炼
2. `character.png` - 人物
3. `technique.png` - 功法
4. `guild.png` - 工会
5. `shop.png` - 商店
6. `cultivator.png` - 修士

**输出**: 11个图标文件

---

### Phase 4: 集成菜单和导航图标 [pending]
**目标**: 替换主界面的菜单和导航栏图标
**依赖**: Phase 3

任务：
1. 更新 `pubspec.yaml` 添加UI资源路径
2. 在 `game_icons.dart` 中添加UI图标映射
3. 找到并更新右上角菜单的代码
4. 找到并更新底部导航栏的代码
5. 测试所有菜单和导航功能

**输出**: 菜单和导航使用自定义图标

---

### Phase 5: 准备地图和工会图标 [pending]
**目标**: 准备5个图标
**文件**: `assets/ui/map/` 和 `assets/ui/guild/`

地图图标（2个）：
1. `treasure.png` - 宝箱/灵石
2. `map_marker.png` - 地图标记

工会图标（3个）：
1. `guild_badge.png` - 工会徽章（256x256）
2. `info_button.png` - 查看详情
3. `exit_button.png` - 退出工会

**输出**: 5个图标文件

---

### Phase 6: 集成地图和工会图标 [pending]
**目标**: 替换地图和工会界面的图标
**依赖**: Phase 5

任务：
1. 更新 `pubspec.yaml` 添加地图和工会资源路径
2. 在 `game_icons.dart` 中添加图标映射
3. 更新 `map_screen.dart` 中的地图图标
4. 更新 `guild_detail_screen.dart` 中的工会图标
5. 测试地图探索和工会功能

**输出**: 地图和工会使用自定义图标

---

### Phase 7: 准备Boss头像图标 [pending]
**目标**: 准备4个Boss头像
**文件**: `assets/bosses/avatars/`

Boss图标（4个，128x128）：
1. `void_refinement_boss.png` - 炼虚合道Boss
2. `ascension_boss.png` - 飞升仙界Boss
3. `nascent_soul_boss.png` - 元婴之境Boss
4. `spirit_transformation_boss.png` - 化神通玄Boss

**输出**: 4个Boss头像文件

---

### Phase 8: 集成Boss头像图标 [pending]
**目标**: 替换Boss挑战列表的头像
**依赖**: Phase 7

任务：
1. 更新 `pubspec.yaml` 添加Boss资源路径
2. 在 `game_icons.dart` 中添加Boss图标映射
3. 更新 `boss_room_screen.dart` 中的Boss头像显示
4. 测试Boss挑战界面

**输出**: Boss列表使用自定义头像

---

### Phase 9: 最终测试和优化 [pending]
**目标**: 全面测试和性能优化

任务：
1. 测试所有界面的图标显示
2. 检查图标加载性能
3. 优化过大的图片文件
4. 更新 `ICON_LIST.md` 和 `IMPLEMENTATION_SUMMARY.md`
5. 创建最终完成报告

**输出**: 完整的图标系统，所有文档更新

---

## 优先级建议

### 高优先级（立即开始）
- Phase 1-2: 成就图标（只需4个新图标，17个复用）
- Phase 3-4: 菜单和导航图标（用户最常见的界面）

### 中优先级（第二批）
- Phase 5-6: 地图和工会图标
- Phase 7-8: Boss头像图标

### 低优先级（最后）
- Phase 9: 最终测试和优化

## 关键决策点

1. **成就图标策略**: 使用通用图标 vs 每个成就独特图标
   - 决定：使用通用图标（节省时间）
   
2. **图标尺寸**: 统一尺寸 vs 按用途分类
   - 决定：按用途分类（小32x32，中48x48，大128x128）

3. **图标风格**: 写实 vs 扁平 vs 古风
   - 待定：需要根据现有图标风格统一

## 预计工作量

| 阶段 | 准备图标 | 编码集成 | 测试 | 总计 |
|------|---------|---------|------|------|
| Phase 1-2 | 1小时 | 30分钟 | 15分钟 | 1.75小时 |
| Phase 3-4 | 2小时 | 1小时 | 30分钟 | 3.5小时 |
| Phase 5-6 | 1小时 | 45分钟 | 20分钟 | 2小时 |
| Phase 7-8 | 1.5小时 | 30分钟 | 15分钟 | 2小时 |
| Phase 9 | - | 1小时 | 1小时 | 2小时 |
| **总计** | **5.5小时** | **3.75小时** | **2小时** | **11.25小时** |

## 风险和缓解

| 风险 | 影响 | 缓解措施 |
|------|------|---------|
| 图标风格不统一 | 中 | 先准备1-2个样例，确认风格后批量制作 |
| 图标文件过大 | 低 | 使用压缩工具优化PNG |
| 代码集成出错 | 低 | 每个阶段完成后立即测试 |
| 找不到合适的图标 | 中 | 准备备用方案（AI生成或购买图标包）|

## 下一步行动

**立即开始**: Phase 1 - 准备4个成就图标
**需要的资源**: 图标设计工具或AI图像生成工具
**预计完成时间**: 1小时

---

**创建时间**: 2026-04-27
**最后更新**: 2026-04-27
