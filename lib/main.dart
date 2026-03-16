import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';
import 'package:windows_single_instance/windows_single_instance.dart';

import 'providers/timer_provider.dart';
import 'providers/alarm_provider.dart';
import 'providers/stats_provider.dart';
import 'providers/settings_provider.dart';
import 'services/storage_service.dart';
import 'services/audio_service.dart';
import 'services/hotkey_service.dart';
import 'services/notification_service.dart';
import 'services/window_service.dart';
import 'services/tray_service.dart';
import 'screens/main_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/alarm_screen.dart';
import 'theme/colors.dart';

// 全局TimerProvider实例，供托盘服务等非Widget上下文使用
late TimerProvider globalTimerProvider;

/// FocusClock 应用入口
void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  // 单实例检测：如已有实例运行，唤醒该实例并退出当前进程
  await WindowsSingleInstance.ensureSingleInstance(
    args,
    'focusclock-single-instance-mutex',
    onSecondWindow: (secondArgs) async {
      await WindowService().show();
    },
  );

  // 初始化窗口管理器
  await windowManager.ensureInitialized();

  // 初始化存储服务
  await StorageService().init();

  // 初始化通知服务
  await NotificationService().init();

  // 初始化窗口服务
  await WindowService().init();

  // 加载设置
  final settingsProvider = SettingsProvider();
  final savedSettings = StorageService().loadSettings();
  if (savedSettings != null) {
    settingsProvider.fromJson(savedSettings);
  }

  // 初始化全局热键服务（呼出窗口快捷键）
  await HotkeyService().init(settingsProvider.settings);

  // 设置变更时同步更新呼出热键
  settingsProvider.addListener(() {
    HotkeyService().updateSummonHotkey(settingsProvider.settings.hotkeySummon);
  });

  // 加载统计数据
  final statsProvider = StatsProvider();
  final savedStats = StorageService().loadDailyStats();
  if (savedStats != null) {
    statsProvider.loadDailyStatsFromStorage(savedStats);
  }
  statsProvider.loadStats(
    dailyStatsMap: {},
    streakDays: StorageService().loadStreakDays(),
    lastActiveDate: StorageService().loadLastActiveDate() != null
        ? DateTime.parse(StorageService().loadLastActiveDate()!)
        : null,
    longestSession: StorageService().loadLongestSession(),
    totalFocusMinutes: StorageService().loadTotalFocusMinutes(),
    totalSessions: StorageService().loadTotalSessions(),
  );

  // 加载闹钟
  final alarmProvider = AlarmProvider();
  final savedAlarms = StorageService().loadAlarms();
  if (savedAlarms != null) {
    alarmProvider.fromJsonList(savedAlarms);
  }
  alarmProvider.init();

  // 设置闹钟触发回调
  alarmProvider.onAlarmTriggered = (alarm) {
    AudioService().playAlarm();
    NotificationService().showAlarmNotice(alarm.label);
    // 保存更新后的闹钟列表（单次闹钟已禁用）
    StorageService().saveAlarms(alarmProvider.toJsonList());
  };

  // 初始化音效服务
  await AudioService().init(
    volume: settingsProvider.settings.volume,
    muted: settingsProvider.settings.muted,
  );

  // 初始化托盘
  await TrayService().init();

  // 创建全局TimerProvider实例
  globalTimerProvider = TimerProvider();
  // 用已加载的设置初始化计时器
  globalTimerProvider.updateSettings(settingsProvider.settings);

  // 设置托盘菜单回调
  TrayService().onMenuItemClicked = (key) async {
    final windowService = WindowService();

    switch (key) {
      case 'show':
        await windowService.show();
        break;
      case 'mini':
        await windowService.toggleMiniMode();
        break;
      case 'start':
        globalTimerProvider.start();
        break;
      case 'pause':
        globalTimerProvider.pause();
        break;
      case 'resume':
        globalTimerProvider.start();
        break;
      case 'reset':
        globalTimerProvider.reset();
        break;
      case 'stats':
        // TODO: 打开统计窗口
        break;
      case 'quit':
        // 注销全局热键，销毁托盘，销毁窗口，强制退出
        await HotkeyService().dispose();
        await TrayService().destroy();
        await windowManager.destroy();
        exit(0);
    }
  };

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsProvider),
        ChangeNotifierProvider.value(value: globalTimerProvider), // 使用全局实例
        ChangeNotifierProvider.value(value: alarmProvider),
        ChangeNotifierProvider.value(value: statsProvider),
      ],
      child: const FocusClockApp(),
    ),
  );
}

/// FocusClock 应用主组件
class FocusClockApp extends StatelessWidget {
  const FocusClockApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;
    
    // 获取主题颜色
    final primaryColor = AppColorScheme.values[settings.colorSchemeIndex.clamp(0, AppColorScheme.values.length - 1)].primaryColor;

    return MaterialApp(
      title: 'FocusClock',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bgPrimary,
        colorScheme: ThemeData.dark().colorScheme.copyWith(
          primary: primaryColor,
          surface: AppColors.bgCard,
        ),
        fontFamily: 'JetBrainsMono',
      ),
      home: const MainNavigator(),
    );
  }
}

/// 主导航器
class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    MainScreenContent(),
    StatsScreen(),
    AlarmScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
    );
  }

  void _navigateTo(int index) {
    setState(() => _currentIndex = index);
  }
}

/// 主界面内容（带导航回调）
class MainScreenContent extends StatelessWidget {
  const MainScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return MainScreen(
      onOpenStats: () => _navigateToScreen(context, 1),
      onOpenAlarm: () => _navigateToScreen(context, 2),
      onOpenSettings: () => _navigateToScreen(context, 3),
    );
  }

  void _navigateToScreen(BuildContext context, int index) {
    // 使用 Navigator 推送新页面
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) {
          switch (index) {
            case 1:
              return const StatsScreen();
            case 2:
              return const AlarmScreen();
            case 3:
              return const SettingsScreen();
            default:
              return const MainScreen();
          }
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 200),
      ),
    );
  }
}