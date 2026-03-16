/// 应用设置模型
/// 集中管理所有用户设置项
class AppSettings {
  // ==================== 计时器设置 ====================
  /// 工作时长（分钟）
  int workMinutes;
  
  /// 休息时长（分钟）
  int breakMinutes;
  
  /// 总轮次
  int totalRounds;
  
  /// 长休息时长（分钟）
  int longBreakMinutes;
  
  /// 每N轮后长休息
  int longBreakAfter;
  
  /// 无限循环模式
  bool infiniteLoop;

  // ==================== 声音设置 ====================
  /// 提示音量 (0.0 ~ 1.0)
  double volume;
  
  /// 静音模式
  bool muted;
  
  /// 最后10秒滴答声
  bool tickSound;
  
  /// 背景氛围音
  bool ambientSound;
  
  /// 背景氛围音类型
  String ambientType;
  
  /// 背景氛围音量
  double ambientVolume;

  // ==================== 窗口设置 ====================
  /// 启动时置顶
  bool alwaysOnTop;
  
  /// 关闭时最小化到托盘
  bool minimizeToTray;
  
  /// 开机自动启动
  bool launchAtStartup;
  
  /// 边缘吸附距离（像素）
  int snapThreshold;
  
  /// 迷你模式
  bool miniMode;

  // ==================== 主题设置 ====================
  /// 配色方案索引 (0: 青色, 1: 绿色, 2: 紫色)
  int colorSchemeIndex;
  
  /// 粒子背景
  bool particleBackground;
  
  /// 扫描线效果
  bool scanlineEffect;

  // ==================== 自定义音效设置 ====================
  /// 工作结束音效自定义路径（null = 使用默认）
  String? customWorkEnd;

  /// 休息结束音效自定义路径（null = 使用默认）
  String? customBreakEnd;

  /// 完成音效自定义路径（null = 使用默认）
  String? customDone;

  /// 闹钟音效自定义路径（null = 使用默认）
  String? customAlarm;

  /// 吸附音效自定义路径（null = 使用默认）
  String? customSnap;

  /// 滴答音效自定义路径（null = 使用默认）
  String? customTick;

  // ==================== 快捷键设置 ====================
  /// 全局呼出窗口快捷键（null = 未设置）格式: "ctrl+shift+f"
  String? hotkeySummon;

  /// 窗口内开始/暂停快捷键（null = 未设置）
  String? hotkeyStart;

  /// 窗口内暂停快捷键（null = 未设置）
  String? hotkeyPause;

  /// 窗口内打开设置快捷键（null = 未设置）
  String? hotkeySettings;

  /// 窗口内最小化快捷键（null = 未设置）
  String? hotkeyMinimize;

  AppSettings({
    // 计时器默认值
    this.workMinutes = 25,
    this.breakMinutes = 5,
    this.totalRounds = 4,
    this.longBreakMinutes = 15,
    this.longBreakAfter = 4,
    this.infiniteLoop = false,
    // 声音默认值
    this.volume = 0.8,
    this.muted = false,
    this.tickSound = true,
    this.ambientSound = false,
    this.ambientType = 'rain',
    this.ambientVolume = 0.3,
    // 窗口默认值
    this.alwaysOnTop = true,
    this.minimizeToTray = true,
    this.launchAtStartup = false,
    this.snapThreshold = 30,
    this.miniMode = false,
    // 主题默认值
    this.colorSchemeIndex = 0,
    this.particleBackground = true,
    this.scanlineEffect = true,
    // 自定义音效默认值
    this.customWorkEnd,
    this.customBreakEnd,
    this.customDone,
    this.customAlarm,
    this.customSnap,
    this.customTick,
    // 快捷键默认值（全部留空）
    this.hotkeySummon,
    this.hotkeyStart,
    this.hotkeyPause,
    this.hotkeySettings,
    this.hotkeyMinimize,
  });

  /// 重置为默认值
  factory AppSettings.defaults() => AppSettings();

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'workMinutes': workMinutes,
      'breakMinutes': breakMinutes,
      'totalRounds': totalRounds,
      'longBreakMinutes': longBreakMinutes,
      'longBreakAfter': longBreakAfter,
      'infiniteLoop': infiniteLoop,
      'volume': volume,
      'muted': muted,
      'tickSound': tickSound,
      'ambientSound': ambientSound,
      'ambientType': ambientType,
      'ambientVolume': ambientVolume,
      'alwaysOnTop': alwaysOnTop,
      'minimizeToTray': minimizeToTray,
      'launchAtStartup': launchAtStartup,
      'snapThreshold': snapThreshold,
      'miniMode': miniMode,
      'colorSchemeIndex': colorSchemeIndex,
      'particleBackground': particleBackground,
      'scanlineEffect': scanlineEffect,
      // 自定义音效路径
      'customWorkEnd': customWorkEnd,
      'customBreakEnd': customBreakEnd,
      'customDone': customDone,
      'customAlarm': customAlarm,
      'customSnap': customSnap,
      'customTick': customTick,
      // 快捷键
      'hotkeySummon': hotkeySummon,
      'hotkeyStart': hotkeyStart,
      'hotkeyPause': hotkeyPause,
      'hotkeySettings': hotkeySettings,
      'hotkeyMinimize': hotkeyMinimize,
    };
  }

  /// 从 JSON 创建
  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      workMinutes: json['workMinutes'] as int? ?? 25,
      breakMinutes: json['breakMinutes'] as int? ?? 5,
      totalRounds: json['totalRounds'] as int? ?? 4,
      longBreakMinutes: json['longBreakMinutes'] as int? ?? 15,
      longBreakAfter: json['longBreakAfter'] as int? ?? 4,
      infiniteLoop: json['infiniteLoop'] as bool? ?? false,
      volume: (json['volume'] as num?)?.toDouble() ?? 0.8,
      muted: json['muted'] as bool? ?? false,
      tickSound: json['tickSound'] as bool? ?? true,
      ambientSound: json['ambientSound'] as bool? ?? false,
      ambientType: json['ambientType'] as String? ?? 'rain',
      ambientVolume: (json['ambientVolume'] as num?)?.toDouble() ?? 0.3,
      alwaysOnTop: json['alwaysOnTop'] as bool? ?? true,
      minimizeToTray: json['minimizeToTray'] as bool? ?? true,
      launchAtStartup: json['launchAtStartup'] as bool? ?? false,
      snapThreshold: json['snapThreshold'] as int? ?? 30,
      miniMode: json['miniMode'] as bool? ?? false,
      colorSchemeIndex: json['colorSchemeIndex'] as int? ?? 0,
      particleBackground: json['particleBackground'] as bool? ?? true,
      scanlineEffect: json['scanlineEffect'] as bool? ?? true,
      // 自定义音效路径
      customWorkEnd: json['customWorkEnd'] as String?,
      customBreakEnd: json['customBreakEnd'] as String?,
      customDone: json['customDone'] as String?,
      customAlarm: json['customAlarm'] as String?,
      customSnap: json['customSnap'] as String?,
      customTick: json['customTick'] as String?,
      // 快捷键
      hotkeySummon: json['hotkeySummon'] as String?,
      hotkeyStart: json['hotkeyStart'] as String?,
      hotkeyPause: json['hotkeyPause'] as String?,
      hotkeySettings: json['hotkeySettings'] as String?,
      hotkeyMinimize: json['hotkeyMinimize'] as String?,
    );
  }

  /// 哨兵对象：用于区分"未传参"与"传入 null（清除）"
  static const _unset = Object();

  /// 复制并修改
  /// 对于可空的 String? 字段（音效路径、快捷键），
  /// 传入 null 表示清除该字段，不传则保留原值。
  AppSettings copyWith({
    int? workMinutes,
    int? breakMinutes,
    int? totalRounds,
    int? longBreakMinutes,
    int? longBreakAfter,
    bool? infiniteLoop,
    double? volume,
    bool? muted,
    bool? tickSound,
    bool? ambientSound,
    String? ambientType,
    double? ambientVolume,
    bool? alwaysOnTop,
    bool? minimizeToTray,
    bool? launchAtStartup,
    int? snapThreshold,
    bool? miniMode,
    int? colorSchemeIndex,
    bool? particleBackground,
    bool? scanlineEffect,
    // 可空字段使用 Object? + 哨兵，以支持传入 null 清除值
    Object? customWorkEnd = _unset,
    Object? customBreakEnd = _unset,
    Object? customDone = _unset,
    Object? customAlarm = _unset,
    Object? customSnap = _unset,
    Object? customTick = _unset,
    Object? hotkeySummon = _unset,
    Object? hotkeyStart = _unset,
    Object? hotkeyPause = _unset,
    Object? hotkeySettings = _unset,
    Object? hotkeyMinimize = _unset,
  }) {
    return AppSettings(
      workMinutes: workMinutes ?? this.workMinutes,
      breakMinutes: breakMinutes ?? this.breakMinutes,
      totalRounds: totalRounds ?? this.totalRounds,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      longBreakAfter: longBreakAfter ?? this.longBreakAfter,
      infiniteLoop: infiniteLoop ?? this.infiniteLoop,
      volume: volume ?? this.volume,
      muted: muted ?? this.muted,
      tickSound: tickSound ?? this.tickSound,
      ambientSound: ambientSound ?? this.ambientSound,
      ambientType: ambientType ?? this.ambientType,
      ambientVolume: ambientVolume ?? this.ambientVolume,
      alwaysOnTop: alwaysOnTop ?? this.alwaysOnTop,
      minimizeToTray: minimizeToTray ?? this.minimizeToTray,
      launchAtStartup: launchAtStartup ?? this.launchAtStartup,
      snapThreshold: snapThreshold ?? this.snapThreshold,
      miniMode: miniMode ?? this.miniMode,
      colorSchemeIndex: colorSchemeIndex ?? this.colorSchemeIndex,
      particleBackground: particleBackground ?? this.particleBackground,
      scanlineEffect: scanlineEffect ?? this.scanlineEffect,
      customWorkEnd: identical(customWorkEnd, _unset) ? this.customWorkEnd : customWorkEnd as String?,
      customBreakEnd: identical(customBreakEnd, _unset) ? this.customBreakEnd : customBreakEnd as String?,
      customDone: identical(customDone, _unset) ? this.customDone : customDone as String?,
      customAlarm: identical(customAlarm, _unset) ? this.customAlarm : customAlarm as String?,
      customSnap: identical(customSnap, _unset) ? this.customSnap : customSnap as String?,
      customTick: identical(customTick, _unset) ? this.customTick : customTick as String?,
      hotkeySummon: identical(hotkeySummon, _unset) ? this.hotkeySummon : hotkeySummon as String?,
      hotkeyStart: identical(hotkeyStart, _unset) ? this.hotkeyStart : hotkeyStart as String?,
      hotkeyPause: identical(hotkeyPause, _unset) ? this.hotkeyPause : hotkeyPause as String?,
      hotkeySettings: identical(hotkeySettings, _unset) ? this.hotkeySettings : hotkeySettings as String?,
      hotkeyMinimize: identical(hotkeyMinimize, _unset) ? this.hotkeyMinimize : hotkeyMinimize as String?,
    );
  }
}