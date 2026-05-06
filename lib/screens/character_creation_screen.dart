import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';
import '../l10n/app_localizations.dart';

/// 角色创建界面（注册后创建角色名）
class CharacterCreationScreen extends StatefulWidget {
  final String username;
  final String password;
  
  const CharacterCreationScreen({
    super.key,
    required this.username,
    required this.password,
  });

  @override
  State<CharacterCreationScreen> createState() => _CharacterCreationScreenState();
}

class _CharacterCreationScreenState extends State<CharacterCreationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _createCharacter() async {
    final l10n = AppLocalizations.of(context)!;
    final playerName = _nameController.text.trim();

    // 验证名字
    if (playerName.isEmpty) {
      setState(() {
        _errorMessage = l10n.character_creation_error_empty;
      });
      return;
    }

    if (playerName.length < 2 || playerName.length > 12) {
      setState(() {
        _errorMessage = l10n.character_creation_error_length;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('🎮 开始创建角色...');
      // 调用注册 API（包含账号和角色信息）
      final result = await _apiService.registerAccount(
        widget.username,
        widget.password,
        playerName,
      );
      
      if (result != null && mounted) {
        debugPrint('✅ 角色创建成功');
        
        // 连接Socket.IO服务器（在初始化游戏数据之前）
        final socketService = Provider.of<SocketService>(context, listen: false);
        final playerId = result['player']['playerId'];
        final playerName = result['player']['name'];
        
        debugPrint('🔌 准备连接Socket.IO服务器...');
        debugPrint('🔌 玩家ID: $playerId');
        debugPrint('🔌 玩家名: $playerName');
        
        // 本地环境：http://localhost:3000
        // 生产环境: https://immortal-cultivation-game-zjwa.onrender.com
        final serverUrl = ApiService.socketUrl;
        debugPrint('🔌 服务器地址: $serverUrl');
        
        socketService.connect(serverUrl, playerId, playerName);
        debugPrint('🔌 Socket.IO连接已调用: $serverUrl');
        
        // 等待Socket连接建立（增加到2秒）
        await Future.delayed(const Duration(seconds: 2));
        debugPrint('🔌 Socket连接状态: ${socketService.isConnected}');
        
        // 注册成功，初始化游戏数据
        final gameProvider = Provider.of<GameProvider>(context, listen: false);
        await gameProvider.initializeFromCloud(result);
        
        // 再次检查Socket状态
        debugPrint('🔌 初始化后Socket连接状态: ${socketService.isConnected}');
        
        // 跳转到主界面
        if (mounted) {
          debugPrint('🚀 跳转到主界面');
          Navigator.of(context).pushReplacementNamed('/home');
        }
      } else {
        print('❌ 角色创建失败');
        setState(() {
          _errorMessage = l10n.character_creation_error_failed;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ 创建角色异常: $e');
      setState(() {
        _errorMessage = l10n.character_creation_error_failed;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primaryMid.withValues(alpha: 0.8),
              AppColors.primaryDark.withValues(alpha: 0.9),
              AppColors.primaryDark,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 游戏标题
                  Icon(
                    Icons.auto_awesome,
                    size: 80,
                    color: AppColors.goldPrimary,
                  ),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.character_creation_main_title,
                    style: AppTextStyles.h1.copyWith(
                      fontSize: 48,
                      shadows: [
                        Shadow(
                          color: AppColors.goldPrimary,
                          blurRadius: 20,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.character_creation_subtitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxl * 1.5),
                  
                  // 创建角色卡片
                  Container(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primaryMid.withValues(alpha: 0.6),
                          AppColors.primaryDark.withValues(alpha: 0.8),
                        ],
                      ),
                      borderRadius: AppRadius.card,
                      border: Border.all(
                        color: AppColors.goldPrimary.withValues(alpha: 0.3),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldPrimary.withValues(alpha: 0.2),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 标题
                        Text(
                          l10n.character_creation_card_title,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.h2.copyWith(
                            color: AppColors.goldPrimary,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.character_creation_account_label(widget.username),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: AppSpacing.lg),

                        // 名字输入框
                        TextField(
                          controller: _nameController,
                          enabled: !_isLoading,
                          maxLength: 12,
                          style: AppTextStyles.body,
                          decoration: InputDecoration(
                            labelText: l10n.character_creation_name_label,
                            labelStyle: AppTextStyles.body.copyWith(
                              color: AppColors.goldLight,
                            ),
                            hintText: l10n.character_creation_name_hint,
                            hintStyle: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary.withValues(alpha: 0.5),
                            ),
                            prefixIcon: Icon(
                              Icons.person,
                              color: AppColors.goldPrimary,
                            ),
                            filled: true,
                            fillColor: AppColors.primaryDark.withValues(alpha: 0.5),
                            border: OutlineInputBorder(
                              borderRadius: AppRadius.button,
                              borderSide: BorderSide(
                                color: AppColors.goldPrimary.withValues(alpha: 0.3),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: AppRadius.button,
                              borderSide: BorderSide(
                                color: AppColors.goldPrimary.withValues(alpha: 0.3),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: AppRadius.button,
                              borderSide: BorderSide(
                                color: AppColors.goldPrimary,
                                width: 2,
                              ),
                            ),
                            counterStyle: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        SizedBox(height: AppSpacing.xs),
                        
                        // 错误提示
                        if (_errorMessage != null)
                          Container(
                            padding: EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: AppColors.flameRed.withValues(alpha: 0.2),
                              borderRadius: AppRadius.radiusSm,
                              border: Border.all(
                                color: AppColors.flameRed.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  color: AppColors.flameRed,
                                  size: 20,
                                ),
                                SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.flameRed,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        SizedBox(height: AppSpacing.lg),
                        
                        // 创建按钮
                        AppButton(
                          onPressed: _isLoading ? null : _createCharacter,
                          type: AppButtonType.primary,
                          text: l10n.character_creation_button,
                          isLoading: _isLoading,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: AppSpacing.xxl),

                  // 提示文字
                  Text(
                    l10n.character_creation_hint,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
