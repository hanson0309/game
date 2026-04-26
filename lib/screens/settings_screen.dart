import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/audio_service.dart';
import '../providers/game_provider.dart';
import '../services/socket_service.dart';
import '../widgets/swipe_back_wrapper.dart';
import '../widgets/floating_notification.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SwipeBackScaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: AppBar(
        title: Text(
          '游戏设置',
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
                // 音效设置卡片
                _buildSettingsCard(
                  '音效设置',
                  Icons.volume_up,
                  [
                    _buildSwitchTile(
                      '背景音乐',
                      '开启/关闭背景音乐',
                      Icons.music_note,
                      audioService.isMusicEnabled,
                      (value) => audioService.setMusicEnabled(value),
                    ),
                    _buildSliderTile(
                      '音乐音量',
                      '调节背景音乐音量',
                      Icons.volume_down,
                      audioService.musicVolume,
                      audioService.isMusicEnabled,
                      (value) => audioService.setMusicVolume(value),
                    ),
                    const Divider(color: Color(0xFF333333)),
                    _buildSwitchTile(
                      '音效',
                      '开启/关闭游戏音效',
                      Icons.volume_up,
                      audioService.isSfxEnabled,
                      (value) => audioService.setSfxEnabled(value),
                    ),
                    _buildSliderTile(
                      '音效音量',
                      '调节游戏音效音量',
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
                            text: '测试音效',
                            size: AppButtonSize.small,
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            onPressed: () => audioService.playGameplayMusic(),
                            type: AppButtonType.primary,
                            text: '测试音乐',
                            size: AppButtonSize.small,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.md),

                // 游戏设置卡片
                _buildSettingsCard(
                  '游戏设置',
                  Icons.gamepad,
                  [
                    _buildActionTile(
                      '登出账号',
                      '退出当前账号并返回登录界面',
                      Icons.logout,
                      AppColors.flameRed,
                      () => _showLogoutDialog(context),
                    ),
                    _buildActionTile(
                      '重置游戏数据',
                      '清除所有游戏进度和数据',
                      Icons.refresh,
                      AppColors.danger,
                      () => _showResetGameDialog(context),
                    ),
                    _buildActionTile(
                      '导出存档',
                      '导出游戏存档数据',
                      Icons.file_download,
                      AppColors.spiritBlue,
                      () => _showComingSoon(context, '导出存档'),
                    ),
                    _buildActionTile(
                      '导入存档',
                      '导入游戏存档数据',
                      Icons.file_upload,
                      AppColors.jadeGreen,
                      () => _showComingSoon(context, '导入存档'),
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.md),
                
                // 关于游戏卡片
                _buildSettingsCard(
                  '关于游戏',
                  Icons.info,
                  [
                    _buildInfoTile('游戏名称', '修仙之路'),
                    _buildInfoTile('版本', '1.0.0'),
                    _buildInfoTile('开发者', 'Hanson'),
                    _buildInfoTile('引擎', 'Flutter 3.9.2'),
                    SizedBox(height: AppSpacing.md),
                    _buildActionTile(
                      '检查更新',
                      '检查是否有新版本',
                      Icons.system_update,
                      AppColors.flameRed,
                      () => _showComingSoon(context, '检查更新'),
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

  Widget _buildSettingsCard(String title, IconData icon, List<Widget> children) {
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

  Widget _buildInfoTile(String label, String value) {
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

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryMid,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
        title: Text(
          '🚪 登出账号',
          style: AppTextStyles.h3,
        ),
        content: Text(
          '确定要退出当前账号吗？\n您可以稍后重新登录继续游戏。',
          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          AppButton(
            onPressed: () => Navigator.of(context).pop(),
            type: AppButtonType.secondary,
            text: '取消',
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
            text: '确定',
            size: AppButtonSize.small,
          ),
        ],
      ),
    );
  }

  void _showResetGameDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primaryMid,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
        title: Text(
          '⚠️ 重置游戏',
          style: AppTextStyles.h3,
        ),
        content: Text(
          '确定要重置所有游戏数据吗？此操作不可撤销！',
          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          AppButton(
            onPressed: () => Navigator.of(context).pop(),
            type: AppButtonType.secondary,
            text: '取消',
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
                  '✅ 游戏数据已重置',
                );
              }
            },
            type: AppButtonType.danger,
            text: '确定',
            size: AppButtonSize.small,
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    FloatingNotification.showInfo(
      context,
      '🚧 $feature 功能即将推出',
    );
  }
}
