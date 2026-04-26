# 游戏中所有 Icon 列表

## 📋 图标替换进度总结

### ✅ 已完成的工作 - 2026-04-27 更新

1. **创建了图标映射系统** (`lib/utils/game_icons.dart`)
   - 装备图标映射（武器、防具、饰品）
   - 消耗品图标映射（丹药）
   - 材料图标映射
   - 属性图标映射

2. **更新了数据模型** (`lib/models/equipment_item.dart`)
   - 添加 `iconPath` 字段支持图片路径
   - 保留 `icon` 字段用于向后兼容
   - 更新 JSON 序列化/反序列化逻辑
   - ✨ `fromJson` 自动为旧数据补充 iconPath

3. **更新了 UI 组件**
   - `lib/widgets/inventory_dialog.dart` - 背包界面支持显示装备图片
   - `lib/widgets/equipment_panel.dart` - 装备面板支持显示装备图片
   - `lib/widgets/common/stat_row.dart` - 属性行支持显示属性图片
   - `lib/widgets/character_stats_panel.dart` - 角色属性面板使用属性图片
   - `lib/screens/shop_screen.dart` - 商店界面支持显示物品图片
   - ✨ 所有图片使用 `BoxFit.contain` 完整显示，不裁剪

4. **更新了商店服务** (`lib/services/shop_service.dart`)
   - 所有商店物品添加 `iconPath` 配置
   - ✨ 新增布甲、皮甲到商店
   - 装备类：木剑、铁剑、布甲、皮甲、钢甲等 25 个装备
   - 消耗品类：疗伤丹、回灵丹、经验丹
   - 自动从 `GameIcons` 获取图标路径

5. **注册了资源文件** (`pubspec.yaml`)
   - assets/equipment/weapons/
   - assets/equipment/armor/
   - assets/items/consumables/
   - assets/items/materials/
   - assets/attributes/

### 🎯 图标替换状态

#### 装备类图标 (23/23 已完成)
- ✅ 木剑 - `assets/equipment/weapons/wooden_sword.png`
- ✅ 铁剑 - `assets/equipment/weapons/Iron_sword.png`
- ✅ 钢刀 - `assets/equipment/weapons/knife.png`
- ✅ 法杖 - `assets/equipment/weapons/staff.png`
- ✅ 布手套 - `assets/equipment/weapons/cloth_gloves.png`
- ✅ 铁制护手 - `assets/equipment/weapons/Iron_gloves.png`
- ✅ 布甲 - `assets/equipment/weapons/cloth_armor.png`
- ✅ 皮甲 - `assets/equipment/weapons/leather_armor.png`
- ✅ 钢甲 - `assets/equipment/weapons/iron_armor.png`
- ✅ 布帽 - `assets/equipment/weapons/shield_magic_hat.png`
- ✅ 铁盔 - `assets/equipment/weapons/shield_magic_hat.png`
- ✅ 布靴 - `assets/equipment/weapons/cloth_shoes.png`
- ✅ 疾风靴 - `assets/equipment/weapons/switf_boots.png`
- ✅ 青铜戒指 - `assets/equipment/weapons/bronze_ring.png`
- ✅ 灵力戒指 - `assets/equipment/weapons/spirit_ring.png`
- ✅ 玉石项链 - `assets/equipment/weapons/jade_necklace.png`
- ✅ 皮革腰带 - `assets/equipment/weapons/leather_belt.png`
- ✅ 力量符文 - `assets/equipment/weapons/power_gem.png`
- ✅ 红宝石 - `assets/equipment/weapons/ruby.png`
- ✅ 蓝宝石 - `assets/equipment/weapons/sapphire.png`
- ✅ 盾牌 - `assets/equipment/armor/shield.png`
- ✅ 鞋子 - `assets/equipment/armor/shoes.png`
- ✅ 护手 - `assets/equipment/armor/shoes_hand_protector.png`

#### 属性类图标 (4/4 已完成)
- ✅ 攻击力 - `assets/attributes/attack.png`
- ✅ 防御力 - `assets/attributes/defense.png`
- ✅ 生命值 - `assets/attributes/health.png`
- ✅ 法力值 - `assets/attributes/bana.png`

#### 消耗品图标 (4/4 已完成) ✅
- ✅ 疗伤丹 - `assets/items/consumables/life_potion.png`
- ✅ 回灵丹 - `assets/items/consumables/mana_potion.png`
- ✅ 经验丹 - `assets/items/consumables/advanced_potion.png`
- ✅ 造气丹 - `assets/items/consumables/qi_generating_pill.png`

#### 材料图标 (7/7 已完成) ✅
- ✅ 灵草 - `assets/items/materials/spirit_herbs.png`
- ✅ 钢材 - `assets/items/materials/steel.png`
- ✅ 铁矿 - `assets/items/materials/iron_ore.png`
- ✅ 蓝晶 - `assets/items/materials/aquamarine.png`
- ✅ 魔晶 - `assets/items/materials/magic_crystal.png`
- ✅ 血莲 - `assets/items/materials/blood_lotus.png`
- ✅ 灵芝 - `assets/items/materials/ganoderma_lucidum.png`

#### 货币图标 (1/2 已完成)
- ✅ 灵石 - `assets/items/materials/spirit_stone.png`
- ⏳ 玉珠 - 待添加图片

#### 功法/技能图标 (6/6 已完成) ✅
- ✅ 基础吐纳术 - `assets/skills/basic_cultivation.png`
- ✅ 聚气诀 - `assets/skills/qi_gathering.png`
- ✅ 灵力冲击 - `assets/skills/spirit_strike.png`
- ✅ 烈焰爆发 - `assets/skills/flame_burst.png`
- ✅ 冥想术 - `assets/skills/meditation.png`
- ✅ 金刚不坏身 - `assets/skills/iron_body.png`

### 📝 使用说明

1. **添加新图标**：在 `lib/utils/game_icons.dart` 中添加映射
2. **图片规格**：建议使用 64x64 或 128x128 PNG 格式，背景透明
3. **命名规范**：使用小写字母和下划线，如 `wooden_sword.png`
4. **自动回退**：如果图片加载失败，会自动显示默认的 Material Icons

### 🔧 技术实现

- **图标映射系统**：`GameIcons` 类提供统一的图标路径管理
- **向后兼容**：保留了 `IconData` 支持，确保旧代码正常运行
- **错误处理**：图片加载失败时自动回退到图标
- **类型安全**：使用 Dart 的类型系统确保图标路径正确

---

## 1. 装备类 Icons

### 武器
- `Icons.flash_on` - 剑/武器
  - 木剑 - 普通的木制长剑，适合初学者（攻击力 +10）
  - 铁剑 - 锋利的铁制长剑（攻击力 +25）
  - 钢刀 - 坚固的钢制刀（可制作，需要钢材x2 + 灵石x35）
  - 法杖 - 魔法武器（可制作，需要魔晶x1 + 灵石x40）
- `Icons.fitness_center` - 护腕/手套
  - 布手套 - 简单的布制手套（攻击力 +5，防御力 +3）
  - 铁制护手 - 坚固的铁制护手（攻击力 +18，防御力 +12）

### 防具
- `Icons.shield` - 盾牌/铠甲
  - 布甲 - 简单的布制护甲（防御力 +8）
  - 皮甲 - 皮革护甲（游戏中提到）
  - 钢甲 - 坚固的钢制护甲（防御力 +20）
- `Icons.auto_awesome` - 法师帽/头盔
  - 布帽 - 简单的布制帽子（防御力 +6，生命值 +20）
  - 铁盔 - 坚固的铁制头盔（防御力 +22，生命值 +60）
- `Icons.directions_run` - 战靴
  - 布靴 - 简单的布制靴子（防御力 +5）
  - 疾风靴 - 蕴含风之力的靴子（防御力 +25，闪避率 +8%）

### 饰品
- `Icons.circle` - 戒指
  - 青铜戒指 - 简单的青铜戒指（法力值 +20）
  - 灵力戒指 - 蕴含灵力的戒指（法力值 +60，修炼速度 +10%）
- 项链
  - 玉石项链 - 温润的玉石项链（防御力 +15，生命值 +40）
- 腰带
  - 皮革腰带 - 坚韧的皮革腰带（防御力 +8，生命值 +25）
- 符文/宝石
  - 力量符文 - 蕴含力量之源的神秘符文（攻击力 +45，暴击率 +8%）
  - 红宝石 - 炽热的红宝石（攻击力 +35，暴击率 +12%）
  - 蓝宝石 - 深邃的蓝宝石（防御力 +30，法力值 +70）

### 装备槽位
- `Icons.person` - 人物/空装备槽
- `Icons.add` / `Icons.add_circle` - 添加装备

## 2. 属性类 Icons

### 基础属性
- `Icons.local_fire_department` - 攻击力/火焰
- `Icons.shield` - 防御力
- `Icons.favorite` - 生命值/血量
- `Icons.auto_awesome` - 法力值/魔法
- `Icons.water_drop` - 法力/水滴

### 战斗相关
- `Icons.sports_martial_arts` - 武术/战斗
- `Icons.healing` - 治疗

## 3. 道具类 Icons

### 消耗品（丹药）
- `Icons.medication` / `Icons.local_pharmacy` - 药品
  - 疗伤丹 - 快速恢复生命值的丹药（+100 HP）
  - 回灵丹 - 快速恢复法力值的丹药（+50 MP）
  - 经验丹 - 服用后获得大量修炼经验（+500 EXP）
  - 造气丹 - 恢复灵力（游戏中提到但未完全实现）

### 材料
- `Icons.build` - 基础材料
  - 钢材 - 锻造武器防具的高级材料
  - 铁矿 - 冶炼金属的基础原材料
- `Icons.diamond` - 珍贵材料
  - 蓝晶 - 稀有水属性材料，用于炼制回灵丹
  - 魔晶 - 稀有魔法材料，用于制作法杖
- `Icons.star` - 特殊材料
  - 血莲 - 珍贵药材，用于炼制疗伤丹
  - 灵芝 - 珍贵药材
  - 灵草 - 常见药材，用于炼制经验丹
- `Icons.monetization_on` - 金币/灵石

### 其他
- `Icons.menu_book` / `Icons.book` - 书籍/功法
- `Icons.article` - 文章/卷轴
- `Icons.inventory` / `Icons.inventory_2_outlined` - 背包/物品栏
- `Icons.card_giftcard` - 礼物/奖励

## 4. 功法/技能类 Icons

### 功法（修炼类）
- `Icons.menu_book` - 功法书籍
  - basic_cultivation（基础吐纳术）- 最基础的修炼功法，提升修炼效率
    - 类型：修炼功法
    - 稀有度：普通
    - 最高等级：10
    - 效果：修炼速度 +10%，经验加成 +5%
  - qi_gathering（聚气诀）- 聚集天地灵气，大幅提升修炼速度
    - 类型：修炼功法
    - 稀有度：稀有
    - 最高等级：15
    - 效果：修炼速度 +30%，经验加成 +10%，法力恢复 +20%

### 战斗技能
- `Icons.flash_on` - 攻击技能
  - spirit_strike（灵力冲击）- 凝聚灵力进行攻击
    - 类型：战斗技能
    - 稀有度：普通
    - 最高等级：20
    - 效果：伤害倍率 1.5x，法力消耗 10
- `Icons.local_fire_department` - 火焰技能
  - flame_burst（烈焰爆发）- 释放强大的火焰攻击
    - 类型：战斗技能
    - 稀有度：史诗
    - 最高等级：25
    - 效果：伤害倍率 2.0x，燃烧伤害 10%，法力消耗 25

### 辅助技能
- `Icons.self_improvement` - 修炼/冥想
  - meditation（冥想术）- 通过冥想恢复法力值
    - 类型：辅助技能
    - 稀有度：普通
    - 最高等级：15
    - 效果：法力恢复 +50%，生命恢复 +20%
- `Icons.shield` - 防御技能
  - iron_body（金刚不坏身）- 强化身体，提升防御力
    - 类型：辅助技能
    - 稀有度：传说
    - 最高等级：30
    - 效果：防御倍率 1.3x，生命倍率 1.2x，伤害减免 5%

### 其他
- `Icons.auto_awesome` - 魔法技能
- `Icons.auto_fix_high` - 特殊技能
- `Icons.school` - 学习
- `Icons.upgrade` - 升级

## 5. 成就/任务类 Icons

- `Icons.emoji_events` - 奖杯/成就
- `Icons.task_alt` / `Icons.task` - 任务
- `Icons.check_circle` - 完成/勾选
- `Icons.stars` - 星级/评级
- `Icons.trending_up` - 进度/提升
- `Icons.diamond` - 稀有成就

## 6. 境界/等级类 Icons

- `Icons.person` - 凡人境
- `Icons.air` - 练气境
- `Icons.circle` - 筑基境
- `Icons.child_care` - 金丹境
- `Icons.psychology` - 元婴境
- `Icons.auto_awesome` - 化神境
- `Icons.stars` - 更高境界

## 7. 公会类 Icons

- `Icons.shield` - 公会徽章
- `Icons.groups_outlined` - 公会成员
- `Icons.chat_bubble_outline` - 聊天
- `Icons.volunteer_activism` - 贡献
- `Icons.exit_to_app` - 退出公会
- `Icons.edit` - 编辑
- `Icons.settings` - 设置
- `Icons.info` - 信息

## 8. UI/导航类 Icons

### 导航
- `Icons.explore` - 探索/战斗
- `Icons.store` - 商店
- `Icons.backpack` - 背包
- `Icons.whatshot` - 热门/火焰
- `Icons.my_location` - 定位

### 操作
- `Icons.arrow_back` - 返回
- `Icons.arrow_forward_ios` - 前进
- `Icons.arrow_upward` / `Icons.arrow_downward` - 上升/下降
- `Icons.keyboard_arrow_left` / `Icons.keyboard_arrow_right` - 左右箭头
- `Icons.chevron_right` - 右箭头
- `Icons.send` - 发送
- `Icons.search` - 搜索
- `Icons.refresh` - 刷新

### 状态
- `Icons.check_circle` - 成功
- `Icons.error` / `Icons.error_outline` - 错误
- `Icons.info` - 信息
- `Icons.warning` - 警告
- `Icons.help` - 帮助

### 设置
- `Icons.settings` - 设置
- `Icons.volume_up` / `Icons.volume_down` - 音量
- `Icons.music_note` - 音乐
- `Icons.gamepad` - 游戏
- `Icons.logout` - 登出
- `Icons.visibility` / `Icons.visibility_off` - 显示/隐藏密码

### 其他
- `Icons.lock` / `Icons.lock_outline` - 锁定
- `Icons.cloud_sync` - 云同步
- `Icons.file_download` / `Icons.file_upload` - 下载/上传
- `Icons.system_update` - 系统更新
- `Icons.wifi` - 网络
- `Icons.play_arrow` - 播放

## 9. 商店类 Icons

### 商店分类
- `Icons.store` - 综合商店
  - 杂货铺 - 售卖各种基础物品的商店
    - 商品：木剑、疗伤丹、回灵丹、基础吐纳术、布靴、布手套、布帽、皮革腰带、青铜戒指
- `Icons.shield` - 兵器坊
  - 兵器坊 - 专门售卖武器装备的商店（需要等级 2）
    - 商品：木剑、铁剑、钢甲、铁制护手、铁盔、玉石项链、疾风靴、灵力戒指
- `Icons.book` - 功法阁
  - 功法阁 - 收藏各种功法秘籍的地方（需要等级 3）
    - 商品：基础吐纳术、高级剑术（待实现）
- `Icons.local_pharmacy` - 丹药房
  - 丹药房 - 售卖各种丹药的商店
    - 商品：疗伤丹、回灵丹、经验丹
- `Icons.star` - 奇珍阁
  - 奇珍阁 - 售卖稀有物品的神秘商店（需要等级 8）
    - 商品：幸运符、高级剑术、力量符文、红宝石、蓝宝石

### 货币类型
- `Icons.diamond` - 灵石（主要货币）
- `Icons.monetization_on` - 玉珠（高级货币）
- `Icons.volunteer_activism` - 贡献点

### 稀有度颜色
- 普通（白色/灰色）- 基础物品
- 不凡（绿色）- 进阶物品
- 稀有（蓝色）- 稀有物品
- 史诗（紫色）- 史诗物品
- 传说（橙色）- 传说物品
- 神话（红色）- 神话物品

## 10. 测试/调试类 Icons

- `Icons.animation` - 动画测试
- `Icons.person` - 人物测试
- `Icons.bug_report` - 调试/错误

---

## 建议的图片替换方案

### 优先级 1（核心游戏元素）
1. **装备类** - 需要替换的装备图标
   - 武器：
     - ✅ 木剑 - `assets/equipment/weapons/wooden_sword.png`
     - ✅ 铁剑 - `assets/equipment/weapons/Iron_sword.png`
     - ✅ 钢刀 - `assets/equipment/weapons/knife.png`
     - ✅ 法杖 - `assets/equipment/weapons/staff.png`
     - ✅ 布手套 - `assets/equipment/weapons/cloth_gloves.png`
     - ✅ 铁制护手 - `assets/equipment/weapons/Iron_gloves.png`
   - 防具：
     - ✅ 布甲 - `assets/equipment/weapons/cloth_armor.png`
     - ✅ 皮甲 - `assets/equipment/weapons/leather_armor.png`
     - ✅ 钢甲 - `assets/equipment/weapons/iron_armor.png`
     - ✅ 布帽 - `assets/equipment/weapons/shield_magic_hat.png`
     - ✅ 铁盔 - `assets/equipment/weapons/shield_magic_hat.png`
     - ✅ 布靴 - `assets/equipment/weapons/cloth_shoes.png`
     - ✅ 疾风靴 - `assets/equipment/weapons/switf_boots.png`
   - 饰品：
     - ✅ 青铜戒指 - `assets/equipment/weapons/bronze_ring.png`
     - ✅ 灵力戒指 - `assets/equipment/weapons/spirit_ring.png`
     - ✅ 玉石项链 - `assets/equipment/weapons/jade_necklace.png`
     - ✅ 皮革腰带 - `assets/equipment/weapons/leather_belt.png`
   - 特殊：
     - ✅ 力量符文 - `assets/equipment/weapons/power_gem.png`
     - ✅ 红宝石 - `assets/equipment/weapons/ruby.png`
     - ✅ 蓝宝石 - `assets/equipment/weapons/sapphire.png`
2. **属性类** - 攻击、防御、生命、法力图标
   - ✅ 攻击力 - `assets/attributes/attack.png`
   - ✅ 防御力 - `assets/attributes/defense.png`
   - ✅ 生命值 - `assets/attributes/health.png`
   - ✅ 法力值 - `assets/attributes/bana.png`
3. **道具类** - 需要替换的道具图标
   - 丹药：
     - ✅ 疗伤丹 - `assets/items/consumables/life_potion.png`
     - ✅ 回灵丹 - `assets/items/consumables/mana_potion.png`
     - ✅ 经验丹 - `assets/items/consumables/advanced_potion.png`
     - 造气丹 - 待添加
   - 材料：
     - ✅ 灵草 - `assets/items/materials/spirit_herbs.png`
     - ✅ 钢材 - `assets/items/materials/steel.png`
     - ✅ 铁矿 - `assets/items/materials/iron_ore.png`
     - ✅ 蓝晶 - `assets/items/materials/aquamarine.png`
     - ✅ 魔晶 - `assets/items/materials/magic_crystal.png`
     - ✅ 血莲 - `assets/items/materials/blood_lotus.png`
     - ✅ 灵芝 - `assets/items/materials/ganoderma_lucidum.png`
   - 货币：灵石、玉珠 - 待添加

### 优先级 2（游戏功能）
4. **功法/技能** - 各种技能图标
   - 修炼功法：基础吐纳术、聚气诀
   - 战斗技能：灵力冲击、烈焰爆发
   - 辅助技能：冥想术、金刚不坏身
5. **境界等级** - 不同境界的图标
   - 凡人境、练气境、筑基境、金丹境、元婴境、化神境
6. **商店分类** - 各个商店的图标
   - 杂货铺、兵器坊、功法阁、丹药房、奇珍阁

### 优先级 3（UI元素）
7. **成就/任务** - 奖杯、任务图标
8. **公会** - 公会相关图标
9. **导航/操作** - 可以保留系统图标

## 图片规格建议

- **装备/道具图标**: 64x64 或 128x128 PNG
- **技能图标**: 64x64 或 128x128 PNG
- **UI图标**: 32x32 或 64x64 PNG
- **背景透明**: 使用 PNG 格式
- **风格统一**: 建议使用修仙/古风主题

## 制作配方总结

### 丹药制作
- 经验丹：灵草 x2 + 灵石 x10
- 疗伤丹：血莲 x1 + 灵石 x15
- 回灵丹：蓝晶 x1 + 灵石 x12

### 武器制作
- 铁剑：铁矿 x3 + 灵石 x20
- 钢刀：钢材 x2 + 灵石 x35
- 法杖：魔晶 x1 + 灵石 x40
