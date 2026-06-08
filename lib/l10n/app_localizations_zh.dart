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

  @override
  String get technique_title => '功法秘籍';

  @override
  String get technique_tab_learned => '已学功法';

  @override
  String get technique_tab_available => '可学功法';

  @override
  String get technique_tab_shop => '功法商店';

  @override
  String get technique_empty_learned => '还没有学会任何功法';

  @override
  String get technique_empty_learned_hint => '去功法商店学习一些基础功法吧！';

  @override
  String technique_level_progress(int current, int max) {
    return '等级: $current/$max';
  }

  @override
  String technique_button_upgrade(int cost) {
    return '升级 ($cost 修炼点)';
  }

  @override
  String get technique_all_learned => '已学会所有功法！';

  @override
  String get technique_all_learned_desc => '你已经掌握了所有的功法秘籍';

  @override
  String technique_cost(int cost) {
    return '消耗: $cost 修炼点';
  }

  @override
  String technique_button_learn(int cost) {
    return '学习 ($cost 修炼点)';
  }

  @override
  String get technique_resource_cultivation_points => '修炼点';

  @override
  String get technique_resource_spirit_stones => '灵石';

  @override
  String get technique_category_cultivation => '修炼功法';

  @override
  String get technique_category_combat => '战斗技能';

  @override
  String get technique_category_support => '辅助技能';

  @override
  String technique_learn_success(String name) {
    return '成功学会 $name！';
  }

  @override
  String get technique_learn_failed => '学习失败，修炼点不足或已学会该功法';

  @override
  String get technique_upgrade_coming_soon => '功法升级功能开发中...';

  @override
  String technique_dialog_type(String type) {
    return '类型: $type';
  }

  @override
  String technique_dialog_rarity(String rarity) {
    return '稀有度: $rarity';
  }

  @override
  String technique_dialog_cost(int cost) {
    return '消耗: $cost 修炼点';
  }

  @override
  String get technique_type_cultivation => '修炼功法';

  @override
  String get technique_type_combat => '战斗技能';

  @override
  String get technique_type_support => '辅助技能';

  @override
  String get technique_rarity_common => '普通';

  @override
  String get technique_rarity_rare => '稀有';

  @override
  String get technique_rarity_epic => '史诗';

  @override
  String get technique_rarity_legendary => '传说';

  @override
  String get technique_rarity_mythic => '神话';

  @override
  String get guild_title => '工会';

  @override
  String get guild_tab_my_guild => '我的工会';

  @override
  String get guild_tab_search => '搜索工会';

  @override
  String get guild_tab_ranking => '排行榜';

  @override
  String get guild_error_retry => '重试';

  @override
  String get guild_empty_not_joined => '你还没有加入工会';

  @override
  String get guild_button_create => '创建工会';

  @override
  String get guild_button_search => '搜索工会';

  @override
  String guild_info_name(String name) {
    return '工会: $name';
  }

  @override
  String guild_info_level_members(int level, int current, int max) {
    return '等级 $level | 成员 $current/$max';
  }

  @override
  String get guild_button_view_details => '查看详情';

  @override
  String get guild_button_leave => '退出工会';

  @override
  String get guild_dialog_create_title => '创建工会';

  @override
  String guild_dialog_create_cost(int cost) {
    return '创建工会需要消耗 $cost 灵石';
  }

  @override
  String get guild_dialog_name_label => '工会名称';

  @override
  String get guild_dialog_name_hint => '请输入工会名称';

  @override
  String get guild_dialog_create_button => '创建';

  @override
  String guild_notif_insufficient_stones(int cost) {
    return '灵石不足！创建工会需要 $cost 灵石';
  }

  @override
  String get guild_notif_sync_failed => '同步玩家数据失败，请检查网络连接';

  @override
  String get guild_notif_create_success => '工会创建成功！';

  @override
  String get guild_notif_create_failed => '创建工会失败，请重试';

  @override
  String get guild_dialog_join_title => '加入工会';

  @override
  String guild_dialog_join_confirm(String name) {
    return '确定要直接加入 $name 吗？';
  }

  @override
  String get guild_notif_join_success => '加入工会成功！';

  @override
  String get guild_notif_join_failed => '加入工会失败，请重试';

  @override
  String get guild_dialog_apply_title => '申请加入工会';

  @override
  String guild_dialog_apply_guild(String name) {
    return '工会：$name';
  }

  @override
  String get guild_dialog_apply_message_label => '申请留言（可选）';

  @override
  String get guild_dialog_apply_message_hint => '向会长介绍一下自己吧';

  @override
  String get guild_dialog_apply_button => '提交申请';

  @override
  String get guild_notif_apply_submitted =>
      '申请已提交！请等待会长审核\n（此功能需要后端支持，暂时使用直接加入）';

  @override
  String get guild_dialog_leave_title => '退出工会';

  @override
  String guild_dialog_leave_confirm(String name) {
    return '确定要退出 $name 吗？';
  }

  @override
  String get guild_notif_leader_cannot_leave => '会长不能退出工会，请先转让会长或解散工会';

  @override
  String get guild_notif_leave_success => '已退出工会';

  @override
  String get guild_notif_leave_failed => '退出工会失败，请重试';

  @override
  String get guild_search_label => '搜索工会';

  @override
  String get guild_search_hint => '输入工会名称';

  @override
  String get guild_search_button => '搜索';

  @override
  String get guild_search_empty => '暂无结果，试试搜索其他工会';

  @override
  String guild_search_level_members(int level, int current, int max) {
    return '等级 $level | 成员 $current/$max';
  }

  @override
  String guild_search_total_power(int power) {
    return '总战力: $power';
  }

  @override
  String get guild_search_status_joined => '已加入';

  @override
  String get guild_search_status_full => '已满';

  @override
  String get guild_search_button_join => '加入';

  @override
  String get guild_search_button_apply => '申请';

  @override
  String get guild_ranking_empty => '暂无数据';

  @override
  String guild_ranking_leader(String name) {
    return '会长: $name';
  }

  @override
  String guild_ranking_level_members(int level, int count) {
    return '等级 $level | 成员 $count';
  }

  @override
  String get guild_ranking_total_power => '总战力';

  @override
  String get guild_ranking_unknown_guild => '未知工会';

  @override
  String get guild_ranking_unknown_leader => '未知';

  @override
  String guild_chat_title(String guildName) {
    return '$guildName - 聊天';
  }

  @override
  String get guild_chat_status_realtime => '实时';

  @override
  String get guild_chat_status_polling => '轮询';

  @override
  String get guild_chat_empty_title => '暂无聊天记录';

  @override
  String get guild_chat_empty_hint => '发送第一条消息吧！';

  @override
  String get guild_chat_input_hint => '输入消息...';

  @override
  String get guild_chat_send_failed => '发送失败，请重试';

  @override
  String get guild_chat_time_just_now => '刚刚';

  @override
  String guild_chat_time_minutes_ago(int minutes) {
    return '$minutes分钟前';
  }

  @override
  String guild_chat_time_hours_ago(int hours) {
    return '$hours小时前';
  }

  @override
  String get guild_chat_unknown_player => '未知';

  @override
  String get guild_detail_chat_tooltip => '工会聊天';

  @override
  String get guild_detail_tab_members => '成员';

  @override
  String get guild_detail_tab_treasury => '仓库';

  @override
  String get guild_detail_tab_ranking => '排行';

  @override
  String get guild_detail_info_leader => '会长';

  @override
  String get guild_detail_info_members => '成员';

  @override
  String get guild_detail_info_total_power => '总战力';

  @override
  String get guild_detail_info_announcement => '公告：';

  @override
  String guild_detail_info_level(int level) {
    return '等级 $level';
  }

  @override
  String get guild_detail_unknown => '未知';

  @override
  String get guild_detail_members_list => '成员列表';

  @override
  String guild_detail_contribution(int amount) {
    return '贡献度: $amount';
  }

  @override
  String get guild_detail_action_promote => '任命为长老';

  @override
  String get guild_detail_action_demote => '撤销长老';

  @override
  String get guild_detail_action_kick => '踢出工会';

  @override
  String get guild_detail_action_transfer_leader => '转让会长';

  @override
  String get guild_detail_treasury_title => '工会仓库';

  @override
  String get guild_detail_treasury_spirit_stones => '灵石';

  @override
  String get guild_detail_treasury_loading => '加载中...';

  @override
  String get guild_detail_donate_button => '捐献灵石';

  @override
  String get guild_detail_ranking_empty => '暂无数据';

  @override
  String get guild_detail_role_leader => '会长';

  @override
  String get guild_detail_role_elder => '长老';

  @override
  String get guild_detail_role_member => '成员';

  @override
  String guild_detail_contribution_amount(int amount) {
    return '$amount 贡献';
  }

  @override
  String get guild_detail_menu_edit_announcement => '修改公告';

  @override
  String get guild_detail_menu_leave_guild => '退出工会';

  @override
  String get guild_detail_dialog_edit_announcement => '修改公告';

  @override
  String get guild_detail_announcement_updated => '公告已更新';

  @override
  String get guild_detail_update_failed => '更新失败';

  @override
  String guild_detail_confirm_action(String action) {
    return '确认$action';
  }

  @override
  String guild_detail_action_success(String action) {
    return '$action成功';
  }

  @override
  String guild_detail_action_failed(String action) {
    return '$action失败';
  }

  @override
  String get guild_detail_donate_dialog_title => '捐献灵石';

  @override
  String get guild_detail_insufficient_stones => '灵石不足';

  @override
  String get guild_detail_donate_failed => '捐献失败';

  @override
  String get guild_detail_leave_dialog_title => '退出工会';

  @override
  String get guild_detail_leave_success => '已退出工会';

  @override
  String get guild_detail_leave_failed => '退出失败';

  @override
  String get forge_title => '锻造坊';

  @override
  String get forge_loading => '玩家数据加载中...';

  @override
  String get forge_realm_qi_refining => '练气期';

  @override
  String get forge_realm_foundation => '筑基期';

  @override
  String get forge_realm_golden_core => '金丹期';

  @override
  String forge_success_rate(int rate) {
    return '成功率: $rate%';
  }

  @override
  String forge_spirit_stones(int amount) {
    return '$amount 灵石';
  }

  @override
  String get forge_materials_required => '需要材料';

  @override
  String get forge_spirit_stone_cost => '灵石消耗';

  @override
  String get forge_crafting => '锻造中...';

  @override
  String get forge_button_start => '开始锻造';

  @override
  String get forge_button_insufficient => '材料不足';

  @override
  String get forge_select_recipe => '请选择配方';

  @override
  String get forge_material_beast_hide => '兽皮';

  @override
  String get forge_material_beast_bone => '兽骨';

  @override
  String get forge_material_beast_fang => '兽牙';

  @override
  String get forge_material_beast_blood => '妖兽精血';

  @override
  String get forge_material_beast_core => '妖兽内丹';

  @override
  String get forge_material_magic_crystal => '魔晶';

  @override
  String get forge_material_demon_core => '魔核';

  @override
  String get forge_material_shadow_essence => '暗影精华';

  @override
  String get forge_material_spirit_herbs => '灵草';

  @override
  String get forge_material_pill_fragment => '丹药残片';

  @override
  String get forge_material_technique_fragment => '功法碎片';

  @override
  String get forge_material_spirit_stone_fragment => '灵石碎片';

  @override
  String get forge_material_elemental_essence => '元素精华';

  @override
  String get forge_material_soul_crystal => '灵魂结晶';

  @override
  String get inventory_loading => '加载中...';

  @override
  String get inventory_empty_title => '暂无材料';

  @override
  String get inventory_empty_hint => '通过战斗获取材料！';

  @override
  String get inventory_recycle_title => '回收材料';

  @override
  String technique_learn_button(int cost) {
    return '学习 ($cost 修炼点)';
  }

  @override
  String technique_upgrade_button(int cost) {
    return '升级 ($cost 修炼点)';
  }

  @override
  String get inventory_title => '背包';

  @override
  String get inventory_tab_equipment => '装备';

  @override
  String get inventory_tab_items => '道具';

  @override
  String get inventory_tab_materials => '材料';

  @override
  String get inventory_equipped_label => '已装备';

  @override
  String get inventory_no_equipment => '暂无装备';

  @override
  String get inventory_go_buy_equipment => '去商店购买一些装备吧！';

  @override
  String get inventory_backpack_empty => '背包空空如也';

  @override
  String get inventory_go_buy_items => '去商店购买一些道具吧！';

  @override
  String inventory_quantity(int count) {
    return '数量: $count';
  }

  @override
  String get inventory_recycle => '回收';

  @override
  String get inventory_owned_quantity => '拥有数量';

  @override
  String get inventory_recycle_all => '全部回收';

  @override
  String inventory_recycle_success(int price) {
    return '回收成功！获得 $price 灵石';
  }

  @override
  String get inventory_spirit_stone_currency_hint => '灵石是货币，不能直接使用';

  @override
  String get inventory_technique_scroll_hint => '功法卷轴需要在功法页面使用';

  @override
  String inventory_crafting_material_hint(String name) {
    return '$name 是制作材料，请在丹堂或铁匠铺使用';
  }

  @override
  String get forge_material_iron_ore => '铁矿';

  @override
  String get forge_material_steel => '钢材';

  @override
  String get map_area_beginner_forest => '新手森林';

  @override
  String get map_area_newbie_forest_name => '新手森林';

  @override
  String get map_area_newbie_forest_desc => '适合初学者的森林区域，有野兔和森林狼出没';

  @override
  String get map_area_dark_valley_name => '幽暗山谷';

  @override
  String get map_area_dark_valley_desc => '危险的山谷地带，有强大的傀儡和灵体';

  @override
  String get map_area_ancient_ruins_name => '远古遗迹';

  @override
  String get map_area_ancient_ruins_desc => '传说中的遗迹，有远古巨龙和魔王守护';

  @override
  String get cultivation_realm_refinement_void => '炼虚期';

  @override
  String get cultivation_breakthrough_return => '突破回层';

  @override
  String get technique_basic_breathing => '基础吐纳术';

  @override
  String get technique_basic_breathing_desc => '最基础的修炼功法，提升修炼效率';

  @override
  String get technique_basic_cultivation => '基础吐纳术';

  @override
  String get technique_basic_cultivation_desc => '最基础的修炼功法，提升修炼效率';

  @override
  String get technique_qi_gathering => '聚气诀';

  @override
  String get technique_qi_gathering_desc => '聚集天地灵气，大幅提升修炼速度';

  @override
  String get technique_spirit_impact => '灵力冲击';

  @override
  String get technique_spirit_impact_desc => '凝聚灵力进行攻击';

  @override
  String get technique_spirit_strike => '灵力冲击';

  @override
  String get technique_spirit_strike_desc => '凝聚灵力进行强力攻击';

  @override
  String get technique_flame_burst => '烈焰爆发';

  @override
  String get technique_flame_burst_desc => '释放强大的火焰爆击';

  @override
  String get technique_meditation => '冥想术';

  @override
  String get technique_meditation_desc => '通过灵魂冥想来提升修为';

  @override
  String get technique_iron_body => '金刚不坏身';

  @override
  String get technique_iron_body_desc => '强化身体，提升防御力和最大生命值';

  @override
  String get equipment_rarity_bronze => '[青铜]';

  @override
  String get equipment_rarity_common => '普通';

  @override
  String get equipment_rarity_legendary => '传说';

  @override
  String get equipment_iron_sword => '铁剑';

  @override
  String get equipment_bronze_armor => '铜甲';

  @override
  String get equipment_combat_boots => '战靴';

  @override
  String get equipment_elemental_talisman => '元素护符';

  @override
  String get map_area_name => '新手森林';

  @override
  String get map_enemies_label => '敌人:';

  @override
  String get map_nearest_enemy_label => '最近敌人距离:';

  @override
  String get equipment_quality_common => '普通';

  @override
  String get equipment_quality_uncommon => '精良';

  @override
  String get equipment_quality_rare => '稀有';

  @override
  String get equipment_quality_epic => '史诗';

  @override
  String get equipment_quality_legendary => '传说';

  @override
  String get equipment_type_weapon => '武器';

  @override
  String get equipment_type_armor => '护甲';

  @override
  String get equipment_type_shoes => '鞋子';

  @override
  String get equipment_type_hat => '帽子';

  @override
  String get equipment_type_gloves => '护腕';

  @override
  String get equipment_type_accessory => '饰品';

  @override
  String get character_creation_title => '修仙之路';

  @override
  String get character_creation_subtitle => '为你的角色取个名字';

  @override
  String get character_creation_card_title => '创建角色';

  @override
  String character_creation_account_label(String username) {
    return '账号：$username';
  }

  @override
  String get character_creation_name_label => '角色名字';

  @override
  String get character_creation_name_hint => '请输入2-12个字符';

  @override
  String get character_creation_button => '开始修仙';

  @override
  String get character_creation_hint => '角色名字创建后不可修改';

  @override
  String get character_creation_error_empty => '请输入角色名字';

  @override
  String get character_creation_error_length => '角色名字长度应在2-12个字符之间';

  @override
  String get character_creation_error_failed => '创建角色失败：无法连接到服务器';

  @override
  String achievement_reward_claimed(String rewards) {
    return '🎉 成就奖励：$rewards';
  }

  @override
  String task_progress(String progress) {
    return '进度: $progress';
  }

  @override
  String item_usage_insufficient(String itemName) {
    return '❌ $itemName 数量不足';
  }

  @override
  String item_usage_title(String itemName) {
    return '使用 $itemName';
  }

  @override
  String item_usage_current_count(int count) {
    return '当前拥有: $count 个';
  }

  @override
  String item_usage_selected_count(int count) {
    return '使用数量: $count';
  }

  @override
  String get item_usage_effect_label => '使用效果';

  @override
  String get item_usage_button_cancel => '取消';

  @override
  String get item_usage_button_confirm => '确认使用';

  @override
  String item_usage_success(int count, String itemName) {
    return '✅ 成功使用了 $count 个 $itemName';
  }

  @override
  String item_usage_failed(String itemName) {
    return '❌ 使用 $itemName 失败';
  }

  @override
  String item_effect_healing_pill(int amount) {
    return '恢复 $amount 点生命值';
  }

  @override
  String item_effect_mana_pill(int amount) {
    return '恢复 $amount 点法力值';
  }

  @override
  String item_effect_exp_pill(int amount) {
    return '获得 $amount 点经验值';
  }

  @override
  String get item_effect_unknown => '使用效果未知';

  @override
  String get technique_effect_label => '功法效果';

  @override
  String get technique_effect_damage_multiplier => '伤害倍率';

  @override
  String get technique_effect_defense_multiplier => '防御倍率';

  @override
  String get technique_effect_health_multiplier => '生命倍率';

  @override
  String get technique_effect_mana_cost => '法力消耗';

  @override
  String get technique_effect_burn_damage => '燃烧伤害';

  @override
  String get technique_upgrade_progress => '升级进度';

  @override
  String get technique_max_level => '已满级';

  @override
  String get shop_title => '修仙商店';

  @override
  String get shop_forge_tooltip => '锻造坊';

  @override
  String get shop_tab_general => '杂货铺';

  @override
  String get shop_tab_weapons => '兵器坊';

  @override
  String get shop_tab_techniques => '功法阁';

  @override
  String get shop_tab_pills => '丹药房';

  @override
  String get shop_tab_treasures => '奇珍阁';

  @override
  String get shop_closed => '商店暂时关闭';

  @override
  String get shop_empty => '商店暂时没有商品\n请稍后再来看看';

  @override
  String shop_locked(String name) {
    return '$name已锁定';
  }

  @override
  String shop_unlock_requirement(String realm) {
    return '需要达到$realm才能解锁';
  }

  @override
  String shop_learn_success(String name) {
    return '📚 成功学习: $name';
  }

  @override
  String shop_current_spirit_stones(int count) {
    return '当前灵石: $count';
  }

  @override
  String get shop_item_price_error => '商品价格错误';

  @override
  String get shop_purchase_success_toast => '购买成功！';

  @override
  String get character_creation_main_title => '修仙之路';

  @override
  String get statistics_title => '数据统计';

  @override
  String get statistics_tab_overview => '总览';

  @override
  String get statistics_tab_cultivation => '修炼';

  @override
  String get statistics_tab_combat => '战斗';

  @override
  String get statistics_tab_achievement => '成就';

  @override
  String get statistics_no_data => '暂无数据';

  @override
  String get statistics_character_info => '角色信息';

  @override
  String get statistics_character_name => '角色名称';

  @override
  String get statistics_current_realm => '当前境界';

  @override
  String get statistics_total_power => '总战力';

  @override
  String get statistics_spirit_stones => '灵石';

  @override
  String get statistics_cultivation_points => '修炼点';

  @override
  String get statistics_attributes => '属性统计';

  @override
  String get statistics_attack => '攻击力';

  @override
  String get statistics_defense => '防御力';

  @override
  String get statistics_health => '生命值';

  @override
  String get statistics_mana => '法力值';

  @override
  String get statistics_progress => '进度统计';

  @override
  String get statistics_realm_progress => '境界进度';

  @override
  String get statistics_total_exp => '总经验值';

  @override
  String get statistics_current_exp => '当前经验';

  @override
  String get statistics_exp_needed => '升级所需';

  @override
  String get statistics_achievement_stats => '成就统计';

  @override
  String get statistics_achievement_completion => '成就完成度';

  @override
  String get statistics_achievements_completed => '已完成成就';

  @override
  String get statistics_rewards_available => '可领取奖励';

  @override
  String get statistics_realm_cultivation => '境界修炼';

  @override
  String get statistics_current_layer => '当前层数';

  @override
  String statistics_layer_format(int current, int total) {
    return '第$current层 / 共$total层';
  }

  @override
  String get statistics_next_realm => '下一境界';

  @override
  String get statistics_layer_progress => '当前层进度';

  @override
  String get statistics_layer_exp => '当前层经验';

  @override
  String get statistics_overall_realm_progress => '整体境界进度';

  @override
  String get statistics_cultivation_efficiency => '修炼效率';

  @override
  String get statistics_exp_bonus => '经验加成';

  @override
  String get statistics_cultivation_speed => '修炼速度';

  @override
  String get statistics_health_regen => '生命恢复';

  @override
  String get statistics_mana_regen => '法力恢复';

  @override
  String get statistics_technique_stats => '功法统计';

  @override
  String get statistics_learned_techniques => '已学功法';

  @override
  String get statistics_total_cultivation_count => '总修炼次数';

  @override
  String get statistics_unknown_technique => '未知功法';

  @override
  String statistics_level_format(int level) {
    return '等级 $level';
  }

  @override
  String get statistics_realm_history => '境界历程';

  @override
  String get statistics_current_badge => '当前';

  @override
  String get statistics_combat_attributes => '战斗属性';

  @override
  String get statistics_critical_rate => '暴击率';

  @override
  String get statistics_critical_damage => '暴击伤害';

  @override
  String get statistics_special_attributes => '特殊属性';

  @override
  String get statistics_skill_damage => '技能伤害';

  @override
  String get statistics_damage_reduction => '伤害减免';

  @override
  String get statistics_dodge_rate => '闪避率';

  @override
  String get statistics_defense_bonus => '防御加成';

  @override
  String get statistics_health_bonus => '生命加成';

  @override
  String get statistics_equipment_stats => '装备统计';

  @override
  String get statistics_equipped => '已装备';

  @override
  String get statistics_inventory_items => '背包物品';

  @override
  String get statistics_equipment_disabled => '装备系统已禁用';

  @override
  String get statistics_achievement_overview => '成就总览';

  @override
  String get statistics_total_achievements => '总成就数';

  @override
  String get statistics_completed => '已完成';

  @override
  String get statistics_completion_rate => '完成率';

  @override
  String get statistics_claimable => '可领取';

  @override
  String get statistics_claimed => '已领取';

  @override
  String get statistics_total_count => '总数';

  @override
  String get statistics_completion_degree => '完成度';

  @override
  String get statistics_achievement_cultivation => '修炼成就';

  @override
  String get statistics_achievement_combat => '战斗成就';

  @override
  String get statistics_achievement_technique => '功法成就';

  @override
  String get statistics_achievement_equipment => '装备成就';

  @override
  String get statistics_achievement_general => '通用成就';

  @override
  String get realm_mortal => '凡人';

  @override
  String get realm_qi_refining => '练气期';

  @override
  String get realm_foundation => '筑基期';

  @override
  String get realm_golden_core => '金丹期';

  @override
  String get realm_nascent_soul => '元婴期';

  @override
  String get realm_spirit_transformation => '化神期';

  @override
  String get realm_void_refinement => '炼虚期';

  @override
  String get realm_unity => '合体期';

  @override
  String get realm_mahayana => '大乘期';

  @override
  String get realm_tribulation => '渡劫期';

  @override
  String get realm_earth_immortal => '地仙';

  @override
  String get realm_heaven_immortal => '天仙';

  @override
  String get realm_mystic_immortal => '玄仙';

  @override
  String get realm_golden_immortal => '金仙';

  @override
  String get realm_taiyi_golden_immortal => '太乙金仙';

  @override
  String get realm_daluo_golden_immortal => '大罗金仙';

  @override
  String get realm_quasi_sage => '准圣';

  @override
  String get realm_hunyuan_daluo => '混元大罗金仙';

  @override
  String get realm_sage => '圣人';

  @override
  String get realm_heavenly_dao_sage => '天道圣人';

  @override
  String get realm_great_dao_sage => '大道圣人';

  @override
  String get realm_chaos_sovereign => '混沌主宰';

  @override
  String get realm_eternal_supreme => '永恒至尊';

  @override
  String get realm_supreme_celestial => '无上天尊';

  @override
  String get realm_soul_formation => '化神期';

  @override
  String get realm_body_integration => '合体期';

  @override
  String get realm_ascension => '飞升期';

  @override
  String get realm_true_immortal => '真仙';

  @override
  String get realm_taiyi_true_immortal => '太乙真仙';

  @override
  String get realm_divine_monarch => '神君';

  @override
  String get realm_true_god => '真神';

  @override
  String get realm_sovereign_god => '神尊';

  @override
  String get realm_supreme_god => '至尊神';

  @override
  String get realm_primordial_dao_ancestor => '混沌道祖';

  @override
  String get realm_primeval_saint_sovereign => '太初圣尊';

  @override
  String get realm_infinite_celestial_sovereign => '无量天尊';

  @override
  String get realm_eternal_sovereign => '永恒主宰';

  @override
  String get realm_stage_mortal => '凡人';

  @override
  String get realm_stage_cultivator => '修士';

  @override
  String get realm_stage_immortal => '仙人';

  @override
  String get realm_stage_deity => '神灵';

  @override
  String get realm_layer_early => '初期';

  @override
  String get realm_layer_middle => '中期';

  @override
  String get realm_layer_late => '后期';

  @override
  String get realm_layer_layer => '层';

  @override
  String get realm_layer_heaven => '重天';

  @override
  String get material_beast_hide => '兽皮';

  @override
  String get material_beast_bone => '兽骨';

  @override
  String get material_beast_fang => '兽牙';

  @override
  String get material_beast_blood => '妖兽精血';

  @override
  String get material_beast_core => '妖兽内丹';

  @override
  String get material_magic_crystal => '魔晶';

  @override
  String get material_magic_essence => '魔族精华';

  @override
  String get material_demon_horn => '魔角';

  @override
  String get material_iron_ore => '铁矿';

  @override
  String get material_copper_ore => '铜矿';

  @override
  String get material_silver_ore => '银矿';

  @override
  String get material_gold_ore => '金矿';

  @override
  String get material_mithril_ore => '秘银矿';

  @override
  String get material_adamantite_ore => '精金矿';

  @override
  String get material_spirit_wood => '灵木';

  @override
  String get material_spirit_stone_fragment => '灵石碎片';

  @override
  String get material_jade_essence => '玉髓';

  @override
  String get material_phoenix_feather => '凤凰羽毛';

  @override
  String get material_dragon_scale => '龙鳞';

  @override
  String get material_spirit_herb => '灵草';

  @override
  String get material_ginseng => '人参';

  @override
  String get material_lingzhi => '灵芝';

  @override
  String get equipment_steel_sword => '钢剑';

  @override
  String get equipment_spirit_sword => '灵剑';

  @override
  String get equipment_leather_armor => '皮甲';

  @override
  String get equipment_iron_armor => '铁甲';

  @override
  String get equipment_steel_armor => '钢甲';

  @override
  String get equipment_jade_pendant => '玉佩';

  @override
  String get equipment_spirit_ring => '灵戒';

  @override
  String get item_healing_pill => '疗伤丹';

  @override
  String get item_mana_pill => '回灵丹';

  @override
  String get item_exp_pill => '经验丹';

  @override
  String get item_spirit_stone => '灵石';

  @override
  String get item_basic_manual => '基础修炼手册';

  @override
  String get equipment_wooden_sword => '木剑';

  @override
  String get equipment_wooden_sword_desc => '普通的木制长剑，适合初学者使用';

  @override
  String get equipment_iron_sword_desc => '锋利的铁制长剑，比木剑更加坚固';

  @override
  String get equipment_cloth_armor => '布甲';

  @override
  String get equipment_cloth_armor_desc => '简单的布制护甲，提供基础防护';

  @override
  String get equipment_leather_armor_desc => '皮革护甲，轻便且坚韧';

  @override
  String get equipment_steel_armor_desc => '坚固的钢制护甲，提供良好的防护';

  @override
  String get equipment_steel_sword_desc => '高品质钢剑，锋利无比';

  @override
  String get equipment_spirit_sword_desc => '蕴含灵力的宝剑';

  @override
  String get equipment_jade_pendant_desc => '增强灵力的玉佩';

  @override
  String get equipment_spirit_ring_desc => '蕴含灵气的戒指';

  @override
  String get shop_item_equipped => '已装备';

  @override
  String get shop_item_buy => '购买';

  @override
  String shop_purchase_success(String itemName) {
    return '✅ 成功购买 $itemName';
  }

  @override
  String shop_insufficient_currency(String currency) {
    return '❌ $currency不足';
  }

  @override
  String get equipment_attack_bonus => '攻击力';

  @override
  String get equipment_defense_bonus => '防御力';

  @override
  String get equipment_durability => '耐久度';

  @override
  String get task_type_daily => '日常';

  @override
  String get task_type_main => '主线';

  @override
  String get task_type_weekly => '周常';

  @override
  String get task_type_completed => '已完成';

  @override
  String get task_empty_message => '还没有完成任何任务\n继续努力修炼吧！';

  @override
  String get task_progress_label => '进度';

  @override
  String get task_claim_reward => '领取奖励';

  @override
  String get task_status_completed => '已完成';

  @override
  String get task_generate_ai => '生成任务';

  @override
  String get enemy_wild_rabbit => '野兔';

  @override
  String get enemy_wild_rabbit_desc => '森林中常见的小动物，虽然弱小但动作敏捷';

  @override
  String get enemy_forest_wolf => '森林狼';

  @override
  String get enemy_forest_wolf_desc => '凶猛的狼群首领，拥有锋利的爪牙';

  @override
  String get enemy_shadow_cat => '影猫';

  @override
  String get enemy_shadow_cat_desc => '神秘的暗影生物，擅长隐身和偷袭';

  @override
  String get enemy_swamp_crocodile => '沼泽鳄鱼';

  @override
  String get enemy_swamp_crocodile_desc => '凶猛的沼泽霸主，拥有强大的咬合力和厚实的鳞甲';

  @override
  String get enemy_iron_golem => '铁傀儡';

  @override
  String get enemy_iron_golem_desc => '用精铁打造的战斗傀儡，防御力惊人';

  @override
  String get enemy_fire_spirit => '火灵';

  @override
  String get enemy_fire_spirit_desc => '由纯粹火焰凝聚而成的灵体，攻击带有灼烧效果';

  @override
  String get enemy_rogue_cultivator => '邪修';

  @override
  String get enemy_rogue_cultivator_desc => '误入歧途的修炼者，使用邪恶的功法';

  @override
  String get enemy_ancient_dragon => '远古巨龙';

  @override
  String get enemy_ancient_dragon_desc => '传说中的强大生物，拥有毁天灭地的力量';

  @override
  String get enemy_demon_lord => '魔王';

  @override
  String get enemy_demon_lord_desc => '来自魔界的强大存在，掌控着黑暗力量';

  @override
  String get enemy_type_beast => '妖兽';

  @override
  String get enemy_type_demon => '魔族';

  @override
  String get enemy_type_cultivator => '修炼者';

  @override
  String get enemy_type_spirit => '灵体';

  @override
  String get achievement_first_breakthrough => '初窥门径';

  @override
  String get achievement_first_breakthrough_desc => '突破到练气期';

  @override
  String get achievement_foundation_builder => '筑基修士';

  @override
  String get achievement_foundation_builder_desc => '突破到筑基期';

  @override
  String get achievement_golden_core => '金丹大道';

  @override
  String get achievement_golden_core_desc => '凝结金丹，踏入金丹期';

  @override
  String get achievement_nascent_soul => '元婴之境';

  @override
  String get achievement_nascent_soul_desc => '元婴出窍，超凡脱俗';

  @override
  String get achievement_spirit_transformation => '化神通玄';

  @override
  String get achievement_spirit_transformation_desc => '突破到化神期';

  @override
  String get achievement_void_refinement => '炼虚合道';

  @override
  String get achievement_void_refinement_desc => '突破到炼虚期，超脱凡俗';

  @override
  String get achievement_immortal_ascension => '飞升仙界';

  @override
  String get achievement_immortal_ascension_desc => '突破到飞升期，成为真正的仙人';

  @override
  String get achievement_layer_10 => '十层之境';

  @override
  String get achievement_layer_10_desc => '在任意境界达到第10层';

  @override
  String get achievement_total_layers_50 => '五十层修为';

  @override
  String get achievement_total_layers_50_desc => '累计突破50个小境界';

  @override
  String get achievement_total_layers_100 => '百层修为';

  @override
  String get achievement_total_layers_100_desc => '累计突破100个小境界';

  @override
  String get achievement_cultivate_100 => '勤修苦练';

  @override
  String get achievement_cultivate_100_desc => '累计修炼100次';

  @override
  String get achievement_cultivate_1000 => '修炼达人';

  @override
  String get achievement_cultivate_1000_desc => '累计修炼1000次';

  @override
  String get achievement_cultivate_10000 => '修炼大师';

  @override
  String get achievement_cultivate_10000_desc => '累计修炼10000次';

  @override
  String get achievement_first_technique => '功法入门';

  @override
  String get achievement_first_technique_desc => '学会第一个功法';

  @override
  String get achievement_technique_collector => '功法收集者';

  @override
  String get achievement_technique_collector_desc => '学会3个不同的功法';

  @override
  String get achievement_technique_master => '功法大师';

  @override
  String get achievement_technique_master_desc => '学会5个不同的功法';

  @override
  String get achievement_first_equipment => '初次装备';

  @override
  String get achievement_first_equipment_desc => '获得第一件装备';

  @override
  String get achievement_equipment_collector => '装备收集者';

  @override
  String get achievement_equipment_collector_desc => '拥有10件装备';

  @override
  String get achievement_equipment_hoarder => '装备囤积者';

  @override
  String get achievement_equipment_hoarder_desc => '拥有50件装备';

  @override
  String get achievement_spirit_stones_1000 => '小有积蓄';

  @override
  String get achievement_spirit_stones_1000_desc => '累计拥有1000灵石';

  @override
  String get achievement_spirit_stones_10000 => '灵石大户';

  @override
  String get achievement_spirit_stones_10000_desc => '累计拥有10000灵石';

  @override
  String get achievement_spirit_stones_100000 => '富甲一方';

  @override
  String get achievement_spirit_stones_100000_desc => '累计拥有100000灵石';

  @override
  String get achievement_shop_purchase_10 => '购物新手';

  @override
  String get achievement_shop_purchase_10_desc => '在商店购买10次物品';

  @override
  String get achievement_shop_purchase_100 => '购物达人';

  @override
  String get achievement_shop_purchase_100_desc => '在商店购买100次物品';

  @override
  String get achievement_item_user_50 => '道具使用者';

  @override
  String get achievement_item_user_50_desc => '使用道具50次';

  @override
  String get achievement_item_user_500 => '道具大师';

  @override
  String get achievement_item_user_500_desc => '使用道具500次';

  @override
  String get achievement_type_cultivation => '修炼';

  @override
  String get achievement_type_combat => '战斗';

  @override
  String get achievement_type_equipment => '装备';

  @override
  String get achievement_type_technique => '功法';

  @override
  String get achievement_type_general => '通用';

  @override
  String get skill_thunder_breath => '雷息术';

  @override
  String get skill_thunder_breath_desc => '聚集天地灵气，提升攻击力和攻击速度';

  @override
  String get skill_spirit_strike => '灵力冲击';

  @override
  String get skill_spirit_strike_desc => '凝聚灵力进行强力攻击，造成150%伤害';

  @override
  String get skill_flame_burst => '烈焰爆发';

  @override
  String get skill_flame_burst_desc => '释放强大的火焰攻击，造成300%伤害并灼烧敌人';

  @override
  String get skill_meditation => '冥想术';

  @override
  String get skill_meditation_desc => '通过冥想快速恢复50%生命值';

  @override
  String get skill_iron_body => '金刚不坏身';

  @override
  String get skill_iron_body_desc => '强化身体，提升200%防御力和50%最大生命值';

  @override
  String get skill_element_thunder => '雷';

  @override
  String get skill_element_spirit => '灵';

  @override
  String get skill_element_fire => '火';

  @override
  String get skill_element_heal => '治疗';

  @override
  String get skill_element_metal => '金';

  @override
  String get skill_type_attack => '攻击';

  @override
  String get skill_type_buff => '增益';

  @override
  String get skill_type_heal => '治疗';

  @override
  String get shop_item_cannot_afford => '买不起';

  @override
  String get shop_technique_learn_fail => '学习功法失败：可能已经学会该功法';

  @override
  String get shop_technique_data_error => '功法数据错误';

  @override
  String get task_daily_all_complete => '今日任务已全部完成！\n明天再来看看吧';

  @override
  String get task_main_all_complete => '主线任务已全部完成！\n恭喜你完成了修仙之路';

  @override
  String get task_weekly_all_complete => '本周任务已全部完成！\n下周再来挑战吧';

  @override
  String get task_achievement_all_complete => '成就任务已全部完成！\n你真是修仙天才';

  @override
  String get language_chinese_simplified => '中文 (简体)';

  @override
  String get language_toggle_zh => '中文';

  @override
  String get language_toggle_en => 'EN';

  @override
  String get equipment_rarity_uncommon => '不凡';

  @override
  String get equipment_rarity_rare => '稀有';

  @override
  String get equipment_rarity_epic => '史诗';

  @override
  String get equipment_rarity_mythic => '神话';

  @override
  String get equipment_stat_attack => '攻击力';

  @override
  String get equipment_stat_defense => '防御力';

  @override
  String get equipment_stat_durability => '耐久度';

  @override
  String get equipment_stat_heal_amount => '恢复生命';

  @override
  String get equipment_stat_mana_amount => '恢复法力';

  @override
  String get equipment_stat_exp_amount => '经验值';

  @override
  String get equipment_stat_exp_bonus => '经验加成';

  @override
  String get equipment_stat_attack_bonus => '攻击加成';

  @override
  String shop_purchase_dialog_title(String itemName) {
    return '购买 $itemName';
  }

  @override
  String shop_purchase_quantity(int count) {
    return '购买数量: $count';
  }

  @override
  String shop_total_cost(int cost) {
    return '总费用: $cost 灵石';
  }

  @override
  String get shop_confirm_purchase => '确定购买';

  @override
  String get shop_insufficient_spirit_stones => '灵石不足';

  @override
  String get button_cancel => '取消';

  @override
  String get button_confirm => '确定';

  @override
  String get task_generate_ai_button => '生成任务';

  @override
  String get task_ai_generated_title => '任务生成成功！';

  @override
  String get task_ai_generated_message => '已为你生成3个个性化任务，快去完成吧！';

  @override
  String get common_unknown => '未知';

  @override
  String get boss_room_world_boss_1 => '上古魔龙';

  @override
  String get task_center_title => '任务中心';

  @override
  String get task_generate_ai_tooltip => '生成AI任务';

  @override
  String task_time_remaining(int hours, int minutes) {
    return '剩余时间: $hours小时$minutes分钟';
  }

  @override
  String get task_reward_spirit_stones => '灵石';

  @override
  String get task_reward_experience => '经验值';

  @override
  String get task_reward_cultivation_points => '修炼点';

  @override
  String get task_reward_equipment => '装备';

  @override
  String get task_reward_technique => '功法';

  @override
  String get task_reward_separator => '，';

  @override
  String task_reward_amount(int amount, String reward) {
    return '$amount $reward';
  }

  @override
  String task_reward_item(String type, String item) {
    return '$type: $item';
  }

  @override
  String task_reward_notification(String task, String rewards) {
    return '$task: $rewards';
  }

  @override
  String get task_ai_generator_title => 'AI任务生成器';

  @override
  String get task_ai_generator_description => '使用AI为你生成个性化的修炼任务';

  @override
  String get task_ai_generator_bullet_difficulty => '- 根据你的修炼境界定制难度';

  @override
  String get task_ai_generator_bullet_type => '- 智能推荐适合的任务类型';

  @override
  String get task_ai_generator_bullet_rewards => '- 动态调整奖励和时间限制';

  @override
  String get task_name_daily_cultivation_10 => '每日修炼';

  @override
  String get task_desc_daily_cultivation_10 => '今日修炼10次';

  @override
  String get task_name_daily_cultivation_30 => '勤勉修行';

  @override
  String get task_desc_daily_cultivation_30 => '今日修炼30次';

  @override
  String get task_name_daily_cultivation_50 => '刻苦修炼';

  @override
  String get task_desc_daily_cultivation_50 => '今日修炼50次';

  @override
  String get task_name_daily_shop_1 => '每日采买';

  @override
  String get task_desc_daily_shop_1 => '今日在商店购买1次';
}
