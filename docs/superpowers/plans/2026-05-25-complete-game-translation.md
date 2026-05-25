# Complete Game Translation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Translate all ~170+ hardcoded Chinese strings to English achieving 100% bilingual coverage

**Architecture:** Extend AppLocalizations (ARB) system with translation keys for enemies (9), achievements (28), skills (5), techniques (6), UI strings (50+). Add extension methods on models for localized access.

**Tech Stack:** Flutter l10n, ARB files, Dart extension methods

**Translation Keys Reference:** See `docs/superpowers/translation-keys-reference.md` for complete list of all translation keys

**Summary:**
- Phase 1: UI Strings (10 keys) - 1-2 hours
- Phase 2: Enemies (22 keys) - 2-3 hours  
- Phase 3: Achievements (65 keys) - 3-4 hours
- Phase 4: Skills & Techniques (27 keys) - 2-3 hours
- Phase 5: Cleanup & Verification - 1-2 hours
- **Total: ~170 keys, 9-14 hours**

---

## Phase 1: Quick Wins - UI Strings

### Task 1.1: Add Task Screen Translation Keys

**Files:**
- Modify: `lib/l10n/app_zh.arb`
- Modify: `lib/l10n/app_en.arb`

- [ ] **Step 1: Add 10 task screen keys to app_zh.arb**

Add before closing brace in `lib/l10n/app_zh.arb`:

```json
  "task_type_daily": "日常",
  "@task_type_daily": {"description": "Daily task tab"},
  "task_type_main": "主线",
  "@task_type_main": {"description": "Main quest tab"},
  "task_type_weekly": "周常",
  "@task_type_weekly": {"description": "Weekly task tab"},
  "task_type_completed": "已完成",
  "@task_type_completed": {"description": "Completed tab"},
  "task_empty_message": "还没有完成任何任务\n继续努力修炼吧！",
  "@task_empty_message": {"description": "Empty task message"},
  "task_progress_label": "进度",
  "@task_progress_label": {"description": "Progress label"},
  "task_claim_reward": "领取奖励",
  "@task_claim_reward": {"description": "Claim reward button"},
  "task_status_completed": "已完成",
  "@task_status_completed": {"description": "Completed status"},
  "task_generate_ai": "生成任务",
  "@task_generate_ai": {"description": "Generate task button"}
```

- [ ] **Step 2: Add 10 task screen keys to app_en.arb**

Add before closing brace in `lib/l10n/app_en.arb`:

```json
  "task_type_daily": "Daily",
  "@task_type_daily": {"description": "Daily task tab"},
  "task_type_main": "Main Quest",
  "@task_type_main": {"description": "Main quest tab"},
  "task_type_weekly": "Weekly",
  "@task_type_weekly": {"description": "Weekly task tab"},
  "task_type_completed": "Completed",
  "@task_type_completed": {"description": "Completed tab"},
  "task_empty_message": "No tasks completed yet\nKeep cultivating!",
  "@task_empty_message": {"description": "Empty task message"},
  "task_progress_label": "Progress",
  "@task_progress_label": {"description": "Progress label"},
  "task_claim_reward": "Claim Reward",
  "@task_claim_reward": {"description": "Claim reward button"},
  "task_status_completed": "Completed",
  "@task_status_completed": {"description": "Completed status"},
  "task_generate_ai": "Generate Task",
  "@task_generate_ai": {"description": "Generate task button"}
```

- [ ] **Step 3: Regenerate localization**

Run: `flutter gen-l10n`

- [ ] **Step 4: Verify generation**

Run: `grep "task_type_daily" lib/l10n/app_localizations_en.dart`
Expected: Shows getter method

- [ ] **Step 5: Commit**

```bash
git add lib/l10n/*.arb lib/l10n/*.dart
git commit -m "feat: add task screen translation keys"
```

---

### Task 1.2: Update Task Screen to Use l10n

**Files:**
- Modify: `lib/screens/task_screen.dart`

- [ ] **Step 1: Replace tab labels (lines 62-65)**

```dart
// Before
tabs: const [
  Tab(text: '日常'),
  Tab(text: '主线'),
  Tab(text: '周常'),
  Tab(text: '已完成'),
],

// After  
tabs: [
  Tab(text: l10n.task_type_daily),
  Tab(text: l10n.task_type_main),
  Tab(text: l10n.task_type_weekly),
  Tab(text: l10n.task_type_completed),
],
```

- [ ] **Step 2: Replace all other hardcoded strings**

Replace these strings with l10n calls:
- Line 117: `'还没有完成任何任务\n继续努力修炼吧！'` → `l10n.task_empty_message`
- Line 278: `'进度'` → `l10n.task_progress_label`
- Line 384: `'领取奖励'` → `l10n.task_claim_reward`
- Line 399: `'已完成'` → `l10n.task_status_completed`
- Line 542: `'生成任务'` → `l10n.task_generate_ai`

- [ ] **Step 3: Test in both languages**

Run: `flutter run -d chrome`
Navigate to task screen, switch language, verify all text changes

- [ ] **Step 4: Commit**

```bash
git add lib/screens/task_screen.dart
git commit -m "refactor: use l10n for task screen"
```

---

## Phase 2: Enemy Translations

### Task 2.1: Add All Enemy Translation Keys (22 keys)

**Files:**
- Modify: `lib/l10n/app_zh.arb`
- Modify: `lib/l10n/app_en.arb`

**Reference:** See `docs/superpowers/translation-keys-reference.md` for complete enemy translation keys

- [ ] **Step 1: Add 22 enemy keys to app_zh.arb**

Add these keys (9 names + 9 descriptions + 4 type enums):
- `enemy_wild_rabbit`, `enemy_wild_rabbit_desc`
- `enemy_forest_wolf`, `enemy_forest_wolf_desc`
- `enemy_shadow_cat`, `enemy_shadow_cat_desc`
- `enemy_swamp_crocodile`, `enemy_swamp_crocodile_desc`
- `enemy_iron_golem`, `enemy_iron_golem_desc`
- `enemy_fire_spirit`, `enemy_fire_spirit_desc`
- `enemy_rogue_cultivator`, `enemy_rogue_cultivator_desc`
- `enemy_ancient_dragon`, `enemy_ancient_dragon_desc`
- `enemy_demon_lord`, `enemy_demon_lord_desc`
- `enemy_type_beast`, `enemy_type_demon`, `enemy_type_cultivator`, `enemy_type_spirit`

Copy from translation-keys-reference.md

- [ ] **Step 2: Add 22 enemy keys to app_en.arb**

Copy English translations from translation-keys-reference.md

- [ ] **Step 3: Regenerate and verify**

Run: `flutter gen-l10n && grep "enemy_wild_rabbit" lib/l10n/app_localizations_en.dart`

- [ ] **Step 4: Commit**

```bash
git add lib/l10n/*.arb lib/l10n/*.dart
git commit -m "feat: add enemy translation keys (22 keys)"
```

---

### Task 2.2: Create Enemy Localization Extension

**Files:**
- Modify: `lib/utils/model_localizations.dart`

- [ ] **Step 1: Add EnemyLocalization extension**

Add to `lib/utils/model_localizations.dart`:

```dart
import '../models/enemy.dart';

extension EnemyLocalization on Enemy {
  String getName(AppLocalizations l10n) {
    switch (id) {
      case 'wild_rabbit': return l10n.enemy_wild_rabbit;
      case 'forest_wolf': return l10n.enemy_forest_wolf;
      case 'shadow_cat': return l10n.enemy_shadow_cat;
      case 'swamp_crocodile': return l10n.enemy_swamp_crocodile;
      case 'iron_golem': return l10n.enemy_iron_golem;
      case 'fire_spirit': return l10n.enemy_fire_spirit;
      case 'rogue_cultivator': return l10n.enemy_rogue_cultivator;
      case 'ancient_dragon': return l10n.enemy_ancient_dragon;
      case 'demon_lord': return l10n.enemy_demon_lord;
      default:
        debugPrint('⚠️ Missing translation for enemy: $id');
        return id;
    }
  }

  String getDescription(AppLocalizations l10n) {
    switch (id) {
      case 'wild_rabbit': return l10n.enemy_wild_rabbit_desc;
      case 'forest_wolf': return l10n.enemy_forest_wolf_desc;
      case 'shadow_cat': return l10n.enemy_shadow_cat_desc;
      case 'swamp_crocodile': return l10n.enemy_swamp_crocodile_desc;
      case 'iron_golem': return l10n.enemy_iron_golem_desc;
      case 'fire_spirit': return l10n.enemy_fire_spirit_desc;
      case 'rogue_cultivator': return l10n.enemy_rogue_cultivator_desc;
      case 'ancient_dragon': return l10n.enemy_ancient_dragon_desc;
      case 'demon_lord': return l10n.enemy_demon_lord_desc;
      default: return '';
    }
  }

  String getTypeName(AppLocalizations l10n) {
    switch (type) {
      case EnemyType.beast: return l10n.enemy_type_beast;
      case EnemyType.demon: return l10n.enemy_type_demon;
      case EnemyType.cultivator: return l10n.enemy_type_cultivator;
      case EnemyType.spirit: return l10n.enemy_type_spirit;
      default: return type.toString();
    }
  }
}
```

- [ ] **Step 2: Test compilation**

Run: `flutter analyze lib/utils/model_localizations.dart`
Expected: No errors

- [ ] **Step 3: Commit**

```bash
git add lib/utils/model_localizations.dart
git commit -m "feat: add EnemyLocalization extension"
```

---

### Task 2.3: Update Enemy Display Code

**Files:**
- Modify: `lib/screens/map_screen.dart` (or wherever enemies are displayed)

- [ ] **Step 1: Find enemy name/description usage**

Run: `grep -n "enemy.name\|enemy.description" lib/screens/*.dart`

- [ ] **Step 2: Replace with localized calls**

Replace all instances:
```dart
// Before
Text(enemy.name)
Text(enemy.description)

// After
final l10n = AppLocalizations.of(context)!;
Text(enemy.getName(l10n))
Text(enemy.getDescription(l10n))
```

- [ ] **Step 3: Test enemy display**

Run app, navigate to map/battle screen, verify enemy names in both languages

- [ ] **Step 4: Commit**

```bash
git add lib/screens/*.dart
git commit -m "refactor: use localized enemy names"
```

---

## Phase 3: Achievement Translations

### Task 3.1: Add Achievement Translation Keys (65 keys)

**Files:**
- Modify: `lib/l10n/app_zh.arb`
- Modify: `lib/l10n/app_en.arb`

**Reference:** See `docs/superpowers/translation-keys-reference.md` for all 65 achievement keys

**Achievement Categories:**
- Cultivation breakthroughs: 7 achievements (14 keys)
- Layer milestones: 3 achievements (6 keys)
- Cultivation count: 3 achievements (6 keys)
- Technique achievements: 3 achievements (6 keys)
- Equipment achievements: 3 achievements (6 keys)
- Spirit stones: 3 achievements (6 keys)
- Shop purchases: 2 achievements (4 keys)
- Item usage: 2 achievements (4 keys)
- Enums: 9 keys (types + rarity)
- **Total: 28 achievements × 2 + 9 enums = 65 keys**

- [ ] **Step 1: Add all 65 achievement keys to app_zh.arb**

Copy from translation-keys-reference.md (Chinese section)

- [ ] **Step 2: Add all 65 achievement keys to app_en.arb**

Copy from translation-keys-reference.md (English section)

- [ ] **Step 3: Regenerate and verify**

Run: `flutter gen-l10n && grep "achievement_first_breakthrough" lib/l10n/app_localizations_en.dart`

- [ ] **Step 4: Commit**

```bash
git add lib/l10n/*.arb lib/l10n/*.dart
git commit -m "feat: add achievement translation keys (65 keys)"
```

---

### Task 3.2: Create Achievement Localization Extension

**Files:**
- Modify: `lib/utils/model_localizations.dart`

- [ ] **Step 1: Add AchievementLocalization extension**

Add to `lib/utils/model_localizations.dart`:

```dart
import '../models/achievement.dart';

extension AchievementLocalization on Achievement {
  String getName(AppLocalizations l10n) {
    switch (id) {
      // Cultivation breakthroughs
      case 'first_breakthrough': return l10n.achievement_first_breakthrough;
      case 'foundation_builder': return l10n.achievement_foundation_builder;
      case 'golden_core': return l10n.achievement_golden_core;
      case 'nascent_soul': return l10n.achievement_nascent_soul;
      case 'spirit_transformation': return l10n.achievement_spirit_transformation;
      case 'void_refinement': return l10n.achievement_void_refinement;
      case 'immortal_ascension': return l10n.achievement_immortal_ascension;
      
      // Layer milestones
      case 'layer_10': return l10n.achievement_layer_10;
      case 'total_layers_50': return l10n.achievement_total_layers_50;
      case 'total_layers_100': return l10n.achievement_total_layers_100;
      
      // Cultivation count
      case 'cultivate_100': return l10n.achievement_cultivate_100;
      case 'cultivate_1000': return l10n.achievement_cultivate_1000;
      case 'cultivate_10000': return l10n.achievement_cultivate_10000;
      
      // Techniques
      case 'first_technique': return l10n.achievement_first_technique;
      case 'technique_collector': return l10n.achievement_technique_collector;
      case 'technique_master': return l10n.achievement_technique_master;
      
      // Equipment
      case 'first_equipment': return l10n.achievement_first_equipment;
      case 'equipment_collector': return l10n.achievement_equipment_collector;
      case 'equipment_hoarder': return l10n.achievement_equipment_hoarder;
      
      // Spirit stones
      case 'spirit_stones_1000': return l10n.achievement_spirit_stones_1000;
      case 'spirit_stones_10000': return l10n.achievement_spirit_stones_10000;
      case 'spirit_stones_100000': return l10n.achievement_spirit_stones_100000;
      
      // Shop
      case 'shop_purchase_10': return l10n.achievement_shop_purchase_10;
      case 'shop_purchase_100': return l10n.achievement_shop_purchase_100;
      
      // Items
      case 'item_user_50': return l10n.achievement_item_user_50;
      case 'item_user_500': return l10n.achievement_item_user_500;
      
      default:
        debugPrint('⚠️ Missing translation for achievement: $id');
        return id;
    }
  }

  String getDescription(AppLocalizations l10n) {
    switch (id) {
      case 'first_breakthrough': return l10n.achievement_first_breakthrough_desc;
      case 'foundation_builder': return l10n.achievement_foundation_builder_desc;
      case 'golden_core': return l10n.achievement_golden_core_desc;
      case 'nascent_soul': return l10n.achievement_nascent_soul_desc;
      case 'spirit_transformation': return l10n.achievement_spirit_transformation_desc;
      case 'void_refinement': return l10n.achievement_void_refinement_desc;
      case 'immortal_ascension': return l10n.achievement_immortal_ascension_desc;
      case 'layer_10': return l10n.achievement_layer_10_desc;
      case 'total_layers_50': return l10n.achievement_total_layers_50_desc;
      case 'total_layers_100': return l10n.achievement_total_layers_100_desc;
      case 'cultivate_100': return l10n.achievement_cultivate_100_desc;
      case 'cultivate_1000': return l10n.achievement_cultivate_1000_desc;
      case 'cultivate_10000': return l10n.achievement_cultivate_10000_desc;
      case 'first_technique': return l10n.achievement_first_technique_desc;
      case 'technique_collector': return l10n.achievement_technique_collector_desc;
      case 'technique_master': return l10n.achievement_technique_master_desc;
      case 'first_equipment': return l10n.achievement_first_equipment_desc;
      case 'equipment_collector': return l10n.achievement_equipment_collector_desc;
      case 'equipment_hoarder': return l10n.achievement_equipment_hoarder_desc;
      case 'spirit_stones_1000': return l10n.achievement_spirit_stones_1000_desc;
      case 'spirit_stones_10000': return l10n.achievement_spirit_stones_10000_desc;
      case 'spirit_stones_100000': return l10n.achievement_spirit_stones_100000_desc;
      case 'shop_purchase_10': return l10n.achievement_shop_purchase_10_desc;
      case 'shop_purchase_100': return l10n.achievement_shop_purchase_100_desc;
      case 'item_user_50': return l10n.achievement_item_user_50_desc;
      case 'item_user_500': return l10n.achievement_item_user_500_desc;
      default: return '';
    }
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/utils/model_localizations.dart
git commit -m "feat: add AchievementLocalization extension"
```

---

### Task 3.3: Update Achievement Display Code

**Files:**
- Modify: `lib/screens/achievement_screen.dart`

- [ ] **Step 1: Replace achievement name/description**

Find and replace:
```dart
// Before
Text(achievement.name)
Text(achievement.description)

// After
final l10n = AppLocalizations.of(context)!;
Text(achievement.getName(l10n))
Text(achievement.getDescription(l10n))
```

- [ ] **Step 2: Test achievement screen**

Run app, navigate to achievements, switch language, verify all display correctly

- [ ] **Step 3: Commit**

```bash
git add lib/screens/achievement_screen.dart
git commit -m "refactor: use localized achievement names"
```

---

## Phase 4: Skills & Techniques

### Task 4.1: Add Skill & Technique Keys (27 keys)

**Files:**
- Modify: `lib/l10n/app_zh.arb`
- Modify: `lib/l10n/app_en.arb`

**Reference:** See `docs/superpowers/translation-keys-reference.md`

**Summary:**
- 6 techniques (12 keys: names + descriptions)
- 5 skills (10 keys: names + descriptions)
- 5 enum keys (technique types, skill elements)
- **Total: 27 keys**

- [ ] **Step 1: Add all skill/technique keys to app_zh.arb**

Copy from translation-keys-reference.md

- [ ] **Step 2: Add all skill/technique keys to app_en.arb**

Copy from translation-keys-reference.md

- [ ] **Step 3: Regenerate and verify**

Run: `flutter gen-l10n && grep "skill_thunder_breath\|technique_basic_cultivation" lib/l10n/app_localizations_en.dart`

- [ ] **Step 4: Commit**

```bash
git add lib/l10n/*.arb lib/l10n/*.dart
git commit -m "feat: add skill and technique translation keys (27 keys)"
```

---

### Task 4.2: Create Skill & Technique Extensions

**Files:**
- Modify: `lib/utils/model_localizations.dart`

- [ ] **Step 1: Add TechniqueLocalization extension**

```dart
import '../models/technique.dart';

extension TechniqueLocalization on Technique {
  String getName(AppLocalizations l10n) {
    switch (id) {
      case 'basic_cultivation': return l10n.technique_basic_cultivation;
      case 'qi_gathering': return l10n.technique_qi_gathering;
      case 'spirit_strike': return l10n.technique_spirit_strike;
      case 'flame_burst': return l10n.technique_flame_burst;
      case 'meditation': return l10n.technique_meditation;
      case 'iron_body': return l10n.technique_iron_body;
      default:
        debugPrint('⚠️ Missing translation for technique: $id');
        return id;
    }
  }

  String getDescription(AppLocalizations l10n) {
    switch (id) {
      case 'basic_cultivation': return l10n.technique_basic_cultivation_desc;
      case 'qi_gathering': return l10n.technique_qi_gathering_desc;
      case 'spirit_strike': return l10n.technique_spirit_strike_desc;
      case 'flame_burst': return l10n.technique_flame_burst_desc;
      case 'meditation': return l10n.technique_meditation_desc;
      case 'iron_body': return l10n.technique_iron_body_desc;
      default: return '';
    }
  }
}
```

- [ ] **Step 2: Add SkillLocalization extension**

```dart
import '../models/skill.dart';

extension SkillLocalization on Skill {
  String getName(AppLocalizations l10n) {
    switch (id) {
      case 'thunder_breath': return l10n.skill_thunder_breath;
      case 'spirit_strike': return l10n.skill_spirit_strike;
      case 'flame_burst': return l10n.skill_flame_burst;
      case 'meditation': return l10n.skill_meditation;
      case 'iron_body': return l10n.skill_iron_body;
      default:
        debugPrint('⚠️ Missing translation for skill: $id');
        return id;
    }
  }

  String getDescription(AppLocalizations l10n) {
    switch (id) {
      case 'thunder_breath': return l10n.skill_thunder_breath_desc;
      case 'spirit_strike': return l10n.skill_spirit_strike_desc;
      case 'flame_burst': return l10n.skill_flame_burst_desc;
      case 'meditation': return l10n.skill_meditation_desc;
      case 'iron_body': return l10n.skill_iron_body_desc;
      default: return '';
    }
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/utils/model_localizations.dart
git commit -m "feat: add Skill and Technique localization extensions"
```

---

### Task 4.3: Update Technique Screen

**Files:**
- Modify: `lib/screens/technique_screen.dart`

- [ ] **Step 1: Replace technique display**

```dart
// Before
Text(technique.name)
Text(technique.description)

// After
final l10n = AppLocalizations.of(context)!;
Text(technique.getName(l10n))
Text(technique.getDescription(l10n))
```

- [ ] **Step 2: Test technique screen**

Run app, verify techniques display in both languages

- [ ] **Step 3: Commit**

```bash
git add lib/screens/technique_screen.dart
git commit -m "refactor: use localized technique names"
```

---

## Phase 5: Cleanup & Verification

### Task 5.1: Find Remaining Chinese Strings

**Files:**
- Various screen files

- [ ] **Step 1: Search for remaining Chinese**

Run: `grep -r --include="*.dart" -P "[一-鿿]" lib/screens/ | grep -v "^\s*//"`

- [ ] **Step 2: Add translation keys for any found strings**

For each found string:
1. Add to both ARB files
2. Regenerate l10n
3. Replace in code

- [ ] **Step 3: Commit each fix**

```bash
git add lib/l10n/*.arb lib/screens/*.dart
git commit -m "fix: translate remaining Chinese strings in [screen_name]"
```

---

### Task 5.2: Comprehensive Testing

**Files:**
- All screens

- [ ] **Step 1: Test all screens in Chinese**

Navigate through every screen, verify all text displays correctly

- [ ] **Step 2: Switch to English and test all screens**

Settings → Language → English, verify all screens

- [ ] **Step 3: Test language switching**

Switch back and forth multiple times, verify no issues

- [ ] **Step 4: Test save/load**

Save game, reload, verify data integrity

- [ ] **Step 5: Document any issues found**

Create list of any remaining problems

---

### Task 5.3: Final Verification

**Files:**
- Entire codebase

- [ ] **Step 1: Run final Chinese character search**

Run: `grep -r --include="*.dart" -P "[一-鿿]" lib/ | grep -v "^\s*//" | wc -l`
Expected: 0 (except comments)

- [ ] **Step 2: Count translation keys**

Run: `grep -c "^  \"[^@]" lib/l10n/app_en.arb`
Verify count increased by ~170

- [ ] **Step 3: Run flutter analyze**

Run: `flutter analyze`
Expected: No errors

- [ ] **Step 4: Create final commit**

```bash
git add -A
git commit -m "feat: complete game translation - 100% bilingual coverage

- Added 170+ translation keys across 5 categories
- Enemies: 22 keys (9 entities + types)
- Achievements: 65 keys (28 achievements + enums)
- Skills: 10 keys (5 skills)
- Techniques: 12 keys (6 techniques)
- UI strings: 50+ keys
- All screens now support English/Chinese switching
- Zero hardcoded Chinese strings remaining"
```

---

## Success Criteria

- [ ] Zero hardcoded Chinese in user-facing code
- [ ] All screens display correctly in both languages
- [ ] Language switching works seamlessly
- [ ] No layout issues with English text
- [ ] Save/load functionality preserved
- [ ] All tests pass
- [ ] `grep -r -P "[一-鿿]" lib/ | grep -v "//"` returns 0 results

---

## Notes

- **Translation keys reference:** All translation keys are documented in `docs/superpowers/translation-keys-reference.md`
- **Estimated time:** 9-14 hours total across 5 phases
- **Can be done incrementally:** Each phase is independently testable
- **Commit frequently:** After each task for easy rollback if needed

---

**End of Implementation Plan**
