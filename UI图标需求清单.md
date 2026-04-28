# UI图标替换需求清单

## 📋 需要添加的图标

### 1. 右上角菜单图标（5个）
**位置**：主界面右上角下拉菜单
**文件夹**：`assets/ui/menu/`

- [ ] **任务图标** - `task.png` (32x32)
- [ ] **成就图标** - `achievement.png` (32x32)
- [ ] **世界Boss图标** - `world_boss.png` (32x32)
- [ ] **设置图标** - `settings.png` (32x32)
- [ ] **云端测试图标** - `cloud_test.png` (32x32)

---

### 2. 底部导航栏图标（6个）
**位置**：主界面底部导航栏
**文件夹**：`assets/ui/navigation/`

- [ ] **修炼图标** - `cultivation.png` (48x48)
- [ ] **人物图标** - `character.png` (48x48)
- [ ] **功法图标** - `technique.png` (48x48)
- [ ] **工会图标** - `guild.png` (48x48)
- [ ] **商店图标** - `shop.png` (48x48)
- [ ] **修士图标** - `cultivator.png` (48x48)

---

### 3. 地图相关图标（2个）
**位置**：地图探索界面
**文件夹**：`assets/ui/map/`

- [ ] **灵石/宝箱图标** - `treasure.png` (64x64)
- [ ] **地图标记图标** - `map_marker.png` (32x32)

---

### 4. 工会界面图标（3个）
**位置**：工会详情界面
**文件夹**：`assets/ui/guild/`

- [ ] **工会徽章** - `guild_badge.png` (256x256)
- [ ] **查看详情按钮图标** - `info_button.png` (32x32)
- [ ] **退出工会按钮图标** - `exit_button.png` (32x32)

---

### 5. Boss头像图标（4个）
**位置**：Boss挑战列表
**文件夹**：`assets/bosses/avatars/`

- [ ] **炼虚合道Boss** - `void_refinement_boss.png` (128x128)
- [ ] **飞升仙界Boss** - `ascension_boss.png` (128x128)
- [ ] **元婴之境Boss** - `nascent_soul_boss.png` (128x128)
- [ ] **化神通玄Boss** - `spirit_transformation_boss.png` (128x128)

---

### 6. 成就图标（仅需4个新图标）
**位置**：成就界面
**文件夹**：`assets/achievements/`

#### 需要新增的图标：
- [ ] **修炼通用图标** - `cultivation_general.png` (128x128)
  - 用于：勤修苦练、修炼达人、修炼大师
  
- [ ] **层数通用图标** - `layers_general.png` (128x128)
  - 用于：十层之境、五十层修为、百层修为
  
- [ ] **道具使用图标** - `item_usage.png` (128x128)
  - 用于：道具使用者、道具大师
  - 可复用：`assets/items/consumables/advanced_potion.png`
  
- [ ] **通用成就图标** - `default_achievement.png` (128x128)
  - 奖杯/勋章图标，用于备用

#### 可复用现有图标的成就（17个）：
- ✅ 境界成就（7个）→ 使用 `assets/realms/` 中的境界图标
- ✅ 功法成就（3个）→ 使用 `assets/skills/` 中的技能图标
- ✅ 装备成就（3个）→ 使用 `assets/equipment/` 中的装备图标
- ✅ 灵石成就（3个）→ 使用 `assets/items/materials/spirit_stone.png`
- ✅ 商店成就（2个）→ 使用 `assets/shop/grocery_story.png`

---

## 📊 统计

### 必须新增的图标
- **菜单图标**：5个
- **导航图标**：6个
- **地图图标**：2个
- **工会图标**：3个
- **Boss图标**：4个
- **成就图标**：4个（其余17个复用现有）

**总计**：24个新图标

### 可复用的图标
- **成就系统**：17个成就可复用现有图标（63%）

---

## 📁 完整文件夹结构

```
assets/
├── ui/
│   ├── menu/
│   │   ├── task.png
│   │   ├── achievement.png
│   │   ├── world_boss.png
│   │   ├── settings.png
│   │   └── cloud_test.png
│   ├── navigation/
│   │   ├── cultivation.png
│   │   ├── character.png
│   │   ├── technique.png
│   │   ├── guild.png
│   │   ├── shop.png
│   │   └── cultivator.png
│   ├── map/
│   │   ├── treasure.png
│   │   └── map_marker.png
│   └── guild/
│       ├── guild_badge.png
│       ├── info_button.png
│       └── exit_button.png
├── bosses/
│   └── avatars/
│       ├── void_refinement_boss.png
│       ├── ascension_boss.png
│       ├── nascent_soul_boss.png
│       └── spirit_transformation_boss.png
└── achievements/
    ├── cultivation_general.png
    ├── layers_general.png
    ├── item_usage.png
    └── default_achievement.png
```

---

## 🎨 设计建议

### 风格要求
- 统一的修仙/古风主题
- 清晰易识别
- 适配深色背景
- PNG格式，透明背景

### 尺寸规范
- **小图标**（按钮）：32x32
- **中图标**（导航/菜单）：48x48
- **大图标**（Boss/徽章/成就）：128x128 或 256x256

---

**创建日期**：2026-04-27  
**状态**：待添加图标  
**总需求**：24个新图标 + 17个复用现有图标
