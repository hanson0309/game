import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';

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
    final playerName = _nameController.text.trim();
    
    // 验证名字
    if (playerName.isEmpty) {
      setState(() {
        _errorMessage = '请输入角色名字';
      });
      return;
    }
    
    if (playerName.length < 2 || playerName.length > 12) {
      setState(() {
        _errorMessage = '角色名字长度应在2-12个字符之间';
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
        const serverUrl = 'https://immortal-cultivation-game-zjwa.onrender.com';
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
          _errorMessage = '创建角色失败：无法连接到服务器';
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ 创建角色异常: $e');
      String errorMsg = '创建角色失败: ';
      if (e.toString().contains('用户名已存在')) {
        errorMsg = '用户名已被占用，请返回重新选择';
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
              Colors.purple.shade900,
              Colors.blue.shade900,
              Colors.black,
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
                  const Icon(
                    Icons.auto_awesome,
                    size: 80,
                    color: Colors.amber,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '修仙之路',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.amber,
                          blurRadius: 20,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '为你的角色取个名字',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 60),
                  
                  // 创建角色卡片
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.amber.withOpacity(0.3),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withOpacity(0.2),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 标题
                        const Text(
                          '创建角色',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '账号：${widget.username}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.6),
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // 名字输入框
                        TextField(
                          controller: _nameController,
                          enabled: !_isLoading,
                          maxLength: 12,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                          decoration: InputDecoration(
                            labelText: '角色名字',
                            labelStyle: TextStyle(
                              color: Colors.amber.withOpacity(0.7),
                            ),
                            hintText: '请输入2-12个字符',
                            hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.3),
                            ),
                            prefixIcon: const Icon(
                              Icons.person,
                              color: Colors.amber,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.1),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.amber.withOpacity(0.3),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.amber.withOpacity(0.3),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Colors.amber,
                                width: 2,
                              ),
                            ),
                            counterStyle: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        
                        // 错误提示
                        if (_errorMessage != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.red.withOpacity(0.5),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 24),
                        
                        // 创建按钮
                        ElevatedButton(
                          onPressed: _isLoading ? null : _createCharacter,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 8,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.black,
                                    ),
                                  ),
                                )
                              : const Text(
                                  '开始修仙',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // 提示文字
                  Text(
                    '角色名字创建后不可修改',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 14,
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
