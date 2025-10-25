import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/api_service.dart';
import 'providers/game_provider.dart';
import 'services/socket_service.dart';

/// 云端同步测试页面
class CloudSyncTestPage extends StatefulWidget {
  const CloudSyncTestPage({Key? key}) : super(key: key);

  @override
  State<CloudSyncTestPage> createState() => _CloudSyncTestPageState();
}

class _CloudSyncTestPageState extends State<CloudSyncTestPage> {
  final ApiService _apiService = ApiService();
  final List<String> _logs = [];
  bool _isLoading = false;

  void _addLog(String message) {
    setState(() {
      _logs.add('${DateTime.now().toString().substring(11, 19)} - $message');
    });
    print(message);
  }

  Future<void> _testConnection() async {
    setState(() {
      _isLoading = true;
      _logs.clear();
    });

    try {
      _addLog('🔍 开始测试服务器连接...');
      final connected = await _apiService.testConnection();
      
      if (connected) {
        _addLog('✅ 服务器连接成功！');
      } else {
        _addLog('❌ 服务器连接失败');
      }
    } catch (e) {
      _addLog('❌ 连接异常: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testTaskAPI() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addLog('📋 测试任务 API...');
      
      // 测试获取任务
      final playerId = await _apiService.getCloudPlayerId() ?? 'test_player_123';
      _addLog('🆔 玩家ID: $playerId');
      
      final tasksData = await _apiService.getPlayerTasks(playerId);
      if (tasksData != null) {
        _addLog('✅ 获取任务数据成功');
        _addLog('📊 任务数量: ${tasksData['tasks']?.length ?? 0}');
      } else {
        _addLog('⚠️ 任务数据为空（首次使用正常）');
      }

      // 测试更新任务进度
      _addLog('📝 测试更新任务进度...');
      final testTasks = [
        {
          'taskId': 'online_time_5min',
          'status': 'active',
          'progress': {'online_time': 150},
          'startTime': DateTime.now().toIso8601String(),
        }
      ];
      
      final updateSuccess = await _apiService.updateTaskProgress(playerId, testTasks);
      if (updateSuccess) {
        _addLog('✅ 任务进度更新成功');
      } else {
        _addLog('❌ 任务进度更新失败');
      }

    } catch (e) {
      _addLog('❌ 任务 API 测试失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testAchievementAPI() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addLog('🏆 测试成就 API...');
      
      final playerId = await _apiService.getCloudPlayerId() ?? 'test_player_123';
      
      // 测试获取成就
      final achievementsData = await _apiService.getPlayerAchievements(playerId);
      if (achievementsData != null) {
        _addLog('✅ 获取成就数据成功');
        _addLog('📊 成就数量: ${achievementsData['achievements']?.length ?? 0}');
      } else {
        _addLog('⚠️ 成就数据为空（首次使用正常）');
      }

      // 测试更新成就进度
      _addLog('📝 测试更新成就进度...');
      final testAchievements = [
        {
          'id': 'first_cultivation',
          'progress': 1,
          'unlocked': true,
          'claimed': false,
          'unlockedAt': DateTime.now().toIso8601String(),
        }
      ];
      
      final updateSuccess = await _apiService.updateAchievementProgress(playerId, testAchievements);
      if (updateSuccess) {
        _addLog('✅ 成就进度更新成功');
      } else {
        _addLog('❌ 成就进度更新失败');
      }

    } catch (e) {
      _addLog('❌ 成就 API 测试失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testPlayerDataAPI() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addLog('👤 测试玩家数据 API...');
      
      final playerId = await _apiService.getCloudPlayerId() ?? 'test_player_123';
      
      // 测试获取玩家完整数据
      final playerData = await _apiService.getPlayerInfo(playerId);
      if (playerData != null) {
        _addLog('✅ 获取玩家数据成功');
        _addLog('📊 玩家名称: ${playerData['name']}');
        _addLog('📊 等级: ${playerData['level']}');
        _addLog('📊 战力: ${playerData['power']}');
        _addLog('📊 装备数量: ${playerData['equipment']?.length ?? 0}');
        _addLog('📊 道具种类: ${playerData['items']?.length ?? 0}');
        _addLog('📊 功法数量: ${playerData['learnedTechniques']?.length ?? 0}');
      } else {
        _addLog('❌ 获取玩家数据失败');
      }

    } catch (e) {
      _addLog('❌ 玩家数据 API 测试失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testSocketConnection() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addLog('🔌 测试 Socket.IO 连接...');
      
      final socketService = Provider.of<SocketService>(context, listen: false);
      
      if (socketService.isConnected) {
        _addLog('✅ Socket 已连接');
        _addLog('📊 连接状态: 正常');
      } else {
        _addLog('⚠️ Socket 未连接');
        _addLog('📝 尝试重新连接...');
        
        final gameProvider = Provider.of<GameProvider>(context, listen: false);
        final playerId = gameProvider.player?.name ?? 'test_player';
        
        socketService.connect(
          'https://immortal-cultivation-game-zjwa.onrender.com',
          playerId,
          playerId,
        );
        
        // 等待连接
        await Future.delayed(const Duration(seconds: 3));
        
        if (socketService.isConnected) {
          _addLog('✅ Socket 重连成功');
        } else {
          _addLog('❌ Socket 重连失败');
        }
      }

    } catch (e) {
      _addLog('❌ Socket 连接测试失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testBatchUpdate() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _addLog('📦 测试批量更新 API...');
      
      final playerId = await _apiService.getCloudPlayerId() ?? 'test_player_123';
      
      // 测试批量更新玩家数据
      final testData = {
        'name': '测试玩家',
        'level': 10,
        'currentExp': 5000,
        'totalExp': 15000,
        'spiritStones': 1000,
        'currentHealth': 1000,
        'currentMana': 500,
        'cultivationPoints': 100,
        'power': 500,
        'equipment': [],
        'equipped': [null, null, null, null, null, null, null, null],
        'items': {'测试道具': 10},
        'learnedTechniques': [],
        'timestamp': DateTime.now().toIso8601String(),
      };
      
      final success = await _apiService.batchUpdatePlayer(playerId, testData);
      if (success) {
        _addLog('✅ 批量更新成功');
      } else {
        _addLog('❌ 批量更新失败');
      }

    } catch (e) {
      _addLog('❌ 批量更新测试失败: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _runAllTests() async {
    await _testConnection();
    await Future.delayed(const Duration(seconds: 1));
    await _testPlayerDataAPI();
    await Future.delayed(const Duration(seconds: 1));
    await _testTaskAPI();
    await Future.delayed(const Duration(seconds: 1));
    await _testAchievementAPI();
    await Future.delayed(const Duration(seconds: 1));
    await _testBatchUpdate();
    await Future.delayed(const Duration(seconds: 1));
    await _testSocketConnection();
    _addLog('');
    _addLog('🎉 所有测试完成！');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('云端同步测试'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          // 测试按钮区域
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[200],
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _testConnection,
                        icon: const Icon(Icons.wifi),
                        label: const Text('测试连接'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _testTaskAPI,
                        icon: const Icon(Icons.task),
                        label: const Text('测试任务'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _testAchievementAPI,
                        icon: const Icon(Icons.emoji_events),
                        label: const Text('测试成就'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _testPlayerDataAPI,
                        icon: const Icon(Icons.person),
                        label: const Text('测试玩家'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _testBatchUpdate,
                        icon: const Icon(Icons.upload),
                        label: const Text('批量更新'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _testSocketConnection,
                        icon: const Icon(Icons.wifi),
                        label: const Text('测试Socket'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyan,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _runAllTests,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('运行全部测试'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 日志显示区域
          Expanded(
            child: Container(
              color: Colors.black,
              padding: const EdgeInsets.all(16),
              child: _logs.isEmpty
                  ? const Center(
                      child: Text(
                        '点击上方按钮开始测试',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _logs.length,
                      itemBuilder: (context, index) {
                        final log = _logs[index];
                        Color textColor = Colors.white;
                        
                        if (log.contains('✅')) {
                          textColor = Colors.green;
                        } else if (log.contains('❌')) {
                          textColor = Colors.red;
                        } else if (log.contains('⚠️')) {
                          textColor = Colors.orange;
                        } else if (log.contains('🎉')) {
                          textColor = Colors.yellow;
                        }
                        
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            log,
                            style: TextStyle(
                              color: textColor,
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),

          // 加载指示器
          if (_isLoading)
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.blue[100],
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text('测试中...'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
