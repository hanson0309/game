/// 调试配置
class DebugConfig {
  // 全局日志开关（设为false可禁用所有非错误日志）
  static const bool enableAllLogs = false;

  // 只显示错误日志
  static void logError(String message) {
    print('❌ $message');
  }

  // 只在启用日志时显示
  static void log(String message) {
    if (enableAllLogs) {
      print(message);
    }
  }
}
