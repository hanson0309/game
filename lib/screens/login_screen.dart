import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/game_provider.dart';
import '../providers/locale_provider.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';
import 'register_screen.dart';
import '../l10n/app_localizations.dart';

/// 登录界面
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _errorMessage;
  bool _obscurePassword = true;
  bool _autoLoginAttempted = false;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUsername = prefs.getString('saved_username');
    final savedPassword = prefs.getString('saved_password');
    if (savedUsername != null && savedPassword != null) {
      _usernameController.text = savedUsername;
      _passwordController.text = savedPassword;
      // 自动登录
      if (!_autoLoginAttempted && mounted) {
        _autoLoginAttempted = true;
        _login();
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    // 验证输入
    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = AppLocalizations.of(context)!.login_error_empty;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('🔐 开始登录流程...');
      // 调用登录 API
      final result = await _apiService.login(username, password);

      if (result != null && mounted) {
        // 保存账号密码以便下次自动登录
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('saved_username', username);
        await prefs.setString('saved_password', password);
        print('✅ 登录成功');
        // 登录成功，加载玩家数据
        final gameProvider = Provider.of<GameProvider>(context, listen: false);
        await gameProvider.initializeFromCloud(result);

        // 连接Socket.IO服务器
        if (mounted) {
          final socketService = Provider.of<SocketService>(
            context,
            listen: false,
          );
          final playerId = result['player']['playerId'];
          final playerName = result['player']['name'];

          // 本地环境：http://localhost:3000
          // 生产环境: https://immortal-cultivation-game-zjwa.onrender.com
          final serverUrl = ApiService.socketUrl;
          socketService.connect(serverUrl, playerId, playerName);
          print('🔌 Socket.IO连接已初始化: $serverUrl');
        }

        // 跳转到主界面
        if (mounted) {
          print('🚀 跳转到主界面');
          Navigator.of(context).pushReplacementNamed('/home');
        }
      } else {
        print('❌ 登录失败');
        setState(() {
          _errorMessage = AppLocalizations.of(context)!.login_error_invalid;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ 登录异常: $e');
      final l10n = AppLocalizations.of(context)!;
      String errorMsg = l10n.login_error_failed;
      if (e.toString().contains('用户名或密码错误')) {
        errorMsg = l10n.login_error_invalid;
      } else if (e.toString().contains('SocketException') ||
          e.toString().contains('连接')) {
        errorMsg = l10n.login_error_connection;
      } else if (e.toString().contains('超时')) {
        errorMsg = l10n.login_error_timeout;
      } else {
        errorMsg += e.toString();
      }

      setState(() {
        _errorMessage = errorMsg;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: InkWashBackground(
        colors: const [Color(0xFF1A1D2E), Color(0xFF2D3142), Color(0xFF1A1D2E)],
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 380;
            final horizontalPadding = isCompact ? AppSpacing.md : AppSpacing.lg;
            final cardPadding = EdgeInsets.all(
              isCompact ? AppSpacing.md : AppSpacing.xl,
            );
            final avatarSize = isCompact ? 96.0 : 120.0;
            final gameTitleFontSize = isCompact ? 30.0 : 36.0;
            final gameTitleLetterSpacing = isCompact ? 2.5 : 4.0;
            final cardTitleFontSize = isCompact ? 18.0 : 20.0;
            final cardTitleLetterSpacing = isCompact ? 1.2 : 2.0;
            final cardTitlePadding = isCompact ? AppSpacing.sm : AppSpacing.md;

            return Stack(
              children: [
                // 背景装饰层 - 水墨云雾效果
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.1,
                    child: CustomPaint(painter: InkCloudPainter()),
                  ),
                ),
                // 主内容
                SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: AppSpacing.lg,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // 头像区域
                            Container(
                              width: avatarSize,
                              height: avatarSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.goldPrimary.withValues(
                                      alpha: 0.3,
                                    ),
                                    AppColors.goldPrimary.withValues(
                                      alpha: 0.1,
                                    ),
                                    Colors.transparent,
                                  ],
                                  stops: [0.0, 0.7, 1.0],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.goldPrimary.withValues(
                                      alpha: 0.5,
                                    ),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Container(
                                margin: EdgeInsets.all(isCompact ? 6 : 8),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF2A2F4A),
                                      Color(0xFF1A1F3A),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: AppColors.goldPrimary,
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  Icons.auto_awesome,
                                  size: avatarSize * 0.42,
                                  color: AppColors.goldPrimary,
                                ),
                              ),
                            ),
                            SizedBox(height: AppSpacing.lg),

                            // 游戏标题
                            Text(
                              l10n.login_game_title,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.h1.copyWith(
                                fontSize: gameTitleFontSize,
                                letterSpacing: gameTitleLetterSpacing,
                                shadows: [
                                  Shadow(
                                    color: AppColors.goldPrimary.withValues(
                                      alpha: 0.8,
                                    ),
                                    blurRadius: 20,
                                  ),
                                  Shadow(
                                    color: AppColors.goldPrimary.withValues(
                                      alpha: 0.5,
                                    ),
                                    blurRadius: 40,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: AppSpacing.md),
                            Text(
                              l10n.login_welcome,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.body.copyWith(
                                fontSize: 16,
                                color: AppColors.goldLight.withValues(
                                  alpha: 0.8,
                                ),
                                letterSpacing: 1,
                                height: 1.5,
                              ),
                            ),
                            SizedBox(height: AppSpacing.xxl),

                            // 登录卡片
                            Container(
                              padding: cardPadding,
                              decoration: InkCardDecoration(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // 标题
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Container(
                                          height: 1,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                Colors.transparent,
                                                AppColors.goldPrimary
                                                    .withValues(alpha: 0.6),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Flexible(
                                        flex: 6,
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: cardTitlePadding,
                                          ),
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              l10n.login_card_title,
                                              maxLines: 1,
                                              softWrap: false,
                                              textAlign: TextAlign.center,
                                              style: AppTextStyles.h2.copyWith(
                                                color: AppColors.goldPrimary,
                                                fontSize: cardTitleFontSize,
                                                letterSpacing:
                                                    cardTitleLetterSpacing,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Container(
                                          height: 1,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                AppColors.goldPrimary
                                                    .withValues(alpha: 0.6),
                                                Colors.transparent,
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: AppSpacing.lg),

                                  // 用户名输入框
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: AppRadius.button,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.goldPrimary
                                              .withValues(alpha: 0.1),
                                          blurRadius: 10,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: TextField(
                                      controller: _usernameController,
                                      enabled: !_isLoading,
                                      style: AppTextStyles.body.copyWith(
                                        color: AppColors.goldLight,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: l10n.login_form_username,
                                        labelStyle: AppTextStyles.body.copyWith(
                                          color: AppColors.goldLight.withValues(
                                            alpha: 0.7,
                                          ),
                                        ),
                                        hintText: l10n.login_form_username_hint,
                                        hintStyle: AppTextStyles.body.copyWith(
                                          color: AppColors.textSecondary
                                              .withValues(alpha: 0.5),
                                        ),
                                        prefixIcon: Icon(
                                          Icons.person_outline,
                                          color: AppColors.goldPrimary,
                                        ),
                                        filled: true,
                                        fillColor: Color(
                                          0xFF0A0E27,
                                        ).withValues(alpha: 0.6),
                                        border: OutlineInputBorder(
                                          borderRadius: AppRadius.button,
                                          borderSide: BorderSide(
                                            color: AppColors.goldPrimary
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: AppRadius.button,
                                          borderSide: BorderSide(
                                            color: AppColors.goldPrimary
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: AppRadius.button,
                                          borderSide: BorderSide(
                                            color: AppColors.goldPrimary,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: AppSpacing.md),

                                  // 密码输入框
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: AppRadius.button,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.goldPrimary
                                              .withValues(alpha: 0.1),
                                          blurRadius: 10,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: TextField(
                                      controller: _passwordController,
                                      enabled: !_isLoading,
                                      obscureText: _obscurePassword,
                                      style: AppTextStyles.body.copyWith(
                                        color: AppColors.goldLight,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: l10n.login_form_password,
                                        labelStyle: AppTextStyles.body.copyWith(
                                          color: AppColors.goldLight.withValues(
                                            alpha: 0.7,
                                          ),
                                        ),
                                        hintText: l10n.login_form_password_hint,
                                        hintStyle: AppTextStyles.body.copyWith(
                                          color: AppColors.textSecondary
                                              .withValues(alpha: 0.5),
                                        ),
                                        prefixIcon: Icon(
                                          Icons.lock_outline,
                                          color: AppColors.goldPrimary,
                                        ),
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                            color: AppColors.goldLight
                                                .withValues(alpha: 0.7),
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _obscurePassword =
                                                  !_obscurePassword;
                                            });
                                          },
                                        ),
                                        filled: true,
                                        fillColor: Color(
                                          0xFF0A0E27,
                                        ).withValues(alpha: 0.6),
                                        border: OutlineInputBorder(
                                          borderRadius: AppRadius.button,
                                          borderSide: BorderSide(
                                            color: AppColors.goldPrimary
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: AppRadius.button,
                                          borderSide: BorderSide(
                                            color: AppColors.goldPrimary
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: AppRadius.button,
                                          borderSide: BorderSide(
                                            color: AppColors.goldPrimary,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: AppSpacing.sm),

                                  // 错误提示
                                  if (_errorMessage != null)
                                    Container(
                                      padding: AppSpacing.paddingSm,
                                      decoration: BoxDecoration(
                                        color: AppColors.flameRed.withValues(
                                          alpha: 0.2,
                                        ),
                                        borderRadius: AppRadius.button,
                                        border: Border.all(
                                          color: AppColors.flameRed.withValues(
                                            alpha: 0.5,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.error_outline,
                                            color: AppColors.flameRed,
                                            size: 20,
                                          ),
                                          SizedBox(width: AppSpacing.sm),
                                          Expanded(
                                            child: Text(
                                              _errorMessage!,
                                              style: AppTextStyles.bodySmall
                                                  .copyWith(
                                                    color: AppColors.flameRed,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  SizedBox(height: AppSpacing.lg),

                                  // 登录按钮
                                  AppButton(
                                    onPressed: _isLoading ? null : _login,
                                    type: AppButtonType.primary,
                                    text: l10n.login_button_submit,
                                    isLoading: _isLoading,
                                  ),
                                  SizedBox(height: AppSpacing.md),

                                  // 快捷登录按钮
                                  AppButton(
                                    onPressed: _isLoading
                                        ? null
                                        : () {
                                            _usernameController.text = 'hs1234';
                                            _passwordController.text = '111111';
                                            setState(() {});
                                          },
                                    type: AppButtonType.ghost,
                                    text: l10n.login_button_quick,
                                    icon: Icons.flash_on,
                                  ),

                                  SizedBox(height: AppSpacing.sm),

                                  // 注册按钮
                                  AppButton(
                                    onPressed: _isLoading
                                        ? null
                                        : () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const RegisterScreen(),
                                              ),
                                            );
                                          },
                                    type: AppButtonType.secondary,
                                    text: l10n.login_button_create_account,
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: AppSpacing.xxl),

                            // 提示文字
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.goldPrimary.withValues(
                                      alpha: 0.5,
                                    ),
                                  ),
                                ),
                                SizedBox(width: AppSpacing.sm),
                                Flexible(
                                  child: Text(
                                    l10n.login_hint_use_credentials,
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.textSecondary.withValues(
                                        alpha: 0.7,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: AppSpacing.sm),
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.goldPrimary.withValues(
                                      alpha: 0.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // 语言切换按钮 - 放在最上层确保可点击
                Positioned(
                  top: AppSpacing.md,
                  right: horizontalPadding,
                  child: SafeArea(
                    child: Consumer<LocaleProvider>(
                      builder: (context, localeProvider, child) {
                        final isZh = localeProvider.locale.languageCode == 'zh';
                        return ElevatedButton.icon(
                          onPressed: () {
                            debugPrint('🌐 Language button pressed!');
                            if (isZh) {
                              debugPrint('🌐 Switching to English');
                              localeProvider.setLocale(
                                const Locale('en', 'US'),
                              );
                            } else {
                              debugPrint('🌐 Switching to Chinese');
                              localeProvider.setLocale(
                                const Locale('zh', 'CN'),
                              );
                            }
                          },
                          icon: Icon(
                            Icons.language,
                            color: AppColors.goldPrimary,
                            size: 20,
                          ),
                          label: Text(
                            isZh ? '中文' : 'EN',
                            style: TextStyle(
                              color: AppColors.goldPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(
                              0xFF1A1F3A,
                            ).withValues(alpha: 0.9),
                            foregroundColor: AppColors.goldPrimary,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: AppColors.goldPrimary.withValues(
                                  alpha: 0.5,
                                ),
                                width: 2,
                              ),
                            ),
                            elevation: 8,
                            shadowColor: AppColors.goldPrimary.withValues(
                              alpha: 0.3,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
