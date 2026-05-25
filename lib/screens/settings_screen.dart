import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../services/audio_service.dart';
import '../providers/game_provider.dart';
import '../providers/locale_provider.dart';
import '../services/socket_service.dart';
import '../widgets/swipe_back_wrapper.dart';
import '../widgets/floating_notification.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  String _getLanguageDisplayName(BuildContext context, Locale locale) {
    final l10n = AppLocalizations.of(context)!;
    switch (locale.languageCode) {
      case 'zh':
        return l10n.language_chinese_simplified;
      case 'en':
        return 'English';
      default:
        return locale.languageCode;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context);

    return SwipeBackScaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: AppBar(
        title: Text(
          l10n.settings_title,
          style: AppTextStyles.h2,
        ),
        backgroundColor: AppColors.primaryMid,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<AudioService>(
        builder: (context, audioService, child) {
          return SingleChildScrollView(
            padding: AppSpacing.paddingMd,
            child: Column(
              children: [
                // Audio settings card
                _buildSettingsCard(
                  context,
                  l10n.settings_audio_title,
                  Icons.volume_up,
                  [
                    _buildSwitchTile(
                      context,
                      l10n.settings_audio_music,
                      l10n.settings_audio_music_desc,
                      Icons.music_note,
                      audioService.isMusicEnabled,
                      (value) => audioService.setMusicEnabled(value),
                    ),
                    _buildSliderTile(
                      context,
                      l10n.settings_audio_music_volume,
                      l10n.settings_audio_music_volume_desc,
                      Icons.volume_down,
                      audioService.musicVolume,
                      audioService.isMusicEnabled,
                      (value) => audioService.setMusicVolume(value),
                    ),
                    const Divider(color: Color(0xFF333333)),
                    _buildSwitchTile(
                      context,
                      l10n.settings_audio_sfx,
                      l10n.settings_audio_sfx_desc,
                      Icons.volume_up,
                      audioService.isSfxEnabled,
                      (value) => audioService.setSfxEnabled(value),
                    ),
                    _buildSliderTile(
                      context,
                      l10n.settings_audio_sfx_volume,
                      l10n.settings_audio_sfx_volume_desc,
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
                            text: l10n.settings_audio_test_sfx,
                            size: AppButtonSize.small,
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            onPressed: () => audioService.playGameplayMusic(),
                            type: AppButtonType.primary,
                            text: l10n.settings_audio_test_music,
                            size: AppButtonSize.small,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.md),

                // Language settings card
                _buildSettingsCard(
                  context,
                  l10n.settings_language_title,
                  Icons.language,
                  [
                    _buildActionTile(
                      context,
                      l10n.settings_language_current,
                      _getLanguageDisplayName(context, localeProvider.locale),
                      Icons.translate,
                      AppColors.spiritBlue,
                      () => _showLanguageDialog(context),
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.md),

                // Game settings card
                _buildSettingsCard(
                  context,
                  l10n.settings_game_title,
                  Icons.gamepad,
                  [
                    _buildActionTile(
                      context,
                      l10n.settings_game_logout,
                      l10n.settings_game_logout_desc,
                      Icons.logout,
                      AppColors.flameRed,
                      () => _showLogoutDialog(context),
                    ),
                    _buildActionTile(
                      context,
                      l10n.settings_game_reset,
                      l10n.settings_game_reset_desc,
                      Icons.refresh,
                      AppColors.danger,
                      () => _showResetGameDialog(context),
                    ),
                    _buildActionTile(
                      context,
                      l10n.settings_game_export,
                      l10n.settings_game_export_desc,
                      Icons.file_download,
                      AppColors.spiritBlue,
                      () => _showComingSoon(context, l10n.settings_game_export),
                    ),
                    _buildActionTile(
                      context,
                      l10n.settings_game_import,
                      l10n.settings_game_import_desc,
                      Icons.file_upload,
                      AppColors.jadeGreen,
                      () => _showComingSoon(context, l10n.settings_game_import),
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.md),

                // About game card
                _buildSettingsCard(
                  context,
                  l10n.settings_about_title,
                  Icons.info,
                  [
                    _buildInfoTile(context, l10n.settings_about_game_name, l10n.settings_about_game_name_value),
                    _buildInfoTile(context, l10n.settings_about_version, '1.0.0'),
                    _buildInfoTile(context, l10n.settings_about_developer, 'Hanson'),
                    _buildInfoTile(context, l10n.settings_about_engine, 'Flutter 3.9.2'),
                    SizedBox(height: AppSpacing.md),
                    _buildActionTile(
                      context,
                      l10n.settings_about_check_update,
                      l10n.settings_about_check_update_desc,
                      Icons.system_update,
                      AppColors.flameRed,
                      () => _showComingSoon(context, l10n.settings_about_check_update),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context, String title, IconData icon, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryMid.withValues(alpha: 0.8),
            AppColors.primaryDark.withValues(alpha: 0.9),
          ],
        ),
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.small,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.goldPrimary, size: 24),
              SizedBox(width: AppSpacing.sm),
              Text(
                title,
                style: AppTextStyles.h3,
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.textSecondary, size: 20),
      title: Text(
        title,
        style: AppTextStyles.body,
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: AppColors.goldPrimary,
      ),
    );
  }

  Widget _buildSliderTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    double value,
    bool enabled,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: AppColors.textSecondary, size: 20),
          title: Text(
            title,
            style: AppTextStyles.body,
          ),
          subtitle: Text(
            subtitle,
            style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
          ),
          trailing: Text(
            '${(value * 100).round()}%',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
          ),
        ),
        Slider(
          value: value,
          onChanged: enabled ? onChanged : null,
          activeColor: AppColors.goldPrimary,
          inactiveColor: AppColors.textSecondary,
          divisions: 10,
        ),
      ],
    );
  }

  Widget _buildActionTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color iconColor,
    VoidCallback onTap,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: iconColor, size: 20),
      title: Text(
        title,
        style: AppTextStyles.body,
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
      ),
      trailing: Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }

  Widget _buildInfoTile(BuildContext context, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryMid,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
        title: Text(
          l10n.settings_language_select,
          style: AppTextStyles.h3,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Text('🇨🇳', style: TextStyle(fontSize: 24)),
              title: Text(AppLocalizations.of(context)!.languageChineseSimplified),
              onTap: () {
                localeProvider.setLocale(const Locale('zh', 'CN'));
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Text('🇺🇸', style: TextStyle(fontSize: 24)),
              title: Text(AppLocalizations.of(context)!.languageEnglish),
              onTap: () {
                localeProvider.setLocale(const Locale('en', 'US'));
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryMid,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
        title: Text(
          '🚪 ${l10n.dialog_logout_title}',
          style: AppTextStyles.h3,
        ),
        content: Text(
          l10n.dialog_logout_message,
          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          AppButton(
            onPressed: () => Navigator.of(context).pop(),
            type: AppButtonType.secondary,
            text: l10n.common_cancel,
            size: AppButtonSize.small,
          ),
          AppButton(
            onPressed: () async {
              // 先获取 Navigator，避免 context 失效
              final navigator = Navigator.of(context);

              try {
                // 停止背景音乐
                final audioService = Provider.of<AudioService>(context, listen: false);
                await audioService.stopBackgroundMusic();

                // 断开Socket连接
                final socketService = Provider.of<SocketService>(context, listen: false);
                socketService.disconnect();

                // 登出账号
                final gameProvider = Provider.of<GameProvider>(context, listen: false);
                await gameProvider.logout();

                // 等待一小段时间确保所有清理完成
                await Future.delayed(const Duration(milliseconds: 100));

                // 关闭对话框
                navigator.pop();

                // 等待对话框关闭动画完成
                await Future.delayed(const Duration(milliseconds: 300));

                // 返回登录界面
                navigator.pushNamedAndRemoveUntil(
                  '/login',
                  (route) => false,
                );
              } catch (e) {
                debugPrint('登出清理失败: $e');
                // 即使出错也要返回登录界面
                navigator.pop();
                await Future.delayed(const Duration(milliseconds: 300));
                navigator.pushNamedAndRemoveUntil(
                  '/login',
                  (route) => false,
                );
              }
            },
            type: AppButtonType.primary,
            text: l10n.common_confirm,
            size: AppButtonSize.small,
          ),
        ],
      ),
    );
  }

  void _showResetGameDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryMid,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
        title: Text(
          '⚠️ ${l10n.dialog_reset_title}',
          style: AppTextStyles.h3,
        ),
        content: Text(
          l10n.dialog_reset_message,
          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          AppButton(
            onPressed: () => Navigator.of(context).pop(),
            type: AppButtonType.secondary,
            text: l10n.common_cancel,
            size: AppButtonSize.small,
          ),
          AppButton(
            onPressed: () async {
              Navigator.of(context).pop();

              // 重置游戏数据
              final gameProvider = Provider.of<GameProvider>(context, listen: false);
              await gameProvider.resetGame();

              // 显示重置成功提示
              if (context.mounted) {
                FloatingNotification.showSuccess(
                  context,
                  '✅ ${l10n.notification_reset_success}',
                );
              }
            },
            type: AppButtonType.danger,
            text: l10n.common_confirm,
            size: AppButtonSize.small,
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    final l10n = AppLocalizations.of(context)!;
    FloatingNotification.showInfo(
      context,
      '🚧 ${l10n.notification_coming_soon(feature)}',
    );
  }
}
