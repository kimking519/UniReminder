import 'dart:async';
import 'package:flutter/material.dart';
import '../models/app_settings.dart';

/// 计时器状态枚举
enum TimerState {
  idle,     // 空闲
  focusing, // 专注中
  breaking, // 休息中
  paused,   // 暂停
  done,     // 完成
}

/// 计时器状态管理 Provider
/// 核心业务逻辑：番茄钟计时器
class TimerProvider extends ChangeNotifier {
  // ==================== 状态 ====================
  TimerState _state = TimerState.idle;
  TimerState get state => _state;

  // ==================== 配置（从设置同步） ====================
  int _workMinutes = 25;
  int _breakMinutes = 5;
  int _totalRounds = 4;
  int _longBreakMinutes = 15;
  int _longBreakAfter = 4;
  bool _infiniteLoop = false;

// ==================== 运行时状态 ====================
  int _currentRound = 1;
  int _remainingSeconds = 25 * 60; // 默认25分钟
  int _totalPhaseSeconds = 25 * 60; // 默认25分钟
  Timer? _ticker;
  String? _currentTask;

  // ==================== Getters ====================
  int get currentRound => _currentRound;
  int get remainingSeconds => _remainingSeconds;
  int get totalPhaseSeconds => _totalPhaseSeconds;
  String? get currentTask => _currentTask;
  
  /// 配置 Getters
  int get workMinutes => _workMinutes;
  int get breakMinutes => _breakMinutes;
  int get totalRounds => _totalRounds;
  int get longBreakMinutes => _longBreakMinutes;
  int get longBreakAfter => _longBreakAfter;
  bool get infiniteLoop => _infiniteLoop;
  
  /// 进度 (0.0 ~ 1.0)
  double get progress {
    if (_totalPhaseSeconds == 0) return 0;
    return 1.0 - (_remainingSeconds / _totalPhaseSeconds);
  }
  
  /// 剩余时间字符串 (MM:SS)
  String get remainingTimeString {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
  
  /// 状态标签文字
  String get stateLabel {
    switch (_state) {
      case TimerState.idle:
        return 'READY';
      case TimerState.focusing:
        return 'FOCUS';
      case TimerState.breaking:
        return 'BREAK';
      case TimerState.paused:
        return 'PAUSED';
      case TimerState.done:
        return 'DONE';
    }
  }
  
  /// 是否正在计时
  bool get isRunning => _state == TimerState.focusing || _state == TimerState.breaking;
  
  /// 是否暂停
  bool get isPaused => _state == TimerState.paused;
  
  /// 是否空闲/完成
  bool get isIdle => _state == TimerState.idle || _state == TimerState.done;
  
  /// 是否是最后一轮
  bool get isLastRound => _currentRound >= _totalRounds && !_infiniteLoop;
  
  /// 是否处于专注阶段
  bool get isFocusing => _state == TimerState.focusing;
  
  /// 是否处于休息阶段
  bool get isBreaking => _state == TimerState.breaking;

  // ==================== 公开方法 ====================
  
  /// 更新设置
  void updateSettings(AppSettings settings) {
    // 只在设置实际变化时更新
    bool hasChanged = false;

    if (_workMinutes != settings.workMinutes) {
      _workMinutes = settings.workMinutes;
      hasChanged = true;
    }
    if (_breakMinutes != settings.breakMinutes) {
      _breakMinutes = settings.breakMinutes;
      hasChanged = true;
    }
    if (_totalRounds != settings.totalRounds) {
      _totalRounds = settings.totalRounds;
      hasChanged = true;
    }
    if (_longBreakMinutes != settings.longBreakMinutes) {
      _longBreakMinutes = settings.longBreakMinutes;
      hasChanged = true;
    }
    if (_longBreakAfter != settings.longBreakAfter) {
      _longBreakAfter = settings.longBreakAfter;
      hasChanged = true;
    }
    if (_infiniteLoop != settings.infiniteLoop) {
      _infiniteLoop = settings.infiniteLoop;
      hasChanged = true;
    }

    // 如果空闲，更新初始时间
    if (_state == TimerState.idle) {
      final newRemaining = _workMinutes * 60;
      if (_remainingSeconds != newRemaining) {
        _remainingSeconds = newRemaining;
        _totalPhaseSeconds = newRemaining;
        hasChanged = true;
      }
    }

    if (hasChanged) {
      notifyListeners();
    }
  }

  /// 设置当前任务标签
  void setTask(String? task) {
    _currentTask = task;
    notifyListeners();
  }

  /// 开始计时
  void start() {
    if (_state == TimerState.done) {
      // 完成后重新开始
      _currentRound = 1;
    }
    
    if (_state == TimerState.idle || _state == TimerState.done) {
      // 从空闲/完成状态开始：进入专注
      _state = TimerState.focusing;
      _remainingSeconds = _workMinutes * 60;
      _totalPhaseSeconds = _remainingSeconds;
    } else if (_state == TimerState.paused) {
      // 从暂停恢复
      _state = _pausedFromState;
    }
    
    _startTicker();
    notifyListeners();
  }

  /// 暂停
  void pause() {
    if (!isRunning) return;
    
    _pausedFromState = _state;
    _state = TimerState.paused;
    _stopTicker();
    notifyListeners();
  }

  /// 切换暂停/继续
  void togglePause() {
    if (isRunning) {
      pause();
    } else if (isPaused) {
      start();
    }
  }

  /// 重置
  void reset() {
    _stopTicker();
    _state = TimerState.idle;
    _currentRound = 1;
    _remainingSeconds = _workMinutes * 60;
    _totalPhaseSeconds = _remainingSeconds;
    _currentTask = null;
    notifyListeners();
  }

  /// 跳过当前阶段
  void skip() {
    if (!isRunning && !isPaused) return;
    _stopTicker();
    _onPhaseEnd();
  }

  // ==================== 私有方法 ====================
  
  TimerState _pausedFromState = TimerState.idle;

  void _startTicker() {
    _stopTicker();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _tick();
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _tick() {
    if (_remainingSeconds > 0) {
      _remainingSeconds--;
      // 使用 microtask 延迟到下一帧执行，避免在构建过程中调用 notifyListeners
      Future.microtask(() => notifyListeners());

      // 最后10秒回调（用于滴答声）
      if (_remainingSeconds <= 10 && _remainingSeconds > 0) {
        onTickFinalSeconds?.call(_remainingSeconds);
      }
    } else {
      _onPhaseEnd();
    }
  }

  void _onPhaseEnd() {
    _stopTicker();
    
    if (_state == TimerState.focusing) {
      // 专注结束
      onWorkEnd?.call(_currentRound);
      
      // 判断是否需要长休息
      final shouldLongBreak = _currentRound % _longBreakAfter == 0;
      final breakTime = shouldLongBreak ? _longBreakMinutes : _breakMinutes;
      
      _state = TimerState.breaking;
      _remainingSeconds = breakTime * 60;
      _totalPhaseSeconds = _remainingSeconds;
      
      _startTicker();
    } else if (_state == TimerState.breaking) {
      // 休息结束
      onBreakEnd?.call();
      
      if (isLastRound) {
        // 最后一轮结束
        _state = TimerState.done;
        _currentRound = 1;
        _remainingSeconds = _workMinutes * 60;
        _totalPhaseSeconds = _remainingSeconds;
        onAllDone?.call();
      } else {
        // 进入下一轮
        _currentRound++;
        _state = TimerState.focusing;
        _remainingSeconds = _workMinutes * 60;
        _totalPhaseSeconds = _remainingSeconds;
        
        if (_infiniteLoop) {
          // 无限循环：重置轮次
          if (_currentRound > _totalRounds) {
            _currentRound = 1;
          }
        }
        
        _startTicker();
      }
    }
    
    notifyListeners();
  }

  // ==================== 回调（由外部服务监听） ====================
  
  /// 工作阶段结束回调
  void Function(int round)? onWorkEnd;
  
  /// 休息阶段结束回调
  void Function()? onBreakEnd;
  
  /// 所有轮次完成回调
  void Function()? onAllDone;
  
  /// 最后10秒每秒回调
  void Function(int seconds)? onTickFinalSeconds;

  // ==================== 生命周期 ====================
  
  @override
  void dispose() {
    _stopTicker();
    super.dispose();
  }
}