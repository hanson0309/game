import 'package:flutter/material.dart';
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
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    
    // 验证输入
    if (username.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      setState(() {
        _errorMessage = '请填写所有字段';
      });
      return;
    }
    
    // 验证用户名格式
    if (!RegExp(r'^[a-zA-Z0-9_]{4,20}$').hasMatch(username)) {
      setState(() {
        _errorMessage = '用户名格式不正确\n4-20个字符，仅限字母数字下划线';
      });
      return;
    }
    
    // 验证密码长度
    if (password.length < 6 || password.length > 50) {
      setState(() {
        _errorMessage = '密码长度必须在6-50个字符之间';
      });
      return;
    }
    
    // 验证两次密码是否一致
    if (password != confirmPassword) {
      setState(() {
        _errorMessage = '两次输入的密码不一致';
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
        _errorMessage = '注册失败: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primaryDark,
              AppColors.primaryMid,
              AppColors.primaryDark,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppSpacing.paddingLg,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 返回按钮
                  Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back,
                        color: AppColors.textPrimary,
                        size: 28,
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),

                  // 游戏标题
                  Icon(
                    Icons.auto_awesome,
                    size: 80,
                    color: AppColors.goldPrimary,
                  ),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    '修仙之路',
                    style: AppTextStyles.h1.copyWith(
                      shadows: AppShadows.goldGlow,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    '创建你的修仙账号',
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxl),

                  // 注册卡片
                  Container(
                    padding: AppSpacing.paddingXl,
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
                      border: Border.all(
                        color: AppColors.goldPrimary.withValues(alpha: 0.3),
                        width: 2,
                      ),
                      boxShadow: AppShadows.goldGlow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 标题
                        Text(
                          '账号注册',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.h2.copyWith(
                            color: AppColors.goldPrimary,
                          ),
                        ),
                        SizedBox(height: AppSpacing.lg),

                        // 用户名输入框
                        TextField(
                          controller: _usernameController,
                          enabled: !_isLoading,
                          maxLength: 20,
                          style: AppTextStyles.body,
                          decoration: InputDecoration(
                            labelText: '用户名',
                            labelStyle: AppTextStyles.body.copyWith(
                              color: AppColors.goldLight,
                            ),
                            hintText: '4-20个字符，字母数字下划线',
                            hintStyle: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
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
                        SizedBox(height: AppSpacing.md),

                        // 密码输入框
                        TextField(
                          controller: _passwordController,
                          enabled: !_isLoading,
                          obscureText: _obscurePassword,
                          style: AppTextStyles.body,
                          decoration: InputDecoration(
                            labelText: '密码',
                            labelStyle: AppTextStyles.body.copyWith(
                              color: AppColors.goldLight,
                            ),
                            hintText: '6-50个字符',
                            hintStyle: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            prefixIcon: Icon(
                              Icons.lock,
                              color: AppColors.goldPrimary,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                color: AppColors.goldLight,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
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
                          ),
                        ),
                        SizedBox(height: AppSpacing.md),

                        // 确认密码输入框
                        TextField(
                          controller: _confirmPasswordController,
                          enabled: !_isLoading,
                          obscureText: _obscureConfirmPassword,
                          style: AppTextStyles.body,
                          decoration: InputDecoration(
                            labelText: '确认密码',
                            labelStyle: AppTextStyles.body.copyWith(
                              color: AppColors.goldLight,
                            ),
                            hintText: '再次输入密码',
                            hintStyle: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            prefixIcon: Icon(
                              Icons.lock_outline,
                              color: AppColors.goldPrimary,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                                color: AppColors.goldLight,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureConfirmPassword = !_obscureConfirmPassword;
                                });
                              },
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
                          text: '下一步：创建角色',
                          isLoading: _isLoading,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: AppSpacing.xxl),

                  // 提示文字
                  Text(
                    '注册后将进入角色创建界面',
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
