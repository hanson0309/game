# Comprehensive Game Translation - Phase 1 Design

**Date:** 2026-05-05  
**Status:** Approved  
**Phase:** 1 of 4 (Authentication & Core Gameplay)

## Overview

This design document outlines Phase 1 of a comprehensive translation effort to add English language support to the entire Immortal Cultivation Game. The project uses a phased approach to translate all UI text and game content while maintaining code quality and testability.

**Goal:** Translate authentication and core gameplay screens to English, establishing the foundation for subsequent phases.

**Scope:** Phase 1 covers 5 critical screens that users encounter first, ensuring a complete English experience for the initial user journey.

## Background

The game currently has a working i18n infrastructure (completed in previous tasks):
- LocaleProvider for state management
- ARB files for translations (Chinese and English)
- Settings screen with language switcher
- Generated localization code

Phase 1 builds on this foundation to translate the remaining screens.

## Translation Strategy

### Mixed Approach (Option C)

**Common terms - Full English translation:**
- UI elements: "登录" → "Login", "设置" → "Settings"
- Stats: "生命值" → "HP", "法力值" → "MP", "经验值" → "EXP"
- Actions: "修炼" → "Cultivate", "突破" → "Breakthrough"
- Buttons: "确定" → "Confirm", "取消" → "Cancel"

**Cultivation-specific terms - Descriptive English:**
- Realms: "炼气期" → "Qi Refining Stage"
- Items: "灵石" → "Spirit Stone"
- Concepts: "丹田" → "Dantian", "经脉" → "Meridian"

**Game content - Context-dependent:**
- Technique names: Mix of translation and pinyin based on cultural significance
- Item names: Translate descriptive items, keep cultural items recognizable
- Quest descriptions: Full English translation

### Rationale

This approach balances:
- **Accessibility:** English speakers can understand the game
- **Cultural authenticity:** Preserves cultivation novel terminology
- **Consistency:** Clear rules for what to translate vs. transliterate

## Phase 1 Scope

### Screens to Translate

1. **Splash Screen** (`splash_screen.dart`)
   - Loading text
   - App name/title
   - Status messages

2. **Login Screen** (`login_screen.dart`)
   - Form labels: "用户名", "密码"
   - Buttons: "登录", "注册"
   - Error messages: "请输入用户名和密码", "登录失败"
   - Success messages
   - Validation text

3. **Register Screen** (`register_screen.dart`)
   - Form labels: "用户名", "密码", "确认密码"
   - Buttons: "注册", "返回登录"
   - Validation messages
   - Error/success notifications
   - Terms and conditions text

4. **Main Game Screen** (`yinian_game_screen.dart`)
   - Bottom navigation tabs (6 tabs)
   - Cultivation button and status
   - HP/MP/EXP displays
   - Level and realm display
   - Breakthrough dialog
   - Equipment synthesis dialog
   - All floating notifications
   - Menu items

5. **Character Info Screen** (`character_info_screen.dart`)
   - Stat labels: "生命值", "法力值", "攻击力", "防御力"
   - Equipment slot labels
   - Attribute names
   - Buttons and actions
   - Status displays

### Translation Categories

**UI Elements:**
- Screen titles
- Button labels
- Tab labels
- Form field labels
- Menu items

**Messages:**
- Error messages
- Success notifications
- Validation messages
- Status updates
- Loading text

**Game Status:**
- HP/MP/EXP labels
- Level displays
- Realm names (for display only, not data)
- Stat names
- Equipment slot names

**Dialogs:**
- Dialog titles
- Dialog content
- Dialog buttons
- Confirmation messages

## Architecture

### Translation Key Organization

**Naming Convention:**
```
{screen}_{category}_{element}
```

**Examples:**
- `splash_loading_text` - "加载中..." / "Loading..."
- `login_form_username` - "用户名" / "Username"
- `login_form_password` - "密码" / "Password"
- `login_button_submit` - "登录" / "Login"
- `login_button_register` - "注册" / "Register"
- `login_error_empty_fields` - "请输入用户名和密码" / "Please enter username and password"
- `login_error_invalid_credentials` - "用户名或密码错误" / "Invalid username or password"
- `register_form_confirm_password` - "确认密码" / "Confirm Password"
- `register_error_password_mismatch` - "两次密码不一致" / "Passwords do not match"
- `main_nav_character` - "角色" / "Character"
- `main_nav_techniques` - "技能" / "Techniques"
- `main_nav_tasks` - "任务" / "Tasks"
- `main_nav_achievements` - "成就" / "Achievements"
- `main_nav_guild` - "公会" / "Guild"
- `main_nav_more` - "更多" / "More"
- `main_cultivation_button` - "修炼" / "Cultivate"
- `main_status_hp` - "生命值" / "HP"
- `main_status_mp` - "法力值" / "MP"
- `main_status_exp` - "经验值" / "EXP"
- `main_status_level` - "等级" / "Level"
- `main_breakthrough_title` - "突破境界" / "Breakthrough"
- `character_stats_attack` - "攻击力" / "Attack"
- `character_stats_defense` - "防御力" / "Defense"
- `character_equipment_weapon` - "武器" / "Weapon"
- `character_equipment_armor` - "护甲" / "Armor"

### File Structure

**Translation Files:**
- `lib/l10n/app_zh.arb` - Add ~150-200 new keys
- `lib/l10n/app_en.arb` - Add corresponding English translations
- Generated files will be updated automatically

**Screen Files to Modify:**
- `lib/screens/splash_screen.dart`
- `lib/screens/login_screen.dart`
- `lib/screens/register_screen.dart`
- `lib/screens/yinian_game_screen.dart`
- `lib/screens/character_info_screen.dart`

### Data Flow

```
User taps language in Settings
    ↓
LocaleProvider.setLocale(newLocale)
    ↓
Save to SharedPreferences
    ↓
notifyListeners()
    ↓
MaterialApp rebuilds with new locale
    ↓
All Phase 1 screens using AppLocalizations auto-update
```

**Key characteristics:**
- Instant language switching (no app restart)
- Locale persists across app restarts
- All screens update reactively
- No manual refresh needed

## Implementation Plan

### Step 1: String Extraction

**For each screen:**
1. Scan for all hardcoded Chinese text
2. Document each string with context
3. Group by category (buttons, labels, messages, etc.)
4. Identify strings with variables/placeholders

**Deliverable:** Complete list of strings to translate (~150-200 keys)

### Step 2: Create Translation Keys

**ARB file updates:**
1. Add keys to `app_zh.arb` with metadata
2. Add English translations to `app_en.arb` with metadata
3. Follow naming convention consistently
4. Include descriptions for context

**Example ARB entry:**
```json
{
  "login_form_username": "用户名",
  "@login_form_username": {
    "description": "Username label on login form"
  }
}
```

**Regenerate localization code:**
```bash
flutter gen-l10n
```

### Step 3: Update Screens

**For each screen:**
1. Import AppLocalizations
2. Get localization instance: `final l10n = AppLocalizations.of(context)!;`
3. Replace hardcoded strings with `l10n.key_name`
4. Handle dynamic strings with placeholders
5. Test in both languages

**Example transformation:**
```dart
// Before
Text('用户名')

// After
final l10n = AppLocalizations.of(context)!;
Text(l10n.login_form_username)
```

**For strings with variables:**
```dart
// ARB file
"exp_gained": "获得 {amount} 经验",
"@exp_gained": {
  "placeholders": {
    "amount": {
      "type": "int"
    }
  }
}

// Code
Text(l10n.exp_gained(expAmount))
```

### Step 4: Handle Text Overflow

English text is typically 30-50% longer than Chinese. Handle this by:

**Buttons:**
- Use `Flexible` or `FittedBox` widgets
- Adjust padding if needed
- Test all button states

**Labels:**
- Use `overflow: TextOverflow.ellipsis` for long labels
- Adjust layout spacing
- Ensure critical text is visible

**Dialogs:**
- Use `SingleChildScrollView` for long messages
- Test with longest expected text
- Adjust dialog width if needed

### Step 5: Testing

**Manual testing checklist:**
- [ ] Switch to English - verify all text translates
- [ ] Switch back to Chinese - verify all text returns
- [ ] Test all buttons and interactions
- [ ] Check for text overflow or layout issues
- [ ] Test all dialogs and notifications
- [ ] Verify no hardcoded Chinese strings remain

**Automated verification:**
```bash
# Check for remaining hardcoded Chinese
grep -n "Text('.*[一-龥]" lib/screens/splash_screen.dart
grep -n "Text('.*[一-龥]" lib/screens/login_screen.dart
grep -n "Text('.*[一-龥]" lib/screens/register_screen.dart
grep -n "Text('.*[一-龥]" lib/screens/yinian_game_screen.dart
grep -n "Text('.*[一-龥]" lib/screens/character_info_screen.dart
```

**Expected result:** No matches

**Test scenarios:**
1. Fresh install - default Chinese
2. Switch to English - all Phase 1 screens update
3. Restart app - English persists
4. Switch back to Chinese - all text returns
5. Test all user flows in both languages

## Error Handling

### Missing Translations

**Problem:** Translation key doesn't exist in ARB file  
**Behavior:** Flutter shows the key name (e.g., "login_button_submit")  
**Prevention:** Verify all keys exist in both ARB files before committing

### Locale Loading Errors

**Problem:** SharedPreferences fails to load saved locale  
**Behavior:** LocaleProvider catches error and falls back to default Chinese  
**Handling:** Already implemented in LocaleProvider with try-catch

### Text Overflow

**Problem:** English text too long for layout  
**Behavior:** Text gets cut off or causes layout issues  
**Prevention:** Test all screens with English text, adjust layouts as needed

### Dynamic Content

**Problem:** Strings with variables need special handling  
**Solution:** Use ARB placeholders with proper type definitions  
**Example:** `"exp_gained": "Gained {amount} EXP"` with `{amount}` as int placeholder

## Testing Strategy

### Manual Testing

**For each screen:**
1. Open screen in Chinese
2. Switch to English via Settings
3. Verify all text translates correctly
4. Check layout and spacing
5. Test all interactions (buttons, forms, dialogs)
6. Switch back to Chinese
7. Verify all text returns correctly

**Specific tests:**

**Login Screen:**
- Test empty field validation
- Test invalid credentials error
- Test successful login flow
- Verify all messages in both languages

**Register Screen:**
- Test password mismatch validation
- Test username taken error
- Test successful registration
- Verify all validation messages

**Main Game Screen:**
- Test all 6 navigation tabs
- Test cultivation button
- Test breakthrough dialog
- Test equipment synthesis dialog
- Verify all floating notifications

**Character Info:**
- Verify all stat labels
- Check equipment slot names
- Test attribute displays
- Verify layout with English text

### Automated Testing

**Grep verification:**
Run grep commands to find any remaining hardcoded Chinese text in Phase 1 screens.

**Unit tests:**
- LocaleProvider tests already exist and pass
- No new unit tests needed for Phase 1

**Integration tests:**
- Manual testing is sufficient for Phase 1
- Consider adding widget tests in future phases

## Deliverables

### 1. Translation Files

**Updated ARB files:**
- `lib/l10n/app_zh.arb` - ~150-200 new keys added
- `lib/l10n/app_en.arb` - Corresponding English translations
- All keys include metadata descriptions

**Generated files:**
- Localization code regenerated via `flutter gen-l10n`
- New getters available for all translation keys

### 2. Updated Screens

**5 screens fully translated:**
- Splash Screen
- Login Screen
- Register Screen
- Main Game Screen
- Character Info Screen

**All changes:**
- Hardcoded strings replaced with AppLocalizations
- Layouts adjusted for English text where needed
- Tested in both languages
- No remaining hardcoded Chinese text

### 3. Documentation

**Update i18n-guide.md:**
- Add Phase 1 completion status
- List translated screens
- Document any known issues or limitations
- Update "Current Status" section

### 4. Git Commits

**Organized commits:**
- One commit per screen for easy review
- Clear commit messages following convention
- Example: `feat: translate login screen to English`

**Commit structure:**
```
feat: add Phase 1 translation keys to ARB files
feat: translate splash screen to English
feat: translate login screen to English
feat: translate register screen to English
feat: translate main game screen to English
feat: translate character info screen to English
docs: update i18n-guide with Phase 1 completion
```

## Future Phases

### Phase 2: Gameplay Screens (Week 2)
- Techniques Screen
- Tasks Screen
- Achievements Screen
- Statistics Screen
- Map Screen
- Boss Room Screen

### Phase 3: Social & Economy (Week 3)
- Guild Screen
- Guild Detail Screen
- Guild Chat Screen
- Shop Screen
- Forge Screen

### Phase 4: Game Content Data (Week 4)
- 24 cultivation realm names
- All technique names and descriptions
- All item names and descriptions
- All enemy names
- All task/quest descriptions
- All dialogue text

## Success Criteria

Phase 1 is complete when:

1. ✅ All 5 screens have zero hardcoded Chinese strings
2. ✅ All translation keys exist in both ARB files
3. ✅ Language switching works instantly for all Phase 1 screens
4. ✅ No text overflow or layout issues in English
5. ✅ All dialogs and notifications display correctly
6. ✅ Grep verification passes (no matches)
7. ✅ Manual testing checklist complete
8. ✅ Documentation updated
9. ✅ All commits pushed and reviewed

## Risks & Mitigation

### Risk: Text Overflow in English

**Impact:** Layout breaks, text gets cut off  
**Likelihood:** Medium  
**Mitigation:** Test all screens with English text, use Flexible/FittedBox widgets, adjust layouts proactively

### Risk: Missing Translation Keys

**Impact:** Key names show instead of translated text  
**Likelihood:** Low  
**Mitigation:** Verify all keys in both ARB files before committing, use grep to find hardcoded strings

### Risk: Inconsistent Translation Style

**Impact:** Game feels unprofessional, confusing terminology  
**Likelihood:** Medium  
**Mitigation:** Follow mixed translation approach consistently, document translation decisions, review all translations before committing

### Risk: Breaking Existing Functionality

**Impact:** Screens crash or behave incorrectly  
**Likelihood:** Low  
**Mitigation:** Test thoroughly in both languages, commit screen-by-screen for easy rollback, use existing LocaleProvider (already tested)

## Conclusion

Phase 1 establishes a solid foundation for comprehensive game translation by focusing on the critical user journey screens. The phased approach allows for incremental progress, thorough testing, and early feedback while maintaining code quality and minimizing risk.

Upon completion of Phase 1, users will have a complete English experience for authentication and core gameplay, with subsequent phases building on this foundation to translate the remaining screens and game content.
