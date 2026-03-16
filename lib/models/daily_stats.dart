/// 每日统计模型
/// 记录每天的专注数据
class DailyStats {
  /// 日期（仅日期部分）
  final DateTime date;
  
  /// 总专注时长（分钟）
  int totalFocusMinutes;
  
  /// 完成的专注块数量
  int completedSessions;
  
  /// 中断的专注块数量
  int interruptedSessions;
  
  /// 总休息时长（分钟）
  int totalBreakMinutes;
  
  /// 任务标签统计
  Map<String, int> taskDistribution;

  DailyStats({
    required this.date,
    this.totalFocusMinutes = 0,
    this.completedSessions = 0,
    this.interruptedSessions = 0,
    this.totalBreakMinutes = 0,
    Map<String, int>? taskDistribution,
  }) : taskDistribution = taskDistribution ?? {};

  /// 专注时长格式化字符串
  String get focusTimeString {
    final hours = totalFocusMinutes ~/ 60;
    final minutes = totalFocusMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  /// 完成率
  double get completionRate {
    final total = completedSessions + interruptedSessions;
    if (total == 0) return 0;
    return completedSessions / total;
  }

  /// 添加专注记录
  void addFocusSession(int minutes, bool completed, String? taskLabel) {
    totalFocusMinutes += minutes;
    if (completed) {
      completedSessions++;
    } else {
      interruptedSessions++;
    }
    if (taskLabel != null && taskLabel.isNotEmpty) {
      taskDistribution[taskLabel] = (taskDistribution[taskLabel] ?? 0) + minutes;
    }
  }

  /// 添加休息记录
  void addBreakSession(int minutes) {
    totalBreakMinutes += minutes;
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String().split('T')[0],
      'totalFocusMinutes': totalFocusMinutes,
      'completedSessions': completedSessions,
      'interruptedSessions': interruptedSessions,
      'totalBreakMinutes': totalBreakMinutes,
      'taskDistribution': taskDistribution,
    };
  }

  /// 从 JSON 创建
  factory DailyStats.fromJson(Map<String, dynamic> json) {
    return DailyStats(
      date: DateTime.parse(json['date'] as String),
      totalFocusMinutes: json['totalFocusMinutes'] as int? ?? 0,
      completedSessions: json['completedSessions'] as int? ?? 0,
      interruptedSessions: json['interruptedSessions'] as int? ?? 0,
      totalBreakMinutes: json['totalBreakMinutes'] as int? ?? 0,
      taskDistribution: Map<String, int>.from(
        json['taskDistribution'] as Map? ?? {},
      ),
    );
  }

  @override
  String toString() {
    return 'DailyStats(date: $date, focus: ${focusTimeString}, sessions: $completedSessions)';
  }
}

/// 全局统计聚合
class GlobalStats {
  /// 总专注时长（分钟）
  final int totalFocusMinutes;
  
  /// 总完成会话数
  final int totalSessions;
  
  /// 连续打卡天数
  final int streakDays;
  
  /// 最长单次专注（分钟）
  final int longestSession;
  
  /// 总使用天数
  final int activeDays;

  GlobalStats({
    this.totalFocusMinutes = 0,
    this.totalSessions = 0,
    this.streakDays = 0,
    this.longestSession = 0,
    this.activeDays = 0,
  });

  /// 格式化总时长
  String get totalFocusString {
    final hours = totalFocusMinutes ~/ 60;
    final minutes = totalFocusMinutes % 60;
    return '${hours}h ${minutes}m';
  }

  /// 平均每日专注时长
  double get averageDailyMinutes {
    if (activeDays == 0) return 0;
    return totalFocusMinutes / activeDays;
  }
}