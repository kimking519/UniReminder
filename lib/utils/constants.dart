/// 应用常量定义
class AppConstants {
  AppConstants._();

  // ==================== 应用信息 ====================
  static const String appName = 'FocusClock';
  static const String appVersion = '1.0.0';
  static const String appAuthor = 'FocusClock Team';
  
  // ==================== 窗口尺寸 ====================
  static const double defaultWidth = 400;
  static const double defaultHeight = 560;
  static const double minWidth = 360;
  static const double minHeight = 480;
  static const double miniWidth = 280;
  static const double miniHeight = 160;
  
  // ==================== 计时器默认值 ====================
  static const int defaultWorkMinutes = 25;
  static const int defaultBreakMinutes = 5;
  static const int defaultTotalRounds = 4;
  static const int defaultLongBreakMinutes = 15;
  static const int defaultLongBreakAfter = 4;
  
  // ==================== 动画时长 ====================
  static const Duration shortAnimation = Duration(milliseconds: 150);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // ==================== 其他 ====================
  static const int snapThreshold = 30;
  static const int tickSoundThreshold = 10; // 最后10秒滴答声
  static const int alarmCheckInterval = 30; // 闹钟检测间隔（秒）
}