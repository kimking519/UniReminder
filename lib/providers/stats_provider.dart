import 'package:flutter/material.dart';
import '../models/session_record.dart';
import '../models/daily_stats.dart';
import '../models/app_settings.dart';

/// 统计数据状态管理 Provider
class StatsProvider extends ChangeNotifier {
  /// 每日统计数据（按日期键）
  Map<String, DailyStats> _dailyStatsMap = {};
  
  /// 连续打卡天数
  int _streakDays = 0;
  
  /// 最后活跃日期
  DateTime? _lastActiveDate;
  
  /// 最长单次专注（分钟）
  int _longestSession = 0;
  
  /// 总专注时长（分钟）
  int _totalFocusMinutes = 0;
  
  /// 总完成会话数
  int _totalSessions = 0;

  // ==================== Getters ====================
  
  int get streakDays => _streakDays;
  int get longestSession => _longestSession;
  int get totalFocusMinutes => _totalFocusMinutes;
  int get totalSessions => _totalSessions;
  
  /// 今日统计
  DailyStats get todayStats {
    final today = _getDateString(DateTime.now());
    return _dailyStatsMap[today] ?? DailyStats(date: DateTime.now());
  }
  
  /// 本周统计
  DailyStats get thisWeekStats {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    
    int totalMinutes = 0;
    int totalSessions = 0;
    
    for (int i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      final stats = _dailyStatsMap[_getDateString(date)];
      if (stats != null) {
        totalMinutes += stats.totalFocusMinutes;
        totalSessions += stats.completedSessions;
      }
    }
    
    return DailyStats(
      date: weekStart,
      totalFocusMinutes: totalMinutes,
      completedSessions: totalSessions,
    );
  }
  
  /// 过去7天数据（用于热力图）
  List<DailyStats> get last7Days {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final date = now.subtract(Duration(days: 6 - i));
      return _dailyStatsMap[_getDateString(date)] ?? DailyStats(date: date);
    });
  }
  
  /// 全局统计
  GlobalStats get globalStats => GlobalStats(
    totalFocusMinutes: _totalFocusMinutes,
    totalSessions: _totalSessions,
    streakDays: _streakDays,
    longestSession: _longestSession,
    activeDays: _dailyStatsMap.length,
  );

  // ==================== 公开方法 ====================
  
  /// 记录完成的专注会话
  void recordFocusSession(SessionRecord record) {
    final dateKey = _getDateString(record.startTime);
    
    // 更新每日统计
    final dailyStats = _dailyStatsMap[dateKey] ?? DailyStats(date: record.startTime);
    dailyStats.addFocusSession(
      record.durationMinutes,
      record.completed,
      record.taskLabel,
    );
    _dailyStatsMap[dateKey] = dailyStats;
    
    // 更新全局统计
    _totalFocusMinutes += record.durationMinutes;
    if (record.completed) {
      _totalSessions++;
    }
    
    // 更新最长单次
    if (record.durationMinutes > _longestSession) {
      _longestSession = record.durationMinutes;
    }
    
    // 更新连续天数
    _updateStreak();
    
    notifyListeners();
  }
  
  /// 记录休息会话
  void recordBreakSession(DateTime startTime, int minutes) {
    final dateKey = _getDateString(startTime);
    final dailyStats = _dailyStatsMap[dateKey] ?? DailyStats(date: startTime);
    dailyStats.addBreakSession(minutes);
    _dailyStatsMap[dateKey] = dailyStats;
    notifyListeners();
  }
  
  /// 加载统计数据
  void loadStats({
    required Map<String, DailyStats> dailyStatsMap,
    required int streakDays,
    required DateTime? lastActiveDate,
    required int longestSession,
    required int totalFocusMinutes,
    required int totalSessions,
  }) {
    _dailyStatsMap = dailyStatsMap;
    _streakDays = streakDays;
    _lastActiveDate = lastActiveDate;
    _longestSession = longestSession;
    _totalFocusMinutes = totalFocusMinutes;
    _totalSessions = totalSessions;
    notifyListeners();
  }
  
  /// 获取指定日期的统计
  DailyStats? getStatsForDate(DateTime date) {
    return _dailyStatsMap[_getDateString(date)];
  }
  
  /// 获取所有每日统计（用于持久化）
  Map<String, Map<String, dynamic>> getDailyStatsForStorage() {
    return _dailyStatsMap.map((key, stats) => MapEntry(key, stats.toJson()));
  }
  
  /// 从存储加载每日统计
  void loadDailyStatsFromStorage(Map<String, dynamic> data) {
    _dailyStatsMap = data.map((key, value) {
      return MapEntry(key, DailyStats.fromJson(value as Map<String, dynamic>));
    });
    notifyListeners();
  }

  // ==================== 私有方法 ====================
  
  String _getDateString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
  
  void _updateStreak() {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    
    if (_lastActiveDate == null) {
      // 首次使用
      _streakDays = 1;
      _lastActiveDate = todayDate;
      return;
    }
    
    final lastDate = DateTime(
      _lastActiveDate!.year,
      _lastActiveDate!.month,
      _lastActiveDate!.day,
    );
    
    final diff = todayDate.difference(lastDate).inDays;
    
    if (diff == 0) {
      // 同一天，不增加
      return;
    } else if (diff == 1) {
      // 连续天
      _streakDays++;
    } else {
      // 断了
      _streakDays = 1;
    }
    
    _lastActiveDate = todayDate;
  }
}