# Internationalization System Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add English language support with Flutter intl package and language switcher in settings screen.

**Architecture:** Use Flutter's official intl package with ARB files for translations, LocaleProvider for state management, and SharedPreferences for persistence. Language switcher in settings allows runtime switching between Chinese and English.

**Tech Stack:** Flutter intl, flutter_localizations, ARB files, Provider, SharedPreferences

---

## File Structure

**New files:**
- `l10n.yaml` - Code generation configuration
- `lib/l10n/app_zh.arb` - Chinese translations (source)
- `lib/l10n/app_en.arb` - English translations
- `lib/providers/locale_provider.dart` - Locale state management
- `test/providers/locale_provider_test.dart` - Unit tests for LocaleProvider

**Modified files:**
- `pubspec.yaml` - Add dependencies and enable code generation
- `lib/main.dart` - Add localization delegates and LocaleProvider
- `lib/screens/settings_screen.dart` - Add language switcher UI

**Generated files (by flutter gen-l10n):**
- `.dart_tool/flutter_gen/gen_l10n/app_localizations.dart`
- `.dart_tool/flutter_gen/gen_l10n/app_localizations_zh.dart`
- `.dart_tool/flutter_gen/gen_l10n/app_localizations_en.dart`

---

### Task 1: Add Dependencies and Configuration

**Files:**
- Modify: `pubspec.yaml`
- Create: `l10n.yaml`

- [ ] **Step 1: Add intl dependency to pubspec.yaml**

Open `pubspec.yaml` and add `intl: any` to dependencies section (after line 36):

```yaml
dependencies:
  flutter:
    sdk: flutter

  cupertino_icons: ^1.0.8
  
  # 状态管理
  provider: ^6.0.5
  
  # 数据持久化
  shared_preferences: ^2.2.2
  
  # JSON序列化
  json_annotation: ^4.8.1
  
  # 动画
  flutter_animate: ^4.2.0+1
  
  # SVG
  flutter_svg: ^2.0.7
  
  # 音效系统
  audioplayers: ^5.2.1
  
  # Google字体
  google_fonts: ^6.1.0
  
  # HTTP 请求
  http: ^1.1.0
  
  # 设备信息（用于生成唯一设备ID）
  device_info_plus: ^10.1.0
  
  # Socket.IO 客户端（实时通信）
  socket_io_client: ^2.0.3+1
  
  # 国际化
  flutter_localizations:
    sdk: flutter
  intl: any
```

- [ ] **Step 2: Enable code generation in pubspec.yaml**

Add `generate: true` to the flutter section (after line 92):

```yaml
flutter:
  uses-material-design: true
  generate: true
```

- [ ] **Step 3: Create l10n.yaml configuration file**

Create `l10n.yaml` in project root:

```yaml
arb-dir: lib/l10n
template-arb-file: app_zh.arb
output-localization-file: app_localizations.dart
```

- [ ] **Step 4: Install dependencies**

Run: `flutter pub get`
Expected: Dependencies installed successfully

- [ ] **Step 5: Commit configuration**

```bash
git add pubspec.yaml l10n.yaml
git commit -m "feat: add intl dependencies and l10n configuration"
```

### Task 2: Create Initial ARB Translation Files

**Files:**
- Create: `lib/l10n/app_zh.arb`
- Create: `lib/l10n/app_en.arb`

- [ ] **Step 1: Create l10n directory**

Run: `mkdir -p lib/l10n`
Expected: Directory created

- [ ] **Step 2: Create Chinese ARB file with settings screen translations**

Create `lib/l10n/app_zh.arb`:

```json
{
  "@@locale": "zh",
  "settings_title": "游戏设置",
  "@settings_title": {
    "description": "Settings screen title"
  },
  "settings_audio_title": "音效设置",
  "@settings_audio_title": {
    "description": "Audio settings card title"
  },
  "settings_audio_music": "背景音乐",
  "@settings_audio_music": {
    "description": "Background music toggle"
  },
  "settings_audio_music_desc": "开启/关闭背景音乐",
  "@settings_audio_music_desc": {
    "description": "Background music description"
  },
  "settings_audio_music_volume": "音乐音量",
  "@settings_audio_music_volume": {
    "description": "Music volume slider"
  },
  "settings_audio_music_volume_desc": "调节背景音乐音量",
  "@settings_audio_music_volume_desc": {
    "description": "Music volume description"
  },
  "settings_audio_sfx": "音效",
  "@settings_audio_sfx": {
    "description": "Sound effects toggle"
  },
  "settings_audio_sfx_desc": "开启/关闭游戏音效",
  "@settings_audio_sfx_desc": {
    "description": "Sound effects description"
  },
  "settings_audio_sfx_volume": "音效音量",
  "@settings_audio_sfx_volume": {
    "description": "SFX volume slider"
  },
  "settings_audio_sfx_volume_desc": "调节游戏音效音量",
  "@settings_audio_sfx_volume_desc": {
    "description": "SFX volume description"
  }
}
```

- [ ] **Step 3: Add more Chinese translations to app_zh.arb**

Continue in `lib/l10n/app_zh.arb`:

```json
  "settings_audio_test_sfx": "测试音效",
  "@settings_audio_test_sfx": {
    "description": "Test sound effects button"
  },
  "settings_audio_test_music": "测试音乐",
  "@settings_audio_test_music": {
    "description": "Test music button"
  },
  "settings_language_title": "语言设置",
  "@settings_language_title": {
    "description": "Language settings card title"
  },
  "settings_language_current": "当前语言",
  "@settings_language_current": {
    "description": "Current language label"
  },
  "settings_language_select": "选择语言",
  "@settings_language_select": {
    "description": "Select language action"
  },
  "settings_game_title": "游戏设置",
  "@settings_game_title": {
    "description": "Game settings card title"
  },
  "settings_game_logout": "登出账号",
  "@settings_game_logout": {
    "description": "Logout button"
  },
  "settings_game_logout_desc": "退出当前账号并返回登录界面",
  "@settings_game_logout_desc": {
    "description": "Logout description"
  },
  "settings_game_reset": "重置游戏数据",
  "@settings_game_reset": {
    "description": "Reset game data button"
  },
  "settings_game_reset_desc": "清除所有游戏进度和数据",
  "@settings_game_reset_desc": {
    "description": "Reset game description"
  }
}
```

- [ ] **Step 4: Create English ARB file with translations**

Create `lib/l10n/app_en.arb`:

```json
{
  "@@locale": "en",
  "settings_title": "Game Settings",
  "settings_audio_title": "Audio Settings",
  "settings_audio_music": "Background Music",
  "settings_audio_music_desc": "Enable/disable background music",
  "settings_audio_music_volume": "Music Volume",
  "settings_audio_music_volume_desc": "Adjust background music volume",
  "settings_audio_sfx": "Sound Effects",
  "settings_audio_sfx_desc": "Enable/disable game sound effects",
  "settings_audio_sfx_volume": "SFX Volume",
  "settings_audio_sfx_volume_desc": "Adjust sound effects volume",
  "settings_audio_test_sfx": "Test SFX",
  "settings_audio_test_music": "Test Music",
  "settings_language_title": "Language Settings",
  "settings_language_current": "Current Language",
  "settings_language_select": "Select Language",
  "settings_game_title": "Game Settings",
  "settings_game_logout": "Logout",
  "settings_game_logout_desc": "Exit current account and return to login",
  "settings_game_reset": "Reset Game Data",
  "settings_game_reset_desc": "Clear all game progress and data"
}
```

- [ ] **Step 5: Generate localization code**

Run: `flutter gen-l10n`
Expected: Generated files in `.dart_tool/flutter_gen/gen_l10n/`

- [ ] **Step 6: Verify generated files exist**

Run: `ls .dart_tool/flutter_gen/gen_l10n/`
Expected: See app_localizations.dart, app_localizations_zh.dart, app_localizations_en.dart

- [ ] **Step 7: Commit ARB files**

```bash
git add lib/l10n/
git commit -m "feat: add initial ARB translation files for settings screen"
```

### Task 3: Create LocaleProvider

**Files:**
- Create: `lib/providers/locale_provider.dart`
- Create: `test/providers/locale_provider_test.dart`

- [ ] **Step 1: Write failing test for LocaleProvider initialization**

Create `test/providers/locale_provider_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xiuxian/providers/locale_provider.dart';

void main() {
  group('LocaleProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('initializes with Chinese locale by default', () {
      final provider = LocaleProvider();
      expect(provider.locale, equals(const Locale('zh', 'CN')));
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/providers/locale_provider_test.dart`
Expected: FAIL with "LocaleProvider not found"

- [ ] **Step 3: Create LocaleProvider with default locale**

Create `lib/providers/locale_provider.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('zh', 'CN');

  Locale get locale => _locale;

  LocaleProvider() {
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('language_code');
    final countryCode = prefs.getString('country_code');
    
    if (languageCode != null && countryCode != null) {
      _locale = Locale(languageCode, countryCode);
      notifyListeners();
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    
    _locale = locale;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale.languageCode);
    await prefs.setString('country_code', locale.countryCode ?? '');
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/providers/locale_provider_test.dart`
Expected: PASS

- [ ] **Step 5: Write test for setLocale**

Add to `test/providers/locale_provider_test.dart`:

```dart
    test('setLocale updates locale and persists to storage', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = LocaleProvider();
      
      await provider.setLocale(const Locale('en', 'US'));
      
      expect(provider.locale, equals(const Locale('en', 'US')));
      
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('language_code'), equals('en'));
      expect(prefs.getString('country_code'), equals('US'));
    });
```

- [ ] **Step 6: Run test to verify it passes**

Run: `flutter test test/providers/locale_provider_test.dart`
Expected: PASS

- [ ] **Step 7: Write test for loading saved locale**

Add to `test/providers/locale_provider_test.dart`:

```dart
    test('loads saved locale from storage on init', () async {
      SharedPreferences.setMockInitialValues({
        'language_code': 'en',
        'country_code': 'US',
      });
      
      final provider = LocaleProvider();
      await Future.delayed(const Duration(milliseconds: 100));
      
      expect(provider.locale, equals(const Locale('en', 'US')));
    });
```

- [ ] **Step 8: Run test to verify it passes**

Run: `flutter test test/providers/locale_provider_test.dart`
Expected: PASS

- [ ] **Step 9: Commit LocaleProvider**

```bash
git add lib/providers/locale_provider.dart test/providers/locale_provider_test.dart
git commit -m "feat: add LocaleProvider for locale state management"
```

### Task 4: Configure Main App with Localization

**Files:**
- Modify: `lib/main.dart:1-74`

- [ ] **Step 1: Add localization imports to main.dart**

Add after line 1 in `lib/main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'providers/game_provider.dart';
import 'providers/locale_provider.dart';
```

- [ ] **Step 2: Add LocaleProvider to MultiProvider**

Modify the MultiProvider in main.dart (around line 31-54) to add LocaleProvider:

```dart
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => LocaleProvider()),
        ChangeNotifierProvider(create: (context) => AudioService()..initialize()),
        ChangeNotifierProvider(create: (context) => AchievementService()..initializeAchievements()),
        ChangeNotifierProvider(create: (context) => TaskService()..initializeTasks()),
        ChangeNotifierProvider(create: (context) => ShopService()..initializeShops()),
        ChangeNotifierProvider(create: (context) => BossService()),
        ChangeNotifierProvider(create: (context) => BattleService()),
        ChangeNotifierProvider(create: (context) {
          final socketService = SocketService();
          return socketService;
        }),
        ChangeNotifierProvider(create: (context) => MapService()),
        ChangeNotifierProxyProvider2<AchievementService, TaskService, GameProvider>(
          create: (context) {
            final gameProvider = GameProvider();
            return gameProvider;
          },
          update: (context, achievementService, taskService, gameProvider) {
            gameProvider?.setAchievementService(achievementService);
            gameProvider?.setTaskService(taskService);
            return gameProvider!;
          },
        ),
      ],
      child: const XiuXianAppContent(),
    );
```

- [ ] **Step 3: Create XiuXianAppContent widget with localization**

Add new widget class after the XiuXianApp class in main.dart:

```dart
class XiuXianAppContent extends StatelessWidget {
  const XiuXianAppContent({super.key});

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    
    return MaterialApp(
      title: '修仙之路',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFe94560),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      locale: localeProvider.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('zh', 'CN'),
        Locale('en', 'US'),
      ],
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const YinianGameScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
```

- [ ] **Step 4: Update XiuXianApp to return MultiProvider**

Modify the XiuXianApp build method to return the MultiProvider structure from Step 2.

- [ ] **Step 5: Run app to verify it compiles**

Run: `flutter run`
Expected: App launches successfully (still shows Chinese text)

- [ ] **Step 6: Commit main.dart changes**

```bash
git add lib/main.dart
git commit -m "feat: configure MaterialApp with localization delegates"
```

### Task 5: Add Language Switcher UI to Settings Screen

**Files:**
- Modify: `lib/screens/settings_screen.dart:1-429`

- [ ] **Step 1: Add AppLocalizations import to settings_screen.dart**

Add after line 1 in `lib/screens/settings_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../services/audio_service.dart';
import '../providers/game_provider.dart';
import '../providers/locale_provider.dart';
```

- [ ] **Step 2: Update settings screen title to use localization**

Replace line 19-22 in settings_screen.dart:

```dart
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.settings_title,
          style: AppTextStyles.h2,
        ),
```

- [ ] **Step 3: Update audio settings card to use localization**

Replace the audio settings card (around line 34-92) with:

```dart
                _buildSettingsCard(
                  AppLocalizations.of(context)!.settings_audio_title,
                  Icons.volume_up,
                  [
                    _buildSwitchTile(
                      AppLocalizations.of(context)!.settings_audio_music,
                      AppLocalizations.of(context)!.settings_audio_music_desc,
                      Icons.music_note,
                      audioService.isMusicEnabled,
                      (value) => audioService.setMusicEnabled(value),
                    ),
                    _buildSliderTile(
                      AppLocalizations.of(context)!.settings_audio_music_volume,
                      AppLocalizations.of(context)!.settings_audio_music_volume_desc,
                      Icons.volume_down,
                      audioService.musicVolume,
                      audioService.isMusicEnabled,
                      (value) => audioService.setMusicVolume(value),
                    ),
                    const Divider(color: Color(0xFF333333)),
                    _buildSwitchTile(
                      AppLocalizations.of(context)!.settings_audio_sfx,
                      AppLocalizations.of(context)!.settings_audio_sfx_desc,
                      Icons.volume_up,
                      audioService.isSfxEnabled,
                      (value) => audioService.setSfxEnabled(value),
                    ),
                    _buildSliderTile(
                      AppLocalizations.of(context)!.settings_audio_sfx_volume,
                      AppLocalizations.of(context)!.settings_audio_sfx_volume_desc,
                      Icons.volume_down,
                      audioService.sfxVolume,
                      audioService.isSfxEnabled,
                      (value) => audioService.setSfxVolume(value),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            onPressed: () => audioService.playClickSound(),
                            type: AppButtonType.primary,
                            text: AppLocalizations.of(context)!.settings_audio_test_sfx,
                            size: AppButtonSize.small,
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            onPressed: () => audioService.playGameplayMusic(),
                            type: AppButtonType.primary,
                            text: AppLocalizations.of(context)!.settings_audio_test_music,
                            size: AppButtonSize.small,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
```

- [ ] **Step 4: Add language settings card after audio settings**

Add new language settings card after the audio settings card (after line 94):

```dart
                SizedBox(height: AppSpacing.md),

                // 语言设置卡片
                _buildSettingsCard(
                  AppLocalizations.of(context)!.settings_language_title,
                  Icons.language,
                  [
                    _buildActionTile(
                      AppLocalizations.of(context)!.settings_language_current,
                      _getCurrentLanguageName(context),
                      Icons.translate,
                      AppColors.spiritBlue,
                      () => _showLanguageDialog(context),
                    ),
                  ],
                ),
```

- [ ] **Step 5: Add helper method to get current language name**

Add method before the _buildSettingsCard method (around line 160):

```dart
  String _getCurrentLanguageName(BuildContext context) {
    final locale = Provider.of<LocaleProvider>(context).locale;
    if (locale.languageCode == 'zh') {
      return '中文 (简体)';
    } else if (locale.languageCode == 'en') {
      return 'English';
    }
    return locale.languageCode;
  }
```

- [ ] **Step 6: Add language selection dialog method**

Add method after _getCurrentLanguageName:

```dart
  void _showLanguageDialog(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final currentLocale = localeProvider.locale;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryMid,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
        title: Text(
          AppLocalizations.of(context)!.settings_language_select,
          style: AppTextStyles.h3,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption(
              context,
              '🇨🇳 中文 (简体)',
              const Locale('zh', 'CN'),
              currentLocale,
              localeProvider,
            ),
            const SizedBox(height: 8),
            _buildLanguageOption(
              context,
              '🇺🇸 English',
              const Locale('en', 'US'),
              currentLocale,
              localeProvider,
            ),
          ],
        ),
      ),
    );
  }
```

- [ ] **Step 7: Add language option widget builder**

Add method after _showLanguageDialog:

```dart
  Widget _buildLanguageOption(
    BuildContext context,
    String label,
    Locale locale,
    Locale currentLocale,
    LocaleProvider localeProvider,
  ) {
    final isSelected = currentLocale == locale;
    
    return InkWell(
      onTap: () async {
        await localeProvider.setLocale(locale);
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      },
      borderRadius: AppRadius.button,
      child: Container(
        padding: AppSpacing.paddingSm,
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.goldPrimary.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: AppRadius.button,
          border: Border.all(
            color: isSelected ? AppColors.goldPrimary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.body.copyWith(
                  color: isSelected ? AppColors.goldPrimary : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: AppColors.goldPrimary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
```

- [ ] **Step 8: Update game settings card to use localization**

Replace the game settings card title (around line 97-98):

```dart
                _buildSettingsCard(
                  AppLocalizations.of(context)!.settings_game_title,
                  Icons.gamepad,
```

- [ ] **Step 9: Update logout and reset buttons to use localization**

Replace the logout and reset action tiles (around line 101-114):

```dart
                    _buildActionTile(
                      AppLocalizations.of(context)!.settings_game_logout,
                      AppLocalizations.of(context)!.settings_game_logout_desc,
                      Icons.logout,
                      AppColors.flameRed,
                      () => _showLogoutDialog(context),
                    ),
                    _buildActionTile(
                      AppLocalizations.of(context)!.settings_game_reset,
                      AppLocalizations.of(context)!.settings_game_reset_desc,
                      Icons.refresh,
                      AppColors.danger,
                      () => _showResetGameDialog(context),
                    ),
```

- [ ] **Step 10: Run app to test language switching**

Run: `flutter run`
Expected: Settings screen shows Chinese by default, language switcher works

- [ ] **Step 11: Test switching to English**

Manual test:
1. Open settings screen
2. Tap on language settings
3. Select English
4. Verify all text updates to English

- [ ] **Step 12: Test switching back to Chinese**

Manual test:
1. Tap on language settings again
2. Select Chinese
3. Verify all text updates to Chinese

- [ ] **Step 13: Test persistence**

Manual test:
1. Switch to English
2. Close and restart app
3. Verify app still shows English

- [ ] **Step 14: Commit settings screen changes**

```bash
git add lib/screens/settings_screen.dart
git commit -m "feat: add language switcher UI to settings screen"
```

### Task 6: Add Common Translations to ARB Files

**Files:**
- Modify: `lib/l10n/app_zh.arb`
- Modify: `lib/l10n/app_en.arb`

- [ ] **Step 1: Add common action translations to app_zh.arb**

Add to `lib/l10n/app_zh.arb`:

```json
  "common_confirm": "确定",
  "@common_confirm": {
    "description": "Confirm button"
  },
  "common_cancel": "取消",
  "@common_cancel": {
    "description": "Cancel button"
  },
  "common_save": "保存",
  "@common_save": {
    "description": "Save button"
  },
  "common_delete": "删除",
  "@common_delete": {
    "description": "Delete button"
  },
  "common_close": "关闭",
  "@common_close": {
    "description": "Close button"
  },
  "common_back": "返回",
  "@common_back": {
    "description": "Back button"
  },
  "common_next": "下一步",
  "@common_next": {
    "description": "Next button"
  },
  "common_loading": "加载中...",
  "@common_loading": {
    "description": "Loading message"
  }
```

- [ ] **Step 2: Add common action translations to app_en.arb**

Add to `lib/l10n/app_en.arb`:

```json
  "common_confirm": "Confirm",
  "common_cancel": "Cancel",
  "common_save": "Save",
  "common_delete": "Delete",
  "common_close": "Close",
  "common_back": "Back",
  "common_next": "Next",
  "common_loading": "Loading..."
```

- [ ] **Step 3: Regenerate localization code**

Run: `flutter gen-l10n`
Expected: Code regenerated successfully

- [ ] **Step 4: Commit common translations**

```bash
git add lib/l10n/
git commit -m "feat: add common action translations"
```

### Task 7: Add Dialog Translations and Update Settings Dialogs

**Files:**
- Modify: `lib/l10n/app_zh.arb`
- Modify: `lib/l10n/app_en.arb`
- Modify: `lib/screens/settings_screen.dart:303-428`

- [ ] **Step 1: Add dialog translations to app_zh.arb**

Add to `lib/l10n/app_zh.arb`:

```json
  "dialog_logout_title": "🚪 登出账号",
  "@dialog_logout_title": {
    "description": "Logout dialog title"
  },
  "dialog_logout_message": "确定要退出当前账号吗？\n您可以稍后重新登录继续游戏。",
  "@dialog_logout_message": {
    "description": "Logout dialog message"
  },
  "dialog_reset_title": "⚠️ 重置游戏",
  "@dialog_reset_title": {
    "description": "Reset game dialog title"
  },
  "dialog_reset_message": "确定要重置所有游戏数据吗？此操作不可撤销！",
  "@dialog_reset_message": {
    "description": "Reset game dialog message"
  },
  "notification_reset_success": "✅ 游戏数据已重置",
  "@notification_reset_success": {
    "description": "Reset success notification"
  },
  "notification_coming_soon": "🚧 {feature} 功能即将推出",
  "@notification_coming_soon": {
    "description": "Coming soon notification",
    "placeholders": {
      "feature": {
        "type": "String"
      }
    }
  },
  "settings_game_export": "导出存档",
  "@settings_game_export": {
    "description": "Export save button"
  },
  "settings_game_export_desc": "导出游戏存档数据",
  "@settings_game_export_desc": {
    "description": "Export save description"
  },
  "settings_game_import": "导入存档",
  "@settings_game_import": {
    "description": "Import save button"
  },
  "settings_game_import_desc": "导入游戏存档数据",
  "@settings_game_import_desc": {
    "description": "Import save description"
  }
```

- [ ] **Step 2: Add dialog translations to app_en.arb**

Add to `lib/l10n/app_en.arb`:

```json
  "dialog_logout_title": "🚪 Logout",
  "dialog_logout_message": "Are you sure you want to logout?\nYou can login again later to continue your game.",
  "dialog_reset_title": "⚠️ Reset Game",
  "dialog_reset_message": "Are you sure you want to reset all game data? This action cannot be undone!",
  "notification_reset_success": "✅ Game data has been reset",
  "notification_coming_soon": "🚧 {feature} feature coming soon",
  "settings_game_export": "Export Save",
  "settings_game_export_desc": "Export game save data",
  "settings_game_import": "Import Save",
  "settings_game_import_desc": "Import game save data"
```

- [ ] **Step 3: Regenerate localization code**

Run: `flutter gen-l10n`
Expected: Code regenerated successfully

- [ ] **Step 4: Update logout dialog to use localization**

Replace _showLogoutDialog method in settings_screen.dart (around line 303-374):

```dart
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryMid,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
        title: Text(
          AppLocalizations.of(context)!.dialog_logout_title,
          style: AppTextStyles.h3,
        ),
        content: Text(
          AppLocalizations.of(context)!.dialog_logout_message,
          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          AppButton(
            onPressed: () => Navigator.of(context).pop(),
            type: AppButtonType.secondary,
            text: AppLocalizations.of(context)!.common_cancel,
            size: AppButtonSize.small,
          ),
          AppButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              
              try {
                final audioService = Provider.of<AudioService>(context, listen: false);
                await audioService.stopBackgroundMusic();

                final socketService = Provider.of<SocketService>(context, listen: false);
                socketService.disconnect();
                
                final gameProvider = Provider.of<GameProvider>(context, listen: false);
                await gameProvider.logout();
                
                await Future.delayed(const Duration(milliseconds: 100));
                navigator.pop();
                await Future.delayed(const Duration(milliseconds: 300));
                
                navigator.pushNamedAndRemoveUntil(
                  '/login',
                  (route) => false,
                );
              } catch (e) {
                debugPrint('登出清理失败: $e');
                navigator.pop();
                await Future.delayed(const Duration(milliseconds: 300));
                navigator.pushNamedAndRemoveUntil(
                  '/login',
                  (route) => false,
                );
              }
            },
            type: AppButtonType.primary,
            text: AppLocalizations.of(context)!.common_confirm,
            size: AppButtonSize.small,
          ),
        ],
      ),
    );
  }
```

- [ ] **Step 5: Update reset game dialog to use localization**

Replace _showResetGameDialog method in settings_screen.dart (around line 376-420):

```dart
  void _showResetGameDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryMid,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
        title: Text(
          AppLocalizations.of(context)!.dialog_reset_title,
          style: AppTextStyles.h3,
        ),
        content: Text(
          AppLocalizations.of(context)!.dialog_reset_message,
          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          AppButton(
            onPressed: () => Navigator.of(context).pop(),
            type: AppButtonType.secondary,
            text: AppLocalizations.of(context)!.common_cancel,
            size: AppButtonSize.small,
          ),
          AppButton(
            onPressed: () async {
              Navigator.of(context).pop();

              final gameProvider = Provider.of<GameProvider>(context, listen: false);
              await gameProvider.resetGame();

              if (context.mounted) {
                FloatingNotification.showSuccess(
                  context,
                  AppLocalizations.of(context)!.notification_reset_success,
                );
              }
            },
            type: AppButtonType.danger,
            text: AppLocalizations.of(context)!.common_confirm,
            size: AppButtonSize.small,
          ),
        ],
      ),
    );
  }
```

- [ ] **Step 6: Update _showComingSoon method to use localization**

Replace _showComingSoon method in settings_screen.dart (around line 422-427):

```dart
  void _showComingSoon(BuildContext context, String feature) {
    FloatingNotification.showInfo(
      context,
      AppLocalizations.of(context)!.notification_coming_soon(feature),
    );
  }
```

- [ ] **Step 7: Update export/import save action tiles**

Replace the export/import action tiles in settings_screen.dart (around line 116-128):

```dart
                    _buildActionTile(
                      AppLocalizations.of(context)!.settings_game_export,
                      AppLocalizations.of(context)!.settings_game_export_desc,
                      Icons.file_download,
                      AppColors.spiritBlue,
                      () => _showComingSoon(context, AppLocalizations.of(context)!.settings_game_export),
                    ),
                    _buildActionTile(
                      AppLocalizations.of(context)!.settings_game_import,
                      AppLocalizations.of(context)!.settings_game_import_desc,
                      Icons.file_upload,
                      AppColors.jadeGreen,
                      () => _showComingSoon(context, AppLocalizations.of(context)!.settings_game_import),
                    ),
```

- [ ] **Step 8: Run app to test dialog translations**

Run: `flutter run`
Expected: All dialogs show translated text

- [ ] **Step 9: Test logout dialog in both languages**

Manual test:
1. Switch to English
2. Tap logout button
3. Verify dialog shows English text
4. Cancel and switch to Chinese
5. Tap logout button
6. Verify dialog shows Chinese text

- [ ] **Step 10: Commit dialog translations**

```bash
git add lib/l10n/ lib/screens/settings_screen.dart
git commit -m "feat: add dialog translations and update settings dialogs"
```

### Task 8: Add About Section Translations

**Files:**
- Modify: `lib/l10n/app_zh.arb`
- Modify: `lib/l10n/app_en.arb`
- Modify: `lib/screens/settings_screen.dart:133-152`

- [ ] **Step 1: Add about section translations to app_zh.arb**

Add to `lib/l10n/app_zh.arb`:

```json
  "settings_about_title": "关于游戏",
  "@settings_about_title": {
    "description": "About section title"
  },
  "settings_about_game_name": "游戏名称",
  "@settings_about_game_name": {
    "description": "Game name label"
  },
  "settings_about_game_name_value": "修仙之路",
  "@settings_about_game_name_value": {
    "description": "Game name value"
  },
  "settings_about_version": "版本",
  "@settings_about_version": {
    "description": "Version label"
  },
  "settings_about_developer": "开发者",
  "@settings_about_developer": {
    "description": "Developer label"
  },
  "settings_about_engine": "引擎",
  "@settings_about_engine": {
    "description": "Engine label"
  },
  "settings_about_check_update": "检查更新",
  "@settings_about_check_update": {
    "description": "Check update button"
  },
  "settings_about_check_update_desc": "检查是否有新版本",
  "@settings_about_check_update_desc": {
    "description": "Check update description"
  }
```

- [ ] **Step 2: Add about section translations to app_en.arb**

Add to `lib/l10n/app_en.arb`:

```json
  "settings_about_title": "About Game",
  "settings_about_game_name": "Game Name",
  "settings_about_game_name_value": "Immortal Cultivation",
  "settings_about_version": "Version",
  "settings_about_developer": "Developer",
  "settings_about_engine": "Engine",
  "settings_about_check_update": "Check for Updates",
  "settings_about_check_update_desc": "Check if new version is available"
```

- [ ] **Step 3: Regenerate localization code**

Run: `flutter gen-l10n`
Expected: Code regenerated successfully

- [ ] **Step 4: Update about section in settings_screen.dart**

Replace the about section (around line 133-152):

```dart
                // 关于游戏卡片
                _buildSettingsCard(
                  AppLocalizations.of(context)!.settings_about_title,
                  Icons.info,
                  [
                    _buildInfoTile(
                      AppLocalizations.of(context)!.settings_about_game_name,
                      AppLocalizations.of(context)!.settings_about_game_name_value,
                    ),
                    _buildInfoTile(
                      AppLocalizations.of(context)!.settings_about_version,
                      '1.0.0',
                    ),
                    _buildInfoTile(
                      AppLocalizations.of(context)!.settings_about_developer,
                      'Hanson',
                    ),
                    _buildInfoTile(
                      AppLocalizations.of(context)!.settings_about_engine,
                      'Flutter 3.9.2',
                    ),
                    SizedBox(height: AppSpacing.md),
                    _buildActionTile(
                      AppLocalizations.of(context)!.settings_about_check_update,
                      AppLocalizations.of(context)!.settings_about_check_update_desc,
                      Icons.system_update,
                      AppColors.flameRed,
                      () => _showComingSoon(context, AppLocalizations.of(context)!.settings_about_check_update),
                    ),
                  ],
                ),
```

- [ ] **Step 5: Run app to test about section**

Run: `flutter run`
Expected: About section shows translated text

- [ ] **Step 6: Test about section in both languages**

Manual test:
1. View about section in Chinese
2. Switch to English
3. Verify about section updates to English

- [ ] **Step 7: Commit about section translations**

```bash
git add lib/l10n/ lib/screens/settings_screen.dart
git commit -m "feat: add about section translations"
```

### Task 9: Final Testing and Documentation

**Files:**
- Create: `docs/i18n-guide.md`

- [ ] **Step 1: Comprehensive language switching test**

Manual test checklist:
1. Launch app (should default to Chinese)
2. Navigate to settings
3. Verify all settings text is in Chinese
4. Switch to English
5. Verify all settings text updates to English immediately
6. Test all buttons and dialogs in English
7. Switch back to Chinese
8. Verify everything returns to Chinese

- [ ] **Step 2: Test persistence across app restarts**

Manual test:
1. Set language to English
2. Close app completely
3. Reopen app
4. Navigate to settings
5. Verify language is still English

- [ ] **Step 3: Test first launch behavior**

Manual test:
1. Clear app data
2. Launch app
3. Verify default language is Chinese

- [ ] **Step 4: Create i18n documentation**

Create `docs/i18n-guide.md`:

```markdown
# Internationalization Guide

## Overview

This app uses Flutter's official intl package with ARB files for translations.

## Supported Languages

- Chinese (Simplified) - `zh_CN` (default)
- English (US) - `en_US`

## Adding New Translations

### 1. Add to ARB files

Add the key and translation to both files:
- `lib/l10n/app_zh.arb` (Chinese)
- `lib/l10n/app_en.arb` (English)

Example:
```json
// app_zh.arb
{
  "my_new_key": "我的新文本",
  "@my_new_key": {
    "description": "Description of what this text is for"
  }
}

// app_en.arb
{
  "my_new_key": "My new text"
}
```

### 2. Regenerate code

Run: `flutter gen-l10n`

### 3. Use in code

```dart
Text(AppLocalizations.of(context)!.my_new_key)
```

## Translation Key Naming Convention

Format: `category_subcategory_element`

Categories:
- `common_` - Shared across app
- `settings_` - Settings screen
- `login_` - Login/register screens
- `game_` - Main game screen
- `dialog_` - Dialog content
- `notification_` - Toast messages
- `error_` - Error messages

## Translations with Variables

ARB file:
```json
{
  "player_level": "等级 {level}",
  "@player_level": {
    "placeholders": {
      "level": {
        "type": "int"
      }
    }
  }
}
```

Usage:
```dart
Text(AppLocalizations.of(context)!.player_level(playerLevel))
```

## Testing

Always test new translations in both languages before committing.

## Future Work

- Add more languages (Japanese, Korean, etc.)
- Translate remaining screens
- Add language-specific fonts
```

- [ ] **Step 5: Run all tests**

Run: `flutter test`
Expected: All tests pass

- [ ] **Step 6: Verify no hardcoded strings remain in settings screen**

Run: `grep -n "Text('.*[一-龥]" lib/screens/settings_screen.dart`
Expected: No matches (all Chinese text should use AppLocalizations)

- [ ] **Step 7: Commit documentation**

```bash
git add docs/i18n-guide.md
git commit -m "docs: add internationalization guide"
```

- [ ] **Step 8: Create final summary commit**

```bash
git add -A
git commit -m "feat: complete i18n implementation for settings screen

- Added Flutter intl with ARB files
- Created LocaleProvider for locale state management
- Added language switcher UI in settings
- Translated all settings screen text
- Added persistence with SharedPreferences
- Supports Chinese (default) and English

Closes #[issue-number]"
```

---

## Spec Coverage Review

✅ **Goal 1:** Support both Chinese and English - Implemented via ARB files
✅ **Goal 2:** Language switcher in settings - Implemented with dialog UI
✅ **Goal 3:** Persist language preference - Implemented via SharedPreferences
✅ **Goal 4:** Use Flutter intl system - Implemented with ARB + code generation
✅ **Goal 5:** Type-safe translation access - Implemented via AppLocalizations

**Phase 1 (Foundation):** Tasks 1-4 ✅
**Phase 2 (Settings Screen):** Tasks 5-8 ✅
**Phase 7 (Polish & Testing):** Task 9 ✅

**Note:** This plan covers Phase 1, 2, and 7 from the spec. Phases 3-6 (translating other screens and game content) are intentionally deferred for future implementation to keep this plan focused and deliverable.

---

## End of Plan

Total tasks: 9
Estimated time: 2-3 hours

