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
}
