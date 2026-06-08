import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// Settings screen title
  ///
  /// In zh, this message translates to:
  /// **'游戏设置'**
  String get settings_title;

  /// Audio settings card title
  ///
  /// In zh, this message translates to:
  /// **'音效设置'**
  String get settings_audio_title;

  /// Background music toggle
  ///
  /// In zh, this message translates to:
  /// **'背景音乐'**
  String get settings_audio_music;

  /// Background music description
  ///
  /// In zh, this message translates to:
  /// **'开启/关闭背景音乐'**
  String get settings_audio_music_desc;

  /// Music volume slider
  ///
  /// In zh, this message translates to:
  /// **'音乐音量'**
  String get settings_audio_music_volume;

  /// Music volume description
  ///
  /// In zh, this message translates to:
  /// **'调节背景音乐音量'**
  String get settings_audio_music_volume_desc;

  /// Sound effects toggle
  ///
  /// In zh, this message translates to:
  /// **'音效'**
  String get settings_audio_sfx;

  /// Sound effects description
  ///
  /// In zh, this message translates to:
  /// **'开启/关闭游戏音效'**
  String get settings_audio_sfx_desc;

  /// SFX volume slider
  ///
  /// In zh, this message translates to:
  /// **'音效音量'**
  String get settings_audio_sfx_volume;

  /// SFX volume description
  ///
  /// In zh, this message translates to:
  /// **'调节游戏音效音量'**
  String get settings_audio_sfx_volume_desc;

  /// Test sound effects button
  ///
  /// In zh, this message translates to:
  /// **'测试音效'**
  String get settings_audio_test_sfx;

  /// Test music button
  ///
  /// In zh, this message translates to:
  /// **'测试音乐'**
  String get settings_audio_test_music;

  /// Language settings card title
  ///
  /// In zh, this message translates to:
  /// **'语言设置'**
  String get settings_language_title;

  /// Current language label
  ///
  /// In zh, this message translates to:
  /// **'当前语言'**
  String get settings_language_current;

  /// Select language action
  ///
  /// In zh, this message translates to:
  /// **'选择语言'**
  String get settings_language_select;

  /// Chinese Simplified language name
  ///
  /// In zh, this message translates to:
  /// **'中文 (简体)'**
  String get languageChineseSimplified;

  /// English language name
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Game settings card title
  ///
  /// In zh, this message translates to:
  /// **'游戏设置'**
  String get settings_game_title;

  /// Logout button
  ///
  /// In zh, this message translates to:
  /// **'登出账号'**
  String get settings_game_logout;

  /// Logout description
  ///
  /// In zh, this message translates to:
  /// **'退出当前账号并返回登录界面'**
  String get settings_game_logout_desc;

  /// Reset game data button
  ///
  /// In zh, this message translates to:
  /// **'重置游戏数据'**
  String get settings_game_reset;

  /// Reset game description
  ///
  /// In zh, this message translates to:
  /// **'清除所有游戏进度和数据'**
  String get settings_game_reset_desc;

  /// Confirm button
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get common_confirm;

  /// Cancel button
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get common_cancel;

  /// Save button
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get common_save;

  /// Delete button
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get common_delete;

  /// Close button
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get common_close;

  /// Back button
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get common_back;

  /// Next button
  ///
  /// In zh, this message translates to:
  /// **'下一步'**
  String get common_next;

  /// Loading message
  ///
  /// In zh, this message translates to:
  /// **'加载中...'**
  String get common_loading;

  /// Logout dialog title
  ///
  /// In zh, this message translates to:
  /// **'登出账号'**
  String get dialog_logout_title;

  /// Logout dialog message
  ///
  /// In zh, this message translates to:
  /// **'确定要退出当前账号吗？\n您可以稍后重新登录继续游戏。'**
  String get dialog_logout_message;

  /// Reset game dialog title
  ///
  /// In zh, this message translates to:
  /// **'重置游戏数据'**
  String get dialog_reset_title;

  /// Reset game dialog message
  ///
  /// In zh, this message translates to:
  /// **'确定要重置所有游戏数据吗？此操作不可撤销！'**
  String get dialog_reset_message;

  /// Reset success notification
  ///
  /// In zh, this message translates to:
  /// **'游戏数据已重置'**
  String get notification_reset_success;

  /// Coming soon notification
  ///
  /// In zh, this message translates to:
  /// **'{feature} 功能即将推出'**
  String notification_coming_soon(String feature);

  /// Export save button
  ///
  /// In zh, this message translates to:
  /// **'导出存档'**
  String get settings_game_export;

  /// Export save description
  ///
  /// In zh, this message translates to:
  /// **'导出游戏存档数据'**
  String get settings_game_export_desc;

  /// Import save button
  ///
  /// In zh, this message translates to:
  /// **'导入存档'**
  String get settings_game_import;

  /// Import save description
  ///
  /// In zh, this message translates to:
  /// **'导入游戏存档数据'**
  String get settings_game_import_desc;

  /// About game card title
  ///
  /// In zh, this message translates to:
  /// **'关于游戏'**
  String get settings_about_title;

  /// Game name label
  ///
  /// In zh, this message translates to:
  /// **'游戏名称'**
  String get settings_about_game_name;

  /// Game name value
  ///
  /// In zh, this message translates to:
  /// **'修仙之路'**
  String get settings_about_game_name_value;

  /// Version label
  ///
  /// In zh, this message translates to:
  /// **'版本'**
  String get settings_about_version;

  /// Developer label
  ///
  /// In zh, this message translates to:
  /// **'开发者'**
  String get settings_about_developer;

  /// Engine label
  ///
  /// In zh, this message translates to:
  /// **'引擎'**
  String get settings_about_engine;

  /// Check for updates button
  ///
  /// In zh, this message translates to:
  /// **'检查更新'**
  String get settings_about_check_update;

  /// Check for updates description
  ///
  /// In zh, this message translates to:
  /// **'检查是否有新版本'**
  String get settings_about_check_update_desc;

  /// Game title on splash screen
  ///
  /// In zh, this message translates to:
  /// **'修仙之路'**
  String get splash_game_title;

  /// Loading text on splash screen
  ///
  /// In zh, this message translates to:
  /// **'正在启动...'**
  String get splash_loading;

  /// Game title on login screen
  ///
  /// In zh, this message translates to:
  /// **'修仙之路'**
  String get login_game_title;

  /// Welcome message on login screen
  ///
  /// In zh, this message translates to:
  /// **'欢迎回来，道友'**
  String get login_welcome;

  /// Login card title
  ///
  /// In zh, this message translates to:
  /// **'账号登录'**
  String get login_card_title;

  /// Username label
  ///
  /// In zh, this message translates to:
  /// **'用户名'**
  String get login_form_username;

  /// Username hint text
  ///
  /// In zh, this message translates to:
  /// **'请输入用户名'**
  String get login_form_username_hint;

  /// Password label
  ///
  /// In zh, this message translates to:
  /// **'密码'**
  String get login_form_password;

  /// Password hint text
  ///
  /// In zh, this message translates to:
  /// **'请输入密码'**
  String get login_form_password_hint;

  /// Login button text
  ///
  /// In zh, this message translates to:
  /// **'登录'**
  String get login_button_submit;

  /// No account text
  ///
  /// In zh, this message translates to:
  /// **'还没有账号？'**
  String get login_no_account;

  /// Register link text
  ///
  /// In zh, this message translates to:
  /// **'立即注册'**
  String get login_register_link;

  /// Empty fields error message
  ///
  /// In zh, this message translates to:
  /// **'请输入用户名和密码'**
  String get login_error_empty;

  /// Invalid credentials error
  ///
  /// In zh, this message translates to:
  /// **'用户名或密码错误'**
  String get login_error_invalid;

  /// Login failed prefix
  ///
  /// In zh, this message translates to:
  /// **'登录失败: '**
  String get login_error_failed;

  /// Connection error message
  ///
  /// In zh, this message translates to:
  /// **'无法连接到服务器\n请检查网络连接'**
  String get login_error_connection;

  /// Timeout error message
  ///
  /// In zh, this message translates to:
  /// **'连接超时\n请检查网络状态'**
  String get login_error_timeout;

  /// Quick login button text
  ///
  /// In zh, this message translates to:
  /// **'快捷登录'**
  String get login_button_quick;

  /// Create new account button text
  ///
  /// In zh, this message translates to:
  /// **'创建新账号'**
  String get login_button_create_account;

  /// Hint text for using credentials
  ///
  /// In zh, this message translates to:
  /// **'使用账号密码登录游戏'**
  String get login_hint_use_credentials;

  /// Game title on register screen
  ///
  /// In zh, this message translates to:
  /// **'修仙之路'**
  String get register_game_title;

  /// Subtitle on register screen
  ///
  /// In zh, this message translates to:
  /// **'创建你的修仙账号'**
  String get register_subtitle;

  /// Register card title
  ///
  /// In zh, this message translates to:
  /// **'账号注册'**
  String get register_card_title;

  /// Username label
  ///
  /// In zh, this message translates to:
  /// **'用户名'**
  String get register_form_username;

  /// Username hint text
  ///
  /// In zh, this message translates to:
  /// **'4-20个字符，字母数字下划线'**
  String get register_form_username_hint;

  /// Password label
  ///
  /// In zh, this message translates to:
  /// **'密码'**
  String get register_form_password;

  /// Password hint text
  ///
  /// In zh, this message translates to:
  /// **'6-50个字符'**
  String get register_form_password_hint;

  /// Confirm password label
  ///
  /// In zh, this message translates to:
  /// **'确认密码'**
  String get register_form_confirm_password;

  /// Confirm password hint text
  ///
  /// In zh, this message translates to:
  /// **'再次输入密码'**
  String get register_form_confirm_password_hint;

  /// Next step button text
  ///
  /// In zh, this message translates to:
  /// **'下一步：创建角色'**
  String get register_button_next;

  /// Hint about next step after registration
  ///
  /// In zh, this message translates to:
  /// **'注册后将进入角色创建界面'**
  String get register_hint_next_step;

  /// Empty fields error message
  ///
  /// In zh, this message translates to:
  /// **'请填写所有字段'**
  String get register_error_empty;

  /// Username format error message
  ///
  /// In zh, this message translates to:
  /// **'用户名格式不正确\n4-20个字符，仅限字母数字下划线'**
  String get register_error_username_format;

  /// Password length error message
  ///
  /// In zh, this message translates to:
  /// **'密码长度必须在6-50个字符之间'**
  String get register_error_password_length;

  /// Password mismatch error message
  ///
  /// In zh, this message translates to:
  /// **'两次输入的密码不一致'**
  String get register_error_password_mismatch;

  /// Registration failed prefix
  ///
  /// In zh, this message translates to:
  /// **'注册失败: '**
  String get register_error_failed;

  /// Cultivation navigation tab
  ///
  /// In zh, this message translates to:
  /// **'修炼'**
  String get main_nav_cultivation;

  /// Character navigation tab
  ///
  /// In zh, this message translates to:
  /// **'人物'**
  String get main_nav_character;

  /// Technique navigation tab
  ///
  /// In zh, this message translates to:
  /// **'功法'**
  String get main_nav_technique;

  /// Guild navigation tab
  ///
  /// In zh, this message translates to:
  /// **'工会'**
  String get main_nav_guild;

  /// Shop navigation tab
  ///
  /// In zh, this message translates to:
  /// **'商店'**
  String get main_nav_shop;

  /// Battle navigation tab
  ///
  /// In zh, this message translates to:
  /// **'战斗'**
  String get main_nav_battle;

  /// More menu tooltip
  ///
  /// In zh, this message translates to:
  /// **'更多'**
  String get main_tooltip_more;

  /// Click to start music tooltip
  ///
  /// In zh, this message translates to:
  /// **'点击启动音乐'**
  String get main_tooltip_music_start;

  /// Click to turn off music tooltip
  ///
  /// In zh, this message translates to:
  /// **'点击关闭音乐'**
  String get main_tooltip_music_off;

  /// Click to turn on music tooltip
  ///
  /// In zh, this message translates to:
  /// **'点击开启音乐'**
  String get main_tooltip_music_on;

  /// Task menu item
  ///
  /// In zh, this message translates to:
  /// **'任务'**
  String get main_menu_task;

  /// Achievement menu item
  ///
  /// In zh, this message translates to:
  /// **'成就'**
  String get main_menu_achievement;

  /// World Boss menu item
  ///
  /// In zh, this message translates to:
  /// **'世界Boss'**
  String get main_menu_world_boss;

  /// Settings menu item
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get main_menu_settings;

  /// Cloud test menu item
  ///
  /// In zh, this message translates to:
  /// **'云端测试'**
  String get main_menu_cloud_test;

  /// Music system started notification
  ///
  /// In zh, this message translates to:
  /// **'🎵 音效系统已启动'**
  String get main_notif_music_started;

  /// Music turned off notification
  ///
  /// In zh, this message translates to:
  /// **'🔇 音乐已关闭'**
  String get main_notif_music_off;

  /// Music turned on notification
  ///
  /// In zh, this message translates to:
  /// **'🎵 音乐已开启'**
  String get main_notif_music_on;

  /// Music hint notification
  ///
  /// In zh, this message translates to:
  /// **'🎵 点击右上角音乐按钮启动背景音乐'**
  String get main_notif_music_hint;

  /// Test materials added notification
  ///
  /// In zh, this message translates to:
  /// **'🎁 已添加制作材料用于测试！\n灵草x10, 血莲x8, 蓝晶x6\n铁矿x15, 钢材x12, 魔晶x5\n灵石+500'**
  String get main_notif_test_materials;

  /// Add test materials tooltip
  ///
  /// In zh, this message translates to:
  /// **'添加制作材料'**
  String get main_tooltip_test_materials;

  /// Next breakthrough time
  ///
  /// In zh, this message translates to:
  /// **'下次突破：{years}道年'**
  String main_breakthrough_next(int years);

  /// Real breakthrough time title
  ///
  /// In zh, this message translates to:
  /// **'真实突破时间'**
  String get main_breakthrough_time_title;

  /// Breakthrough completed message
  ///
  /// In zh, this message translates to:
  /// **'已完成突破！'**
  String get main_breakthrough_time_completed;

  /// Breakthrough time with hours
  ///
  /// In zh, this message translates to:
  /// **'{hours}小时{minutes}分钟{seconds}秒'**
  String main_breakthrough_time_hours(int hours, int minutes, int seconds);

  /// Breakthrough time with minutes
  ///
  /// In zh, this message translates to:
  /// **'{minutes}分钟{seconds}秒'**
  String main_breakthrough_time_minutes(int minutes, int seconds);

  /// Breakthrough time with seconds only
  ///
  /// In zh, this message translates to:
  /// **'{seconds}秒'**
  String main_breakthrough_time_seconds(int seconds);

  /// No experience pills notification
  ///
  /// In zh, this message translates to:
  /// **'💊 你没有经验丹'**
  String get main_pill_no_pills;

  /// Use experience pill dialog title
  ///
  /// In zh, this message translates to:
  /// **'服用经验丹'**
  String get main_pill_dialog_title;

  /// Current pill count label
  ///
  /// In zh, this message translates to:
  /// **'当前拥有:'**
  String get main_pill_current_count;

  /// Pill count value
  ///
  /// In zh, this message translates to:
  /// **'{count} 个'**
  String main_pill_count_value(int count);

  /// Use count label
  ///
  /// In zh, this message translates to:
  /// **'使用数量: {count}'**
  String main_pill_use_count(int count);

  /// Pill effect preview
  ///
  /// In zh, this message translates to:
  /// **'获得 {exp} 点经验值'**
  String main_pill_effect_preview(int exp);

  /// Confirm use button
  ///
  /// In zh, this message translates to:
  /// **'确定使用'**
  String get main_pill_use_confirm;

  /// Pill use success notification
  ///
  /// In zh, this message translates to:
  /// **'💊 成功使用了 {count} 个经验丹，获得 {exp} 点经验值'**
  String main_pill_use_success(int count, int exp);

  /// Pill use failed notification
  ///
  /// In zh, this message translates to:
  /// **'💊 使用失败，经验丹数量不足'**
  String get main_pill_use_failed;

  /// Pharmacy dialog title
  ///
  /// In zh, this message translates to:
  /// **'药堂 - 丹药制作'**
  String get main_pharmacy_title;

  /// Experience pill name
  ///
  /// In zh, this message translates to:
  /// **'经验丹'**
  String get main_pharmacy_exp_pill;

  /// Experience pill description
  ///
  /// In zh, this message translates to:
  /// **'提升50点经验值'**
  String get main_pharmacy_exp_pill_desc;

  /// Healing pill name
  ///
  /// In zh, this message translates to:
  /// **'疗伤丹'**
  String get main_pharmacy_healing_pill;

  /// Healing pill description
  ///
  /// In zh, this message translates to:
  /// **'恢复100点生命值'**
  String get main_pharmacy_healing_pill_desc;

  /// Mana pill name
  ///
  /// In zh, this message translates to:
  /// **'回灵丹'**
  String get main_pharmacy_mana_pill;

  /// Mana pill description
  ///
  /// In zh, this message translates to:
  /// **'恢复80点法力值'**
  String get main_pharmacy_mana_pill_desc;

  /// Materials needed label
  ///
  /// In zh, this message translates to:
  /// **'所需材料:'**
  String get main_pharmacy_materials_needed;

  /// Craft button
  ///
  /// In zh, this message translates to:
  /// **'制作'**
  String get main_pharmacy_craft_button;

  /// Craft success notification
  ///
  /// In zh, this message translates to:
  /// **'🧪 成功制作了 {item}！'**
  String main_craft_success(String item);

  /// Insufficient spirit stones notification
  ///
  /// In zh, this message translates to:
  /// **'💎 灵石不足！需要 {needed} 灵石'**
  String main_craft_insufficient_stones(int needed);

  /// Insufficient material notification
  ///
  /// In zh, this message translates to:
  /// **'🧪 {material} 不足！需要 {needed} 个，当前只有 {current} 个'**
  String main_craft_insufficient_material(
    String material,
    int needed,
    int current,
  );

  /// Blacksmith dialog title
  ///
  /// In zh, this message translates to:
  /// **'铁匠铺'**
  String get main_blacksmith_title;

  /// Weapon crafting tab
  ///
  /// In zh, this message translates to:
  /// **'武器打造'**
  String get main_blacksmith_tab_craft;

  /// Equipment enhancement tab
  ///
  /// In zh, this message translates to:
  /// **'装备强化'**
  String get main_blacksmith_tab_enhance;

  /// Iron sword name
  ///
  /// In zh, this message translates to:
  /// **'铁剑'**
  String get main_blacksmith_iron_sword;

  /// Iron sword description
  ///
  /// In zh, this message translates to:
  /// **'攻击力 +15'**
  String get main_blacksmith_iron_sword_desc;

  /// Steel blade name
  ///
  /// In zh, this message translates to:
  /// **'钢刀'**
  String get main_blacksmith_steel_blade;

  /// Steel blade description
  ///
  /// In zh, this message translates to:
  /// **'攻击力 +25'**
  String get main_blacksmith_steel_blade_desc;

  /// Magic staff name
  ///
  /// In zh, this message translates to:
  /// **'法杖'**
  String get main_blacksmith_magic_staff;

  /// Magic staff description
  ///
  /// In zh, this message translates to:
  /// **'法力值 +30'**
  String get main_blacksmith_magic_staff_desc;

  /// Forge button
  ///
  /// In zh, this message translates to:
  /// **'打造'**
  String get main_blacksmith_forge_button;

  /// Forge success notification
  ///
  /// In zh, this message translates to:
  /// **'⚔️ 成功打造了 {weapon}！'**
  String main_forge_success(String weapon);

  /// Forge insufficient material notification
  ///
  /// In zh, this message translates to:
  /// **'🔨 {material} 不足！需要 {needed} 个，当前只有 {current} 个'**
  String main_forge_insufficient_material(
    String material,
    int needed,
    int current,
  );

  /// No equipment in inventory title
  ///
  /// In zh, this message translates to:
  /// **'背包中没有装备'**
  String get main_enhance_empty_title;

  /// No equipment in inventory subtitle
  ///
  /// In zh, this message translates to:
  /// **'去地图探索获取装备吧！'**
  String get main_enhance_empty_subtitle;

  /// Select equipment to synthesize title
  ///
  /// In zh, this message translates to:
  /// **'选择装备进行合成'**
  String get main_enhance_select_title;

  /// Enhancement requirements
  ///
  /// In zh, this message translates to:
  /// **'需要3个相同装备 • 消耗100灵石 • 属性提升30%'**
  String get main_enhance_requirements;

  /// Can synthesize label
  ///
  /// In zh, this message translates to:
  /// **'可合成'**
  String get main_enhance_can_synthesize;

  /// Equipment synthesis dialog title
  ///
  /// In zh, this message translates to:
  /// **'装备合成'**
  String get main_enhance_dialog_title;

  /// Synthesis confirmation question
  ///
  /// In zh, this message translates to:
  /// **'确定要合成吗？'**
  String get main_enhance_dialog_confirm;

  /// Synthesis cost
  ///
  /// In zh, this message translates to:
  /// **'消耗：{cost}灵石'**
  String main_enhance_dialog_cost(int cost);

  /// Synthesis attribute bonus
  ///
  /// In zh, this message translates to:
  /// **'属性提升：+30%'**
  String get main_enhance_dialog_bonus;

  /// Synthesis input items
  ///
  /// In zh, this message translates to:
  /// **'3个 {name}'**
  String main_enhance_dialog_input(String name);

  /// Synthesis output item
  ///
  /// In zh, this message translates to:
  /// **'1个更强的{name}'**
  String main_enhance_dialog_output(String name);

  /// Synthesize button
  ///
  /// In zh, this message translates to:
  /// **'合成'**
  String get main_enhance_dialog_synthesize;

  /// Insufficient spirit stones for enhancement
  ///
  /// In zh, this message translates to:
  /// **'灵石不足！'**
  String get main_enhance_insufficient_stones;

  /// Need 3 same equipment
  ///
  /// In zh, this message translates to:
  /// **'需要3个相同装备！'**
  String get main_enhance_insufficient_equipment;

  /// Enhancement success notification
  ///
  /// In zh, this message translates to:
  /// **'✨ 合成成功！获得{name}'**
  String main_enhance_success(String name);

  /// Character stats section title
  ///
  /// In zh, this message translates to:
  /// **'属性'**
  String get character_stats_title;

  /// Attack stat label
  ///
  /// In zh, this message translates to:
  /// **'攻击力'**
  String get character_stats_attack;

  /// Defense stat label
  ///
  /// In zh, this message translates to:
  /// **'防御力'**
  String get character_stats_defense;

  /// Health stat label
  ///
  /// In zh, this message translates to:
  /// **'生命值'**
  String get character_stats_health;

  /// Mana stat label
  ///
  /// In zh, this message translates to:
  /// **'法力值'**
  String get character_stats_mana;

  /// Cultivation section title
  ///
  /// In zh, this message translates to:
  /// **'修炼'**
  String get character_cultivation_title;

  /// Cultivation realm label
  ///
  /// In zh, this message translates to:
  /// **'境界'**
  String get character_cultivation_realm;

  /// Level label
  ///
  /// In zh, this message translates to:
  /// **'等级'**
  String get character_cultivation_level;

  /// Experience label
  ///
  /// In zh, this message translates to:
  /// **'经验'**
  String get character_cultivation_exp;

  /// Resources section title
  ///
  /// In zh, this message translates to:
  /// **'资源'**
  String get character_resources_title;

  /// Spirit stones label
  ///
  /// In zh, this message translates to:
  /// **'灵石'**
  String get character_resources_spirit_stones;

  /// Health bar label
  ///
  /// In zh, this message translates to:
  /// **'生命'**
  String get character_health_bar;

  /// Mana bar label
  ///
  /// In zh, this message translates to:
  /// **'法力'**
  String get character_mana_bar;

  /// Weapon equipment slot label
  ///
  /// In zh, this message translates to:
  /// **'武器'**
  String get character_equipment_weapon;

  /// Armor equipment slot label
  ///
  /// In zh, this message translates to:
  /// **'护甲'**
  String get character_equipment_armor;

  /// Shoes equipment slot label
  ///
  /// In zh, this message translates to:
  /// **'鞋子'**
  String get character_equipment_shoes;

  /// Gloves equipment slot label
  ///
  /// In zh, this message translates to:
  /// **'护腕'**
  String get character_equipment_gloves;

  /// Hat equipment slot label
  ///
  /// In zh, this message translates to:
  /// **'帽子'**
  String get character_equipment_hat;

  /// Accessory slot 1 label
  ///
  /// In zh, this message translates to:
  /// **'饰品1'**
  String get character_equipment_accessory1;

  /// Accessory slot 2 label
  ///
  /// In zh, this message translates to:
  /// **'饰品2'**
  String get character_equipment_accessory2;

  /// Accessory slot 3 label
  ///
  /// In zh, this message translates to:
  /// **'饰品3'**
  String get character_equipment_accessory3;

  /// Auto equip all button
  ///
  /// In zh, this message translates to:
  /// **'一键装备'**
  String get character_auto_equip_button;

  /// Auto equip success notification
  ///
  /// In zh, this message translates to:
  /// **'✨ 一键装备完成！装备了 {count} 件装备'**
  String character_auto_equip_success(int count);

  /// No items to auto equip notification
  ///
  /// In zh, this message translates to:
  /// **'💡 没有找到可装备的装备'**
  String get character_auto_equip_no_items;

  /// Auto equip complete message
  ///
  /// In zh, this message translates to:
  /// **'✨ 一键装备完成！'**
  String get character_auto_equip_complete;

  /// Equipped count message
  ///
  /// In zh, this message translates to:
  /// **'装备了 {count} 件'**
  String character_auto_equip_equipped_count(int count);

  /// Replaced count message
  ///
  /// In zh, this message translates to:
  /// **'替换了 {count} 件'**
  String character_auto_equip_replaced_count(int count);

  /// Already best configuration notification
  ///
  /// In zh, this message translates to:
  /// **'💡 当前装备已是最佳配置'**
  String get character_auto_equip_best_config;

  /// Equipment equipped notification
  ///
  /// In zh, this message translates to:
  /// **'✨ 已装备: {name}'**
  String character_equip_success(String name);

  /// Equipment unequipped notification
  ///
  /// In zh, this message translates to:
  /// **'📦 装备已卸载'**
  String get character_unequip_success;

  /// Unequip button in dialog
  ///
  /// In zh, this message translates to:
  /// **'卸载'**
  String get character_dialog_unequip;

  /// Select equipment dialog title
  ///
  /// In zh, this message translates to:
  /// **'选择{slot}'**
  String character_dialog_select_equipment(String slot);

  /// Select equipment to equip message
  ///
  /// In zh, this message translates to:
  /// **'选择要装备的{slot}'**
  String character_dialog_select_to_equip(String slot);

  /// No available equipment message
  ///
  /// In zh, this message translates to:
  /// **'背包中没有可用的{slot}'**
  String character_dialog_no_available(String slot);

  /// Equip slot synthesis message
  ///
  /// In zh, this message translates to:
  /// **'装备 {slot}: {name}'**
  String character_synthesis_equip_slot(String slot, String name);

  /// Replace slot synthesis message
  ///
  /// In zh, this message translates to:
  /// **'替换 {slot}: {oldName} → {newName}'**
  String character_synthesis_replace_slot(
    String slot,
    String oldName,
    String newName,
  );

  /// Death screen title
  ///
  /// In zh, this message translates to:
  /// **'你已死亡'**
  String get map_death_title;

  /// Respawn countdown text
  ///
  /// In zh, this message translates to:
  /// **'秒后复活'**
  String get map_respawn_countdown;

  /// Enemy count display
  ///
  /// In zh, this message translates to:
  /// **'敌人: {count}'**
  String map_enemies_count(int count);

  /// Nearest enemy distance display
  ///
  /// In zh, this message translates to:
  /// **'最近敌人距离: {distance}'**
  String map_nearest_enemy(int distance);

  /// Boss room screen title
  ///
  /// In zh, this message translates to:
  /// **'世界Boss房间'**
  String get boss_room_title;

  /// No character warning
  ///
  /// In zh, this message translates to:
  /// **'请先创建或加载角色'**
  String get boss_room_no_character;

  /// Damage ranking title
  ///
  /// In zh, this message translates to:
  /// **'伤害排行'**
  String get boss_room_damage_ranking;

  /// Unknown boss name
  ///
  /// In zh, this message translates to:
  /// **'未知Boss'**
  String get boss_room_unknown_boss;

  /// Boss defeated status
  ///
  /// In zh, this message translates to:
  /// **'已被击败，等待刷新'**
  String get boss_room_status_defeated;

  /// Boss not spawned status
  ///
  /// In zh, this message translates to:
  /// **'Boss未出现'**
  String get boss_room_status_not_spawned;

  /// Boss fighting status
  ///
  /// In zh, this message translates to:
  /// **'战斗中'**
  String get boss_room_status_fighting;

  /// My status section title
  ///
  /// In zh, this message translates to:
  /// **'我的状态'**
  String get boss_room_my_status;

  /// Health display
  ///
  /// In zh, this message translates to:
  /// **'生命: {current} / {max}'**
  String boss_room_health(String current, String max);

  /// Realm display
  ///
  /// In zh, this message translates to:
  /// **'境界: {realm}'**
  String boss_room_realm(String realm);

  /// Attack boss button
  ///
  /// In zh, this message translates to:
  /// **'攻击Boss'**
  String get boss_room_attack_button;

  /// Auto attack toggle
  ///
  /// In zh, this message translates to:
  /// **'自动攻击'**
  String get boss_room_auto_attack;

  /// No damage data message
  ///
  /// In zh, this message translates to:
  /// **'暂时没有伤害数据'**
  String get boss_room_no_damage_data;

  /// Achievement screen title
  ///
  /// In zh, this message translates to:
  /// **'成就系统'**
  String get achievement_title;

  /// All achievements tab
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get achievement_tab_all;

  /// Cultivation achievements tab
  ///
  /// In zh, this message translates to:
  /// **'修炼'**
  String get achievement_tab_cultivation;

  /// Combat achievements tab
  ///
  /// In zh, this message translates to:
  /// **'战斗'**
  String get achievement_tab_combat;

  /// Technique achievements tab
  ///
  /// In zh, this message translates to:
  /// **'功法'**
  String get achievement_tab_technique;

  /// Equipment achievements tab
  ///
  /// In zh, this message translates to:
  /// **'装备'**
  String get achievement_tab_equipment;

  /// General achievements tab
  ///
  /// In zh, this message translates to:
  /// **'通用'**
  String get achievement_tab_general;

  /// Total achievements stat
  ///
  /// In zh, this message translates to:
  /// **'总成就'**
  String get achievement_stat_total;

  /// Completed achievements stat
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get achievement_stat_completed;

  /// Unclaimed achievements stat
  ///
  /// In zh, this message translates to:
  /// **'可领取'**
  String get achievement_stat_unclaimed;

  /// Completion rate stat
  ///
  /// In zh, this message translates to:
  /// **'完成度'**
  String get achievement_stat_completion;

  /// Claim reward button
  ///
  /// In zh, this message translates to:
  /// **'领取'**
  String get achievement_claim_button;

  /// Achievement progress display
  ///
  /// In zh, this message translates to:
  /// **'进度: {current} / {target}'**
  String achievement_progress(int current, int target);

  /// Spirit stones reward
  ///
  /// In zh, this message translates to:
  /// **'灵石 +{amount}'**
  String achievement_reward_spirit_stones(int amount);

  /// Cultivation points reward
  ///
  /// In zh, this message translates to:
  /// **'修炼点 +{amount}'**
  String achievement_reward_cultivation_points(int amount);

  /// Reward label
  ///
  /// In zh, this message translates to:
  /// **'奖励: {rewards}'**
  String achievement_reward_label(String rewards);

  /// Common rarity
  ///
  /// In zh, this message translates to:
  /// **'普通'**
  String get achievement_rarity_common;

  /// Rare rarity
  ///
  /// In zh, this message translates to:
  /// **'稀有'**
  String get achievement_rarity_rare;

  /// Epic rarity
  ///
  /// In zh, this message translates to:
  /// **'史诗'**
  String get achievement_rarity_epic;

  /// Legendary rarity
  ///
  /// In zh, this message translates to:
  /// **'传说'**
  String get achievement_rarity_legendary;

  /// Spirit stones reward name
  ///
  /// In zh, this message translates to:
  /// **'灵石'**
  String get achievement_reward_name_spirit_stones;

  /// Cultivation points reward name
  ///
  /// In zh, this message translates to:
  /// **'修炼点'**
  String get achievement_reward_name_cultivation_points;

  /// Technique screen title
  ///
  /// In zh, this message translates to:
  /// **'功法秘籍'**
  String get technique_title;

  /// Learned techniques tab
  ///
  /// In zh, this message translates to:
  /// **'已学功法'**
  String get technique_tab_learned;

  /// Available techniques tab
  ///
  /// In zh, this message translates to:
  /// **'可学功法'**
  String get technique_tab_available;

  /// Technique shop tab
  ///
  /// In zh, this message translates to:
  /// **'功法商店'**
  String get technique_tab_shop;

  /// No learned techniques message
  ///
  /// In zh, this message translates to:
  /// **'还没有学会任何功法'**
  String get technique_empty_learned;

  /// Hint to visit technique shop
  ///
  /// In zh, this message translates to:
  /// **'去功法商店学习一些基础功法吧！'**
  String get technique_empty_learned_hint;

  /// Technique level progress
  ///
  /// In zh, this message translates to:
  /// **'等级: {current}/{max}'**
  String technique_level_progress(int current, int max);

  /// Upgrade technique button
  ///
  /// In zh, this message translates to:
  /// **'升级 ({cost} 修炼点)'**
  String technique_button_upgrade(int cost);

  /// All techniques learned message
  ///
  /// In zh, this message translates to:
  /// **'已学会所有功法！'**
  String get technique_all_learned;

  /// All techniques learned description
  ///
  /// In zh, this message translates to:
  /// **'你已经掌握了所有的功法秘籍'**
  String get technique_all_learned_desc;

  /// Technique cost display
  ///
  /// In zh, this message translates to:
  /// **'消耗: {cost} 修炼点'**
  String technique_cost(int cost);

  /// Learn technique button
  ///
  /// In zh, this message translates to:
  /// **'学习 ({cost} 修炼点)'**
  String technique_button_learn(int cost);

  /// Cultivation points resource label
  ///
  /// In zh, this message translates to:
  /// **'修炼点'**
  String get technique_resource_cultivation_points;

  /// Spirit stones resource label
  ///
  /// In zh, this message translates to:
  /// **'灵石'**
  String get technique_resource_spirit_stones;

  /// Cultivation techniques category
  ///
  /// In zh, this message translates to:
  /// **'修炼功法'**
  String get technique_category_cultivation;

  /// Combat skills category
  ///
  /// In zh, this message translates to:
  /// **'战斗技能'**
  String get technique_category_combat;

  /// Support skills category
  ///
  /// In zh, this message translates to:
  /// **'辅助技能'**
  String get technique_category_support;

  /// Technique learned success message
  ///
  /// In zh, this message translates to:
  /// **'成功学会 {name}！'**
  String technique_learn_success(String name);

  /// Technique learning failed message
  ///
  /// In zh, this message translates to:
  /// **'学习失败，修炼点不足或已学会该功法'**
  String get technique_learn_failed;

  /// Upgrade feature coming soon message
  ///
  /// In zh, this message translates to:
  /// **'功法升级功能开发中...'**
  String get technique_upgrade_coming_soon;

  /// Technique type in dialog
  ///
  /// In zh, this message translates to:
  /// **'类型: {type}'**
  String technique_dialog_type(String type);

  /// Technique rarity in dialog
  ///
  /// In zh, this message translates to:
  /// **'稀有度: {rarity}'**
  String technique_dialog_rarity(String rarity);

  /// Technique cost in dialog
  ///
  /// In zh, this message translates to:
  /// **'消耗: {cost} 修炼点'**
  String technique_dialog_cost(int cost);

  /// Cultivation technique type name
  ///
  /// In zh, this message translates to:
  /// **'修炼功法'**
  String get technique_type_cultivation;

  /// Combat skill type name
  ///
  /// In zh, this message translates to:
  /// **'战斗技能'**
  String get technique_type_combat;

  /// Support skill type name
  ///
  /// In zh, this message translates to:
  /// **'辅助技能'**
  String get technique_type_support;

  /// Common rarity
  ///
  /// In zh, this message translates to:
  /// **'普通'**
  String get technique_rarity_common;

  /// Rare rarity
  ///
  /// In zh, this message translates to:
  /// **'稀有'**
  String get technique_rarity_rare;

  /// Epic rarity
  ///
  /// In zh, this message translates to:
  /// **'史诗'**
  String get technique_rarity_epic;

  /// Legendary rarity
  ///
  /// In zh, this message translates to:
  /// **'传说'**
  String get technique_rarity_legendary;

  /// Mythic rarity
  ///
  /// In zh, this message translates to:
  /// **'神话'**
  String get technique_rarity_mythic;

  /// Guild screen title
  ///
  /// In zh, this message translates to:
  /// **'工会'**
  String get guild_title;

  /// My guild tab
  ///
  /// In zh, this message translates to:
  /// **'我的工会'**
  String get guild_tab_my_guild;

  /// Search guild tab
  ///
  /// In zh, this message translates to:
  /// **'搜索工会'**
  String get guild_tab_search;

  /// Guild ranking tab
  ///
  /// In zh, this message translates to:
  /// **'排行榜'**
  String get guild_tab_ranking;

  /// Retry button
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get guild_error_retry;

  /// Not joined guild message
  ///
  /// In zh, this message translates to:
  /// **'你还没有加入工会'**
  String get guild_empty_not_joined;

  /// Create guild button
  ///
  /// In zh, this message translates to:
  /// **'创建工会'**
  String get guild_button_create;

  /// Search guild button
  ///
  /// In zh, this message translates to:
  /// **'搜索工会'**
  String get guild_button_search;

  /// Guild name display
  ///
  /// In zh, this message translates to:
  /// **'工会: {name}'**
  String guild_info_name(String name);

  /// Guild level and member count
  ///
  /// In zh, this message translates to:
  /// **'等级 {level} | 成员 {current}/{max}'**
  String guild_info_level_members(int level, int current, int max);

  /// View guild details button
  ///
  /// In zh, this message translates to:
  /// **'查看详情'**
  String get guild_button_view_details;

  /// Leave guild button
  ///
  /// In zh, this message translates to:
  /// **'退出工会'**
  String get guild_button_leave;

  /// Create guild dialog title
  ///
  /// In zh, this message translates to:
  /// **'创建工会'**
  String get guild_dialog_create_title;

  /// Guild creation cost message
  ///
  /// In zh, this message translates to:
  /// **'创建工会需要消耗 {cost} 灵石'**
  String guild_dialog_create_cost(int cost);

  /// Guild name input label
  ///
  /// In zh, this message translates to:
  /// **'工会名称'**
  String get guild_dialog_name_label;

  /// Guild name input hint
  ///
  /// In zh, this message translates to:
  /// **'请输入工会名称'**
  String get guild_dialog_name_hint;

  /// Create button in dialog
  ///
  /// In zh, this message translates to:
  /// **'创建'**
  String get guild_dialog_create_button;

  /// Insufficient spirit stones notification
  ///
  /// In zh, this message translates to:
  /// **'灵石不足！创建工会需要 {cost} 灵石'**
  String guild_notif_insufficient_stones(int cost);

  /// Sync failed notification
  ///
  /// In zh, this message translates to:
  /// **'同步玩家数据失败，请检查网络连接'**
  String get guild_notif_sync_failed;

  /// Guild creation success notification
  ///
  /// In zh, this message translates to:
  /// **'工会创建成功！'**
  String get guild_notif_create_success;

  /// Guild creation failed notification
  ///
  /// In zh, this message translates to:
  /// **'创建工会失败，请重试'**
  String get guild_notif_create_failed;

  /// Join guild dialog title
  ///
  /// In zh, this message translates to:
  /// **'加入工会'**
  String get guild_dialog_join_title;

  /// Join guild confirmation message
  ///
  /// In zh, this message translates to:
  /// **'确定要直接加入 {name} 吗？'**
  String guild_dialog_join_confirm(String name);

  /// Join guild success notification
  ///
  /// In zh, this message translates to:
  /// **'加入工会成功！'**
  String get guild_notif_join_success;

  /// Join guild failed notification
  ///
  /// In zh, this message translates to:
  /// **'加入工会失败，请重试'**
  String get guild_notif_join_failed;

  /// Apply to guild dialog title
  ///
  /// In zh, this message translates to:
  /// **'申请加入工会'**
  String get guild_dialog_apply_title;

  /// Guild name in apply dialog
  ///
  /// In zh, this message translates to:
  /// **'工会：{name}'**
  String guild_dialog_apply_guild(String name);

  /// Application message input label
  ///
  /// In zh, this message translates to:
  /// **'申请留言（可选）'**
  String get guild_dialog_apply_message_label;

  /// Application message input hint
  ///
  /// In zh, this message translates to:
  /// **'向会长介绍一下自己吧'**
  String get guild_dialog_apply_message_hint;

  /// Submit application button
  ///
  /// In zh, this message translates to:
  /// **'提交申请'**
  String get guild_dialog_apply_button;

  /// Application submitted notification
  ///
  /// In zh, this message translates to:
  /// **'申请已提交！请等待会长审核\n（此功能需要后端支持，暂时使用直接加入）'**
  String get guild_notif_apply_submitted;

  /// Leave guild dialog title
  ///
  /// In zh, this message translates to:
  /// **'退出工会'**
  String get guild_dialog_leave_title;

  /// Leave guild confirmation message
  ///
  /// In zh, this message translates to:
  /// **'确定要退出 {name} 吗？'**
  String guild_dialog_leave_confirm(String name);

  /// Leader cannot leave notification
  ///
  /// In zh, this message translates to:
  /// **'会长不能退出工会，请先转让会长或解散工会'**
  String get guild_notif_leader_cannot_leave;

  /// Leave guild success notification
  ///
  /// In zh, this message translates to:
  /// **'已退出工会'**
  String get guild_notif_leave_success;

  /// Leave guild failed notification
  ///
  /// In zh, this message translates to:
  /// **'退出工会失败，请重试'**
  String get guild_notif_leave_failed;

  /// Search guild input label
  ///
  /// In zh, this message translates to:
  /// **'搜索工会'**
  String get guild_search_label;

  /// Search guild input hint
  ///
  /// In zh, this message translates to:
  /// **'输入工会名称'**
  String get guild_search_hint;

  /// Search button
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get guild_search_button;

  /// Empty search results message
  ///
  /// In zh, this message translates to:
  /// **'暂无结果，试试搜索其他工会'**
  String get guild_search_empty;

  /// Guild level and members in search results
  ///
  /// In zh, this message translates to:
  /// **'等级 {level} | 成员 {current}/{max}'**
  String guild_search_level_members(int level, int current, int max);

  /// Guild total power display
  ///
  /// In zh, this message translates to:
  /// **'总战力: {power}'**
  String guild_search_total_power(int power);

  /// Already joined status label
  ///
  /// In zh, this message translates to:
  /// **'已加入'**
  String get guild_search_status_joined;

  /// Guild full status label
  ///
  /// In zh, this message translates to:
  /// **'已满'**
  String get guild_search_status_full;

  /// Join button in search results
  ///
  /// In zh, this message translates to:
  /// **'加入'**
  String get guild_search_button_join;

  /// Apply button in search results
  ///
  /// In zh, this message translates to:
  /// **'申请'**
  String get guild_search_button_apply;

  /// Empty ranking message
  ///
  /// In zh, this message translates to:
  /// **'暂无数据'**
  String get guild_ranking_empty;

  /// Guild leader display
  ///
  /// In zh, this message translates to:
  /// **'会长: {name}'**
  String guild_ranking_leader(String name);

  /// Guild level and member count in ranking
  ///
  /// In zh, this message translates to:
  /// **'等级 {level} | 成员 {count}'**
  String guild_ranking_level_members(int level, int count);

  /// Total power label in ranking
  ///
  /// In zh, this message translates to:
  /// **'总战力'**
  String get guild_ranking_total_power;

  /// Unknown guild name
  ///
  /// In zh, this message translates to:
  /// **'未知工会'**
  String get guild_ranking_unknown_guild;

  /// Unknown leader name
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get guild_ranking_unknown_leader;

  /// Guild chat screen title
  ///
  /// In zh, this message translates to:
  /// **'{guildName} - 聊天'**
  String guild_chat_title(String guildName);

  /// Realtime connection status
  ///
  /// In zh, this message translates to:
  /// **'实时'**
  String get guild_chat_status_realtime;

  /// Polling connection status
  ///
  /// In zh, this message translates to:
  /// **'轮询'**
  String get guild_chat_status_polling;

  /// Empty chat history message
  ///
  /// In zh, this message translates to:
  /// **'暂无聊天记录'**
  String get guild_chat_empty_title;

  /// Hint to send first message
  ///
  /// In zh, this message translates to:
  /// **'发送第一条消息吧！'**
  String get guild_chat_empty_hint;

  /// Chat input placeholder
  ///
  /// In zh, this message translates to:
  /// **'输入消息...'**
  String get guild_chat_input_hint;

  /// Message send failed notification
  ///
  /// In zh, this message translates to:
  /// **'发送失败，请重试'**
  String get guild_chat_send_failed;

  /// Just now time label
  ///
  /// In zh, this message translates to:
  /// **'刚刚'**
  String get guild_chat_time_just_now;

  /// Minutes ago time label
  ///
  /// In zh, this message translates to:
  /// **'{minutes}分钟前'**
  String guild_chat_time_minutes_ago(int minutes);

  /// Hours ago time label
  ///
  /// In zh, this message translates to:
  /// **'{hours}小时前'**
  String guild_chat_time_hours_ago(int hours);

  /// Unknown player name
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get guild_chat_unknown_player;

  /// Guild chat button tooltip
  ///
  /// In zh, this message translates to:
  /// **'工会聊天'**
  String get guild_detail_chat_tooltip;

  /// Members tab
  ///
  /// In zh, this message translates to:
  /// **'成员'**
  String get guild_detail_tab_members;

  /// Treasury tab
  ///
  /// In zh, this message translates to:
  /// **'仓库'**
  String get guild_detail_tab_treasury;

  /// Ranking tab
  ///
  /// In zh, this message translates to:
  /// **'排行'**
  String get guild_detail_tab_ranking;

  /// Leader label
  ///
  /// In zh, this message translates to:
  /// **'会长'**
  String get guild_detail_info_leader;

  /// Members label
  ///
  /// In zh, this message translates to:
  /// **'成员'**
  String get guild_detail_info_members;

  /// Total power label
  ///
  /// In zh, this message translates to:
  /// **'总战力'**
  String get guild_detail_info_total_power;

  /// Announcement label
  ///
  /// In zh, this message translates to:
  /// **'公告：'**
  String get guild_detail_info_announcement;

  /// Guild level display
  ///
  /// In zh, this message translates to:
  /// **'等级 {level}'**
  String guild_detail_info_level(int level);

  /// Unknown value placeholder
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get guild_detail_unknown;

  /// Member list title
  ///
  /// In zh, this message translates to:
  /// **'成员列表'**
  String get guild_detail_members_list;

  /// Member contribution display
  ///
  /// In zh, this message translates to:
  /// **'贡献度: {amount}'**
  String guild_detail_contribution(int amount);

  /// Promote to elder action
  ///
  /// In zh, this message translates to:
  /// **'任命为长老'**
  String get guild_detail_action_promote;

  /// Demote elder action
  ///
  /// In zh, this message translates to:
  /// **'撤销长老'**
  String get guild_detail_action_demote;

  /// Kick member action
  ///
  /// In zh, this message translates to:
  /// **'踢出工会'**
  String get guild_detail_action_kick;

  /// Transfer guild leader action
  ///
  /// In zh, this message translates to:
  /// **'转让会长'**
  String get guild_detail_action_transfer_leader;

  /// Guild treasury title
  ///
  /// In zh, this message translates to:
  /// **'工会仓库'**
  String get guild_detail_treasury_title;

  /// Spirit stones label
  ///
  /// In zh, this message translates to:
  /// **'灵石'**
  String get guild_detail_treasury_spirit_stones;

  /// Loading treasury data
  ///
  /// In zh, this message translates to:
  /// **'加载中...'**
  String get guild_detail_treasury_loading;

  /// Donate button
  ///
  /// In zh, this message translates to:
  /// **'捐献灵石'**
  String get guild_detail_donate_button;

  /// Empty ranking message
  ///
  /// In zh, this message translates to:
  /// **'暂无数据'**
  String get guild_detail_ranking_empty;

  /// Leader role
  ///
  /// In zh, this message translates to:
  /// **'会长'**
  String get guild_detail_role_leader;

  /// Elder role
  ///
  /// In zh, this message translates to:
  /// **'长老'**
  String get guild_detail_role_elder;

  /// Member role
  ///
  /// In zh, this message translates to:
  /// **'成员'**
  String get guild_detail_role_member;

  /// Contribution amount display
  ///
  /// In zh, this message translates to:
  /// **'{amount} 贡献'**
  String guild_detail_contribution_amount(int amount);

  /// Edit announcement menu item
  ///
  /// In zh, this message translates to:
  /// **'修改公告'**
  String get guild_detail_menu_edit_announcement;

  /// Leave guild menu item
  ///
  /// In zh, this message translates to:
  /// **'退出工会'**
  String get guild_detail_menu_leave_guild;

  /// Edit announcement dialog title
  ///
  /// In zh, this message translates to:
  /// **'修改公告'**
  String get guild_detail_dialog_edit_announcement;

  /// Announcement updated notification
  ///
  /// In zh, this message translates to:
  /// **'公告已更新'**
  String get guild_detail_announcement_updated;

  /// Update failed notification
  ///
  /// In zh, this message translates to:
  /// **'更新失败'**
  String get guild_detail_update_failed;

  /// Confirm action dialog title
  ///
  /// In zh, this message translates to:
  /// **'确认{action}'**
  String guild_detail_confirm_action(String action);

  /// Action success notification
  ///
  /// In zh, this message translates to:
  /// **'{action}成功'**
  String guild_detail_action_success(String action);

  /// Action failed notification
  ///
  /// In zh, this message translates to:
  /// **'{action}失败'**
  String guild_detail_action_failed(String action);

  /// Donate dialog title
  ///
  /// In zh, this message translates to:
  /// **'捐献灵石'**
  String get guild_detail_donate_dialog_title;

  /// Insufficient spirit stones notification
  ///
  /// In zh, this message translates to:
  /// **'灵石不足'**
  String get guild_detail_insufficient_stones;

  /// Donation failed notification
  ///
  /// In zh, this message translates to:
  /// **'捐献失败'**
  String get guild_detail_donate_failed;

  /// Leave guild dialog title
  ///
  /// In zh, this message translates to:
  /// **'退出工会'**
  String get guild_detail_leave_dialog_title;

  /// Leave guild success notification
  ///
  /// In zh, this message translates to:
  /// **'已退出工会'**
  String get guild_detail_leave_success;

  /// Leave guild failed notification
  ///
  /// In zh, this message translates to:
  /// **'退出失败'**
  String get guild_detail_leave_failed;

  /// Forge screen title
  ///
  /// In zh, this message translates to:
  /// **'锻造坊'**
  String get forge_title;

  /// Loading player data message
  ///
  /// In zh, this message translates to:
  /// **'玩家数据加载中...'**
  String get forge_loading;

  /// Qi Refining realm
  ///
  /// In zh, this message translates to:
  /// **'练气期'**
  String get forge_realm_qi_refining;

  /// Foundation Establishment realm
  ///
  /// In zh, this message translates to:
  /// **'筑基期'**
  String get forge_realm_foundation;

  /// Golden Core realm
  ///
  /// In zh, this message translates to:
  /// **'金丹期'**
  String get forge_realm_golden_core;

  /// Crafting success rate
  ///
  /// In zh, this message translates to:
  /// **'成功率: {rate}%'**
  String forge_success_rate(int rate);

  /// Spirit stones cost
  ///
  /// In zh, this message translates to:
  /// **'{amount} 灵石'**
  String forge_spirit_stones(int amount);

  /// Required materials section title
  ///
  /// In zh, this message translates to:
  /// **'需要材料'**
  String get forge_materials_required;

  /// Spirit stone cost label
  ///
  /// In zh, this message translates to:
  /// **'灵石消耗'**
  String get forge_spirit_stone_cost;

  /// Crafting in progress message
  ///
  /// In zh, this message translates to:
  /// **'锻造中...'**
  String get forge_crafting;

  /// Start crafting button
  ///
  /// In zh, this message translates to:
  /// **'开始锻造'**
  String get forge_button_start;

  /// Insufficient materials button
  ///
  /// In zh, this message translates to:
  /// **'材料不足'**
  String get forge_button_insufficient;

  /// Empty state message
  ///
  /// In zh, this message translates to:
  /// **'请选择配方'**
  String get forge_select_recipe;

  /// Beast hide material
  ///
  /// In zh, this message translates to:
  /// **'兽皮'**
  String get forge_material_beast_hide;

  /// Beast bone material
  ///
  /// In zh, this message translates to:
  /// **'兽骨'**
  String get forge_material_beast_bone;

  /// Beast fang material
  ///
  /// In zh, this message translates to:
  /// **'兽牙'**
  String get forge_material_beast_fang;

  /// Beast blood essence material
  ///
  /// In zh, this message translates to:
  /// **'妖兽精血'**
  String get forge_material_beast_blood;

  /// Beast core material
  ///
  /// In zh, this message translates to:
  /// **'妖兽内丹'**
  String get forge_material_beast_core;

  /// Magic crystal material
  ///
  /// In zh, this message translates to:
  /// **'魔晶'**
  String get forge_material_magic_crystal;

  /// Demon core material
  ///
  /// In zh, this message translates to:
  /// **'魔核'**
  String get forge_material_demon_core;

  /// Shadow essence material
  ///
  /// In zh, this message translates to:
  /// **'暗影精华'**
  String get forge_material_shadow_essence;

  /// Spirit herbs material
  ///
  /// In zh, this message translates to:
  /// **'灵草'**
  String get forge_material_spirit_herbs;

  /// Pill fragment material
  ///
  /// In zh, this message translates to:
  /// **'丹药残片'**
  String get forge_material_pill_fragment;

  /// Technique fragment material
  ///
  /// In zh, this message translates to:
  /// **'功法碎片'**
  String get forge_material_technique_fragment;

  /// Spirit stone fragment material
  ///
  /// In zh, this message translates to:
  /// **'灵石碎片'**
  String get forge_material_spirit_stone_fragment;

  /// Elemental essence material
  ///
  /// In zh, this message translates to:
  /// **'元素精华'**
  String get forge_material_elemental_essence;

  /// Soul crystal material
  ///
  /// In zh, this message translates to:
  /// **'灵魂结晶'**
  String get forge_material_soul_crystal;

  /// Loading inventory message
  ///
  /// In zh, this message translates to:
  /// **'加载中...'**
  String get inventory_loading;

  /// Empty inventory title
  ///
  /// In zh, this message translates to:
  /// **'暂无材料'**
  String get inventory_empty_title;

  /// Empty inventory hint
  ///
  /// In zh, this message translates to:
  /// **'通过战斗获取材料！'**
  String get inventory_empty_hint;

  /// Recycle material dialog title
  ///
  /// In zh, this message translates to:
  /// **'回收材料'**
  String get inventory_recycle_title;

  /// Learn technique button
  ///
  /// In zh, this message translates to:
  /// **'学习 ({cost} 修炼点)'**
  String technique_learn_button(int cost);

  /// Upgrade technique button
  ///
  /// In zh, this message translates to:
  /// **'升级 ({cost} 修炼点)'**
  String technique_upgrade_button(int cost);

  /// Inventory dialog title
  ///
  /// In zh, this message translates to:
  /// **'背包'**
  String get inventory_title;

  /// Equipment tab in inventory
  ///
  /// In zh, this message translates to:
  /// **'装备'**
  String get inventory_tab_equipment;

  /// Items tab in inventory
  ///
  /// In zh, this message translates to:
  /// **'道具'**
  String get inventory_tab_items;

  /// Materials tab in inventory
  ///
  /// In zh, this message translates to:
  /// **'材料'**
  String get inventory_tab_materials;

  /// Equipped status label
  ///
  /// In zh, this message translates to:
  /// **'已装备'**
  String get inventory_equipped_label;

  /// No equipment message in inventory
  ///
  /// In zh, this message translates to:
  /// **'暂无装备'**
  String get inventory_no_equipment;

  /// Go buy equipment hint
  ///
  /// In zh, this message translates to:
  /// **'去商店购买一些装备吧！'**
  String get inventory_go_buy_equipment;

  /// Backpack empty message
  ///
  /// In zh, this message translates to:
  /// **'背包空空如也'**
  String get inventory_backpack_empty;

  /// Go buy items hint
  ///
  /// In zh, this message translates to:
  /// **'去商店购买一些道具吧！'**
  String get inventory_go_buy_items;

  /// Item quantity display with parameter
  ///
  /// In zh, this message translates to:
  /// **'数量: {count}'**
  String inventory_quantity(int count);

  /// Recycle button label
  ///
  /// In zh, this message translates to:
  /// **'回收'**
  String get inventory_recycle;

  /// Owned quantity label
  ///
  /// In zh, this message translates to:
  /// **'拥有数量'**
  String get inventory_owned_quantity;

  /// Recycle all button label
  ///
  /// In zh, this message translates to:
  /// **'全部回收'**
  String get inventory_recycle_all;

  /// Recycle success notification with price
  ///
  /// In zh, this message translates to:
  /// **'回收成功！获得 {price} 灵石'**
  String inventory_recycle_success(int price);

  /// Spirit stone currency hint
  ///
  /// In zh, this message translates to:
  /// **'灵石是货币，不能直接使用'**
  String get inventory_spirit_stone_currency_hint;

  /// Technique scroll hint
  ///
  /// In zh, this message translates to:
  /// **'功法卷轴需要在功法页面使用'**
  String get inventory_technique_scroll_hint;

  /// Crafting material hint with name
  ///
  /// In zh, this message translates to:
  /// **'{name} 是制作材料，请在丹堂或铁匠铺使用'**
  String inventory_crafting_material_hint(String name);

  /// Iron ore material
  ///
  /// In zh, this message translates to:
  /// **'铁矿'**
  String get forge_material_iron_ore;

  /// Steel material
  ///
  /// In zh, this message translates to:
  /// **'钢材'**
  String get forge_material_steel;

  /// Beginner forest map area
  ///
  /// In zh, this message translates to:
  /// **'新手森林'**
  String get map_area_beginner_forest;

  /// Beginner forest map area name
  ///
  /// In zh, this message translates to:
  /// **'新手森林'**
  String get map_area_newbie_forest_name;

  /// Beginner forest map area description
  ///
  /// In zh, this message translates to:
  /// **'适合初学者的森林区域，有野兔和森林狼出没'**
  String get map_area_newbie_forest_desc;

  /// Dark valley map area name
  ///
  /// In zh, this message translates to:
  /// **'幽暗山谷'**
  String get map_area_dark_valley_name;

  /// Dark valley map area description
  ///
  /// In zh, this message translates to:
  /// **'危险的山谷地带，有强大的傀儡和灵体'**
  String get map_area_dark_valley_desc;

  /// Ancient ruins map area name
  ///
  /// In zh, this message translates to:
  /// **'远古遗迹'**
  String get map_area_ancient_ruins_name;

  /// Ancient ruins map area description
  ///
  /// In zh, this message translates to:
  /// **'传说中的遗迹，有远古巨龙和魔王守护'**
  String get map_area_ancient_ruins_desc;

  /// Refinement Void cultivation realm
  ///
  /// In zh, this message translates to:
  /// **'炼虚期'**
  String get cultivation_realm_refinement_void;

  /// Breakthrough return/regression
  ///
  /// In zh, this message translates to:
  /// **'突破回层'**
  String get cultivation_breakthrough_return;

  /// Basic Breathing Technique
  ///
  /// In zh, this message translates to:
  /// **'基础吐纳术'**
  String get technique_basic_breathing;

  /// Basic Breathing Technique description
  ///
  /// In zh, this message translates to:
  /// **'最基础的修炼功法，提升修炼效率'**
  String get technique_basic_breathing_desc;

  /// Basic Cultivation Technique
  ///
  /// In zh, this message translates to:
  /// **'基础吐纳术'**
  String get technique_basic_cultivation;

  /// Basic Cultivation Technique description
  ///
  /// In zh, this message translates to:
  /// **'最基础的修炼功法，提升修炼效率'**
  String get technique_basic_cultivation_desc;

  /// Qi Gathering Technique
  ///
  /// In zh, this message translates to:
  /// **'聚气诀'**
  String get technique_qi_gathering;

  /// Qi Gathering Technique description
  ///
  /// In zh, this message translates to:
  /// **'聚集天地灵气，大幅提升修炼速度'**
  String get technique_qi_gathering_desc;

  /// Spirit Impact skill
  ///
  /// In zh, this message translates to:
  /// **'灵力冲击'**
  String get technique_spirit_impact;

  /// Spirit Impact skill description
  ///
  /// In zh, this message translates to:
  /// **'凝聚灵力进行攻击'**
  String get technique_spirit_impact_desc;

  /// Spirit Strike technique
  ///
  /// In zh, this message translates to:
  /// **'灵力冲击'**
  String get technique_spirit_strike;

  /// Spirit Strike technique description
  ///
  /// In zh, this message translates to:
  /// **'凝聚灵力进行强力攻击'**
  String get technique_spirit_strike_desc;

  /// Flame Burst skill
  ///
  /// In zh, this message translates to:
  /// **'烈焰爆发'**
  String get technique_flame_burst;

  /// Flame Burst skill description
  ///
  /// In zh, this message translates to:
  /// **'释放强大的火焰爆击'**
  String get technique_flame_burst_desc;

  /// Meditation Technique
  ///
  /// In zh, this message translates to:
  /// **'冥想术'**
  String get technique_meditation;

  /// Meditation Technique description
  ///
  /// In zh, this message translates to:
  /// **'通过灵魂冥想来提升修为'**
  String get technique_meditation_desc;

  /// Iron Body Technique
  ///
  /// In zh, this message translates to:
  /// **'金刚不坏身'**
  String get technique_iron_body;

  /// Iron Body Technique description
  ///
  /// In zh, this message translates to:
  /// **'强化身体，提升防御力和最大生命值'**
  String get technique_iron_body_desc;

  /// Bronze rarity prefix
  ///
  /// In zh, this message translates to:
  /// **'[青铜]'**
  String get equipment_rarity_bronze;

  /// Common rarity
  ///
  /// In zh, this message translates to:
  /// **'普通'**
  String get equipment_rarity_common;

  /// Legendary rarity
  ///
  /// In zh, this message translates to:
  /// **'传说'**
  String get equipment_rarity_legendary;

  /// Iron sword equipment
  ///
  /// In zh, this message translates to:
  /// **'铁剑'**
  String get equipment_iron_sword;

  /// Bronze Armor equipment name
  ///
  /// In zh, this message translates to:
  /// **'铜甲'**
  String get equipment_bronze_armor;

  /// Combat Boots equipment name
  ///
  /// In zh, this message translates to:
  /// **'战靴'**
  String get equipment_combat_boots;

  /// Elemental Talisman equipment name
  ///
  /// In zh, this message translates to:
  /// **'元素护符'**
  String get equipment_elemental_talisman;

  /// Map area name display
  ///
  /// In zh, this message translates to:
  /// **'新手森林'**
  String get map_area_name;

  /// Enemies label on map
  ///
  /// In zh, this message translates to:
  /// **'敌人:'**
  String get map_enemies_label;

  /// Nearest enemy distance label
  ///
  /// In zh, this message translates to:
  /// **'最近敌人距离:'**
  String get map_nearest_enemy_label;

  /// Common quality
  ///
  /// In zh, this message translates to:
  /// **'普通'**
  String get equipment_quality_common;

  /// Uncommon quality
  ///
  /// In zh, this message translates to:
  /// **'精良'**
  String get equipment_quality_uncommon;

  /// Rare quality
  ///
  /// In zh, this message translates to:
  /// **'稀有'**
  String get equipment_quality_rare;

  /// Epic quality
  ///
  /// In zh, this message translates to:
  /// **'史诗'**
  String get equipment_quality_epic;

  /// Legendary quality
  ///
  /// In zh, this message translates to:
  /// **'传说'**
  String get equipment_quality_legendary;

  /// Weapon type
  ///
  /// In zh, this message translates to:
  /// **'武器'**
  String get equipment_type_weapon;

  /// Armor type
  ///
  /// In zh, this message translates to:
  /// **'护甲'**
  String get equipment_type_armor;

  /// Shoes type
  ///
  /// In zh, this message translates to:
  /// **'鞋子'**
  String get equipment_type_shoes;

  /// Hat type
  ///
  /// In zh, this message translates to:
  /// **'帽子'**
  String get equipment_type_hat;

  /// Gloves type
  ///
  /// In zh, this message translates to:
  /// **'护腕'**
  String get equipment_type_gloves;

  /// Accessory type
  ///
  /// In zh, this message translates to:
  /// **'饰品'**
  String get equipment_type_accessory;

  /// Character creation screen title
  ///
  /// In zh, this message translates to:
  /// **'修仙之路'**
  String get character_creation_title;

  /// Character creation subtitle
  ///
  /// In zh, this message translates to:
  /// **'为你的角色取个名字'**
  String get character_creation_subtitle;

  /// Create character card title
  ///
  /// In zh, this message translates to:
  /// **'创建角色'**
  String get character_creation_card_title;

  /// Account label with username
  ///
  /// In zh, this message translates to:
  /// **'账号：{username}'**
  String character_creation_account_label(String username);

  /// Character name input label
  ///
  /// In zh, this message translates to:
  /// **'角色名字'**
  String get character_creation_name_label;

  /// Character name input hint
  ///
  /// In zh, this message translates to:
  /// **'请输入2-12个字符'**
  String get character_creation_name_hint;

  /// Start cultivation button
  ///
  /// In zh, this message translates to:
  /// **'开始修仙'**
  String get character_creation_button;

  /// Character name cannot be changed hint
  ///
  /// In zh, this message translates to:
  /// **'角色名字创建后不可修改'**
  String get character_creation_hint;

  /// Empty name error
  ///
  /// In zh, this message translates to:
  /// **'请输入角色名字'**
  String get character_creation_error_empty;

  /// Name length error
  ///
  /// In zh, this message translates to:
  /// **'角色名字长度应在2-12个字符之间'**
  String get character_creation_error_length;

  /// Character creation failed error
  ///
  /// In zh, this message translates to:
  /// **'创建角色失败：无法连接到服务器'**
  String get character_creation_error_failed;

  /// Achievement reward claimed notification
  ///
  /// In zh, this message translates to:
  /// **'🎉 成就奖励：{rewards}'**
  String achievement_reward_claimed(String rewards);

  /// Task progress label
  ///
  /// In zh, this message translates to:
  /// **'进度: {progress}'**
  String task_progress(String progress);

  /// Insufficient item quantity error
  ///
  /// In zh, this message translates to:
  /// **'❌ {itemName} 数量不足'**
  String item_usage_insufficient(String itemName);

  /// Item usage dialog title
  ///
  /// In zh, this message translates to:
  /// **'使用 {itemName}'**
  String item_usage_title(String itemName);

  /// Current item count
  ///
  /// In zh, this message translates to:
  /// **'当前拥有: {count} 个'**
  String item_usage_current_count(int count);

  /// Selected usage count
  ///
  /// In zh, this message translates to:
  /// **'使用数量: {count}'**
  String item_usage_selected_count(int count);

  /// Usage effect label
  ///
  /// In zh, this message translates to:
  /// **'使用效果'**
  String get item_usage_effect_label;

  /// Cancel button
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get item_usage_button_cancel;

  /// Confirm usage button
  ///
  /// In zh, this message translates to:
  /// **'确认使用'**
  String get item_usage_button_confirm;

  /// Item usage success message
  ///
  /// In zh, this message translates to:
  /// **'✅ 成功使用了 {count} 个 {itemName}'**
  String item_usage_success(int count, String itemName);

  /// Item usage failed message
  ///
  /// In zh, this message translates to:
  /// **'❌ 使用 {itemName} 失败'**
  String item_usage_failed(String itemName);

  /// Healing pill effect
  ///
  /// In zh, this message translates to:
  /// **'恢复 {amount} 点生命值'**
  String item_effect_healing_pill(int amount);

  /// Mana pill effect
  ///
  /// In zh, this message translates to:
  /// **'恢复 {amount} 点法力值'**
  String item_effect_mana_pill(int amount);

  /// Experience pill effect
  ///
  /// In zh, this message translates to:
  /// **'获得 {amount} 点经验值'**
  String item_effect_exp_pill(int amount);

  /// Unknown item effect
  ///
  /// In zh, this message translates to:
  /// **'使用效果未知'**
  String get item_effect_unknown;

  /// Technique effect label
  ///
  /// In zh, this message translates to:
  /// **'功法效果'**
  String get technique_effect_label;

  /// Damage multiplier technique effect label
  ///
  /// In zh, this message translates to:
  /// **'伤害倍率'**
  String get technique_effect_damage_multiplier;

  /// Defense multiplier technique effect label
  ///
  /// In zh, this message translates to:
  /// **'防御倍率'**
  String get technique_effect_defense_multiplier;

  /// Health multiplier technique effect label
  ///
  /// In zh, this message translates to:
  /// **'生命倍率'**
  String get technique_effect_health_multiplier;

  /// Mana cost technique effect label
  ///
  /// In zh, this message translates to:
  /// **'法力消耗'**
  String get technique_effect_mana_cost;

  /// Burn damage technique effect label
  ///
  /// In zh, this message translates to:
  /// **'燃烧伤害'**
  String get technique_effect_burn_damage;

  /// Technique upgrade progress
  ///
  /// In zh, this message translates to:
  /// **'升级进度'**
  String get technique_upgrade_progress;

  /// Max level reached
  ///
  /// In zh, this message translates to:
  /// **'已满级'**
  String get technique_max_level;

  /// Shop screen title
  ///
  /// In zh, this message translates to:
  /// **'修仙商店'**
  String get shop_title;

  /// Forge tooltip
  ///
  /// In zh, this message translates to:
  /// **'锻造坊'**
  String get shop_forge_tooltip;

  /// General store tab
  ///
  /// In zh, this message translates to:
  /// **'杂货铺'**
  String get shop_tab_general;

  /// Weapons shop tab
  ///
  /// In zh, this message translates to:
  /// **'兵器坊'**
  String get shop_tab_weapons;

  /// Techniques pavilion tab
  ///
  /// In zh, this message translates to:
  /// **'功法阁'**
  String get shop_tab_techniques;

  /// Pills pharmacy tab
  ///
  /// In zh, this message translates to:
  /// **'丹药房'**
  String get shop_tab_pills;

  /// Treasures pavilion tab
  ///
  /// In zh, this message translates to:
  /// **'奇珍阁'**
  String get shop_tab_treasures;

  /// Shop closed message
  ///
  /// In zh, this message translates to:
  /// **'商店暂时关闭'**
  String get shop_closed;

  /// Shop empty message
  ///
  /// In zh, this message translates to:
  /// **'商店暂时没有商品\n请稍后再来看看'**
  String get shop_empty;

  /// Shop locked message with name
  ///
  /// In zh, this message translates to:
  /// **'{name}已锁定'**
  String shop_locked(String name);

  /// Shop unlock requirement with realm
  ///
  /// In zh, this message translates to:
  /// **'需要达到{realm}才能解锁'**
  String shop_unlock_requirement(String realm);

  /// Shop learn success message with name
  ///
  /// In zh, this message translates to:
  /// **'📚 成功学习: {name}'**
  String shop_learn_success(String name);

  /// Current spirit stones display with count
  ///
  /// In zh, this message translates to:
  /// **'当前灵石: {count}'**
  String shop_current_spirit_stones(int count);

  /// Item price error message
  ///
  /// In zh, this message translates to:
  /// **'商品价格错误'**
  String get shop_item_price_error;

  /// Purchase success toast
  ///
  /// In zh, this message translates to:
  /// **'购买成功！'**
  String get shop_purchase_success_toast;

  /// Character creation main title
  ///
  /// In zh, this message translates to:
  /// **'修仙之路'**
  String get character_creation_main_title;

  /// Statistics screen title
  ///
  /// In zh, this message translates to:
  /// **'数据统计'**
  String get statistics_title;

  /// Overview tab
  ///
  /// In zh, this message translates to:
  /// **'总览'**
  String get statistics_tab_overview;

  /// Cultivation tab
  ///
  /// In zh, this message translates to:
  /// **'修炼'**
  String get statistics_tab_cultivation;

  /// Combat tab
  ///
  /// In zh, this message translates to:
  /// **'战斗'**
  String get statistics_tab_combat;

  /// Achievement tab
  ///
  /// In zh, this message translates to:
  /// **'成就'**
  String get statistics_tab_achievement;

  /// No data available
  ///
  /// In zh, this message translates to:
  /// **'暂无数据'**
  String get statistics_no_data;

  /// Character info card title
  ///
  /// In zh, this message translates to:
  /// **'角色信息'**
  String get statistics_character_info;

  /// Character name label
  ///
  /// In zh, this message translates to:
  /// **'角色名称'**
  String get statistics_character_name;

  /// Current realm label
  ///
  /// In zh, this message translates to:
  /// **'当前境界'**
  String get statistics_current_realm;

  /// Total power label
  ///
  /// In zh, this message translates to:
  /// **'总战力'**
  String get statistics_total_power;

  /// Spirit stones label
  ///
  /// In zh, this message translates to:
  /// **'灵石'**
  String get statistics_spirit_stones;

  /// Cultivation points label
  ///
  /// In zh, this message translates to:
  /// **'修炼点'**
  String get statistics_cultivation_points;

  /// Attributes card title
  ///
  /// In zh, this message translates to:
  /// **'属性统计'**
  String get statistics_attributes;

  /// Attack label
  ///
  /// In zh, this message translates to:
  /// **'攻击力'**
  String get statistics_attack;

  /// Defense label
  ///
  /// In zh, this message translates to:
  /// **'防御力'**
  String get statistics_defense;

  /// Health label
  ///
  /// In zh, this message translates to:
  /// **'生命值'**
  String get statistics_health;

  /// Mana label
  ///
  /// In zh, this message translates to:
  /// **'法力值'**
  String get statistics_mana;

  /// Progress card title
  ///
  /// In zh, this message translates to:
  /// **'进度统计'**
  String get statistics_progress;

  /// Realm progress label
  ///
  /// In zh, this message translates to:
  /// **'境界进度'**
  String get statistics_realm_progress;

  /// Total experience label
  ///
  /// In zh, this message translates to:
  /// **'总经验值'**
  String get statistics_total_exp;

  /// Current experience label
  ///
  /// In zh, this message translates to:
  /// **'当前经验'**
  String get statistics_current_exp;

  /// Experience needed label
  ///
  /// In zh, this message translates to:
  /// **'升级所需'**
  String get statistics_exp_needed;

  /// Achievement stats card title
  ///
  /// In zh, this message translates to:
  /// **'成就统计'**
  String get statistics_achievement_stats;

  /// Achievement completion label
  ///
  /// In zh, this message translates to:
  /// **'成就完成度'**
  String get statistics_achievement_completion;

  /// Completed achievements label
  ///
  /// In zh, this message translates to:
  /// **'已完成成就'**
  String get statistics_achievements_completed;

  /// Available rewards label
  ///
  /// In zh, this message translates to:
  /// **'可领取奖励'**
  String get statistics_rewards_available;

  /// Realm cultivation card title
  ///
  /// In zh, this message translates to:
  /// **'境界修炼'**
  String get statistics_realm_cultivation;

  /// Current layer label
  ///
  /// In zh, this message translates to:
  /// **'当前层数'**
  String get statistics_current_layer;

  /// Layer format
  ///
  /// In zh, this message translates to:
  /// **'第{current}层 / 共{total}层'**
  String statistics_layer_format(int current, int total);

  /// Next realm label
  ///
  /// In zh, this message translates to:
  /// **'下一境界'**
  String get statistics_next_realm;

  /// Layer progress label
  ///
  /// In zh, this message translates to:
  /// **'当前层进度'**
  String get statistics_layer_progress;

  /// Layer experience label
  ///
  /// In zh, this message translates to:
  /// **'当前层经验'**
  String get statistics_layer_exp;

  /// Overall realm progress label
  ///
  /// In zh, this message translates to:
  /// **'整体境界进度'**
  String get statistics_overall_realm_progress;

  /// Cultivation efficiency card title
  ///
  /// In zh, this message translates to:
  /// **'修炼效率'**
  String get statistics_cultivation_efficiency;

  /// Experience bonus label
  ///
  /// In zh, this message translates to:
  /// **'经验加成'**
  String get statistics_exp_bonus;

  /// Cultivation speed label
  ///
  /// In zh, this message translates to:
  /// **'修炼速度'**
  String get statistics_cultivation_speed;

  /// Health regeneration label
  ///
  /// In zh, this message translates to:
  /// **'生命恢复'**
  String get statistics_health_regen;

  /// Mana regeneration label
  ///
  /// In zh, this message translates to:
  /// **'法力恢复'**
  String get statistics_mana_regen;

  /// Technique stats card title
  ///
  /// In zh, this message translates to:
  /// **'功法统计'**
  String get statistics_technique_stats;

  /// Learned techniques label
  ///
  /// In zh, this message translates to:
  /// **'已学功法'**
  String get statistics_learned_techniques;

  /// Total cultivation count label
  ///
  /// In zh, this message translates to:
  /// **'总修炼次数'**
  String get statistics_total_cultivation_count;

  /// Unknown technique
  ///
  /// In zh, this message translates to:
  /// **'未知功法'**
  String get statistics_unknown_technique;

  /// Level format
  ///
  /// In zh, this message translates to:
  /// **'等级 {level}'**
  String statistics_level_format(int level);

  /// Realm history card title
  ///
  /// In zh, this message translates to:
  /// **'境界历程'**
  String get statistics_realm_history;

  /// Current badge
  ///
  /// In zh, this message translates to:
  /// **'当前'**
  String get statistics_current_badge;

  /// Combat attributes card title
  ///
  /// In zh, this message translates to:
  /// **'战斗属性'**
  String get statistics_combat_attributes;

  /// Critical rate label
  ///
  /// In zh, this message translates to:
  /// **'暴击率'**
  String get statistics_critical_rate;

  /// Critical damage label
  ///
  /// In zh, this message translates to:
  /// **'暴击伤害'**
  String get statistics_critical_damage;

  /// Special attributes card title
  ///
  /// In zh, this message translates to:
  /// **'特殊属性'**
  String get statistics_special_attributes;

  /// Skill damage label
  ///
  /// In zh, this message translates to:
  /// **'技能伤害'**
  String get statistics_skill_damage;

  /// Damage reduction label
  ///
  /// In zh, this message translates to:
  /// **'伤害减免'**
  String get statistics_damage_reduction;

  /// Dodge rate label
  ///
  /// In zh, this message translates to:
  /// **'闪避率'**
  String get statistics_dodge_rate;

  /// Defense bonus label
  ///
  /// In zh, this message translates to:
  /// **'防御加成'**
  String get statistics_defense_bonus;

  /// Health bonus label
  ///
  /// In zh, this message translates to:
  /// **'生命加成'**
  String get statistics_health_bonus;

  /// Equipment stats card title
  ///
  /// In zh, this message translates to:
  /// **'装备统计'**
  String get statistics_equipment_stats;

  /// Equipped label
  ///
  /// In zh, this message translates to:
  /// **'已装备'**
  String get statistics_equipped;

  /// Inventory items label
  ///
  /// In zh, this message translates to:
  /// **'背包物品'**
  String get statistics_inventory_items;

  /// Equipment system disabled message
  ///
  /// In zh, this message translates to:
  /// **'装备系统已禁用'**
  String get statistics_equipment_disabled;

  /// Achievement overview card title
  ///
  /// In zh, this message translates to:
  /// **'成就总览'**
  String get statistics_achievement_overview;

  /// Total achievements label
  ///
  /// In zh, this message translates to:
  /// **'总成就数'**
  String get statistics_total_achievements;

  /// Completed label
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get statistics_completed;

  /// Completion rate label
  ///
  /// In zh, this message translates to:
  /// **'完成率'**
  String get statistics_completion_rate;

  /// Claimable label
  ///
  /// In zh, this message translates to:
  /// **'可领取'**
  String get statistics_claimable;

  /// Claimed label
  ///
  /// In zh, this message translates to:
  /// **'已领取'**
  String get statistics_claimed;

  /// Total count label
  ///
  /// In zh, this message translates to:
  /// **'总数'**
  String get statistics_total_count;

  /// Completion degree label
  ///
  /// In zh, this message translates to:
  /// **'完成度'**
  String get statistics_completion_degree;

  /// Cultivation achievements
  ///
  /// In zh, this message translates to:
  /// **'修炼成就'**
  String get statistics_achievement_cultivation;

  /// Combat achievements
  ///
  /// In zh, this message translates to:
  /// **'战斗成就'**
  String get statistics_achievement_combat;

  /// Technique achievements
  ///
  /// In zh, this message translates to:
  /// **'功法成就'**
  String get statistics_achievement_technique;

  /// Equipment achievements
  ///
  /// In zh, this message translates to:
  /// **'装备成就'**
  String get statistics_achievement_equipment;

  /// General achievements
  ///
  /// In zh, this message translates to:
  /// **'通用成就'**
  String get statistics_achievement_general;

  /// Mortal realm
  ///
  /// In zh, this message translates to:
  /// **'凡人'**
  String get realm_mortal;

  /// Qi Refining realm
  ///
  /// In zh, this message translates to:
  /// **'练气期'**
  String get realm_qi_refining;

  /// Foundation Establishment realm
  ///
  /// In zh, this message translates to:
  /// **'筑基期'**
  String get realm_foundation;

  /// Golden Core realm
  ///
  /// In zh, this message translates to:
  /// **'金丹期'**
  String get realm_golden_core;

  /// Nascent Soul realm
  ///
  /// In zh, this message translates to:
  /// **'元婴期'**
  String get realm_nascent_soul;

  /// Spirit Transformation realm
  ///
  /// In zh, this message translates to:
  /// **'化神期'**
  String get realm_spirit_transformation;

  /// Void Refinement realm
  ///
  /// In zh, this message translates to:
  /// **'炼虚期'**
  String get realm_void_refinement;

  /// Unity realm
  ///
  /// In zh, this message translates to:
  /// **'合体期'**
  String get realm_unity;

  /// Mahayana realm
  ///
  /// In zh, this message translates to:
  /// **'大乘期'**
  String get realm_mahayana;

  /// Tribulation realm
  ///
  /// In zh, this message translates to:
  /// **'渡劫期'**
  String get realm_tribulation;

  /// Earth Immortal realm
  ///
  /// In zh, this message translates to:
  /// **'地仙'**
  String get realm_earth_immortal;

  /// Heaven Immortal realm
  ///
  /// In zh, this message translates to:
  /// **'天仙'**
  String get realm_heaven_immortal;

  /// Mystic Immortal realm
  ///
  /// In zh, this message translates to:
  /// **'玄仙'**
  String get realm_mystic_immortal;

  /// Golden Immortal realm
  ///
  /// In zh, this message translates to:
  /// **'金仙'**
  String get realm_golden_immortal;

  /// Taiyi Golden Immortal realm
  ///
  /// In zh, this message translates to:
  /// **'太乙金仙'**
  String get realm_taiyi_golden_immortal;

  /// Daluo Golden Immortal realm
  ///
  /// In zh, this message translates to:
  /// **'大罗金仙'**
  String get realm_daluo_golden_immortal;

  /// Quasi-Sage realm
  ///
  /// In zh, this message translates to:
  /// **'准圣'**
  String get realm_quasi_sage;

  /// Hunyuan Daluo Golden Immortal realm
  ///
  /// In zh, this message translates to:
  /// **'混元大罗金仙'**
  String get realm_hunyuan_daluo;

  /// Sage realm
  ///
  /// In zh, this message translates to:
  /// **'圣人'**
  String get realm_sage;

  /// Heavenly Dao Sage realm
  ///
  /// In zh, this message translates to:
  /// **'天道圣人'**
  String get realm_heavenly_dao_sage;

  /// Great Dao Sage realm
  ///
  /// In zh, this message translates to:
  /// **'大道圣人'**
  String get realm_great_dao_sage;

  /// Chaos Sovereign realm
  ///
  /// In zh, this message translates to:
  /// **'混沌主宰'**
  String get realm_chaos_sovereign;

  /// Eternal Supreme realm
  ///
  /// In zh, this message translates to:
  /// **'永恒至尊'**
  String get realm_eternal_supreme;

  /// Supreme Celestial realm
  ///
  /// In zh, this message translates to:
  /// **'无上天尊'**
  String get realm_supreme_celestial;

  /// Soul Formation realm
  ///
  /// In zh, this message translates to:
  /// **'化神期'**
  String get realm_soul_formation;

  /// Body Integration realm
  ///
  /// In zh, this message translates to:
  /// **'合体期'**
  String get realm_body_integration;

  /// Ascension realm
  ///
  /// In zh, this message translates to:
  /// **'飞升期'**
  String get realm_ascension;

  /// True Immortal realm
  ///
  /// In zh, this message translates to:
  /// **'真仙'**
  String get realm_true_immortal;

  /// Taiyi True Immortal realm
  ///
  /// In zh, this message translates to:
  /// **'太乙真仙'**
  String get realm_taiyi_true_immortal;

  /// Divine Monarch realm
  ///
  /// In zh, this message translates to:
  /// **'神君'**
  String get realm_divine_monarch;

  /// True God realm
  ///
  /// In zh, this message translates to:
  /// **'真神'**
  String get realm_true_god;

  /// Sovereign God realm
  ///
  /// In zh, this message translates to:
  /// **'神尊'**
  String get realm_sovereign_god;

  /// Supreme God realm
  ///
  /// In zh, this message translates to:
  /// **'至尊神'**
  String get realm_supreme_god;

  /// Primordial Dao Ancestor realm
  ///
  /// In zh, this message translates to:
  /// **'混沌道祖'**
  String get realm_primordial_dao_ancestor;

  /// Primeval Saint Sovereign realm
  ///
  /// In zh, this message translates to:
  /// **'太初圣尊'**
  String get realm_primeval_saint_sovereign;

  /// Infinite Celestial Sovereign realm
  ///
  /// In zh, this message translates to:
  /// **'无量天尊'**
  String get realm_infinite_celestial_sovereign;

  /// Eternal Sovereign realm
  ///
  /// In zh, this message translates to:
  /// **'永恒主宰'**
  String get realm_eternal_sovereign;

  /// Mortal stage
  ///
  /// In zh, this message translates to:
  /// **'凡人'**
  String get realm_stage_mortal;

  /// Cultivator stage
  ///
  /// In zh, this message translates to:
  /// **'修士'**
  String get realm_stage_cultivator;

  /// Immortal stage
  ///
  /// In zh, this message translates to:
  /// **'仙人'**
  String get realm_stage_immortal;

  /// Deity stage
  ///
  /// In zh, this message translates to:
  /// **'神灵'**
  String get realm_stage_deity;

  /// Early layer
  ///
  /// In zh, this message translates to:
  /// **'初期'**
  String get realm_layer_early;

  /// Middle layer
  ///
  /// In zh, this message translates to:
  /// **'中期'**
  String get realm_layer_middle;

  /// Late layer
  ///
  /// In zh, this message translates to:
  /// **'后期'**
  String get realm_layer_late;

  /// Layer suffix
  ///
  /// In zh, this message translates to:
  /// **'层'**
  String get realm_layer_layer;

  /// Heaven suffix
  ///
  /// In zh, this message translates to:
  /// **'重天'**
  String get realm_layer_heaven;

  /// Beast hide material
  ///
  /// In zh, this message translates to:
  /// **'兽皮'**
  String get material_beast_hide;

  /// Beast bone material
  ///
  /// In zh, this message translates to:
  /// **'兽骨'**
  String get material_beast_bone;

  /// Beast fang material
  ///
  /// In zh, this message translates to:
  /// **'兽牙'**
  String get material_beast_fang;

  /// Beast blood material
  ///
  /// In zh, this message translates to:
  /// **'妖兽精血'**
  String get material_beast_blood;

  /// Beast core material
  ///
  /// In zh, this message translates to:
  /// **'妖兽内丹'**
  String get material_beast_core;

  /// Magic crystal material
  ///
  /// In zh, this message translates to:
  /// **'魔晶'**
  String get material_magic_crystal;

  /// Magic essence material
  ///
  /// In zh, this message translates to:
  /// **'魔族精华'**
  String get material_magic_essence;

  /// Demon horn material
  ///
  /// In zh, this message translates to:
  /// **'魔角'**
  String get material_demon_horn;

  /// Iron ore material
  ///
  /// In zh, this message translates to:
  /// **'铁矿'**
  String get material_iron_ore;

  /// Copper ore material
  ///
  /// In zh, this message translates to:
  /// **'铜矿'**
  String get material_copper_ore;

  /// Silver ore material
  ///
  /// In zh, this message translates to:
  /// **'银矿'**
  String get material_silver_ore;

  /// Gold ore material
  ///
  /// In zh, this message translates to:
  /// **'金矿'**
  String get material_gold_ore;

  /// Mithril ore material
  ///
  /// In zh, this message translates to:
  /// **'秘银矿'**
  String get material_mithril_ore;

  /// Adamantite ore material
  ///
  /// In zh, this message translates to:
  /// **'精金矿'**
  String get material_adamantite_ore;

  /// Spirit wood material
  ///
  /// In zh, this message translates to:
  /// **'灵木'**
  String get material_spirit_wood;

  /// Spirit stone fragment material
  ///
  /// In zh, this message translates to:
  /// **'灵石碎片'**
  String get material_spirit_stone_fragment;

  /// Jade essence material
  ///
  /// In zh, this message translates to:
  /// **'玉髓'**
  String get material_jade_essence;

  /// Phoenix feather material
  ///
  /// In zh, this message translates to:
  /// **'凤凰羽毛'**
  String get material_phoenix_feather;

  /// Dragon scale material
  ///
  /// In zh, this message translates to:
  /// **'龙鳞'**
  String get material_dragon_scale;

  /// Spirit herb material
  ///
  /// In zh, this message translates to:
  /// **'灵草'**
  String get material_spirit_herb;

  /// Ginseng material
  ///
  /// In zh, this message translates to:
  /// **'人参'**
  String get material_ginseng;

  /// Lingzhi material
  ///
  /// In zh, this message translates to:
  /// **'灵芝'**
  String get material_lingzhi;

  /// Steel sword equipment
  ///
  /// In zh, this message translates to:
  /// **'钢剑'**
  String get equipment_steel_sword;

  /// Spirit sword equipment
  ///
  /// In zh, this message translates to:
  /// **'灵剑'**
  String get equipment_spirit_sword;

  /// Leather armor equipment
  ///
  /// In zh, this message translates to:
  /// **'皮甲'**
  String get equipment_leather_armor;

  /// Iron armor equipment
  ///
  /// In zh, this message translates to:
  /// **'铁甲'**
  String get equipment_iron_armor;

  /// Steel armor equipment
  ///
  /// In zh, this message translates to:
  /// **'钢甲'**
  String get equipment_steel_armor;

  /// Jade pendant equipment
  ///
  /// In zh, this message translates to:
  /// **'玉佩'**
  String get equipment_jade_pendant;

  /// Spirit ring equipment
  ///
  /// In zh, this message translates to:
  /// **'灵戒'**
  String get equipment_spirit_ring;

  /// Healing pill item
  ///
  /// In zh, this message translates to:
  /// **'疗伤丹'**
  String get item_healing_pill;

  /// Mana pill item
  ///
  /// In zh, this message translates to:
  /// **'回灵丹'**
  String get item_mana_pill;

  /// Experience pill item
  ///
  /// In zh, this message translates to:
  /// **'经验丹'**
  String get item_exp_pill;

  /// Spirit stone item
  ///
  /// In zh, this message translates to:
  /// **'灵石'**
  String get item_spirit_stone;

  /// Basic cultivation manual item
  ///
  /// In zh, this message translates to:
  /// **'基础修炼手册'**
  String get item_basic_manual;

  /// Wooden sword equipment
  ///
  /// In zh, this message translates to:
  /// **'木剑'**
  String get equipment_wooden_sword;

  /// Wooden sword description
  ///
  /// In zh, this message translates to:
  /// **'普通的木制长剑，适合初学者使用'**
  String get equipment_wooden_sword_desc;

  /// Iron sword description
  ///
  /// In zh, this message translates to:
  /// **'锋利的铁制长剑，比木剑更加坚固'**
  String get equipment_iron_sword_desc;

  /// Cloth armor equipment
  ///
  /// In zh, this message translates to:
  /// **'布甲'**
  String get equipment_cloth_armor;

  /// Cloth armor description
  ///
  /// In zh, this message translates to:
  /// **'简单的布制护甲，提供基础防护'**
  String get equipment_cloth_armor_desc;

  /// Leather armor description
  ///
  /// In zh, this message translates to:
  /// **'皮革护甲，轻便且坚韧'**
  String get equipment_leather_armor_desc;

  /// Steel armor description
  ///
  /// In zh, this message translates to:
  /// **'坚固的钢制护甲，提供良好的防护'**
  String get equipment_steel_armor_desc;

  /// Steel sword description
  ///
  /// In zh, this message translates to:
  /// **'高品质钢剑，锋利无比'**
  String get equipment_steel_sword_desc;

  /// Spirit sword description
  ///
  /// In zh, this message translates to:
  /// **'蕴含灵力的宝剑'**
  String get equipment_spirit_sword_desc;

  /// Jade pendant description
  ///
  /// In zh, this message translates to:
  /// **'增强灵力的玉佩'**
  String get equipment_jade_pendant_desc;

  /// Spirit ring description
  ///
  /// In zh, this message translates to:
  /// **'蕴含灵气的戒指'**
  String get equipment_spirit_ring_desc;

  /// Equipped status label in shop
  ///
  /// In zh, this message translates to:
  /// **'已装备'**
  String get shop_item_equipped;

  /// Buy button in shop
  ///
  /// In zh, this message translates to:
  /// **'购买'**
  String get shop_item_buy;

  /// Purchase success notification
  ///
  /// In zh, this message translates to:
  /// **'✅ 成功购买 {itemName}'**
  String shop_purchase_success(String itemName);

  /// Insufficient currency notification
  ///
  /// In zh, this message translates to:
  /// **'❌ {currency}不足'**
  String shop_insufficient_currency(String currency);

  /// Attack bonus label
  ///
  /// In zh, this message translates to:
  /// **'攻击力'**
  String get equipment_attack_bonus;

  /// Defense bonus label
  ///
  /// In zh, this message translates to:
  /// **'防御力'**
  String get equipment_defense_bonus;

  /// Durability label
  ///
  /// In zh, this message translates to:
  /// **'耐久度'**
  String get equipment_durability;

  /// Daily task tab
  ///
  /// In zh, this message translates to:
  /// **'日常'**
  String get task_type_daily;

  /// Main quest tab
  ///
  /// In zh, this message translates to:
  /// **'主线'**
  String get task_type_main;

  /// Weekly task tab
  ///
  /// In zh, this message translates to:
  /// **'周常'**
  String get task_type_weekly;

  /// Completed tab
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get task_type_completed;

  /// Empty task message
  ///
  /// In zh, this message translates to:
  /// **'还没有完成任何任务\n继续努力修炼吧！'**
  String get task_empty_message;

  /// Progress label
  ///
  /// In zh, this message translates to:
  /// **'进度'**
  String get task_progress_label;

  /// Claim reward button
  ///
  /// In zh, this message translates to:
  /// **'领取奖励'**
  String get task_claim_reward;

  /// Completed status
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get task_status_completed;

  /// Generate task button
  ///
  /// In zh, this message translates to:
  /// **'生成任务'**
  String get task_generate_ai;

  /// Wild Rabbit enemy name
  ///
  /// In zh, this message translates to:
  /// **'野兔'**
  String get enemy_wild_rabbit;

  /// Wild Rabbit enemy description
  ///
  /// In zh, this message translates to:
  /// **'森林中常见的小动物，虽然弱小但动作敏捷'**
  String get enemy_wild_rabbit_desc;

  /// Forest Wolf enemy name
  ///
  /// In zh, this message translates to:
  /// **'森林狼'**
  String get enemy_forest_wolf;

  /// Forest Wolf enemy description
  ///
  /// In zh, this message translates to:
  /// **'凶猛的狼群首领，拥有锋利的爪牙'**
  String get enemy_forest_wolf_desc;

  /// Shadow Cat enemy name
  ///
  /// In zh, this message translates to:
  /// **'影猫'**
  String get enemy_shadow_cat;

  /// Shadow Cat enemy description
  ///
  /// In zh, this message translates to:
  /// **'神秘的暗影生物，擅长隐身和偷袭'**
  String get enemy_shadow_cat_desc;

  /// Swamp Crocodile enemy name
  ///
  /// In zh, this message translates to:
  /// **'沼泽鳄鱼'**
  String get enemy_swamp_crocodile;

  /// Swamp Crocodile enemy description
  ///
  /// In zh, this message translates to:
  /// **'凶猛的沼泽霸主，拥有强大的咬合力和厚实的鳞甲'**
  String get enemy_swamp_crocodile_desc;

  /// Iron Golem enemy name
  ///
  /// In zh, this message translates to:
  /// **'铁傀儡'**
  String get enemy_iron_golem;

  /// Iron Golem enemy description
  ///
  /// In zh, this message translates to:
  /// **'用精铁打造的战斗傀儡，防御力惊人'**
  String get enemy_iron_golem_desc;

  /// Fire Spirit enemy name
  ///
  /// In zh, this message translates to:
  /// **'火灵'**
  String get enemy_fire_spirit;

  /// Fire Spirit enemy description
  ///
  /// In zh, this message translates to:
  /// **'由纯粹火焰凝聚而成的灵体，攻击带有灼烧效果'**
  String get enemy_fire_spirit_desc;

  /// Rogue Cultivator enemy name
  ///
  /// In zh, this message translates to:
  /// **'邪修'**
  String get enemy_rogue_cultivator;

  /// Rogue Cultivator enemy description
  ///
  /// In zh, this message translates to:
  /// **'误入歧途的修炼者，使用邪恶的功法'**
  String get enemy_rogue_cultivator_desc;

  /// Ancient Dragon enemy name
  ///
  /// In zh, this message translates to:
  /// **'远古巨龙'**
  String get enemy_ancient_dragon;

  /// Ancient Dragon enemy description
  ///
  /// In zh, this message translates to:
  /// **'传说中的强大生物，拥有毁天灭地的力量'**
  String get enemy_ancient_dragon_desc;

  /// Demon Lord enemy name
  ///
  /// In zh, this message translates to:
  /// **'魔王'**
  String get enemy_demon_lord;

  /// Demon Lord enemy description
  ///
  /// In zh, this message translates to:
  /// **'来自魔界的强大存在，掌控着黑暗力量'**
  String get enemy_demon_lord_desc;

  /// Beast enemy type
  ///
  /// In zh, this message translates to:
  /// **'妖兽'**
  String get enemy_type_beast;

  /// Demon enemy type
  ///
  /// In zh, this message translates to:
  /// **'魔族'**
  String get enemy_type_demon;

  /// Cultivator enemy type
  ///
  /// In zh, this message translates to:
  /// **'修炼者'**
  String get enemy_type_cultivator;

  /// Spirit enemy type
  ///
  /// In zh, this message translates to:
  /// **'灵体'**
  String get enemy_type_spirit;

  /// First breakthrough achievement name
  ///
  /// In zh, this message translates to:
  /// **'初窥门径'**
  String get achievement_first_breakthrough;

  /// First breakthrough achievement description
  ///
  /// In zh, this message translates to:
  /// **'突破到练气期'**
  String get achievement_first_breakthrough_desc;

  /// Foundation builder achievement name
  ///
  /// In zh, this message translates to:
  /// **'筑基修士'**
  String get achievement_foundation_builder;

  /// Foundation builder achievement description
  ///
  /// In zh, this message translates to:
  /// **'突破到筑基期'**
  String get achievement_foundation_builder_desc;

  /// Golden core achievement name
  ///
  /// In zh, this message translates to:
  /// **'金丹大道'**
  String get achievement_golden_core;

  /// Golden core achievement description
  ///
  /// In zh, this message translates to:
  /// **'凝结金丹，踏入金丹期'**
  String get achievement_golden_core_desc;

  /// Nascent soul achievement name
  ///
  /// In zh, this message translates to:
  /// **'元婴之境'**
  String get achievement_nascent_soul;

  /// Nascent soul achievement description
  ///
  /// In zh, this message translates to:
  /// **'元婴出窍，超凡脱俗'**
  String get achievement_nascent_soul_desc;

  /// Spirit transformation achievement name
  ///
  /// In zh, this message translates to:
  /// **'化神通玄'**
  String get achievement_spirit_transformation;

  /// Spirit transformation achievement description
  ///
  /// In zh, this message translates to:
  /// **'突破到化神期'**
  String get achievement_spirit_transformation_desc;

  /// Void refinement achievement name
  ///
  /// In zh, this message translates to:
  /// **'炼虚合道'**
  String get achievement_void_refinement;

  /// Void refinement achievement description
  ///
  /// In zh, this message translates to:
  /// **'突破到炼虚期，超脱凡俗'**
  String get achievement_void_refinement_desc;

  /// Immortal ascension achievement name
  ///
  /// In zh, this message translates to:
  /// **'飞升仙界'**
  String get achievement_immortal_ascension;

  /// Immortal ascension achievement description
  ///
  /// In zh, this message translates to:
  /// **'突破到飞升期，成为真正的仙人'**
  String get achievement_immortal_ascension_desc;

  /// Layer 10 achievement name
  ///
  /// In zh, this message translates to:
  /// **'十层之境'**
  String get achievement_layer_10;

  /// Layer 10 achievement description
  ///
  /// In zh, this message translates to:
  /// **'在任意境界达到第10层'**
  String get achievement_layer_10_desc;

  /// Total layers 50 achievement name
  ///
  /// In zh, this message translates to:
  /// **'五十层修为'**
  String get achievement_total_layers_50;

  /// Total layers 50 achievement description
  ///
  /// In zh, this message translates to:
  /// **'累计突破50个小境界'**
  String get achievement_total_layers_50_desc;

  /// Total layers 100 achievement name
  ///
  /// In zh, this message translates to:
  /// **'百层修为'**
  String get achievement_total_layers_100;

  /// Total layers 100 achievement description
  ///
  /// In zh, this message translates to:
  /// **'累计突破100个小境界'**
  String get achievement_total_layers_100_desc;

  /// Cultivate 100 times achievement name
  ///
  /// In zh, this message translates to:
  /// **'勤修苦练'**
  String get achievement_cultivate_100;

  /// Cultivate 100 times achievement description
  ///
  /// In zh, this message translates to:
  /// **'累计修炼100次'**
  String get achievement_cultivate_100_desc;

  /// Cultivate 1000 times achievement name
  ///
  /// In zh, this message translates to:
  /// **'修炼达人'**
  String get achievement_cultivate_1000;

  /// Cultivate 1000 times achievement description
  ///
  /// In zh, this message translates to:
  /// **'累计修炼1000次'**
  String get achievement_cultivate_1000_desc;

  /// Cultivate 10000 times achievement name
  ///
  /// In zh, this message translates to:
  /// **'修炼大师'**
  String get achievement_cultivate_10000;

  /// Cultivate 10000 times achievement description
  ///
  /// In zh, this message translates to:
  /// **'累计修炼10000次'**
  String get achievement_cultivate_10000_desc;

  /// First technique achievement name
  ///
  /// In zh, this message translates to:
  /// **'功法入门'**
  String get achievement_first_technique;

  /// First technique achievement description
  ///
  /// In zh, this message translates to:
  /// **'学会第一个功法'**
  String get achievement_first_technique_desc;

  /// Technique collector achievement name
  ///
  /// In zh, this message translates to:
  /// **'功法收集者'**
  String get achievement_technique_collector;

  /// Technique collector achievement description
  ///
  /// In zh, this message translates to:
  /// **'学会3个不同的功法'**
  String get achievement_technique_collector_desc;

  /// Technique master achievement name
  ///
  /// In zh, this message translates to:
  /// **'功法大师'**
  String get achievement_technique_master;

  /// Technique master achievement description
  ///
  /// In zh, this message translates to:
  /// **'学会5个不同的功法'**
  String get achievement_technique_master_desc;

  /// First equipment achievement name
  ///
  /// In zh, this message translates to:
  /// **'初次装备'**
  String get achievement_first_equipment;

  /// First equipment achievement description
  ///
  /// In zh, this message translates to:
  /// **'获得第一件装备'**
  String get achievement_first_equipment_desc;

  /// Equipment collector achievement name
  ///
  /// In zh, this message translates to:
  /// **'装备收集者'**
  String get achievement_equipment_collector;

  /// Equipment collector achievement description
  ///
  /// In zh, this message translates to:
  /// **'拥有10件装备'**
  String get achievement_equipment_collector_desc;

  /// Equipment hoarder achievement name
  ///
  /// In zh, this message translates to:
  /// **'装备囤积者'**
  String get achievement_equipment_hoarder;

  /// Equipment hoarder achievement description
  ///
  /// In zh, this message translates to:
  /// **'拥有50件装备'**
  String get achievement_equipment_hoarder_desc;

  /// Spirit stones 1000 achievement name
  ///
  /// In zh, this message translates to:
  /// **'小有积蓄'**
  String get achievement_spirit_stones_1000;

  /// Spirit stones 1000 achievement description
  ///
  /// In zh, this message translates to:
  /// **'累计拥有1000灵石'**
  String get achievement_spirit_stones_1000_desc;

  /// Spirit stones 10000 achievement name
  ///
  /// In zh, this message translates to:
  /// **'灵石大户'**
  String get achievement_spirit_stones_10000;

  /// Spirit stones 10000 achievement description
  ///
  /// In zh, this message translates to:
  /// **'累计拥有10000灵石'**
  String get achievement_spirit_stones_10000_desc;

  /// Spirit stones 100000 achievement name
  ///
  /// In zh, this message translates to:
  /// **'富甲一方'**
  String get achievement_spirit_stones_100000;

  /// Spirit stones 100000 achievement description
  ///
  /// In zh, this message translates to:
  /// **'累计拥有100000灵石'**
  String get achievement_spirit_stones_100000_desc;

  /// Shop purchase 10 achievement name
  ///
  /// In zh, this message translates to:
  /// **'购物新手'**
  String get achievement_shop_purchase_10;

  /// Shop purchase 10 achievement description
  ///
  /// In zh, this message translates to:
  /// **'在商店购买10次物品'**
  String get achievement_shop_purchase_10_desc;

  /// Shop purchase 100 achievement name
  ///
  /// In zh, this message translates to:
  /// **'购物达人'**
  String get achievement_shop_purchase_100;

  /// Shop purchase 100 achievement description
  ///
  /// In zh, this message translates to:
  /// **'在商店购买100次物品'**
  String get achievement_shop_purchase_100_desc;

  /// Item user 50 achievement name
  ///
  /// In zh, this message translates to:
  /// **'道具使用者'**
  String get achievement_item_user_50;

  /// Item user 50 achievement description
  ///
  /// In zh, this message translates to:
  /// **'使用道具50次'**
  String get achievement_item_user_50_desc;

  /// Item user 500 achievement name
  ///
  /// In zh, this message translates to:
  /// **'道具大师'**
  String get achievement_item_user_500;

  /// Item user 500 achievement description
  ///
  /// In zh, this message translates to:
  /// **'使用道具500次'**
  String get achievement_item_user_500_desc;

  /// Cultivation achievement type
  ///
  /// In zh, this message translates to:
  /// **'修炼'**
  String get achievement_type_cultivation;

  /// Combat achievement type
  ///
  /// In zh, this message translates to:
  /// **'战斗'**
  String get achievement_type_combat;

  /// Equipment achievement type
  ///
  /// In zh, this message translates to:
  /// **'装备'**
  String get achievement_type_equipment;

  /// Technique achievement type
  ///
  /// In zh, this message translates to:
  /// **'功法'**
  String get achievement_type_technique;

  /// General achievement type
  ///
  /// In zh, this message translates to:
  /// **'通用'**
  String get achievement_type_general;

  /// Thunder breath skill name
  ///
  /// In zh, this message translates to:
  /// **'雷息术'**
  String get skill_thunder_breath;

  /// Thunder breath skill description
  ///
  /// In zh, this message translates to:
  /// **'聚集天地灵气，提升攻击力和攻击速度'**
  String get skill_thunder_breath_desc;

  /// Spirit strike skill name
  ///
  /// In zh, this message translates to:
  /// **'灵力冲击'**
  String get skill_spirit_strike;

  /// Spirit strike skill description
  ///
  /// In zh, this message translates to:
  /// **'凝聚灵力进行强力攻击，造成150%伤害'**
  String get skill_spirit_strike_desc;

  /// Flame burst skill name
  ///
  /// In zh, this message translates to:
  /// **'烈焰爆发'**
  String get skill_flame_burst;

  /// Flame burst skill description
  ///
  /// In zh, this message translates to:
  /// **'释放强大的火焰攻击，造成300%伤害并灼烧敌人'**
  String get skill_flame_burst_desc;

  /// Meditation skill name
  ///
  /// In zh, this message translates to:
  /// **'冥想术'**
  String get skill_meditation;

  /// Meditation skill description
  ///
  /// In zh, this message translates to:
  /// **'通过冥想快速恢复50%生命值'**
  String get skill_meditation_desc;

  /// Iron body skill name
  ///
  /// In zh, this message translates to:
  /// **'金刚不坏身'**
  String get skill_iron_body;

  /// Iron body skill description
  ///
  /// In zh, this message translates to:
  /// **'强化身体，提升200%防御力和50%最大生命值'**
  String get skill_iron_body_desc;

  /// Thunder element
  ///
  /// In zh, this message translates to:
  /// **'雷'**
  String get skill_element_thunder;

  /// Spirit element
  ///
  /// In zh, this message translates to:
  /// **'灵'**
  String get skill_element_spirit;

  /// Fire element
  ///
  /// In zh, this message translates to:
  /// **'火'**
  String get skill_element_fire;

  /// Heal element
  ///
  /// In zh, this message translates to:
  /// **'治疗'**
  String get skill_element_heal;

  /// Metal element
  ///
  /// In zh, this message translates to:
  /// **'金'**
  String get skill_element_metal;

  /// Attack skill type
  ///
  /// In zh, this message translates to:
  /// **'攻击'**
  String get skill_type_attack;

  /// Buff skill type
  ///
  /// In zh, this message translates to:
  /// **'增益'**
  String get skill_type_buff;

  /// Heal skill type
  ///
  /// In zh, this message translates to:
  /// **'治疗'**
  String get skill_type_heal;

  /// Cannot afford item button text
  ///
  /// In zh, this message translates to:
  /// **'买不起'**
  String get shop_item_cannot_afford;

  /// Technique learning failed message
  ///
  /// In zh, this message translates to:
  /// **'学习功法失败：可能已经学会该功法'**
  String get shop_technique_learn_fail;

  /// Technique data error message
  ///
  /// In zh, this message translates to:
  /// **'功法数据错误'**
  String get shop_technique_data_error;

  /// All daily tasks completed message
  ///
  /// In zh, this message translates to:
  /// **'今日任务已全部完成！\n明天再来看看吧'**
  String get task_daily_all_complete;

  /// All main quests completed message
  ///
  /// In zh, this message translates to:
  /// **'主线任务已全部完成！\n恭喜你完成了修仙之路'**
  String get task_main_all_complete;

  /// All weekly tasks completed message
  ///
  /// In zh, this message translates to:
  /// **'本周任务已全部完成！\n下周再来挑战吧'**
  String get task_weekly_all_complete;

  /// All achievement tasks completed message
  ///
  /// In zh, this message translates to:
  /// **'成就任务已全部完成！\n你真是修仙天才'**
  String get task_achievement_all_complete;

  /// Chinese Simplified language name
  ///
  /// In zh, this message translates to:
  /// **'中文 (简体)'**
  String get language_chinese_simplified;

  /// Chinese language toggle button
  ///
  /// In zh, this message translates to:
  /// **'中文'**
  String get language_toggle_zh;

  /// English language toggle button
  ///
  /// In zh, this message translates to:
  /// **'EN'**
  String get language_toggle_en;

  /// Uncommon rarity
  ///
  /// In zh, this message translates to:
  /// **'不凡'**
  String get equipment_rarity_uncommon;

  /// Rare rarity
  ///
  /// In zh, this message translates to:
  /// **'稀有'**
  String get equipment_rarity_rare;

  /// Epic rarity
  ///
  /// In zh, this message translates to:
  /// **'史诗'**
  String get equipment_rarity_epic;

  /// Mythic rarity
  ///
  /// In zh, this message translates to:
  /// **'神话'**
  String get equipment_rarity_mythic;

  /// Attack stat label
  ///
  /// In zh, this message translates to:
  /// **'攻击力'**
  String get equipment_stat_attack;

  /// Defense stat label
  ///
  /// In zh, this message translates to:
  /// **'防御力'**
  String get equipment_stat_defense;

  /// Durability stat label
  ///
  /// In zh, this message translates to:
  /// **'耐久度'**
  String get equipment_stat_durability;

  /// Heal amount stat label
  ///
  /// In zh, this message translates to:
  /// **'恢复生命'**
  String get equipment_stat_heal_amount;

  /// Mana amount stat label
  ///
  /// In zh, this message translates to:
  /// **'恢复法力'**
  String get equipment_stat_mana_amount;

  /// Experience amount stat label
  ///
  /// In zh, this message translates to:
  /// **'经验值'**
  String get equipment_stat_exp_amount;

  /// Experience bonus stat label
  ///
  /// In zh, this message translates to:
  /// **'经验加成'**
  String get equipment_stat_exp_bonus;

  /// Attack bonus stat label
  ///
  /// In zh, this message translates to:
  /// **'攻击加成'**
  String get equipment_stat_attack_bonus;

  /// Purchase dialog title
  ///
  /// In zh, this message translates to:
  /// **'购买 {itemName}'**
  String shop_purchase_dialog_title(String itemName);

  /// Purchase quantity label
  ///
  /// In zh, this message translates to:
  /// **'购买数量: {count}'**
  String shop_purchase_quantity(int count);

  /// Total cost label
  ///
  /// In zh, this message translates to:
  /// **'总费用: {cost} 灵石'**
  String shop_total_cost(int cost);

  /// Confirm purchase button
  ///
  /// In zh, this message translates to:
  /// **'确定购买'**
  String get shop_confirm_purchase;

  /// Insufficient spirit stones message
  ///
  /// In zh, this message translates to:
  /// **'灵石不足'**
  String get shop_insufficient_spirit_stones;

  /// Cancel button
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get button_cancel;

  /// Confirm button
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get button_confirm;

  /// Generate AI task button
  ///
  /// In zh, this message translates to:
  /// **'生成任务'**
  String get task_generate_ai_button;

  /// AI tasks generated success title
  ///
  /// In zh, this message translates to:
  /// **'任务生成成功！'**
  String get task_ai_generated_title;

  /// AI tasks generated success message
  ///
  /// In zh, this message translates to:
  /// **'已为你生成3个个性化任务，快去完成吧！'**
  String get task_ai_generated_message;

  /// Generic unknown fallback
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get common_unknown;

  /// World boss name for world_boss_1
  ///
  /// In zh, this message translates to:
  /// **'上古魔龙'**
  String get boss_room_world_boss_1;

  /// Task center screen title
  ///
  /// In zh, this message translates to:
  /// **'任务中心'**
  String get task_center_title;

  /// Generate AI tasks icon tooltip
  ///
  /// In zh, this message translates to:
  /// **'生成AI任务'**
  String get task_generate_ai_tooltip;

  /// Task remaining time label
  ///
  /// In zh, this message translates to:
  /// **'剩余时间: {hours}小时{minutes}分钟'**
  String task_time_remaining(int hours, int minutes);

  /// Task reward name for spirit stones
  ///
  /// In zh, this message translates to:
  /// **'灵石'**
  String get task_reward_spirit_stones;

  /// Task reward name for experience
  ///
  /// In zh, this message translates to:
  /// **'经验值'**
  String get task_reward_experience;

  /// Task reward name for cultivation points
  ///
  /// In zh, this message translates to:
  /// **'修炼点'**
  String get task_reward_cultivation_points;

  /// Task reward name for equipment
  ///
  /// In zh, this message translates to:
  /// **'装备'**
  String get task_reward_equipment;

  /// Task reward name for technique
  ///
  /// In zh, this message translates to:
  /// **'功法'**
  String get task_reward_technique;

  /// Separator between task reward items
  ///
  /// In zh, this message translates to:
  /// **'，'**
  String get task_reward_separator;

  /// Task reward amount text
  ///
  /// In zh, this message translates to:
  /// **'{amount} {reward}'**
  String task_reward_amount(int amount, String reward);

  /// Task reward item text
  ///
  /// In zh, this message translates to:
  /// **'{type}: {item}'**
  String task_reward_item(String type, String item);

  /// Task reward notification text
  ///
  /// In zh, this message translates to:
  /// **'{task}: {rewards}'**
  String task_reward_notification(String task, String rewards);

  /// AI task generator dialog title
  ///
  /// In zh, this message translates to:
  /// **'AI任务生成器'**
  String get task_ai_generator_title;

  /// AI task generator dialog description
  ///
  /// In zh, this message translates to:
  /// **'使用AI为你生成个性化的修炼任务'**
  String get task_ai_generator_description;

  /// AI task generator difficulty bullet
  ///
  /// In zh, this message translates to:
  /// **'- 根据你的修炼境界定制难度'**
  String get task_ai_generator_bullet_difficulty;

  /// AI task generator type bullet
  ///
  /// In zh, this message translates to:
  /// **'- 智能推荐适合的任务类型'**
  String get task_ai_generator_bullet_type;

  /// AI task generator rewards bullet
  ///
  /// In zh, this message translates to:
  /// **'- 动态调整奖励和时间限制'**
  String get task_ai_generator_bullet_rewards;

  /// Daily cultivation 10 task name
  ///
  /// In zh, this message translates to:
  /// **'每日修炼'**
  String get task_name_daily_cultivation_10;

  /// Daily cultivation 10 task description
  ///
  /// In zh, this message translates to:
  /// **'今日修炼10次'**
  String get task_desc_daily_cultivation_10;

  /// Daily cultivation 30 task name
  ///
  /// In zh, this message translates to:
  /// **'勤勉修行'**
  String get task_name_daily_cultivation_30;

  /// Daily cultivation 30 task description
  ///
  /// In zh, this message translates to:
  /// **'今日修炼30次'**
  String get task_desc_daily_cultivation_30;

  /// Daily cultivation 50 task name
  ///
  /// In zh, this message translates to:
  /// **'刻苦修炼'**
  String get task_name_daily_cultivation_50;

  /// Daily cultivation 50 task description
  ///
  /// In zh, this message translates to:
  /// **'今日修炼50次'**
  String get task_desc_daily_cultivation_50;

  /// Daily shop 1 task name
  ///
  /// In zh, this message translates to:
  /// **'每日采买'**
  String get task_name_daily_shop_1;

  /// Daily shop 1 task description
  ///
  /// In zh, this message translates to:
  /// **'今日在商店购买1次'**
  String get task_desc_daily_shop_1;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
