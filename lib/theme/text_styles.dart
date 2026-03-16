import 'package:flutter/material.dart';
import 'colors.dart';

/// FocusClock 字体样式定义
/// 使用 Orbitron 作为标题字体，JetBrainsMono 作为代码/数字字体
class AppTextStyles {
  AppTextStyles._();

  // ==================== 时钟显示 ====================
  /// 时钟数字 - 超大号，用于倒计时显示
  static const clockDisplay = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontSize: 72,
    fontWeight: FontWeight.bold,
    letterSpacing: 4.0,
    color: AppColors.neonCyan,
  );
  
  /// 时钟数字 - 迷你模式
  static const clockDisplayMini = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontSize: 36,
    fontWeight: FontWeight.bold,
    letterSpacing: 2.0,
    color: AppColors.neonCyan,
  );
  
  /// 时钟冒号分隔符
  static const clockColon = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontSize: 72,
    fontWeight: FontWeight.bold,
    letterSpacing: 4.0,
    color: AppColors.neonCyan,
  );

  // ==================== 状态标签 ====================
  /// 状态标签 - 大写字母，宽字间距
  static const statusLabel = TextStyle(
    fontFamily: 'Orbitron',
    fontSize: 14,
    fontWeight: FontWeight.bold,
    letterSpacing: 6.0,
    color: AppColors.neonCyan,
  );
  
  /// 状态标签 - 迷你模式
  static const statusLabelMini = TextStyle(
    fontFamily: 'Orbitron',
    fontSize: 10,
    fontWeight: FontWeight.bold,
    letterSpacing: 4.0,
    color: AppColors.neonCyan,
  );

  // ==================== 标题 ====================
  /// 页面标题
  static const titleLarge = TextStyle(
    fontFamily: 'Orbitron',
    fontSize: 20,
    fontWeight: FontWeight.bold,
    letterSpacing: 2.0,
    color: AppColors.textPrimary,
  );
  
  /// 卡片标题
  static const titleMedium = TextStyle(
    fontFamily: 'Orbitron',
    fontSize: 16,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.5,
    color: AppColors.textPrimary,
  );
  
  /// 小标题
  static const titleSmall = TextStyle(
    fontFamily: 'Orbitron',
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.0,
    color: AppColors.textPrimary,
  );

  // ==================== 正文 ====================
  /// 通用正文
  static const body = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontSize: 13,
    color: AppColors.textPrimary,
  );
  
  /// 次要正文
  static const bodyDim = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontSize: 13,
    color: AppColors.textDim,
  );
  
  /// 小号正文
  static const bodySmall = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontSize: 11,
    color: AppColors.textDim,
  );

  // ==================== 数字/统计 ====================
  /// 统计数字 - 大
  static const statsLarge = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.neonCyan,
  );
  
  /// 统计数字 - 中
  static const statsMedium = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );

  // ==================== 按钮 ====================
  /// 按钮文字
  static const button = TextStyle(
    fontFamily: 'Orbitron',
    fontSize: 12,
    fontWeight: FontWeight.bold,
    letterSpacing: 2.0,
    color: AppColors.textPrimary,
  );

  // ==================== 辅助方法 ====================
  /// 创建带发光效果的文字样式
  static TextStyle withGlow(TextStyle base, Color glowColor) {
    return base.copyWith(
      shadows: [
        Shadow(color: glowColor, blurRadius: 10),
        Shadow(color: glowColor, blurRadius: 30),
        Shadow(color: glowColor.withOpacity(0.5), blurRadius: 60),
      ],
    );
  }
  
  /// 根据颜色创建霓虹发光样式
  static TextStyle neonText(Color color, {double fontSize = 13}) {
    return TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: fontSize,
      fontWeight: FontWeight.bold,
      color: color,
      shadows: [
        Shadow(color: color, blurRadius: 10),
        Shadow(color: color, blurRadius: 30),
        Shadow(color: color.withOpacity(0.5), blurRadius: 60),
      ],
    );
  }
}