import 'package:flutter/material.dart';
import '../models/app_settings.dart';

/// 设置状态管理 Provider
class SettingsProvider extends ChangeNotifier {
  AppSettings _settings = AppSettings.defaults();
  AppSettings get settings => _settings;

  /// 更新设置
  void updateSettings(AppSettings newSettings) {
    _settings = newSettings;
    notifyListeners();
  }

  /// 更新单个设置项
  void updateSetting<T>({
    required String key,
    required T value,
  }) {
    // 根据类型更新
    switch (key) {
      // 计时器设置
      case 'workMinutes':
        _settings = _settings.copyWith(workMinutes: value as int);
      case 'breakMinutes':
        _settings = _settings.copyWith(breakMinutes: value as int);
      case 'totalRounds':
        _settings = _settings.copyWith(totalRounds: value as int);
      case 'longBreakMinutes':
        _settings = _settings.copyWith(longBreakMinutes: value as int);
      case 'longBreakAfter':
        _settings = _settings.copyWith(longBreakAfter: value as int);
      case 'infiniteLoop':
        _settings = _settings.copyWith(infiniteLoop: value as bool);
      // 声音设置
      case 'volume':
        _settings = _settings.copyWith(volume: value as double);
      case 'muted':
        _settings = _settings.copyWith(muted: value as bool);
      case 'tickSound':
        _settings = _settings.copyWith(tickSound: value as bool);
      case 'ambientSound':
        _settings = _settings.copyWith(ambientSound: value as bool);
      case 'ambientType':
        _settings = _settings.copyWith(ambientType: value as String);
      case 'ambientVolume':
        _settings = _settings.copyWith(ambientVolume: value as double);
      // 窗口设置
      case 'alwaysOnTop':
        _settings = _settings.copyWith(alwaysOnTop: value as bool);
      case 'minimizeToTray':
        _settings = _settings.copyWith(minimizeToTray: value as bool);
      case 'launchAtStartup':
        _settings = _settings.copyWith(launchAtStartup: value as bool);
      case 'snapThreshold':
        _settings = _settings.copyWith(snapThreshold: value as int);
      case 'miniMode':
        _settings = _settings.copyWith(miniMode: value as bool);
      // 主题设置
      case 'colorSchemeIndex':
        _settings = _settings.copyWith(colorSchemeIndex: value as int);
      case 'particleBackground':
        _settings = _settings.copyWith(particleBackground: value as bool);
      case 'scanlineEffect':
        _settings = _settings.copyWith(scanlineEffect: value as bool);
      // 自定义音效设置
      case 'customWorkEnd':
        _settings = _settings.copyWith(customWorkEnd: value as String?);
      case 'customBreakEnd':
        _settings = _settings.copyWith(customBreakEnd: value as String?);
      case 'customDone':
        _settings = _settings.copyWith(customDone: value as String?);
      case 'customAlarm':
        _settings = _settings.copyWith(customAlarm: value as String?);
      case 'customSnap':
        _settings = _settings.copyWith(customSnap: value as String?);
      case 'customTick':
        _settings = _settings.copyWith(customTick: value as String?);
      // 快捷键设置
      case 'hotkeySummon':
        _settings = _settings.copyWith(hotkeySummon: value as String?);
      case 'hotkeyStart':
        _settings = _settings.copyWith(hotkeyStart: value as String?);
      case 'hotkeyPause':
        _settings = _settings.copyWith(hotkeyPause: value as String?);
      case 'hotkeySettings':
        _settings = _settings.copyWith(hotkeySettings: value as String?);
      case 'hotkeyMinimize':
        _settings = _settings.copyWith(hotkeyMinimize: value as String?);
    }
    notifyListeners();
  }

  /// 重置为默认设置
  void resetToDefaults() {
    _settings = AppSettings.defaults();
    notifyListeners();
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() => _settings.toJson();

  /// 从 JSON 加载
  void fromJson(Map<String, dynamic> json) {
    _settings = AppSettings.fromJson(json);
    notifyListeners();
  }
}