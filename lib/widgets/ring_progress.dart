import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/colors.dart';
import '../theme/text_styles.dart';

/// 环形进度条组件
/// 使用 CustomPainter 绘制带发光效果的环形进度
class RingProgressWidget extends StatefulWidget {
  /// 进度值 (0.0 ~ 1.0)
  final double progress;
  
  /// 进度颜色
  final Color color;
  
  /// 是否脉冲（最后10秒）
  final bool isPulsing;
  
  /// 中心内容
  final Widget? child;
  
  /// 尺寸
  final double size;
  
  /// 线宽
  final double strokeWidth;

  const RingProgressWidget({
    super.key,
    required this.progress,
    required this.color,
    this.isPulsing = false,
    this.child,
    this.size = 260,
    this.strokeWidth = 8,
  });

  @override
  State<RingProgressWidget> createState() => _RingProgressWidgetState();
}

class _RingProgressWidgetState extends State<RingProgressWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0,
      end: widget.progress,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));
    _controller.forward();
  }

  @override
  void didUpdateWidget(RingProgressWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _animation = Tween<double>(
        begin: _animation.value,
        end: widget.progress,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ));
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: RingProgressPainter(
              progress: _animation.value,
              color: widget.color,
              isPulsing: widget.isPulsing,
              strokeWidth: widget.strokeWidth,
            ),
            child: Center(child: widget.child),
          );
        },
      ),
    );
  }
}

/// 环形进度条绘制器
class RingProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool isPulsing;
  final double strokeWidth;

  RingProgressPainter({
    required this.progress,
    required this.color,
    this.isPulsing = false,
    this.strokeWidth = 8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth * 2) / 2;

    // 1. 绘制背景轨道
    _drawBackgroundTrack(canvas, center, radius);

    // 2. 绘制进度弧（带发光）
    if (progress > 0) {
      _drawProgressArc(canvas, center, radius);
    }
  }

  /// 绘制背景轨道
  void _drawBackgroundTrack(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = AppColors.bgBorder.withOpacity(0.5)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, paint);
  }

  /// 绘制进度弧
  void _drawProgressArc(Canvas canvas, Offset center, double radius) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final startAngle = -math.pi / 2; // 从顶部开始
    final sweepAngle = 2 * math.pi * progress;

    // 发光效果
    final glowPaint = Paint()
      ..color = color.withOpacity(isPulsing ? 0.3 : 0.15)
      ..strokeWidth = strokeWidth * 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    canvas.drawArc(rect, startAngle, sweepAngle, false, glowPaint);

    // 主进度弧
    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle, false, progressPaint);

    // 进度终点光晕
    if (progress > 0 && progress < 1) {
      _drawEndGlow(canvas, center, radius, startAngle + sweepAngle);
    }
  }

  /// 绘制终点光晕
  void _drawEndGlow(Canvas canvas, Offset center, double radius, double angle) {
    final endX = center.dx + radius * math.cos(angle);
    final endY = center.dy + radius * math.sin(angle);
    final endOffset = Offset(endX, endY);

    // 外层光晕
    final outerPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    canvas.drawCircle(endOffset, strokeWidth * 2, outerPaint);

    // 内层亮点
    final innerPaint = Paint()..color = color;
    canvas.drawCircle(endOffset, strokeWidth / 2, innerPaint);
  }

  @override
  bool shouldRepaint(covariant RingProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.isPulsing != isPulsing;
  }
}