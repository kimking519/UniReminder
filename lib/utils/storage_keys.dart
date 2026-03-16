/// 存储键常量定义
/// 统一管理所有 SharedPreferences 键名
class StorageKeys {
  StorageKeys._();

  // ==================== 设置相关 ====================
  static const String settings = 'settings';
  static const String workMinutes = 'setting_work_min';
  static const String breakMinutes = 'setting_break_min';
  static const String totalRounds = 'setting_rounds';
  static const String volume = 'setting_volume';
  static const String alwaysOnTop = 'setting_always_on_top';
  static const String launchAtStartup = 'setting_launch_startup';
  static const String snapThreshold = 'setting_snap_threshold';

  // ==================== 闹钟相关 ====================
  static const String alarmList = 'alarm_list_json';

  // ==================== 统计相关 ====================
  /// 获取指定日期的统计键
  static String statsKey(DateTime date) =>
      'stats_${date.year}_${date.month}_${date.day}';

  static const String streakDays = 'stats_streak';
  static const String lastActiveDate = 'stats_last_date';
  static const String longestSession = 'stats_longest_session';
  static const String totalFocusMinutes = 'stats_total_focus_minutes';
  static const String totalSessions = 'stats_total_sessions';

  // ==================== 窗口状态 ====================
  static const String windowPosition = 'window_position';
  static const String windowSize = 'window_size';
  static const String isMiniMode = 'window_mini_mode';

  // ==================== 快捷键相关 ====================
  static const String hotkeySummon = 'setting_hotkey_summon';
  static const String hotkeyStart = 'setting_hotkey_start';
  static const String hotkeyPause = 'setting_hotkey_pause';
  static const String hotkeySettings = 'setting_hotkey_settings';
  static const String hotkeyMinimize = 'setting_hotkey_minimize';

  // ==================== 其他 ====================
  static const String firstLaunch = 'first_launch';
  static const String lastVersion = 'last_version';
}