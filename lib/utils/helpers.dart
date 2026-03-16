import 'package:flutter/material.dart';
import '../theme/colors.dart';

/// 霓虹发光效果的 BoxDecoration
BoxDecoration neonBorder(Color color, {double borderRadius = 12}) {
  return BoxDecoration(
    border: Border.all(color: color.withOpacity(0.8), width: 1),
    borderRadius: BorderRadius.circular(borderRadius),
    boxShadow: [
      BoxShadow(
        color: color.withOpacity(0.3),
        blurRadius: 20,
        spreadRadius: 2,
      ),
      BoxShadow(
        color: color.withOpacity(0.1),
        blurRadius: 40,
        spreadRadius: 8,
      ),
    ],
  );
}

/// 创建带发光效果的文字
Text neonText(
  String text,
  TextStyle style,
  Color glowColor, {
  TextAlign textAlign = TextAlign.start,
}) {
  return Text(
    text,
    textAlign: textAlign,
    style: style.copyWith(
      shadows: [
        Shadow(color: glowColor, blurRadius: 10),
        Shadow(color: glowColor, blurRadius: 30),
        Shadow(color: glowColor.withOpacity(0.5), blurRadius: 60),
      ],
    ),
  );
}

/// 霓虹按钮样式
ButtonStyle neonButtonStyle(Color color) {
  return ButtonStyle(
    foregroundColor: WidgetStateProperty.all(color),
    overlayColor: WidgetStateProperty.all(color.withOpacity(0.1)),
    shape: WidgetStateProperty.all(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: color.withOpacity(0.5)),
      ),
    ),
  );
}

/// 时间格式化
String formatTime(int seconds) {
  final minutes = seconds ~/ 60;
  final secs = seconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
}

/// 时长格式化
String formatDuration(int minutes) {
  if (minutes < 60) {
    return '${minutes}m';
  }
  final hours = minutes ~/ 60;
  final mins = minutes % 60;
  if (mins == 0) {
    return '${hours}h';
  }
  return '${hours}h ${mins}m';
}

/// 日期格式化
String formatDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final targetDate = DateTime(date.year, date.month, date.day);
  
  final diff = today.difference(targetDate).inDays;
  
  if (diff == 0) {
    return '今天';
  } else if (diff == 1) {
    return '昨天';
  } else if (diff < 7) {
    return '$diff 天前';
  } else {
    return '${date.month}/${date.day}';
  }
}