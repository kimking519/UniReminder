import 'dart:async';
import 'package:flutter/material.dart';
import '../models/alarm.dart';

/// 闹钟状态管理 Provider
class AlarmProvider extends ChangeNotifier {
  /// 闹钟列表
  List<Alarm> _alarms = [];
  List<Alarm> get alarms => List.unmodifiable(_alarms);
  
  /// 启用的闹钟
  List<Alarm> get enabledAlarms => _alarms.where((a) => a.enabled).toList();
  
  /// 后台检测定时器
  Timer? _checkTimer;
  
  /// 上次触发的分钟（防止同一分钟重复触发）
  int _lastTriggeredMinute = -1;

  /// 闹钟触发回调
  void Function(Alarm alarm)? onAlarmTriggered;

  /// 初始化：启动后台检测
  void init() {
    _checkTimer?.cancel();
    _checkTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      // 使用 microtask 延迟到下一帧执行，避免在构建过程中调用 notifyListeners
      Future.microtask(() => _checkAlarms());
    });
  }

  /// 检查闹钟
  void _checkAlarms() {
    final now = DateTime.now();
    final currentMinute = now.hour * 60 + now.minute;
    
    // 防止同一分钟重复触发
    if (currentMinute == _lastTriggeredMinute) return;
    
    for (final alarm in enabledAlarms) {
      if (alarm.matchesCurrentTime()) {
        _lastTriggeredMinute = currentMinute;
        onAlarmTriggered?.call(alarm);
        
        // 单次闹钟触发后禁用
        if (alarm.repeat == AlarmRepeat.once) {
          _disableAlarm(alarm.id);
        }
        break; // 一次只触发一个闹钟
      }
    }
  }

  /// 从列表加载闹钟
  void loadAlarms(List<Alarm> alarms) {
    _alarms = List.from(alarms);
    notifyListeners();
  }

  /// 添加闹钟
  void addAlarm(Alarm alarm) {
    _alarms.add(alarm);
    notifyListeners();
  }

  /// 更新闹钟
  void updateAlarm(Alarm alarm) {
    final index = _alarms.indexWhere((a) => a.id == alarm.id);
    if (index != -1) {
      _alarms[index] = alarm;
      notifyListeners();
    }
  }

  /// 删除闹钟
  void removeAlarm(String id) {
    _alarms.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  /// 切换闹钟启用状态
  void toggleAlarm(String id) {
    final index = _alarms.indexWhere((a) => a.id == id);
    if (index != -1) {
      _alarms[index] = _alarms[index].copyWith(
        enabled: !_alarms[index].enabled,
      );
      notifyListeners();
    }
  }

  /// 禁用闹钟（内部方法）
  void _disableAlarm(String id) {
    final index = _alarms.indexWhere((a) => a.id == id);
    if (index != -1) {
      _alarms[index] = _alarms[index].copyWith(enabled: false);
      notifyListeners();
    }
  }

  /// 获取闹钟
  Alarm? getAlarm(String id) {
    try {
      return _alarms.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  /// 转换为 JSON 列表
  List<Map<String, dynamic>> toJsonList() {
    return _alarms.map((a) => a.toJson()).toList();
  }

  /// 从 JSON 列表加载
  void fromJsonList(List<dynamic> jsonList) {
    _alarms = jsonList
        .map((json) => Alarm.fromJson(json as Map<String, dynamic>))
        .toList();
    notifyListeners();
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    super.dispose();
  }
}