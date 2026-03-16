import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import '../providers/timer_provider.dart';
import '../providers/stats_provider.dart';
import '../providers/settings_provider.dart';
import '../models/session_record.dart';
import '../widgets/title_bar.dart';
import '../widgets/ring_progress.dart';
import '../widgets/clock_display.dart';
import '../widgets/control_buttons.dart';
import '../widgets/particle_background.dart';
import '../widgets/scanline_overlay.dart';
import '../widgets/floating_ball.dart';
import '../services/window_service.dart';
import '../services/audio_service.dart';
import '../services/hotkey_service.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

/// 主界面 - 完整集成版本
class MainScreen extends StatefulWidget {
  final VoidCallback? onOpenStats;
  final VoidCallback? onOpenAlarm;
  final VoidCallback? onOpenSettings;

  const MainScreen({
    super.key,
    this.onOpenStats,
    this.onOpenAlarm,
    this.onOpenSettings,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  final WindowService _windowService = WindowService();
  final TextEditingController _taskController = TextEditingController();
  final FocusNode _taskFocusNode = FocusNode();
  
  /// Glitch 动画控制器
  late AnimationController _glitchController;
  bool _showGlitch = false;

  /// 状态切换时间戳（用于 Glitch 触发）
  TimerState? _lastTimerState;

  /// 是否显示浮动球模式
  bool _showFloatingBall = false;

  /// 是否已设置监听器
  bool _hasSetListeners = false;

  @override
  void initState() {
    super.initState();
    _glitchController = AnimationController(
      duration: const Duration(milliseconds: 50),
      vsync: this,
    );
    
    // 延迟初始化服务集成
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setupServiceIntegrations();
    });
  }

  /// 设置服务集成（音效、通知、统计）
  void _setupServiceIntegrations() {
    final statsProvider = context.read<StatsProvider>();
    final settingsProvider = context.read<SettingsProvider>();
    final timerProvider = context.read<TimerProvider>();

    // 监听 TimerProvider 状态变化触发 Glitch
    if (!_hasSetListeners) {
      _hasSetListeners = true;
      timerProvider.addListener(_onTimerStateChanged);
      // 初始化 _lastTimerState
      _lastTimerState = timerProvider.state;
    }

    // 设置回调：工作结束
    timerProvider.onWorkEnd = (round) {
      // 播放音效
      AudioService().playWorkEnd();

      // 发送通知
      NotificationService().showWorkEndNotice(round);

      // 更新托盘状态
      _updateTrayStatus();
    };

    // 设置回调：休息结束
    timerProvider.onBreakEnd = () {
      AudioService().playBreakEnd();
      NotificationService().showBreakEndNotice();
      _updateTrayStatus();
    };

    // 设置回调：全部完成
    timerProvider.onAllDone = () {
      AudioService().playDone();
      NotificationService().showAllDoneNotice();

      // 记录完成
      _recordSessionCompleted(timerProvider, statsProvider);
    };

    // 设置回调：最后10秒滴答声
    timerProvider.onTickFinalSeconds = (seconds) {
      if (settingsProvider.settings.tickSound) {
        AudioService().playTick();
      }
    };
  }

  /// TimerProvider 状态变化监听器
  void _onTimerStateChanged() {
    if (!mounted) return;
    final timer = context.read<TimerProvider>();
    if (_lastTimerState != null && _lastTimerState != timer.state) {
      // 延迟到下一帧执行，避免在构建过程中调用 setState
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _triggerGlitch();
        }
      });
    }
    _lastTimerState = timer.state;
  }

  /// 触发 Glitch 动画
  void _triggerGlitch() {
    if (!mounted) return;
    setState(() => _showGlitch = true);
    
    // 2秒后关闭 Glitch
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _showGlitch = false);
      }
    });
  }

  /// 记录完成的专注会话
  void _recordSessionCompleted(TimerProvider timer, StatsProvider stats) {
    final record = SessionRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startTime: DateTime.now().subtract(Duration(minutes: timer.workMinutes)),
      durationMinutes: timer.workMinutes,
      completed: true,
      taskLabel: timer.currentTask,
      type: SessionType.focus,
    );
    
    stats.recordFocusSession(record);
    
    // 持久化统计
    _saveStats(stats);
  }

  /// 保存统计数据
  void _saveStats(StatsProvider stats) {
    StorageService().saveDailyStats(stats.getDailyStatsForStorage());
    StorageService().saveStreakDays(stats.streakDays);
    if (stats.globalStats.activeDays > 0) {
      StorageService().saveLastActiveDate(
        DateTime.now().toIso8601String().split('T')[0]
      );
    }
    StorageService().saveLongestSession(stats.longestSession);
    StorageService().saveTotalFocusMinutes(stats.totalFocusMinutes);
    StorageService().saveTotalSessions(stats.totalSessions);
  }

  /// 更新托盘状态
  void _updateTrayStatus() {
    final timer = context.read<TimerProvider>();
    // TrayService().updateStatus(
    //   state: timer.stateLabel,
    //   time: timer.remainingTimeString,
    //   isRunning: timer.isRunning,
    //   isPaused: timer.isPaused,
    // );
  }

  @override
  void dispose() {
    _taskController.dispose();
    _taskFocusNode.dispose();
    _glitchController.dispose();

    // 移除 TimerProvider 监听器
    try {
      context.read<TimerProvider>().removeListener(_onTimerStateChanged);
    } catch (_) {}

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<TimerProvider, SettingsProvider, StatsProvider>(
      builder: (context, timer, settings, stats, child) {
        // 获取当前状态颜色
        final stateColor = _getStateColor(timer.state);

        return CallbackShortcuts(
          bindings: _buildShortcuts(timer, settings),
          child: Focus(
            autofocus: true,
            child: Stack(
              children: [
                // 粒子背景（可配置开关）
                if (settings.settings.particleBackground)
                  const ParticleBackground(),
                
                // 扫描线叠加层（可配置开关）
                if (settings.settings.scanlineEffect)
                  const ScanlineOverlay(),
                
                // 主内容
                Column(
                  children: [
                    // 自定义标题栏
                    _buildTitleBar(stateColor),
                    
                    // 主体内容
                    Expanded(
                      child: _buildMainContent(timer, stateColor),
                    ),
                    
                    // 底部快捷统计
                    _buildQuickStats(stats),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 构建快捷键绑定映射（硬编码默认值 + 用户自定义快捷键）
  Map<ShortcutActivator, VoidCallback> _buildShortcuts(
    TimerProvider timer,
    SettingsProvider settings,
  ) {
    final bindings = <ShortcutActivator, VoidCallback>{
      // 硬编码默认快捷键
      const SingleActivator(LogicalKeyboardKey.space): () {
        if (!_taskFocusNode.hasFocus) timer.togglePause();
      },
      const SingleActivator(LogicalKeyboardKey.keyR): () {
        if (!_taskFocusNode.hasFocus) timer.reset();
      },
      const SingleActivator(LogicalKeyboardKey.keyS): () {
        if (!_taskFocusNode.hasFocus) timer.skip();
      },
      const SingleActivator(LogicalKeyboardKey.keyM): () {
        if (!_taskFocusNode.hasFocus) {
          final newMuted = !settings.settings.muted;
          settings.updateSetting(key: 'muted', value: newMuted);
          AudioService().setMuted(newMuted);
        }
      },
    };

    // 用户自定义窗口内快捷键（空值跳过，不覆盖硬编码默认值）
    final s = settings.settings;

    final startActivator = _parseToActivator(s.hotkeyStart);
    if (startActivator != null) {
      bindings[startActivator] = () {
        if (!_taskFocusNode.hasFocus) timer.togglePause();
      };
    }

    final pauseActivator = _parseToActivator(s.hotkeyPause);
    if (pauseActivator != null) {
      bindings[pauseActivator] = () {
        if (!_taskFocusNode.hasFocus) timer.pause();
      };
    }

    final settingsActivator = _parseToActivator(s.hotkeySettings);
    if (settingsActivator != null) {
      bindings[settingsActivator] = () {
        if (!_taskFocusNode.hasFocus) widget.onOpenSettings?.call();
      };
    }

    final minimizeActivator = _parseToActivator(s.hotkeyMinimize);
    if (minimizeActivator != null) {
      bindings[minimizeActivator] = () {
        if (!_taskFocusNode.hasFocus) _windowService.minimize();
      };
    }

    return bindings;
  }

  /// 将存储格式快捷键字符串（如 "ctrl+shift+f"）转换为 SingleActivator
  SingleActivator? _parseToActivator(String? hotkeyString) {
    if (hotkeyString == null || hotkeyString.isEmpty) return null;
    final parts = hotkeyString.toLowerCase().split('+');
    if (parts.isEmpty) return null;

    final keyString = parts.last;
    final modifiers = parts.sublist(0, parts.length - 1);

    final logicalKey = HotkeyService.stringToLogicalKey(keyString);
    if (logicalKey == null) return null;

    return SingleActivator(
      logicalKey,
      control: modifiers.contains('ctrl'),
      shift: modifiers.contains('shift'),
      alt: modifiers.contains('alt'),
      meta: modifiers.contains('meta'),
    );
  }

  /// 获取状态对应颜色
  Color _getStateColor(TimerState state) {
    switch (state) {
      case TimerState.idle:
        return AppColors.neonCyan; // 移除半透明，使用完整青色
      case TimerState.focusing:
        return AppColors.neonCyan;
      case TimerState.breaking:
        return AppColors.neonGreen;
      case TimerState.paused:
        return AppColors.neonOrange;
      case TimerState.done:
        return AppColors.neonPurple;
    }
  }

  Widget _buildTitleBar(Color accentColor) {
    return GestureDetector(
      onPanStart: (_) => _windowService.startDragging(),
      child: CustomTitleBar(
        title: 'FocusClock',
        accentColor: accentColor,
        isPinned: _windowService.isAlwaysOnTop,
        onTogglePin: () async {
          await _windowService.toggleAlwaysOnTop();
          setState(() {});
        },
        onStats: widget.onOpenStats,
        onAlarm: widget.onOpenAlarm,
        onSettings: widget.onOpenSettings,
        onMinimize: () async {
          // 普通最小化到任务栏
          await _windowService.minimize();
        },
        onClose: () => _windowService.close(
          minimizeToTray: context.read<SettingsProvider>().settings.minimizeToTray,
        ),
        onToggleMini: () => _windowService.toggleMiniMode(),
      ),
    );
  }

  Widget _buildMainContent(TimerProvider timer, Color stateColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 状态标签
          AnimatedStatusLabel(
            label: timer.stateLabel,
            color: stateColor,
          ),
          
          const SizedBox(height: 16),
          
          // 环形进度 + 时钟
          RingProgressWidget(
            progress: timer.progress,
            color: stateColor,
            isPulsing: timer.remainingSeconds <= 10 && timer.isRunning,
            child: ClockDisplay(
              timeString: timer.remainingTimeString,
              color: stateColor,
              showGlitch: _showGlitch,
            ),
          ),
          
          const SizedBox(height: 8),
          
          // 轮次指示器
          RoundIndicator(
            current: timer.currentRound,
            total: timer.totalRounds,
            color: stateColor,
          ),
          
          const SizedBox(height: 24),
          
          // 控制按钮
          ControlButtons(
            isRunning: timer.isRunning,
            isPaused: timer.isPaused,
            color: stateColor,
            onStart: () => timer.start(),
            onPause: () => timer.pause(),
            onResume: () => timer.start(),
            onReset: () => timer.reset(),
            onSkip: () => timer.skip(),
          ),
          
          const SizedBox(height: 24),
          
          // 任务输入框
          _buildTaskInput(timer),
        ],
      ),
    );
  }

  Widget _buildTaskInput(TimerProvider timer) {
    return Container(
      width: 260,
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.bgBorder),
      ),
      child: TextField(
        controller: _taskController,
        focusNode: _taskFocusNode,
        style: AppTextStyles.body,
        decoration: InputDecoration(
          hintText: '当前任务...',
          hintStyle: AppTextStyles.bodyDim,
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
          isDense: true,
        ),
        onSubmitted: (value) {
          timer.setTask(value.isEmpty ? null : value);
        },
      ),
    );
  }

  Widget _buildQuickStats(StatsProvider stats) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildQuickStat('今日', stats.todayStats.focusTimeString),
          Container(
            width: 1,
            height: 20,
            color: AppColors.bgBorder,
          ),
          _buildQuickStat('连续', '${stats.streakDays} 天'),
          Container(
            width: 1,
            height: 20,
            color: AppColors.bgBorder,
          ),
          _buildQuickStat('完成', '${stats.totalSessions} 次'),
        ],
      ),
    );
  }

  Widget _buildQuickStat(String label, String value) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: AppTextStyles.statsMedium.copyWith(fontSize: 14),
        ),
        Text(
          label,
          style: AppTextStyles.bodySmall,
        ),
      ],
    );
  }
}

/// 迷你模式界面
class MiniScreen extends StatelessWidget {
  const MiniScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();
    final settings = context.watch<SettingsProvider>();
    final stateColor = _getStateColor(timer.state);
    final windowService = WindowService();

    return Stack(
      children: [
        // 背景
        Container(color: AppColors.bgPrimary),
        
        // 扫描线
        if (settings.settings.scanlineEffect)
          const ScanlineOverlay(),
        
        // 内容
        Column(
          children: [
            // 标题栏
            GestureDetector(
              onPanStart: (_) => windowService.startDragging(),
              child: CustomTitleBar(
                title: '',
                accentColor: stateColor,
                isMiniMode: true,
                onToggleMini: () => windowService.toggleMiniMode(),
                onClose: () => windowService.close(),
              ),
            ),
            
            // 迷你内容
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 状态
                    AnimatedStatusLabel(
                      label: timer.stateLabel,
                      color: stateColor,
                      isMini: true,
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // 时间 + 进度
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClockDisplayMini(
                          timeString: timer.remainingTimeString,
                          color: stateColor,
                        ),
                        const SizedBox(width: 12),
                        // 线性进度
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.bgBorder,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: FractionallySizedBox(
                            widthFactor: timer.progress,
                            alignment: Alignment.centerLeft,
                            child: Container(
                              decoration: BoxDecoration(
                                color: stateColor,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          timer.totalRounds == 0 
                              ? '${timer.currentRound}/∞'
                              : '${timer.currentRound}/${timer.totalRounds}',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // 控制按钮
                    ControlButtonsMini(
                      isRunning: timer.isRunning,
                      isPaused: timer.isPaused,
                      color: stateColor,
                      onStart: () => timer.start(),
                      onPause: () => timer.pause(),
                      onResume: () => timer.start(),
                      onReset: () => timer.reset(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Color _getStateColor(TimerState state) {
    switch (state) {
      case TimerState.idle:
        return AppColors.neonCyan; // 使用完整青色，不透明
      case TimerState.focusing:
        return AppColors.neonCyan;
      case TimerState.breaking:
        return AppColors.neonGreen;
      case TimerState.paused:
        return AppColors.neonOrange;
      case TimerState.done:
        return AppColors.neonPurple;
    }
  }
}