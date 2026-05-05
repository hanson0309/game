// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get settings_title => '游戏设置';

  @override
  String get settings_audio_title => '音效设置';

  @override
  String get settings_audio_music => '背景音乐';

  @override
  String get settings_audio_music_desc => '开启/关闭背景音乐';

  @override
  String get settings_audio_music_volume => '音乐音量';

  @override
  String get settings_audio_music_volume_desc => '调节背景音乐音量';

  @override
  String get settings_audio_sfx => '音效';

  @override
  String get settings_audio_sfx_desc => '开启/关闭游戏音效';

  @override
  String get settings_audio_sfx_volume => '音效音量';

  @override
  String get settings_audio_sfx_volume_desc => '调节游戏音效音量';

  @override
  String get settings_audio_test_sfx => '测试音效';

  @override
  String get settings_audio_test_music => '测试音乐';

  @override
  String get settings_language_title => '语言设置';

  @override
  String get settings_language_current => '当前语言';

  @override
  String get settings_language_select => '选择语言';

  @override
  String get languageChineseSimplified => '中文 (简体)';

  @override
  String get languageEnglish => 'English';

  @override
  String get settings_game_title => '游戏设置';

  @override
  String get settings_game_logout => '登出账号';

  @override
  String get settings_game_logout_desc => '退出当前账号并返回登录界面';

  @override
  String get settings_game_reset => '重置游戏数据';

  @override
  String get settings_game_reset_desc => '清除所有游戏进度和数据';

  @override
  String get common_confirm => '确定';

  @override
  String get common_cancel => '取消';

  @override
  String get common_save => '保存';

  @override
  String get common_delete => '删除';

  @override
  String get common_close => '关闭';

  @override
  String get common_back => '返回';

  @override
  String get common_next => '下一步';

  @override
  String get common_loading => '加载中...';

  @override
  String get dialog_logout_title => '登出账号';

  @override
  String get dialog_logout_message => '确定要退出当前账号吗？\n您可以稍后重新登录继续游戏。';

  @override
  String get dialog_reset_title => '重置游戏数据';

  @override
  String get dialog_reset_message => '确定要重置所有游戏数据吗？此操作不可撤销！';

  @override
  String get notification_reset_success => '游戏数据已重置';

  @override
  String notification_coming_soon(String feature) {
    return '$feature 功能即将推出';
  }

  @override
  String get settings_game_export => '导出存档';

  @override
  String get settings_game_export_desc => '导出游戏存档数据';

  @override
  String get settings_game_import => '导入存档';

  @override
  String get settings_game_import_desc => '导入游戏存档数据';

  @override
  String get settings_about_title => '关于游戏';

  @override
  String get settings_about_game_name => '游戏名称';

  @override
  String get settings_about_game_name_value => '修仙之路';

  @override
  String get settings_about_version => '版本';

  @override
  String get settings_about_developer => '开发者';

  @override
  String get settings_about_engine => '引擎';

  @override
  String get settings_about_check_update => '检查更新';

  @override
  String get settings_about_check_update_desc => '检查是否有新版本';

  @override
  String get splash_game_title => '修仙之路';

  @override
  String get splash_loading => '正在启动...';

  @override
  String get login_game_title => '修仙之路';

  @override
  String get login_welcome => '欢迎回来，道友';

  @override
  String get login_card_title => '账号登录';

  @override
  String get login_form_username => '用户名';

  @override
  String get login_form_username_hint => '请输入用户名';

  @override
  String get login_form_password => '密码';

  @override
  String get login_form_password_hint => '请输入密码';

  @override
  String get login_button_submit => '登录';

  @override
  String get login_no_account => '还没有账号？';

  @override
  String get login_register_link => '立即注册';

  @override
  String get login_error_empty => '请输入用户名和密码';

  @override
  String get login_error_invalid => '用户名或密码错误';

  @override
  String get login_error_failed => '登录失败: ';

  @override
  String get login_error_connection => '无法连接到服务器\n请检查网络连接';

  @override
  String get login_error_timeout => '连接超时\n请检查网络状态';

  @override
  String get login_button_quick => '快捷登录';

  @override
  String get login_button_create_account => '创建新账号';

  @override
  String get login_hint_use_credentials => '使用账号密码登录游戏';

  @override
  String get register_game_title => '修仙之路';

  @override
  String get register_subtitle => '创建你的修仙账号';

  @override
  String get register_card_title => '账号注册';

  @override
  String get register_form_username => '用户名';

  @override
  String get register_form_username_hint => '4-20个字符，字母数字下划线';

  @override
  String get register_form_password => '密码';

  @override
  String get register_form_password_hint => '6-50个字符';

  @override
  String get register_form_confirm_password => '确认密码';

  @override
  String get register_form_confirm_password_hint => '再次输入密码';

  @override
  String get register_button_next => '下一步：创建角色';

  @override
  String get register_hint_next_step => '注册后将进入角色创建界面';

  @override
  String get register_error_empty => '请填写所有字段';

  @override
  String get register_error_username_format => '用户名格式不正确\n4-20个字符，仅限字母数字下划线';

  @override
  String get register_error_password_length => '密码长度必须在6-50个字符之间';

  @override
  String get register_error_password_mismatch => '两次输入的密码不一致';

  @override
  String get register_error_failed => '注册失败: ';
}
