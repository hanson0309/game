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

  @override
  String get main_nav_cultivation => '修炼';

  @override
  String get main_nav_character => '人物';

  @override
  String get main_nav_technique => '功法';

  @override
  String get main_nav_guild => '工会';

  @override
  String get main_nav_shop => '商店';

  @override
  String get main_nav_battle => '战斗';

  @override
  String get main_tooltip_more => '更多';

  @override
  String get main_tooltip_music_start => '点击启动音乐';

  @override
  String get main_tooltip_music_off => '点击关闭音乐';

  @override
  String get main_tooltip_music_on => '点击开启音乐';

  @override
  String get main_menu_task => '任务';

  @override
  String get main_menu_achievement => '成就';

  @override
  String get main_menu_world_boss => '世界Boss';

  @override
  String get main_menu_settings => '设置';

  @override
  String get main_menu_cloud_test => '云端测试';

  @override
  String get main_notif_music_started => '🎵 音效系统已启动';

  @override
  String get main_notif_music_off => '🔇 音乐已关闭';

  @override
  String get main_notif_music_on => '🎵 音乐已开启';

  @override
  String get main_notif_music_hint => '🎵 点击右上角音乐按钮启动背景音乐';

  @override
  String get main_notif_test_materials =>
      '🎁 已添加制作材料用于测试！\n灵草x10, 血莲x8, 蓝晶x6\n铁矿x15, 钢材x12, 魔晶x5\n灵石+500';

  @override
  String get main_tooltip_test_materials => '添加制作材料';

  @override
  String main_breakthrough_next(int years) {
    return '下次突破：$years道年';
  }

  @override
  String get main_breakthrough_time_title => '真实突破时间';

  @override
  String get main_breakthrough_time_completed => '已完成突破！';

  @override
  String main_breakthrough_time_hours(int hours, int minutes, int seconds) {
    return '$hours小时$minutes分钟$seconds秒';
  }

  @override
  String main_breakthrough_time_minutes(int minutes, int seconds) {
    return '$minutes分钟$seconds秒';
  }

  @override
  String main_breakthrough_time_seconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String get main_pill_no_pills => '💊 你没有经验丹';

  @override
  String get main_pill_dialog_title => '服用经验丹';

  @override
  String get main_pill_current_count => '当前拥有:';

  @override
  String main_pill_count_value(int count) {
    return '$count 个';
  }

  @override
  String main_pill_use_count(int count) {
    return '使用数量: $count';
  }

  @override
  String main_pill_effect_preview(int exp) {
    return '获得 $exp 点经验值';
  }

  @override
  String get main_pill_use_confirm => '确定使用';

  @override
  String main_pill_use_success(int count, int exp) {
    return '💊 成功使用了 $count 个经验丹，获得 $exp 点经验值';
  }

  @override
  String get main_pill_use_failed => '💊 使用失败，经验丹数量不足';

  @override
  String get main_pharmacy_title => '药堂 - 丹药制作';

  @override
  String get main_pharmacy_exp_pill => '经验丹';

  @override
  String get main_pharmacy_exp_pill_desc => '提升50点经验值';

  @override
  String get main_pharmacy_healing_pill => '疗伤丹';

  @override
  String get main_pharmacy_healing_pill_desc => '恢复100点生命值';

  @override
  String get main_pharmacy_mana_pill => '回灵丹';

  @override
  String get main_pharmacy_mana_pill_desc => '恢复80点法力值';

  @override
  String get main_pharmacy_materials_needed => '所需材料:';

  @override
  String get main_pharmacy_craft_button => '制作';

  @override
  String main_craft_success(String item) {
    return '🧪 成功制作了 $item！';
  }

  @override
  String main_craft_insufficient_stones(int needed) {
    return '💎 灵石不足！需要 $needed 灵石';
  }

  @override
  String main_craft_insufficient_material(
    String material,
    int needed,
    int current,
  ) {
    return '🧪 $material 不足！需要 $needed 个，当前只有 $current 个';
  }

  @override
  String get main_blacksmith_title => '铁匠铺';

  @override
  String get main_blacksmith_tab_craft => '武器打造';

  @override
  String get main_blacksmith_tab_enhance => '装备强化';

  @override
  String get main_blacksmith_iron_sword => '铁剑';

  @override
  String get main_blacksmith_iron_sword_desc => '攻击力 +15';

  @override
  String get main_blacksmith_steel_blade => '钢刀';

  @override
  String get main_blacksmith_steel_blade_desc => '攻击力 +25';

  @override
  String get main_blacksmith_magic_staff => '法杖';

  @override
  String get main_blacksmith_magic_staff_desc => '法力值 +30';

  @override
  String get main_blacksmith_forge_button => '打造';

  @override
  String main_forge_success(String weapon) {
    return '⚔️ 成功打造了 $weapon！';
  }

  @override
  String main_forge_insufficient_material(
    String material,
    int needed,
    int current,
  ) {
    return '🔨 $material 不足！需要 $needed 个，当前只有 $current 个';
  }

  @override
  String get main_enhance_empty_title => '背包中没有装备';

  @override
  String get main_enhance_empty_subtitle => '去地图探索获取装备吧！';

  @override
  String get main_enhance_select_title => '选择装备进行合成';

  @override
  String get main_enhance_requirements => '需要3个相同装备 • 消耗100灵石 • 属性提升30%';

  @override
  String get main_enhance_can_synthesize => '可合成';

  @override
  String get main_enhance_dialog_title => '装备合成';

  @override
  String get main_enhance_dialog_confirm => '确定要合成吗？';

  @override
  String main_enhance_dialog_cost(int cost) {
    return '消耗：$cost灵石';
  }

  @override
  String get main_enhance_dialog_bonus => '属性提升：+30%';

  @override
  String main_enhance_dialog_input(String name) {
    return '3个 $name';
  }

  @override
  String main_enhance_dialog_output(String name) {
    return '1个更强的$name';
  }

  @override
  String get main_enhance_dialog_synthesize => '合成';

  @override
  String get main_enhance_insufficient_stones => '灵石不足！';

  @override
  String get main_enhance_insufficient_equipment => '需要3个相同装备！';

  @override
  String main_enhance_success(String name) {
    return '✨ 合成成功！获得$name';
  }

  @override
  String get character_stats_title => '属性';

  @override
  String get character_stats_attack => '攻击力';

  @override
  String get character_stats_defense => '防御力';

  @override
  String get character_stats_health => '生命值';

  @override
  String get character_stats_mana => '法力值';

  @override
  String get character_cultivation_title => '修炼';

  @override
  String get character_cultivation_realm => '境界';

  @override
  String get character_cultivation_level => '等级';

  @override
  String get character_cultivation_exp => '经验';

  @override
  String get character_resources_title => '资源';

  @override
  String get character_resources_spirit_stones => '灵石';

  @override
  String get character_health_bar => '生命';

  @override
  String get character_mana_bar => '法力';

  @override
  String get character_equipment_weapon => '武器';

  @override
  String get character_equipment_armor => '护甲';

  @override
  String get character_equipment_shoes => '鞋子';

  @override
  String get character_equipment_gloves => '护腕';

  @override
  String get character_equipment_hat => '帽子';

  @override
  String get character_equipment_accessory1 => '饰品1';

  @override
  String get character_equipment_accessory2 => '饰品2';

  @override
  String get character_equipment_accessory3 => '饰品3';

  @override
  String get character_auto_equip_button => '一键装备';

  @override
  String character_auto_equip_success(int count) {
    return '✨ 一键装备完成！装备了 $count 件装备';
  }

  @override
  String get character_auto_equip_no_items => '💡 没有找到可装备的装备';

  @override
  String get character_auto_equip_complete => '✨ 一键装备完成！';

  @override
  String character_auto_equip_equipped_count(int count) {
    return '装备了 $count 件';
  }

  @override
  String character_auto_equip_replaced_count(int count) {
    return '替换了 $count 件';
  }

  @override
  String get character_auto_equip_best_config => '💡 当前装备已是最佳配置';

  @override
  String character_equip_success(String name) {
    return '✨ 已装备: $name';
  }

  @override
  String get character_unequip_success => '📦 装备已卸载';

  @override
  String get character_dialog_unequip => '卸载';

  @override
  String character_dialog_select_equipment(String slot) {
    return '选择$slot';
  }

  @override
  String character_dialog_select_to_equip(String slot) {
    return '选择要装备的$slot';
  }

  @override
  String character_dialog_no_available(String slot) {
    return '背包中没有可用的$slot';
  }

  @override
  String character_synthesis_equip_slot(String slot, String name) {
    return '装备 $slot: $name';
  }

  @override
  String character_synthesis_replace_slot(
    String slot,
    String oldName,
    String newName,
  ) {
    return '替换 $slot: $oldName → $newName';
  }

  @override
  String get map_death_title => '你已死亡';

  @override
  String get map_respawn_countdown => '秒后复活';

  @override
  String map_enemies_count(int count) {
    return '敌人: $count';
  }

  @override
  String map_nearest_enemy(int distance) {
    return '最近敌人距离: $distance';
  }

  @override
  String get boss_room_title => '世界Boss房间';

  @override
  String get boss_room_no_character => '请先创建或加载角色';

  @override
  String get boss_room_damage_ranking => '伤害排行';

  @override
  String get boss_room_unknown_boss => '未知Boss';

  @override
  String get boss_room_status_defeated => '已被击败，等待刷新';

  @override
  String get boss_room_status_not_spawned => 'Boss未出现';

  @override
  String get boss_room_status_fighting => '战斗中';

  @override
  String get boss_room_my_status => '我的状态';

  @override
  String boss_room_health(String current, String max) {
    return '生命: $current / $max';
  }

  @override
  String boss_room_realm(String realm) {
    return '境界: $realm';
  }

  @override
  String get boss_room_attack_button => '攻击Boss';

  @override
  String get boss_room_auto_attack => '自动攻击';

  @override
  String get boss_room_no_damage_data => '暂时没有伤害数据';

  @override
  String get achievement_title => '成就系统';

  @override
  String get achievement_tab_all => '全部';

  @override
  String get achievement_tab_cultivation => '修炼';

  @override
  String get achievement_tab_combat => '战斗';

  @override
  String get achievement_tab_technique => '功法';

  @override
  String get achievement_tab_equipment => '装备';

  @override
  String get achievement_tab_general => '通用';

  @override
  String get achievement_stat_total => '总成就';

  @override
  String get achievement_stat_completed => '已完成';

  @override
  String get achievement_stat_unclaimed => '可领取';

  @override
  String get achievement_stat_completion => '完成度';

  @override
  String get achievement_claim_button => '领取';

  @override
  String achievement_progress(int current, int target) {
    return '进度: $current / $target';
  }

  @override
  String achievement_reward_spirit_stones(int amount) {
    return '灵石 +$amount';
  }

  @override
  String achievement_reward_cultivation_points(int amount) {
    return '修炼点 +$amount';
  }

  @override
  String achievement_reward_label(String rewards) {
    return '奖励: $rewards';
  }

  @override
  String get achievement_rarity_common => '普通';

  @override
  String get achievement_rarity_rare => '稀有';

  @override
  String get achievement_rarity_epic => '史诗';

  @override
  String get achievement_rarity_legendary => '传说';

  @override
  String get achievement_reward_name_spirit_stones => '灵石';

  @override
  String get achievement_reward_name_cultivation_points => '修炼点';
}
