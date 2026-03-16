/// 专注会话记录模型
/// 记录每次专注的详细信息，用于统计分析
class SessionRecord {
  /// 会话唯一ID
  final String id;
  
  /// 开始时间
  final DateTime startTime;
  
  /// 专注时长（分钟）
  final int durationMinutes;
  
  /// 是否完整完成（未中断）
  final bool completed;
  
  /// 绑定的任务标签
  final String? taskLabel;
  
  /// 会话类型：工作/休息
  final SessionType type;

  SessionRecord({
    required this.id,
    required this.startTime,
    required this.durationMinutes,
    required this.completed,
    this.taskLabel,
    this.type = SessionType.focus,
  });

  /// 结束时间（计算属性）
  DateTime get endTime => startTime.add(Duration(minutes: durationMinutes));

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'startTime': startTime.toIso8601String(),
      'durationMinutes': durationMinutes,
      'completed': completed,
      'taskLabel': taskLabel,
      'type': type.index,
    };
  }

  /// 从 JSON 创建
  factory SessionRecord.fromJson(Map<String, dynamic> json) {
    return SessionRecord(
      id: json['id'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      durationMinutes: json['durationMinutes'] as int,
      completed: json['completed'] as bool,
      taskLabel: json['taskLabel'] as String?,
      type: SessionType.values[json['type'] as int? ?? 0],
    );
  }

  @override
  String toString() {
    return 'SessionRecord(id: $id, startTime: $startTime, duration: ${durationMinutes}min, completed: $completed)';
  }
}

/// 会话类型枚举
enum SessionType {
  focus,  // 专注
  break_, // 休息
}