import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import '../models/guild.dart';

/// API 服务类
class ApiService {
  // 后端 API 地址
  // 开发环境：使用 localhost
  // static const String baseUrl = 'http://localhost:3000';

  // 生产环境：HTTP API 已迁移到 Vercel
  // 使用 git-main 分支的部署 URL（最新代码）
  static const String baseUrl =
      'https://xiuxian-git-main-hanson0309s-projects.vercel.app';

  // Socket.IO 仍使用 Render（免费服务可能会休眠）
  static const String socketUrl =
      'https://immortal-cultivation-game-zjwa.onrender.com';
  static const String chatBaseUrl = socketUrl;

  // 超时时间（秒）- Vercel 通常不需要等待唤醒
  static const int timeoutSeconds = 20;

  // 单例模式
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // 设备ID缓存
  String? _deviceId;

  /// 获取设备唯一ID
  Future<String> getDeviceId() async {
    if (_deviceId != null) return _deviceId!;

    final prefs = await SharedPreferences.getInstance();
    String? savedDeviceId = prefs.getString('device_id');

    if (savedDeviceId != null) {
      _deviceId = savedDeviceId;
      return savedDeviceId;
    }

    // 生成新的设备ID
    final deviceInfo = DeviceInfoPlugin();
    String deviceId;

    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceId = 'android_${androidInfo.id}';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceId = 'ios_${iosInfo.identifierForVendor}';
      } else if (Platform.isWindows) {
        final windowsInfo = await deviceInfo.windowsInfo;
        deviceId = 'windows_${windowsInfo.deviceId}';
      } else {
        deviceId = 'device_${DateTime.now().millisecondsSinceEpoch}';
      }
    } catch (e) {
      deviceId = 'device_${DateTime.now().millisecondsSinceEpoch}';
    }

    await prefs.setString('device_id', deviceId);
    _deviceId = deviceId;
    return deviceId;
  }

  /// 获取或创建云端玩家ID
  Future<String?> getCloudPlayerId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('cloud_player_id');
  }

  /// 保存云端玩家ID
  Future<void> saveCloudPlayerId(String playerId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cloud_player_id', playerId);
  }

  /// 检查服务器健康状态
  Future<bool> checkServerHealth() async {
    try {
      print('🏥 检查服务器健康状态...');
      print('🌐 服务器地址: $baseUrl');

      final response = await http
          .get(Uri.parse(baseUrl))
          .timeout(
            Duration(seconds: timeoutSeconds),
            onTimeout: () {
              print('❌ 服务器健康检查超时');
              print('💡 提示：服务器可能正在唤醒（首次连接需要 30-50 秒）');
              throw Exception('服务器连接超时');
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          print('✅ 服务器运行正常');
          print('📊 服务器信息: ${data['message']}');
          print('🔢 版本: ${data['version']}');
          return true;
        }
      }

      print('⚠️ 服务器响应异常: ${response.statusCode}');
      return false;
    } catch (e) {
      print('❌ 服务器健康检查失败: $e');
      return false;
    }
  }

  // ==================== 账号相关 API ====================

  /// 账号注册（包含角色创建）
  Future<Map<String, dynamic>?> registerAccount(
    String username,
    String password,
    String playerName,
  ) async {
    try {
      print('📝 开始账号注册...');
      print('👤 用户名: $username');
      print('🎮 角色名: $playerName');
      print('🌐 API地址: $baseUrl/api/account/register');

      final response = await http
          .post(
            Uri.parse('$baseUrl/api/account/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'password': password,
              'playerName': playerName,
            }),
          )
          .timeout(
            Duration(seconds: timeoutSeconds),
            onTimeout: () {
              print('❌ 请求超时：无法连接到服务器');
              print('💡 提示：如果是首次连接，服务器可能正在唤醒，请稍后重试');
              throw Exception('连接超时，服务器可能正在唤醒，请稍后重试');
            },
          );

      print('📡 响应状态码: ${response.statusCode}');
      print('📄 响应内容: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final playerId = data['player']['playerId'];
          await saveCloudPlayerId(playerId);
          print('✅ 注册成功: $playerId');
          return data;
        } else {
          print('❌ 注册失败: ${data['error'] ?? '未知错误'}');
          throw Exception(data['error'] ?? '注册失败');
        }
      } else if (response.statusCode == 409) {
        final data = jsonDecode(response.body);
        throw Exception(data['error'] ?? '用户名已存在');
      } else {
        print('❌ HTTP错误: ${response.statusCode}');
        throw Exception('注册失败');
      }
    } catch (e) {
      print('❌ 注册账号异常: $e');
      print('📍 错误类型: ${e.runtimeType}');
      rethrow;
    }
  }

  /// 账号登录
  Future<Map<String, dynamic>?> login(String username, String password) async {
    try {
      print('🔐 开始账号登录...');
      print('👤 用户名: $username');
      print('🌐 API地址: $baseUrl/api/account/login');

      final response = await http
          .post(
            Uri.parse('$baseUrl/api/account/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(
            Duration(seconds: timeoutSeconds),
            onTimeout: () {
              print('❌ 请求超时：无法连接到服务器');
              print('💡 提示：如果是首次连接，服务器可能正在唤醒，请稍后重试');
              throw Exception('连接超时，服务器可能正在唤醒，请稍后重试');
            },
          );

      print('📡 响应状态码: ${response.statusCode}');
      print('📄 响应内容: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final playerId = data['player']['playerId'];
          await saveCloudPlayerId(playerId);
          print('✅ 登录成功: $playerId');
          return data;
        } else {
          print('❌ 登录失败: ${data['error'] ?? '未知错误'}');
          throw Exception(data['error'] ?? '登录失败');
        }
      } else if (response.statusCode == 401) {
        final data = jsonDecode(response.body);
        throw Exception(data['error'] ?? '用户名或密码错误');
      } else {
        print('❌ HTTP错误: ${response.statusCode}');
        throw Exception('登录失败');
      }
    } catch (e) {
      print('❌ 登录异常: $e');
      print('📍 错误类型: ${e.runtimeType}');
      rethrow;
    }
  }

  // ==================== 玩家相关 API ====================

  /// 注册/登录玩家（旧版本，保留兼容性）
  Future<Map<String, dynamic>?> registerPlayer(String playerName) async {
    try {
      final deviceId = await getDeviceId();
      print('🔍 开始注册玩家...');
      print('📱 设备ID: $deviceId');
      print('👤 玩家名: $playerName');
      print('🌐 API地址: $baseUrl/api/player/register');

      final response = await http
          .post(
            Uri.parse('$baseUrl/api/player/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'name': playerName, 'deviceId': deviceId}),
          )
          .timeout(
            Duration(seconds: timeoutSeconds),
            onTimeout: () {
              print('❌ 请求超时：无法连接到服务器');
              print('💡 提示：如果是首次连接，服务器可能正在唤醒，请稍后重试');
              throw Exception('连接超时，服务器可能正在唤醒，请稍后重试');
            },
          );

      print('📡 响应状态码: ${response.statusCode}');
      print('📄 响应内容: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final playerId = data['player']['playerId'];
          await saveCloudPlayerId(playerId);
          print('✅ 注册成功: $playerId');
          return data;
        } else {
          print('❌ 注册失败: ${data['error'] ?? '未知错误'}');
        }
      } else {
        print('❌ HTTP错误: ${response.statusCode}');
      }
      return null;
    } catch (e) {
      print('❌ 注册玩家异常: $e');
      print('📍 错误类型: ${e.runtimeType}');
      rethrow;
    }
  }

  /// 获取玩家信息
  Future<Map<String, dynamic>?> getPlayerInfo(String playerId) async {
    try {
      print('📥 开始获取玩家完整信息: $playerId');
      final url = '$baseUrl/api/player/$playerId';
      print('🌐 请求URL: $url');

      final response = await http.get(Uri.parse(url));

      print('📡 响应状态码: ${response.statusCode}');
      print('📄 响应内容: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          print('✅ 成功获取玩家信息');
          return data['player'];
        } else {
          print('❌ API返回失败: ${data['error'] ?? '未知错误'}');
          return null;
        }
      } else {
        print('❌ HTTP错误: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ 获取玩家信息异常: $e');
      print('📍 错误类型: ${e.runtimeType}');
      return null;
    }
  }

  /// 更新玩家信息
  Future<bool> updatePlayerInfo(
    String playerId,
    Map<String, dynamic> updateData,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/player/$playerId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(updateData),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('更新玩家信息失败: $e');
      return false;
    }
  }

  /// 同步本地玩家数据到云端
  Future<bool> syncPlayerToCloud({
    required String playerName,
    required int level,
    required int power,
  }) async {
    try {
      String? playerId = await getCloudPlayerId();

      // 如果没有云端ID，先注册
      if (playerId == null) {
        final registerResult = await registerPlayer(playerName);
        if (registerResult == null) return false;
        playerId = registerResult['player']['playerId'];
      }

      // 更新玩家信息
      return await updatePlayerInfo(playerId!, {
        'name': playerName,
        'level': level,
        'power': power,
        'lastLoginAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('同步玩家数据失败: $e');
      return false;
    }
  }

  // ==================== 工会相关 API ====================

  /// 创建工会
  Future<Guild?> createGuild(String guildName) async {
    try {
      final playerId = await getCloudPlayerId();
      if (playerId == null) {
        print('未找到云端玩家ID，请先同步玩家数据');
        return null;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/api/guild/create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': guildName, 'leaderId': playerId}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return Guild.fromJson(data['guild']);
        } else {
          print('创建工会失败: ${data['error']}');
        }
      }
      return null;
    } catch (e) {
      print('创建工会失败: $e');
      return null;
    }
  }

  /// 搜索工会
  Future<List<Guild>> searchGuilds({
    String? keyword,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParams = {'page': page.toString(), 'limit': limit.toString()};
      if (keyword != null && keyword.isNotEmpty) {
        queryParams['keyword'] = keyword;
      }

      final uri = Uri.parse(
        '$baseUrl/api/guild/search',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final guilds = (data['guilds'] as List)
              .map((g) => Guild.fromJson(g))
              .toList();
          return guilds;
        }
      }
      return [];
    } catch (e) {
      print('搜索工会失败: $e');
      return [];
    }
  }

  /// 获取工会详情
  Future<Guild?> getGuildInfo(String guildId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/guild/$guildId'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return Guild.fromJson(data['guild']);
        }
      }
      return null;
    } catch (e) {
      print('获取工会信息失败: $e');
      return null;
    }
  }

  /// 加入工会
  Future<bool> joinGuild(String guildId) async {
    try {
      final playerId = await getCloudPlayerId();
      if (playerId == null) {
        print('未找到云端玩家ID，请先同步玩家数据');
        return false;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/api/guild/$guildId/join'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'playerId': playerId}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return true;
        } else {
          print('加入工会失败: ${data['error']}');
        }
      }
      return false;
    } catch (e) {
      print('加入工会失败: $e');
      return false;
    }
  }

  /// 获取玩家的工会信息
  Future<Guild?> getMyGuild() async {
    try {
      final playerId = await getCloudPlayerId();
      if (playerId == null) return null;

      final playerInfo = await getPlayerInfo(playerId);
      if (playerInfo == null) return null;

      final guildId = playerInfo['guildId'];
      if (guildId == null) return null;

      return await getGuildInfo(guildId);
    } catch (e) {
      print('获取我的工会失败: $e');
      return null;
    }
  }

  /// 测试连接
  Future<bool> testConnection() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/'));
      return response.statusCode == 200;
    } catch (e) {
      print('连接测试失败: $e');
      return false;
    }
  }

  // ==================== 工会聊天 API ====================

  /// 发送聊天消息
  Future<Map<String, dynamic>?> sendChatMessage(
    String guildId,
    String message,
  ) async {
    try {
      final playerId = await getCloudPlayerId();
      final playerName = await getPlayerName();

      if (playerId == null || playerName == null) return null;

      final response = await http
          .post(
            Uri.parse('$chatBaseUrl/api/guild/$guildId/chat/send'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'playerId': playerId,
              'playerName': playerName,
              'message': message,
            }),
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          if (data['messageData'] != null) {
            return Map<String, dynamic>.from(data['messageData']);
          }
          return {'_refreshAfterSend': true};
        }
      }
      debugPrint('发送聊天HTTP失败: ${response.statusCode} ${response.body}');
      return null;
    } catch (e) {
      print('发送消息失败: $e');
      return null;
    }
  }

  /// 获取聊天记录
  Future<List<Map<String, dynamic>>> getChatMessages(
    String guildId, {
    int limit = 50,
  }) async {
    try {
      final uri = Uri.parse(
        '$chatBaseUrl/api/guild/$guildId/chat/messages',
      ).replace(queryParameters: {'limit': limit.toString()});

      final response = await http
          .get(uri)
          .timeout(Duration(seconds: timeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return List<Map<String, dynamic>>.from(data['messages']);
        }
      }
      return [];
    } catch (e) {
      print('获取聊天记录失败: $e');
      return [];
    }
  }

  /// 获取玩家名字
  Future<String?> getPlayerName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('player_name');
    } catch (e) {
      print('获取玩家名字失败: $e');
      return null;
    }
  }

  // ==================== 工会管理 API ====================

  /// 踢出成员
  Future<bool> kickMember(String guildId, String targetPlayerId) async {
    try {
      final playerId = await getCloudPlayerId();
      if (playerId == null) return false;

      final response = await http.post(
        Uri.parse('$baseUrl/api/guild/$guildId/kick'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'leaderId': playerId,
          'targetPlayerId': targetPlayerId,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('踢出成员失败: $e');
      return false;
    }
  }

  /// 任命长老
  Future<bool> promoteMember(String guildId, String targetPlayerId) async {
    try {
      final playerId = await getCloudPlayerId();
      if (playerId == null) return false;

      final response = await http.post(
        Uri.parse('$baseUrl/api/guild/$guildId/promote'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'leaderId': playerId,
          'targetPlayerId': targetPlayerId,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('任命长老失败: $e');
      return false;
    }
  }

  /// 撤销长老
  Future<bool> demoteMember(String guildId, String targetPlayerId) async {
    try {
      final playerId = await getCloudPlayerId();
      if (playerId == null) return false;

      final response = await http.post(
        Uri.parse('$baseUrl/api/guild/$guildId/demote'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'leaderId': playerId,
          'targetPlayerId': targetPlayerId,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('撤销长老失败: $e');
      return false;
    }
  }

  /// 转让会长
  Future<bool> transferLeader(String guildId, String targetPlayerId) async {
    try {
      final playerId = await getCloudPlayerId();
      if (playerId == null) return false;

      final response = await http
          .post(
            Uri.parse('$baseUrl/api/guild/$guildId/transfer-leader'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'leaderId': playerId,
              'targetPlayerId': targetPlayerId,
            }),
          )
          .timeout(
            Duration(seconds: timeoutSeconds),
            onTimeout: () {
              print('Transfer leader request timed out');
              throw Exception('Transfer leader timeout');
            },
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('Transfer leader failed: $e');
      return false;
    }
  }

  Future<bool> updateAnnouncement(String guildId, String announcement) async {
    try {
      final playerId = await getCloudPlayerId();
      if (playerId == null) return false;

      final response = await http.put(
        Uri.parse('$baseUrl/api/guild/$guildId/announcement'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'playerId': playerId, 'announcement': announcement}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('修改公告失败: $e');
      return false;
    }
  }

  /// 退出工会
  Future<bool> leaveGuild(String guildId) async {
    try {
      final playerId = await getCloudPlayerId();
      if (playerId == null) return false;

      final response = await http.post(
        Uri.parse('$baseUrl/api/guild/$guildId/leave'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'playerId': playerId}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('退出工会失败: $e');
      return false;
    }
  }

  // ==================== 工会仓库 API ====================

  /// 捐献灵石
  Future<Map<String, dynamic>?> donateToGuild(
    String guildId,
    int amount,
  ) async {
    try {
      final playerId = await getCloudPlayerId();
      if (playerId == null) return null;

      final response = await http.post(
        Uri.parse('$baseUrl/api/guild/$guildId/donate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'playerId': playerId, 'amount': amount}),
      );

      print('捐献响应: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return {
            'contribution': data['contribution'] ?? amount,
            'message': data['message'] ?? '捐献成功',
          };
        }
      }
      return null;
    } catch (e) {
      print('捐献失败: $e');
      return null;
    }
  }

  /// 获取工会仓库
  Future<Map<String, dynamic>?> getGuildTreasury(String guildId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/guild/$guildId/treasury'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return data['treasury'];
        }
      }
      return null;
    } catch (e) {
      print('获取工会仓库失败: $e');
      return null;
    }
  }

  // ==================== 排行榜 API ====================

  /// 获取工会排行榜
  Future<List<Map<String, dynamic>>> getGuildRanking({
    String type = 'power',
    int limit = 50,
  }) async {
    try {
      final uri = Uri.parse(
        '$baseUrl/api/guild/ranking',
      ).replace(queryParameters: {'type': type, 'limit': limit.toString()});

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['guilds'] != null) {
          return List<Map<String, dynamic>>.from(data['guilds']);
        }
      }
      return [];
    } catch (e) {
      print('获取排行榜失败: $e');
      return [];
    }
  }

  /// 获取工会成员贡献度排行
  Future<List<Map<String, dynamic>>> getContributionRanking(
    String guildId,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/guild/$guildId/contribution-ranking'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] && data['ranking'] != null) {
          return List<Map<String, dynamic>>.from(data['ranking']);
        }
      }
      return [];
    } catch (e) {
      print('获取贡献度排行失败: $e');
      return [];
    }
  }

  // ==================== 任务系统 API ====================

  /// 获取玩家所有任务
  Future<Map<String, dynamic>?> getPlayerTasks(String playerId) async {
    try {
      print('📋 获取玩家任务: $playerId');
      final response = await http.get(
        Uri.parse('$baseUrl/api/tasks/$playerId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          print('✅ 任务数据获取成功');
          return data['data'];
        }
      }
      print('⚠️ 任务数据为空，返回默认值');
      return null;
    } catch (e) {
      print('❌ 获取任务失败: $e');
      return null;
    }
  }

  /// 更新任务进度
  Future<bool> updateTaskProgress(
    String playerId,
    List<Map<String, dynamic>> tasks,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/tasks/$playerId/progress'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'tasks': tasks}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('❌ 更新任务进度失败: $e');
      return false;
    }
  }

  /// 领取任务奖励
  Future<bool> claimTaskReward(String playerId, String taskId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/tasks/$playerId/claim'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'taskId': taskId}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('❌ 领取任务奖励失败: $e');
      return false;
    }
  }

  // ==================== 成就系统 API ====================

  /// 获取玩家所有成就
  Future<Map<String, dynamic>?> getPlayerAchievements(String playerId) async {
    try {
      print('🏆 获取玩家成就: $playerId');
      final response = await http.get(
        Uri.parse('$baseUrl/api/achievements/$playerId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          print('✅ 成就数据获取成功');
          return data['data'];
        }
      }
      print('⚠️ 成就数据为空，返回默认值');
      return null;
    } catch (e) {
      print('❌ 获取成就失败: $e');
      return null;
    }
  }

  /// 更新成就进度
  Future<bool> updateAchievementProgress(
    String playerId,
    List<Map<String, dynamic>> achievements,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/achievements/$playerId/progress'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'achievements': achievements}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('❌ 更新成就进度失败: $e');
      return false;
    }
  }

  /// 领取成就奖励
  Future<bool> claimAchievementReward(
    String playerId,
    String achievementId,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/achievements/$playerId/claim'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'achievementId': achievementId}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('❌ 领取成就奖励失败: $e');
      return false;
    }
  }

  // ==================== 批量更新 API ====================

  /// 批量更新玩家数据
  Future<bool> batchUpdatePlayer(
    String playerId,
    Map<String, dynamic> updates,
  ) async {
    try {
      print('📦 批量更新玩家数据: $playerId');
      print('   更新字段: ${updates.keys.join(", ")}');

      // 详细显示装备和道具数据
      if (updates.containsKey('equipment')) {
        final equipment = updates['equipment'] as List;
        print('   📦 装备背包: ${equipment.length} 件');
      }
      if (updates.containsKey('equipped')) {
        final equipped = updates['equipped'] as List;
        final count = equipped.where((e) => e != null).length;
        print('   ⚔️ 装备栏: $count 件');
      }
      if (updates.containsKey('items')) {
        final items = updates['items'] as Map;
        print('   💊 道具背包: ${items.length} 种');
        items.forEach((key, value) {
          print('      - $key: $value 个');
        });
      }
      if (updates.containsKey('materials')) {
        final materials = updates['materials'] as Map;
        print('   💎 材料背包: ${materials.length} 种');
        materials.forEach((key, value) {
          print('      - $key: $value 个');
        });
      }
      if (updates.containsKey('learnedTechniques')) {
        final techniques = updates['learnedTechniques'] as List;
        print('   📚 功法: ${techniques.length} 个');
        if (techniques.isNotEmpty) {
          for (var tech in techniques) {
            print('      - ${tech['techniqueId']}: 等级 ${tech['level']}');
          }
        }
      }

      final response = await http.post(
        Uri.parse('$baseUrl/api/player/$playerId/batch-update'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(updates),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          print('✅ 批量更新成功');
          return true;
        }
      }
      print('⚠️ 批量更新失败: ${response.statusCode}');
      print('   响应: ${response.body}');
      return false;
    } catch (e) {
      print('❌ 批量更新异常: $e');
      return false;
    }
  }
}
