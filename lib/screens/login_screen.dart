import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/game_provider.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common/app_button.dart';
import 'register_screen.dart';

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
        _errorMessage = '请输入用户名和密码';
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
          final socketService = Provider.of<SocketService>(context, listen: false);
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
          _errorMessage = '用户名或密码错误';
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ 登录异常: $e');
      String errorMsg = '登录失败: ';
      if (e.toString().contains('用户名或密码错误')) {
        errorMsg = '用户名或密码错误';
      } else if (e.toString().contains('SocketException') || e.toString().contains('连接')) {
        errorMsg += '无法连接到服务器\n请检查网络连接';
      } else if (e.toString().contains('超时')) {
        errorMsg += '连接超时\n请检查网络状态';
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
                    '欢迎回来，道友',
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxl),

                  // 登录卡片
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
                          '账号登录',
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
                          style: AppTextStyles.body,
                          decoration: InputDecoration(
                            labelText: '用户名',
                            labelStyle: AppTextStyles.body.copyWith(
                              color: AppColors.goldLight,
                            ),
                            hintText: '请输入用户名',
                            hintStyle: AppTextStyles.body.copyWith(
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
                            hintText: '请输入密码',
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

                        // 登录按钮
                        AppButton(
                          onPressed: _isLoading ? null : _login,
                          type: AppButtonType.primary,
                          text: '登录',
                          isLoading: _isLoading,
                        ),
                        SizedBox(height: AppSpacing.md),

                        // 快捷登录按钮
                        AppButton(
                          onPressed: _isLoading ? null : () {
                            _usernameController.text = 'hs1234';
                            _passwordController.text = '111111';
                            setState(() {});
                          },
                          type: AppButtonType.ghost,
                          text: '快捷登录',
                          icon: Icons.flash_on,
                        ),

                        SizedBox(height: AppSpacing.sm),

                        // 注册按钮
                        AppButton(
                          onPressed: _isLoading ? null : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RegisterScreen(),
                              ),
                            );
                          },
                          type: AppButtonType.secondary,
                          text: '创建新账号',
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: AppSpacing.xxl),

                  // 提示文字
                  Text(
                    '使用账号密码登录游戏',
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
