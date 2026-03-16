import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// 本地存储服务
/// 封装 SharedPreferences，统一管理所有持久化数据
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  // ==================== 存储键 ====================
  static const String _keySettings = 'settings';
  static const String _keyAlarms = 'alarms';
  static const String _keyDailyStats = 'daily_stats';
  static const String _keyStreakDays = 'streak_days';
  static const String _keyLastActiveDate = 'last_active_date';
  static const String _keyLongestSession = 'longest_session';
  static const String _keyTotalFocusMinutes = 'total_focus_minutes';
  static const String _keyTotalSessions = 'total_sessions';
  static const String _keyWindowPosition = 'window_position';
  static const String _keyFirstLaunch = 'first_launch';

  /// 初始化
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// 确保 SharedPreferences 已初始化
  SharedPreferences get _prefsChecked {
    if (_prefs == null) {
      throw StateError('StorageService not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // ==================== 设置 ====================

  /// 保存设置
  Future<bool> saveSettings(Map<String, dynamic> settings) async {
    final json = jsonEncode(settings);
    return _prefsChecked.setString(_keySettings, json);
  }

  /// 加载设置
  Map<String, dynamic>? loadSettings() {
    final json = _prefsChecked.getString(_keySettings);
    if (json == null) return null;
    try {
      return jsonDecode(json) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // ==================== 闹钟 ====================

  /// 保存闹钟列表
  Future<bool> saveAlarms(List<Map<String, dynamic>> alarms) async {
    final json = jsonEncode(alarms);
    return _prefsChecked.setString(_keyAlarms, json);
  }

  /// 加载闹钟列表
  List<Map<String, dynamic>>? loadAlarms() {
    final json = _prefsChecked.getString(_keyAlarms);
    if (json == null) return null;
    try {
      final list = jsonDecode(json) as List;
      return list.cast<Map<String, dynamic>>();
    } catch (_) {
      return null;
    }
  }

  // ==================== 统计 ====================

  /// 保存每日统计
  Future<bool> saveDailyStats(Map<String, dynamic> stats) async {
    final json = jsonEncode(stats);
    return _prefsChecked.setString(_keyDailyStats, json);
  }

  /// 加载每日统计
  Map<String, dynamic>? loadDailyStats() {
    final json = _prefsChecked.getString(_keyDailyStats);
    if (json == null) return null;
    try {
      return jsonDecode(json) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// 保存连续天数
  Future<bool> saveStreakDays(int days) async {
    return _prefsChecked.setInt(_keyStreakDays, days);
  }

  /// 加载连续天数
  int loadStreakDays() {
    return _prefsChecked.getInt(_keyStreakDays) ?? 0;
  }

  /// 保存最后活跃日期
  Future<bool> saveLastActiveDate(String date) async {
    return _prefsChecked.setString(_keyLastActiveDate, date);
  }

  /// 加载最后活跃日期
  String? loadLastActiveDate() {
    return _prefsChecked.getString(_keyLastActiveDate);
  }

  /// 保存最长单次专注
  Future<bool> saveLongestSession(int minutes) async {
    return _prefsChecked.setInt(_keyLongestSession, minutes);
  }

  /// 加载最长单次专注
  int loadLongestSession() {
    return _prefsChecked.getInt(_keyLongestSession) ?? 0;
  }

  /// 保存总专注时长
  Future<bool> saveTotalFocusMinutes(int minutes) async {
    return _prefsChecked.setInt(_keyTotalFocusMinutes, minutes);
  }

  /// 加载总专注时长
  int loadTotalFocusMinutes() {
    return _prefsChecked.getInt(_keyTotalFocusMinutes) ?? 0;
  }

  /// 保存总会话数
  Future<bool> saveTotalSessions(int count) async {
    return _prefsChecked.setInt(_keyTotalSessions, count);
  }

  /// 加载总会话数
  int loadTotalSessions() {
    return _prefsChecked.getInt(_keyTotalSessions) ?? 0;
  }

  // ==================== 窗口状态 ====================

  /// 保存窗口位置
  Future<bool> saveWindowPosition(double x, double y) async {
    return _prefsChecked.setString(
      _keyWindowPosition,
      '$x,$y',
    );
  }

  /// 加载窗口位置
  (double, double)? loadWindowPosition() {
    final value = _prefsChecked.getString(_keyWindowPosition);
    if (value == null) return null;
    try {
      final parts = value.split(',');
      return (double.parse(parts[0]), double.parse(parts[1]));
    } catch (_) {
      return null;
    }
  }

  // ==================== 其他 ====================

  /// 是否首次启动
  bool isFirstLaunch() {
    return _prefsChecked.getBool(_keyFirstLaunch) ?? true;
  }

  /// 标记非首次启动
  Future<bool> markLaunched() async {
    return _prefsChecked.setBool(_keyFirstLaunch, false);
  }

  /// 清除所有数据
  Future<bool> clearAll() async {
    return _prefsChecked.clear();
  }

  // ==================== 文件选择器路径 ====================
  
  static const String _keyLastAudioPath = 'last_audio_path';

  /// 保存上次音频选择路径
  Future<bool> saveLastAudioPath(String? path) async {
    if (path == null || path.isEmpty) {
      return _prefsChecked.remove(_keyLastAudioPath);
    }
    return _prefsChecked.setString(_keyLastAudioPath, path);
  }

  /// 加载上次音频选择路径
  String? loadLastAudioPath() {
    return _prefsChecked.getString(_keyLastAudioPath);
  }
}