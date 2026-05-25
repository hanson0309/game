# Complete Game Translation Design

**Date:** 2026-05-25  
**Status:** Approved  
**Goal:** Translate all Chinese text in the immortal cultivation game to English, achieving 100% bilingual coverage

---

## Executive Summary

This design provides a comprehensive plan to translate all ~200+ hardcoded Chinese strings in the game to English using the existing AppLocalizations (ARB) system. The work is organized into 5 phases over an estimated 9-14 hours, covering enemies, achievements, skills, realms, and UI strings.

**Key Decisions:**
- Use Pure ARB Expansion approach (extend existing l10n system)
- Implement extension methods for model localization
- Organize translations by category in ARB files
- Maintain backward compatibility with existing code
- Phase implementation for incremental delivery

---

## Current State Analysis

### Translation Coverage

**✅ Already Localized (1000+ keys):**
- All UI strings in screens (settings, login, register, etc.)
- Main game interface elements
- Dialog messages and notifications
- Button labels and tooltips
- Achievement system UI
- Guild system UI
- Shop system UI

**⚠️ Needs Translation (~200+ strings):**
- **Enemies:** 30+ names + descriptions (60 keys)
- **Achievements:** 50+ names + descriptions (100 keys)
- **Skills/Techniques:** 10+ names + descriptions (20 keys)
- **Cultivation Realms:** Already have keys, but need verification
- **UI Strings:** ~10-15 hardcoded strings in screens
- **Miscellaneous:** Equipment, materials, tasks

### Current Localization System

**Infrastructure:**
- `lib/l10n/app_zh.arb` - Chinese translations (template)
- `lib/l10n/app_en.arb` - English translations
- `lib/l10n/app_localizations.dart` - Generated interface
- `l10n.yaml` - Configuration (template: app_zh.arb)

**Utilities:**
- `lib/utils/item_localizer.dart` - Equipment/material localization
- `lib/utils/realm_localizer.dart` - Realm name localization
- `lib/utils/model_localizations.dart` - Model extension methods

**Pattern:**
```dart
final l10n = AppLocalizations.of(context)!;
Text(l10n.some_translation_key)
```

---

## Architecture Design

### Core Principle

Extend the existing AppLocalizations system to cover all game content, eliminating all hardcoded Chinese strings through a consistent, maintainable pattern.

### Translation Key Naming Convention

```
{category}_{item_id}         // For names
{category}_{item_id}_desc    // For descriptions

Examples:
enemy_wild_rabbit           → "Wild Rabbit" / "野兔"
enemy_wild_rabbit_desc      → "A common small animal..." / "森林中常见的小动物..."
achievement_first_breakthrough → "First Breakthrough" / "初窥门径"
skill_qi_gathering          → "Qi Gathering Art" / "聚气诀"
```

### Model Localization Pattern

**Extension Method Approach (Recommended):**

```dart
// lib/utils/model_localizations.dart

extension EnemyLocalization on Enemy {
  String getName(AppLocalizations l10n) {
    switch (id) {
      case 'wild_rabbit': return l10n.enemy_wild_rabbit;
      case 'forest_wolf': return l10n.enemy_forest_wolf;
      case 'shadow_cat': return l10n.enemy_shadow_cat;
      // ... all 30+ enemies
      default: 
        debugPrint('⚠️ Missing translation for enemy: $id');
        return id; // Fallback to ID
    }
  }
  
  String getDescription(AppLocalizations l10n) {
    switch (id) {
      case 'wild_rabbit': return l10n.enemy_wild_rabbit_desc;
      case 'forest_wolf': return l10n.enemy_forest_wolf_desc;
      // ... all descriptions
      default: return '';
    }
  }
}

// Similar extensions for Achievement, Skill, Technique
```

**Benefits:**
- Clean separation: models stay data-focused
- Type-safe: compile-time checking
- Extensible: easy to add new entities
- Consistent: same pattern across all models

### UI Usage Pattern

**Before:**
```dart
Text(enemy.name) // Hardcoded Chinese
```

**After:**
```dart
final l10n = AppLocalizations.of(context)!;
Text(enemy.getName(l10n)) // Localized
```

---

## ARB File Organization

### Structure

Organize keys by category with clear section headers:

```json
{
  "@@locale": "en",
  
  // ============================================
  // ENEMIES (30+ entries)
  // ============================================
  "enemy_wild_rabbit": "Wild Rabbit",
  "@enemy_wild_rabbit": {
    "description": "Wild Rabbit enemy name"
  },
  "enemy_wild_rabbit_desc": "A common small animal in the forest, weak but agile",
  "@enemy_wild_rabbit_desc": {
    "description": "Wild Rabbit enemy description"
  },
  
  // ============================================
  // ACHIEVEMENTS (50+ entries)
  // ============================================
  "achievement_first_breakthrough": "First Breakthrough",
  "@achievement_first_breakthrough": {
    "description": "First breakthrough achievement name"
  },
  
  // ... more categories
}
```

### Ordering Rules

- **Categorical grouping:** Enemies together, achievements together, etc.
- **Alphabetical within category:** By item ID for consistency
- **Clear section headers:** Using JSON comments for readability

---

## Implementation Phases

### Phase 1: Quick Wins - UI Strings (1-2 hours)

**Goal:** Fix all hardcoded Chinese in screen files

**Files to update:**
- `lib/screens/task_screen.dart` - Tab labels ('日常', '主线', '周常', '已完成')
- Any other screens with hardcoded strings found during grep

**New ARB keys:** ~10-15 keys

**Steps:**
1. Grep for hardcoded Chinese in screens
2. Add keys to both ARB files
3. Replace hardcoded strings with l10n calls
4. Test language switching

**Verification:**
```bash
grep -r --include="*.dart" "Text(" lib/screens/ | grep -v "l10n\."
```

---

### Phase 2: Enemies (2-3 hours)

**Goal:** Translate all enemy names and descriptions

**Work involved:**
1. Add ~60 keys to ARB files (30 names + 30 descriptions)
2. Create `EnemyLocalization` extension in `lib/utils/model_localizations.dart`
3. Update enemy display code to use `enemy.getName(l10n)`

**Files to modify:**
- `lib/l10n/app_zh.arb` - Add Chinese enemy translations
- `lib/l10n/app_en.arb` - Add English enemy translations
- `lib/utils/model_localizations.dart` - Add EnemyLocalization extension
- `lib/models/enemy.dart` - Optionally remove hardcoded name/description fields
- `lib/screens/map_screen.dart` - Update enemy display code

**Enemy Translation Examples:**
```
野兔 → Wild Rabbit
森林狼 → Forest Wolf
影猫 → Shadow Cat
巨型蜘蛛 → Giant Spider
毒蝎 → Poison Scorpion
```

**Verification:**
- Test map screen in both languages
- Verify all enemy names display correctly
- Check enemy info dialogs

---

### Phase 3: Achievements (3-4 hours)

**Goal:** Translate all achievement names and descriptions

**Work involved:**
1. Add ~100 keys to ARB files (50 names + 50 descriptions)
2. Create `AchievementLocalization` extension
3. Update achievement display code

**Files to modify:**
- `lib/l10n/app_zh.arb`
- `lib/l10n/app_en.arb`
- `lib/utils/model_localizations.dart`
- `lib/screens/achievement_screen.dart`
- `lib/models/achievement.dart`

**Achievement Translation Examples:**
```
初窥门径 → First Steps / Entering the Path
筑基修士 → Foundation Builder
金丹大道 → Golden Core Ascension
百战精英 → Battle Veteran
装备大师 → Equipment Master
```

**Verification:**
- Test achievement screen in both languages
- Verify achievement notifications
- Check achievement progress displays

---

### Phase 4: Skills & Techniques (2-3 hours)

**Goal:** Translate all skill/technique names and descriptions

**Work involved:**
1. Add ~20 keys to ARB files (10 names + 10 descriptions)
2. Create `SkillLocalization` and `TechniqueLocalization` extensions
3. Update technique display code

**Files to modify:**
- `lib/l10n/app_zh.arb`
- `lib/l10n/app_en.arb`
- `lib/utils/model_localizations.dart`
- `lib/screens/technique_screen.dart`
- `lib/models/skill.dart`
- `lib/models/technique.dart`

**Skill Translation Examples:**
```
基础吐纳术 → Basic Breathing Technique
聚气诀 → Qi Gathering Art
灵力冲击 → Spirit Impact
烈焰爆发 → Flame Burst
冥想术 → Meditation Art
```

**Verification:**
- Test technique screen in both languages
- Verify skill descriptions
- Check technique learning dialogs

---

### Phase 5: Cleanup & Polish (1-2 hours)

**Goal:** Handle remaining edge cases and verify completeness

**Work involved:**
1. Search for any remaining Chinese strings
2. Update any missed UI elements
3. Test language switching across all screens
4. Verify all translations are contextually appropriate
5. Fix any layout issues caused by longer English text

**Verification checklist:**
- [ ] Run grep for Chinese characters
- [ ] Test all major screens in both languages
- [ ] Verify no text overflow issues
- [ ] Check all dialogs and tooltips
- [ ] Test language switching multiple times
- [ ] Verify save/load still works
- [ ] Check achievement triggers still work
- [ ] Verify equipment system still functions

**Final grep check:**
```bash
# Should return 0 results (except comments)
grep -r --include="*.dart" -P "[一-鿿]" lib/ | grep -v "^\s*//"
```

---

## Translation Content Guidelines

### Tone & Style

**Cultivation Terms:**
- Use established xianxia/wuxia terminology
- 练气期 → "Qi Refining" (not "Qi Training")
- 筑基期 → "Foundation Establishment"
- 金丹期 → "Golden Core"
- 元婴期 → "Nascent Soul"

**Enemy Names:**
- Keep fantasy game feel
- Descriptive and clear
- 野兔 → "Wild Rabbit" (simple, clear)
- 森林狼 → "Forest Wolf"
- 影猫 → "Shadow Cat" (evocative)

**Achievement Names:**
- Inspirational and achievement-focused
- Active voice preferred
- Clear indication of what was accomplished

**Skill Descriptions:**
- Clear and concise
- Focus on what the skill does
- Use active voice
- Keep consistent terminology

### Terminology Glossary

| Chinese | English | Usage |
|---------|---------|-------|
| 灵石 | Spirit Stones | Currency |
| 修炼 | Cultivation | Core mechanic |
| 突破 | Breakthrough | Realm advancement |
| 功法 | Technique/Skill | Learnable abilities |
| 境界 | Realm | Cultivation stage |
| 灵力 | Spiritual Energy/Qi | Mana equivalent |
| 法力 | Mana | Magic power |
| 妖兽 | Demon Beast | Enemy type |
| 层 | Layer | Realm subdivision |
| 级 | Level | Character level |

### Context-Aware Translations

Some terms need different translations based on context:

**层 (layer/floor):**
- Realms: "Layer" (练气期第三层 → "Qi Refining Layer 3")
- Buildings: "Floor" (第三层 → "3rd Floor")

**级 (level/grade):**
- Character: "Level" (等级5 → "Level 5")
- Quality: "Grade" (品级 → "Grade")

### Length Considerations

English text is typically 20-30% longer than Chinese:

**Solutions:**
- Test all UI with English text
- Use shorter alternatives in tight spaces
- Adjust UI layouts if needed
- Consider abbreviations for compact displays

**Examples:**
- "Foundation Establishment" → "Foundation" (in tight UI)
- "Cultivation Points" → "CP" (in compact displays)

---

## Technical Implementation Details

### Model Class Changes

**Option A: Remove hardcoded fields (Recommended)**
```dart
// Before
class Enemy {
  final String id;
  final String name;        // Remove
  final String description; // Remove
  final int level;
}

// After
class Enemy {
  final String id;
  final int level;
  // name and description accessed via extension
}
```

**Option B: Keep fields for backward compatibility**
```dart
class Enemy {
  final String id;
  final String name;        // Keep but deprecated
  final String description; // Keep but deprecated
  final int level;
}
```

**Recommendation:** Use Option A for cleaner code, but Option B if backward compatibility with saved game data is critical.

### Handling Missing Translations

**Fallback strategy:**
```dart
String getName(AppLocalizations l10n) {
  switch (id) {
    case 'wild_rabbit': return l10n.enemy_wild_rabbit;
    // ... all cases
    default: 
      debugPrint('⚠️ Missing translation for enemy: $id');
      return id; // Show ID as fallback
  }
}
```

**Benefits:**
- Graceful degradation
- Easy to spot missing translations during testing
- App doesn't crash on missing keys

### Simplifying Existing Localizers

**Current `ItemLocalizer` has redundant switch cases:**
```dart
// Before - duplicates Chinese strings
case '木剑':
case 'wooden_sword':
  return l10n.equipment_wooden_sword;
```

**After - only ID needed:**
```dart
// Simplified - only ID
case 'wooden_sword':
  return l10n.equipment_wooden_sword;
```

**Apply to:**
- `lib/utils/item_localizer.dart`
- `lib/utils/realm_localizer.dart`

---

## Testing Strategy

### Automated Verification

**Find untranslated Chinese:**
```bash
# Search for Chinese characters in Dart files (excluding comments)
grep -r --include="*.dart" -P "[一-鿿]" lib/ | grep -v "^\s*//"

# Check for missing l10n usage in UI files
grep -r --include="*.dart" "Text(" lib/screens/ | grep -v "l10n\."
```

**Run after each phase to verify completeness**

### Manual Testing Checklist

Test each screen in both languages:

- [ ] Login/Register screens
- [ ] Main game screen (cultivation chamber)
- [ ] Character info screen
- [ ] Equipment/Inventory screens
- [ ] Shop screen (all tabs)
- [ ] Technique screen
- [ ] Achievement screen
- [ ] Task screen
- [ ] Guild screen
- [ ] Boss room screen
- [ ] Map screen
- [ ] Settings screen

**For each screen verify:**
1. All text displays in selected language
2. No Chinese characters when English is selected
3. No layout issues (text overflow, wrapping)
4. Buttons and labels are readable
5. Tooltips and dialogs are translated

### Language Switching Test

1. Start app in Chinese
2. Navigate to several screens
3. Switch to English in settings
4. Verify all screens update correctly
5. Switch back to Chinese
6. Verify everything returns to Chinese

### Edge Cases

**Test these scenarios:**
- Missing translations (fallback to ID works?)
- Special characters in English (apostrophes, etc.)
- Long text (fits in UI?)
- Empty states (translated?)
- Error messages (translated?)

### Regression Testing

**After all phases complete:**

**Functional tests:**
- Can still save/load game?
- Do achievements still trigger?
- Does equipment still work?
- Do enemies still spawn correctly?

**Data integrity:**
- Old save files still load?
- Player data not corrupted?
- Achievement progress preserved?

---

## Maintenance & Future Considerations

### Adding New Content

**When adding new enemies/achievements/skills:**

**Process:**
1. Add entity to model with unique ID
2. Add translation keys to both ARB files
3. Add case to extension method
4. Run `flutter gen-l10n` to regenerate
5. Test in both languages

**Checklist template:**
- [ ] Chinese translation added to app_zh.arb
- [ ] English translation added to app_en.arb
- [ ] Extension method updated
- [ ] Localization regenerated
- [ ] Tested in both languages

### Documentation

**Create:** `docs/TRANSLATION_GUIDE.md`

**Contents:**
- How the localization system works
- Where to add new translations
- Naming conventions for keys
- Terminology glossary
- Common pitfalls to avoid
- Testing checklist

### Scalability

**Current approach scales well:**
- Extension methods are O(1) lookups
- ARB files can handle thousands of keys
- Generated code is optimized by Flutter

**If adding more languages:**
- Same pattern works for any number of languages
- Just add `app_ja.arb`, `app_ko.arb`, etc.
- No code changes needed

**If ARB files become too large (5000+ keys):**
- Consider splitting by feature
- Flutter supports multiple ARB files

### Monitoring Translation Coverage

**Periodic checks:**
```bash
# Count translation keys
grep -c "^  \"[^@]" lib/l10n/app_en.arb

# Find TODO placeholders
grep -r "TODO" lib/l10n/*.arb

# Find untranslated Chinese
grep -r --include="*.dart" -P "[一-鿿]" lib/ | grep -v "^\s*//" | wc -l
```

**Goal:** Zero Chinese characters in code (except comments)

---

## Success Criteria

**Definition of Done:**

1. **Zero hardcoded Chinese strings** in user-facing code
2. **All screens** display correctly in both languages
3. **Language switching** works seamlessly
4. **No layout issues** with English text
5. **All tests pass** (functional and regression)
6. **Documentation complete** (translation guide)
7. **Code review passed** (quality and consistency)

**Metrics:**
- Translation coverage: 100%
- Grep for Chinese: 0 results (excluding comments)
- Manual testing: All screens pass
- User feedback: Positive on English quality

---

## Risks & Mitigation

### Risk 1: English Text Too Long

**Impact:** UI layout breaks, text overflows

**Mitigation:**
- Test all UI with English early
- Use shorter alternatives where needed
- Adjust layouts proactively
- Have fallback abbreviations ready

### Risk 2: Translation Quality Issues

**Impact:** Poor user experience, confusing terminology

**Mitigation:**
- Use established xianxia terminology
- Create and follow glossary
- Review all translations for consistency
- Get feedback from English-speaking players

### Risk 3: Breaking Existing Functionality

**Impact:** Save files don't load, features break

**Mitigation:**
- Thorough regression testing
- Keep backward compatibility option
- Test with existing save files
- Incremental rollout by phase

### Risk 4: Maintenance Burden

**Impact:** Hard to add new content, translations get out of sync

**Mitigation:**
- Clear documentation
- Consistent patterns
- Automated verification scripts
- Checklist for new content

---

## Timeline Estimate

**Total: 9-14 hours**

- Phase 1 (UI Strings): 1-2 hours
- Phase 2 (Enemies): 2-3 hours
- Phase 3 (Achievements): 3-4 hours
- Phase 4 (Skills): 2-3 hours
- Phase 5 (Cleanup): 1-2 hours

**Can be done incrementally over multiple sessions**

---

## Next Steps

After design approval:

1. **Create implementation plan** using writing-plans skill
2. **Set up task tracking** for each phase
3. **Begin Phase 1** (quick wins)
4. **Iterate through phases** with testing between each
5. **Final verification** and documentation
6. **Code review** and merge

---

## Appendix: File Inventory

### Files Requiring Translation Work

**High Priority (Hardcoded Chinese):**
1. `lib/models/cultivation_realm.dart` - 24 realms
2. `lib/models/achievement.dart` - 50+ achievements
3. `lib/models/enemy.dart` - 30+ enemies
4. `lib/models/skill.dart` - 10+ skills
5. `lib/screens/task_screen.dart` - Tab labels

**Medium Priority (Localizer maintenance):**
1. `lib/utils/realm_localizer.dart` - 24 switch cases
2. `lib/utils/item_localizer.dart` - 50+ switch cases
3. `lib/utils/model_localizations.dart` - Extension methods

**Low Priority (Already localized):**
- All screen files using AppLocalizations
- All UI strings in main game screens

### ARB Files

- `lib/l10n/app_zh.arb` - Chinese translations (template)
- `lib/l10n/app_en.arb` - English translations
- `lib/l10n/app_localizations.dart` - Generated (auto)
- `lib/l10n/app_localizations_zh.dart` - Generated (auto)
- `lib/l10n/app_localizations_en.dart` - Generated (auto)

---

**End of Design Document**
