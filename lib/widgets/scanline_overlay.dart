import 'package:flutter/material.dart';
import '../theme/colors.dart';

/// 扫描线覆盖层
/// CRT 风格扫描线效果
class ScanlineOverlay extends StatelessWidget {
  /// 扫描线间距
  final double spacing;
  
  /// 扫描线颜色
  final Color color;
  
  /// 透明度
  final double opacity;

  const ScanlineOverlay({
    super.key,
    this.spacing = 3,
    this.color = AppColors.neonCyan,
    this.opacity = 0.025,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: ScanlinePainter(
          spacing: spacing,
          color: color,
          opacity: opacity,
        ),
        size: Size.infinite,
      ),
    );
  }
}

/// 扫描线绘制器
class ScanlinePainter extends CustomPainter {
  final double spacing;
  final Color color;
  final double opacity;

  ScanlinePainter({
    required this.spacing,
    required this.color,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(opacity)
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ScanlinePainter oldDelegate) {
    return oldDelegate.spacing != spacing ||
        oldDelegate.color != color ||
        oldDelegate.opacity != opacity;
  }
}

/// 噪点叠加层（可选）
class NoiseOverlay extends StatelessWidget {
  final double opacity;

  const NoiseOverlay({
    super.key,
    this.opacity = 0.02,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/noise.png'),
              repeat: ImageRepeat.repeat,
              opacity: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}