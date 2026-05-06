import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';
import 'character_creation_screen.dart';

/// 注册界面
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final l10n = AppLocalizations.of(context)!;
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    // 验证输入
    if (username.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      setState(() {
        _errorMessage = l10n.register_error_empty;
      });
      return;
    }

    // 验证用户名格式
    if (!RegExp(r'^[a-zA-Z0-9_]{4,20}$').hasMatch(username)) {
      setState(() {
        _errorMessage = l10n.register_error_username_format;
      });
      return;
    }

    // 验证密码长度
    if (password.length < 6 || password.length > 50) {
      setState(() {
        _errorMessage = l10n.register_error_password_length;
      });
      return;
    }

    // 验证两次密码是否一致
    if (password != confirmPassword) {
      setState(() {
        _errorMessage = l10n.register_error_password_mismatch;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('📝 开始注册流程...');
      // 跳转到角色创建界面，传递账号信息
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => CharacterCreationScreen(
              username: username,
              password: password,
            ),
          ),
        );
      }
    } catch (e) {
      print('❌ 注册异常: $e');
      setState(() {
        _errorMessage = '${l10n.register_error_failed}${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: InkWashBackground(
        colors: const [
          Color(0xFF1A1D2E),
          Color(0xFF2D3142),
          Color(0xFF1A1D2E),
        ],
        child: Stack(
          children: [
            // 背景装饰层 - 水墨云雾效果
            Positioned.fill(
              child: Opacity(
                opacity: 0.1,
                child: CustomPaint(
                  painter: InkCloudPainter(),
                ),
              ),
            ),
            // 主内容
            SafeArea(
              child: Column(
                children: [
                  // 返回按钮
                  Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back,
                        color: AppColors.goldLight,
                        size: 28,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: AppSpacing.paddingLg,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // 头像区域
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.goldPrimary.withValues(alpha: 0.3),
                                    AppColors.goldPrimary.withValues(alpha: 0.1),
                                    Colors.transparent,
                                  ],
                                  stops: [0.0, 0.7, 1.0],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.goldPrimary.withValues(alpha: 0.5),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Container(
                                margin: EdgeInsets.all(6),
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
                                  size: 40,
                                  color: AppColors.goldPrimary,
                                ),
                              ),
                            ),
                            SizedBox(height: AppSpacing.lg),

                            // 游戏标题
                            Text(
                              l10n.register_game_title,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.h1.copyWith(
                                fontSize: 32,
                                letterSpacing: 4,
                                shadows: [
                                  Shadow(
                                    color: AppColors.goldPrimary.withValues(alpha: 0.8),
                                    blurRadius: 20,
                                  ),
                                  Shadow(
                                    color: AppColors.goldPrimary.withValues(alpha: 0.5),
                                    blurRadius: 40,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: AppSpacing.md),
                            Text(
                              l10n.register_subtitle,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.body.copyWith(
                                fontSize: 16,
                                color: AppColors.goldLight.withValues(alpha: 0.8),
                                letterSpacing: 1,
                                height: 1.5,
                              ),
                            ),
                            SizedBox(height: AppSpacing.xxl),

                            // 注册卡片
                            Container(
                              padding: AppSpacing.paddingXl,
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
                                                AppColors.goldPrimary.withValues(alpha: 0.6),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                                        child: Text(
                                          l10n.register_card_title,
                                          textAlign: TextAlign.center,
                                          style: AppTextStyles.h2.copyWith(
                                            color: AppColors.goldPrimary,
                                            fontSize: 20,
                                            letterSpacing: 2,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Container(
                                          height: 1,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                AppColors.goldPrimary.withValues(alpha: 0.6),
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
                                          color: AppColors.goldPrimary.withValues(alpha: 0.1),
                                          blurRadius: 10,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: TextField(
                                      controller: _usernameController,
                                      enabled: !_isLoading,
                                      maxLength: 20,
                                      style: AppTextStyles.body.copyWith(
                                        color: AppColors.goldLight,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: l10n.register_form_username,
                                        labelStyle: AppTextStyles.body.copyWith(
                                          color: AppColors.goldLight.withValues(alpha: 0.7),
                                        ),
                                        hintText: l10n.register_form_username_hint,
                                        hintStyle: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.textSecondary.withValues(alpha: 0.5),
                                        ),
                                        prefixIcon: Icon(
                                          Icons.person_outline,
                                          color: AppColors.goldPrimary,
                                        ),
                                        filled: true,
                                        fillColor: Color(0xFF0A0E27).withValues(alpha: 0.6),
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
                                          color: AppColors.textSecondary.withValues(alpha: 0.7),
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
                                          color: AppColors.goldPrimary.withValues(alpha: 0.1),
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
                                        labelText: l10n.register_form_password,
                                        labelStyle: AppTextStyles.body.copyWith(
                                          color: AppColors.goldLight.withValues(alpha: 0.7),
                                        ),
                                        hintText: l10n.register_form_password_hint,
                                        hintStyle: AppTextStyles.body.copyWith(
                                          color: AppColors.textSecondary.withValues(alpha: 0.5),
                                        ),
                                        prefixIcon: Icon(
                                          Icons.lock_outline,
                                          color: AppColors.goldPrimary,
                                        ),
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                            color: AppColors.goldLight.withValues(alpha: 0.7),
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _obscurePassword = !_obscurePassword;
                                            });
                                          },
                                        ),
                                        filled: true,
                                        fillColor: Color(0xFF0A0E27).withValues(alpha: 0.6),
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
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: AppSpacing.md),

                                  // 确认密码输入框
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: AppRadius.button,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.goldPrimary.withValues(alpha: 0.1),
                                          blurRadius: 10,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: TextField(
                                      controller: _confirmPasswordController,
                                      enabled: !_isLoading,
                                      obscureText: _obscureConfirmPassword,
                                      style: AppTextStyles.body.copyWith(
                                        color: AppColors.goldLight,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: l10n.register_form_confirm_password,
                                        labelStyle: AppTextStyles.body.copyWith(
                                          color: AppColors.goldLight.withValues(alpha: 0.7),
                                        ),
                                        hintText: l10n.register_form_confirm_password_hint,
                                        hintStyle: AppTextStyles.body.copyWith(
                                          color: AppColors.textSecondary.withValues(alpha: 0.5),
                                        ),
                                        prefixIcon: Icon(
                                          Icons.lock_outline,
                                          color: AppColors.goldPrimary,
                                        ),
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                            color: AppColors.goldLight.withValues(alpha: 0.7),
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _obscureConfirmPassword = !_obscureConfirmPassword;
                                            });
                                          },
                                        ),
                                        filled: true,
                                        fillColor: Color(0xFF0A0E27).withValues(alpha: 0.6),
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
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: AppSpacing.sm),

                                  // 错误提示
                                  if (_errorMessage != null)
                                    Container(
                                      padding: AppSpacing.paddingSm,
                                      decoration: BoxDecoration(
                                        color: AppColors.flameRed.withValues(alpha: 0.2),
                                        borderRadius: AppRadius.button,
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
                                          SizedBox(width: AppSpacing.sm),
                                          Expanded(
                                            child: Text(
                                              _errorMessage!,
                                              style: AppTextStyles.bodySmall.copyWith(
                                                color: AppColors.flameRed,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  SizedBox(height: AppSpacing.lg),

                                  // 注册按钮
                                  AppButton(
                                    onPressed: _isLoading ? null : _register,
                                    type: AppButtonType.primary,
                                    text: l10n.register_button_next,
                                    isLoading: _isLoading,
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
                                    color: AppColors.goldPrimary.withValues(alpha: 0.5),
                                  ),
                                ),
                                SizedBox(width: AppSpacing.sm),
                                Text(
                                  l10n.register_hint_next_step,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                                  ),
                                ),
                                SizedBox(width: AppSpacing.sm),
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.goldPrimary.withValues(alpha: 0.5),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
