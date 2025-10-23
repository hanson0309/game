import 'package:flutter/material.dart';
import 'services/api_service.dart';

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

  Future<void> _runAllTests() async {
    await _testConnection();
    await Future.delayed(const Duration(seconds: 1));
    await _testTaskAPI();
    await Future.delayed(const Duration(seconds: 1));
    await _testAchievementAPI();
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
                        onPressed: _isLoading ? null : _runAllTests,
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('全部测试'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                        ),
                      ),
                    ),
                  ],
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
