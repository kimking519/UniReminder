import 'package:flutter/material.dart';

/// 闹钟数据模型
class Alarm {
  /// 唯一标识符
  final String id;
  
  /// 显示标签
  String label;
  
  /// 触发时间
  TimeOfDay time;
  
  /// 重复模式
  AlarmRepeat repeat;
  
  /// 是否启用
  bool enabled;
  
  /// 音效文件名
  String soundName;
  
  /// 创建时间
  final DateTime createdAt;

  Alarm({
    required this.id,
    required this.label,
    required this.time,
    this.repeat = AlarmRepeat.once,
    this.enabled = true,
    this.soundName = 'alarm',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// 检查是否应该在今天触发
  bool shouldTriggerToday() {
    if (!enabled) return false;
    
    final now = DateTime.now();
    switch (repeat) {
      case AlarmRepeat.once:
        return true; // 单次闹钟
      case AlarmRepeat.daily:
        return true; // 每天触发
      case AlarmRepeat.weekdays:
        return now.weekday >= 1 && now.weekday <= 5; // 周一到周五
      case AlarmRepeat.weekends:
        return now.weekday == 6 || now.weekday == 7; // 周六周日
    }
  }

  /// 检查是否匹配当前时间（分钟级匹配）
  bool matchesCurrentTime() {
    if (!shouldTriggerToday()) return false;
    
    final now = TimeOfDay.now();
    return now.hour == time.hour && now.minute == time.minute;
  }

  /// 获取时间字符串
  String get timeString {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// 获取重复模式描述
  String get repeatDescription {
    switch (repeat) {
      case AlarmRepeat.once:
        return '单次';
      case AlarmRepeat.daily:
        return '每天';
      case AlarmRepeat.weekdays:
        return '工作日';
      case AlarmRepeat.weekends:
        return '周末';
    }
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'hour': time.hour,
      'minute': time.minute,
      'repeat': repeat.index,
      'enabled': enabled,
      'soundName': soundName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// 从 JSON 创建
  factory Alarm.fromJson(Map<String, dynamic> json) {
    return Alarm(
      id: json['id'] as String,
      label: json['label'] as String,
      time: TimeOfDay(
        hour: json['hour'] as int,
        minute: json['minute'] as int,
      ),
      repeat: AlarmRepeat.values[json['repeat'] as int? ?? 0],
      enabled: json['enabled'] as bool? ?? true,
      soundName: json['soundName'] as String? ?? 'alarm',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  /// 复制并修改
  Alarm copyWith({
    String? id,
    String? label,
    TimeOfDay? time,
    AlarmRepeat? repeat,
    bool? enabled,
    String? soundName,
    DateTime? createdAt,
  }) {
    return Alarm(
      id: id ?? this.id,
      label: label ?? this.label,
      time: time ?? this.time,
      repeat: repeat ?? this.repeat,
      enabled: enabled ?? this.enabled,
      soundName: soundName ?? this.soundName,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Alarm(id: $id, label: $label, time: $timeString, repeat: $repeatDescription, enabled: $enabled)';
  }
}

/// 闹钟重复模式
enum AlarmRepeat {
  once,      // 单次
  daily,     // 每天
  weekdays,  // 工作日
  weekends,  // 周末
}