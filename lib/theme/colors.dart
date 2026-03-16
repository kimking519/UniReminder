import 'package:flutter/material.dart';

/// FocusClock 赛博朋克配色方案
/// 主色调：霓虹青色，配合深蓝黑背景营造科技感
class AppColors {
  AppColors._();

  // ==================== 背景色系 ====================
  /// 主背景 - 极深蓝黑
  static const bgPrimary = Color(0xFF050810);
  
  /// 卡片背景 - 深蓝
  static const bgCard = Color(0xFF0A0F1E);
  
  /// 边框/分割线 - 蓝色描边
  static const bgBorder = Color(0xFF1A2744);
  
  /// 悬停背景 - 半透明蓝
  static const bgHover = Color(0x1A00FFFF);

  // ==================== 霓虹色系 ====================
  /// 主题色 - 霓虹青色（专注状态）
  static const neonCyan = Color(0xFF00FFFF);
  
  /// 霓虹绿色（休息状态）
  static const neonGreen = Color(0xFF39FF14);
  
  /// 霓虹橙色（暂停状态）
  static const neonOrange = Color(0xFFFF6B00);
  
  /// 霓虹紫色（完成状态）
  static const neonPurple = Color(0xFFBF00FF);
  
  /// 霓虹红色（警告/闹钟）
  static const neonRed = Color(0xFFFF0055);
  
  /// 霓虹粉色
  static const neonPink = Color(0xFFFF00FF);

  // ==================== 文字色系 ====================
  /// 主要文字 - 亮白
  static const textPrimary = Color(0xFFE8F4FD);
  
  /// 次要文字 - 暗淡蓝灰
  static const textDim = Color(0xFF4A6080);
  
  /// 强调文字 - 霓虹色
  static const textAccent = neonCyan;

  // ==================== 状态色映射 ====================
  /// 根据计时器状态获取对应霓虹色
  static Color getTimerStateColor(TimerStateType state) {
    switch (state) {
      case TimerStateType.focusing:
        return neonCyan;
      case TimerStateType.breaking:
        return neonGreen;
      case TimerStateType.paused:
        return neonOrange;
      case TimerStateType.done:
        return neonPurple;
      case TimerStateType.idle:
      default:
        return neonCyan; // 使用完整青色，不透明
    }
  }
}

/// 计时器状态枚举（用于颜色映射）
enum TimerStateType {
  idle,
  focusing,
  breaking,
  paused,
  done,
}

/// 主题配色方案（重命名避免与 Flutter ColorScheme 冲突）
enum AppColorScheme {
  cyan,
  green,
  purple,
}

/// 主题配色扩展
extension AppColorSchemeExtension on AppColorScheme {
  Color get primaryColor {
    switch (this) {
      case AppColorScheme.green:
        return AppColors.neonGreen;
      case AppColorScheme.purple:
        return AppColors.neonPurple;
      case AppColorScheme.cyan:
      default:
        return AppColors.neonCyan;
    }
  }
  
  String get displayName {
    switch (this) {
      case AppColorScheme.green:
        return '绿色';
      case AppColorScheme.purple:
        return '紫色';
      case AppColorScheme.cyan:
      default:
        return '青色';
    }
  }
}