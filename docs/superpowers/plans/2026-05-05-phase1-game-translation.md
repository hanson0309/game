# Phase 1 Game Translation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Translate 5 screens (Splash, Login, Register, Main Game, Character Info) to English

**Architecture:** Add ~50 translation keys to ARB files, update screens to use AppLocalizations

**Tech Stack:** Flutter i18n, ARB files, LocaleProvider (existing)

**Strategy:** Due to the large number of strings (~150+), this plan provides a streamlined approach: add keys per screen, translate immediately, test, commit. This allows for incremental progress and easier debugging.

---

## Task 1: Translate Splash Screen

**Files:**
- Modify: `lib/l10n/app_zh.arb`
- Modify: `lib/l10n/app_en.arb`
- Modify: `lib/screens/splash_screen.dart:1-140`

- [ ] **Step 1: Add splash screen keys to app_zh.arb**

Add after line 192 (after existing keys):

```json
  "splash_game_title": "修仙之路",
  "@splash_game_title": {
    "description": "Game title on splash screen"
  },
  "splash_loading": "正在启动...",
  "@splash_loading": {
    "description": "Loading text on splash screen"
  }
```

- [ ] **Step 2: Add splash screen keys to app_en.arb**

Add after line 192:

```json
  "splash_game_title": "Immortal Cultivation",
  "@splash_game_title": {
    "description": "Game title on splash screen"
  },
  "splash_loading": "Starting...",
  "@splash_loading": {
    "description": "Loading text on splash screen"
  }
```

- [ ] **Step 3: Regenerate localization code**

Run:
```bash
flutter gen-l10n
```

Expected: Code generation successful

- [ ] **Step 4: Update splash_screen.dart**

Add import after line 7:

```dart
import '../l10n/app_localizations.dart';
```

Replace line 110 (game title):

```dart
// Before: '修仙之路',
// After:
AppLocalizations.of(context)!.splash_game_title,
```

Replace line 129 (loading text):

```dart
// Before: '正在启动...',
// After:
AppLocalizations.of(context)!.splash_loading,
```

- [ ] **Step 5: Test splash screen**

Run: `flutter run`
Expected: Splash screen shows "Immortal Cultivation" and "Starting..." in English (if language is set to English)

- [ ] **Step 6: Verify no hardcoded Chinese**

Run:
```bash
grep -n "'.*[一-龥]" lib/screens/splash_screen.dart
```

Expected: No matches

- [ ] **Step 7: Commit splash screen translation**

```bash
git add lib/l10n/app_zh.arb lib/l10n/app_en.arb lib/screens/splash_screen.dart
git commit -m "feat: translate splash screen to English"
```

---

## Task 2: Translate Login Screen

**Files:**
- Modify: `lib/l10n/app_zh.arb`
- Modify: `lib/l10n/app_en.arb`
- Modify: `lib/screens/login_screen.dart:1-550`

**Note:** Login screen has ~15 strings. This task provides the approach with key examples.

- [ ] **Step 1: Add login screen keys to both ARB files**

Add these 15 keys to both `app_zh.arb` and `app_en.arb`:

**Chinese (app_zh.arb):**
```json
  "login_game_title": "修仙之路",
  "login_welcome": "欢迎回来，道友",
  "login_card_title": "账号登录",
  "login_form_username": "用户名",
  "login_form_username_hint": "请输入用户名",
  "login_form_password": "密码",
  "login_form_password_hint": "请输入密码",
  "login_button_submit": "登录",
  "login_no_account": "还没有账号？",
  "login_register_link": "立即注册",
  "login_error_empty": "请输入用户名和密码",
  "login_error_invalid": "用户名或密码错误",
  "login_error_failed": "登录失败: ",
  "login_error_connection": "无法连接到服务器\n请检查网络连接",
  "login_error_timeout": "连接超时\n请检查网络状态"
```

**English (app_en.arb):**
```json
  "login_game_title": "Immortal Cultivation",
  "login_welcome": "Welcome back, Fellow Cultivator",
  "login_card_title": "Account Login",
  "login_form_username": "Username",
  "login_form_username_hint": "Please enter username",
  "login_form_password": "Password",
  "login_form_password_hint": "Please enter password",
  "login_button_submit": "Login",
  "login_no_account": "Don't have an account?",
  "login_register_link": "Register Now",
  "login_error_empty": "Please enter username and password",
  "login_error_invalid": "Invalid username or password",
  "login_error_failed": "Login failed: ",
  "login_error_connection": "Cannot connect to server\nPlease check network connection",
  "login_error_timeout": "Connection timeout\nPlease check network status"
```

Add metadata (@key) for each in app_zh.arb.

- [ ] **Step 2: Regenerate localization code**

Run: `flutter gen-l10n`

- [ ] **Step 3: Update login_screen.dart**

Add import after line 7:
```dart
import '../l10n/app_localizations.dart';
```

Add at start of build method (around line 134):
```dart
final l10n = AppLocalizations.of(context)!;
```

Replace all hardcoded Chinese strings with `l10n.login_*` keys. Key replacements:
- Line 211: `'修仙之路'` → `l10n.login_game_title`
- Line 229: `'欢迎回来，道友'` → `l10n.login_welcome`
- Line 263: `'账号登录'` → `l10n.login_card_title`
- Line 305: `labelText: '用户名'` → `labelText: l10n.login_form_username`
- Line 309: `hintText: '请输入用户名'` → `hintText: l10n.login_form_username_hint`
- And 10 more replacements for password, buttons, errors

- [ ] **Step 4: Test login screen**

Run: `flutter run`
Test: Switch language to English, verify all text translates

- [ ] **Step 5: Verify no hardcoded Chinese**

Run: `grep -n "'.*[一-龥]" lib/screens/login_screen.dart`
Expected: No matches

- [ ] **Step 6: Commit**

```bash
git add lib/l10n/ lib/screens/login_screen.dart
git commit -m "feat: translate login screen to English"
```

---

## Task 3: Translate Register Screen

**Files:**
- Modify: `lib/l10n/app_zh.arb`
- Modify: `lib/l10n/app_en.arb`
- Modify: `lib/screens/register_screen.dart`

- [ ] **Step 1: Read register_screen.dart to identify all Chinese strings**

Run: `grep -n "'.*[一-龥]" lib/screens/register_screen.dart`

Document all strings found (~12 keys expected).

- [ ] **Step 2: Add register screen keys to both ARB files**

Add keys for: title, form labels (username, password, confirm password), hints, buttons (register, back to login), error messages (empty fields, password mismatch, username taken).

Example keys:
```json
"register_title": "创建账号" / "Create Account",
"register_form_username": "用户名" / "Username",
"register_button_submit": "注册" / "Register",
"register_error_password_mismatch": "两次密码不一致" / "Passwords do not match"
```

- [ ] **Step 3: Regenerate localization**

Run: `flutter gen-l10n`

- [ ] **Step 4: Update register_screen.dart**

Import AppLocalizations, add `final l10n = AppLocalizations.of(context)!;`, replace all Chinese strings with `l10n.register_*` keys.

- [ ] **Step 5: Test and verify**

Run app, test register screen in both languages.
Run: `grep -n "'.*[一-龥]" lib/screens/register_screen.dart`
Expected: No matches

- [ ] **Step 6: Commit**

```bash
git add lib/l10n/ lib/screens/register_screen.dart
git commit -m "feat: translate register screen to English"
```

---

## Task 4: Translate Main Game Screen

**Files:**
- Modify: `lib/l10n/app_zh.arb`
- Modify: `lib/l10n/app_en.arb`
- Modify: `lib/screens/yinian_game_screen.dart`

**Note:** Main game screen is the largest with ~80+ strings (navigation, dialogs, notifications, menus). This task will take longer.

- [ ] **Step 1: Read yinian_game_screen.dart to identify all Chinese strings**

Run: `grep -n "'.*[一-龥]" lib/screens/yinian_game_screen.dart | wc -l`

This will show the count. Expect 80-100 strings.

- [ ] **Step 2: Categorize strings**

Group strings by category:
- Navigation tabs (6 keys): 角色, 技能, 任务, 成就, 公会, 更多
- Status labels (4 keys): 生命值, 法力值, 经验值, 等级
- Cultivation (5 keys): 修炼, 突破, 突破境界, etc.
- Dialogs (20+ keys): Equipment synthesis, breakthrough, etc.
- Notifications (10+ keys): Various floating messages
- Menu items (20+ keys): Settings, map, boss room, etc.

- [ ] **Step 3: Add main game keys to both ARB files in batches**

Add navigation keys first, then status, then dialogs, etc. This makes it manageable.

Example navigation keys:
```json
"main_nav_character": "角色" / "Character",
"main_nav_techniques": "技能" / "Techniques",
"main_nav_tasks": "任务" / "Tasks",
"main_nav_achievements": "成就" / "Achievements",
"main_nav_guild": "公会" / "Guild",
"main_nav_more": "更多" / "More"
```

- [ ] **Step 4: Regenerate localization after each batch**

Run: `flutter gen-l10n` after adding each batch of keys.

- [ ] **Step 5: Update yinian_game_screen.dart**

Import AppLocalizations, add `final l10n = AppLocalizations.of(context)!;` at start of build method, replace all Chinese strings with `l10n.main_*` keys.

Work section by section: navigation first, then status displays, then dialogs, then notifications.

- [ ] **Step 6: Test and verify**

Run app, test main game screen thoroughly in both languages. Test all dialogs, notifications, navigation.

Run: `grep -n "'.*[一-龥]" lib/screens/yinian_game_screen.dart`
Expected: No matches

- [ ] **Step 7: Commit**

```bash
git add lib/l10n/ lib/screens/yinian_game_screen.dart
git commit -m "feat: translate main game screen to English"
```

---

## Task 5: Translate Character Info Screen

**Files:**
- Modify: `lib/l10n/app_zh.arb`
- Modify: `lib/l10n/app_en.arb`
- Modify: `lib/screens/character_info_screen.dart`

- [ ] **Step 1: Read character_info_screen.dart to identify all Chinese strings**

Run: `grep -n "'.*[一-龥]" lib/screens/character_info_screen.dart`

Document all strings (~20 keys expected).

- [ ] **Step 2: Add character info keys to both ARB files**

Add keys for: stat labels (HP, MP, Attack, Defense, Speed, etc.), equipment slots (Weapon, Armor, Accessory, etc.), buttons, titles.

Example keys:
```json
"character_stats_hp": "生命值" / "HP",
"character_stats_attack": "攻击力" / "Attack",
"character_equipment_weapon": "武器" / "Weapon",
"character_equipment_armor": "护甲" / "Armor"
```

- [ ] **Step 3: Regenerate localization**

Run: `flutter gen-l10n`

- [ ] **Step 4: Update character_info_screen.dart**

Import AppLocalizations, add `final l10n = AppLocalizations.of(context)!;`, replace all Chinese strings with `l10n.character_*` keys.

- [ ] **Step 5: Test and verify**

Run app, test character info screen in both languages.
Run: `grep -n "'.*[一-龥]" lib/screens/character_info_screen.dart`
Expected: No matches

- [ ] **Step 6: Commit**

```bash
git add lib/l10n/ lib/screens/character_info_screen.dart
git commit -m "feat: translate character info screen to English"
```

---

## Task 6: Final Testing and Documentation

**Files:**
- Modify: `docs/i18n-guide.md`

- [ ] **Step 1: Run comprehensive grep verification**

Check all Phase 1 screens for remaining Chinese:

```bash
grep -n "'.*[一-龥]" lib/screens/splash_screen.dart
grep -n "'.*[一-龥]" lib/screens/login_screen.dart
grep -n "'.*[一-龥]" lib/screens/register_screen.dart
grep -n "'.*[一-龥]" lib/screens/yinian_game_screen.dart
grep -n "'.*[一-龥]" lib/screens/character_info_screen.dart
```

Expected: All commands return no matches

- [ ] **Step 2: Manual testing checklist**

Test each screen:
1. Start app in Chinese (default)
2. Navigate through all 5 Phase 1 screens
3. Go to Settings, switch to English
4. Navigate through all 5 screens again - verify all text is English
5. Test all buttons, dialogs, forms
6. Restart app - verify English persists
7. Switch back to Chinese - verify all text returns

- [ ] **Step 3: Test specific scenarios**

- Login with empty fields - verify error message in English
- Login with wrong credentials - verify error in English
- Register with mismatched passwords - verify error in English
- Open all dialogs on main game screen - verify English
- Check character stats - verify all labels in English

- [ ] **Step 4: Update i18n-guide.md**

Add Phase 1 completion section:

```markdown
## Phase 1 Completion Status

**Completed:** 2026-05-05

**Translated Screens:**
- ✅ Splash Screen (2 keys)
- ✅ Login Screen (15 keys)
- ✅ Register Screen (12 keys)
- ✅ Main Game Screen (80+ keys)
- ✅ Character Info Screen (20 keys)

**Total Translation Keys Added:** ~130 keys

**Testing:** All screens tested in both Chinese and English. Language switching works instantly. No hardcoded Chinese strings remain in Phase 1 screens.

**Next Steps:** Phase 2 will translate gameplay screens (Techniques, Tasks, Achievements, Statistics, Map, Boss Room).
```

- [ ] **Step 5: Commit documentation**

```bash
git add docs/i18n-guide.md
git commit -m "docs: update i18n-guide with Phase 1 completion status"
```

- [ ] **Step 6: Create summary commit (optional)**

If needed, create a summary commit:

```bash
git commit --allow-empty -m "feat: complete Phase 1 game translation

- Translated 5 core screens to English
- Added ~130 translation keys
- All screens support instant language switching
- Zero hardcoded Chinese strings in Phase 1 screens

Screens translated:
- Splash Screen
- Login Screen  
- Register Screen
- Main Game Screen
- Character Info Screen"
```

---

## Success Criteria

Phase 1 is complete when:

- ✅ All 5 screens have zero hardcoded Chinese strings (grep verification passes)
- ✅ All translation keys exist in both app_zh.arb and app_en.arb
- ✅ Language switching works instantly for all Phase 1 screens
- ✅ No text overflow or layout issues in English
- ✅ All dialogs and notifications display correctly in both languages
- ✅ Manual testing checklist complete
- ✅ Documentation updated
- ✅ All commits pushed

---

## Notes for Implementer

**Large Scope:** Main game screen (Task 4) is the largest with 80+ strings. Budget extra time for this task.

**Testing:** Test frequently as you go. Don't wait until the end to test all screens.

**Commit Often:** Commit after each screen translation for easy rollback if needed.

**Translation Style:** Follow the mixed approach - translate common UI terms fully, use descriptive English for cultivation terms (e.g., "Qi Refining Stage" not "Lianqi Stage").

**Text Overflow:** If English text causes layout issues, use `Flexible`, `FittedBox`, or adjust padding. Don't skip this - test all screens with English text.

**Placeholders:** Some strings may have variables (e.g., "获得 {amount} 经验"). Use ARB placeholders:
```json
"exp_gained": "获得 {amount} 经验",
"@exp_gained": {
  "placeholders": {
    "amount": {"type": "int"}
  }
}
```

Then in code: `l10n.exp_gained(expAmount)`
