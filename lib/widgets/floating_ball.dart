import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import '../providers/timer_provider.dart';
import 'package:provider/provider.dart';

/// 浮动球组件
/// 最小化时显示在屏幕上的小球，显示当前状态
class FloatingBall extends StatefulWidget {
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const FloatingBall({
    super.key,
    this.onTap,
    this.onLongPress,
  });

  @override
  State<FloatingBall> createState() => _FloatingBallState();
}

class _FloatingBallState extends State<FloatingBall>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  Offset _position = const Offset(50, 100); // 初始位置
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(
      begin: 0.3,
      end: 0.6,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TimerProvider>(
      builder: (context, timer, child) {
        final stateColor = _getStateColor(timer.state);
        
        return Positioned(
          left: _position.dx,
          top: _position.dy,
          child: GestureDetector(
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            onPanStart: (_) => setState(() => _isDragging = true),
            onPanUpdate: (details) {
              setState(() {
                _position = Offset(
                  _position.dx + details.delta.dx,
                  _position.dy + details.delta.dy,
                );
                
                // 边界限制
                final size = MediaQuery.of(context).size;
                _position = Offset(
                  _position.dx.clamp(0.0, size.width - 60),
                  _position.dy.clamp(0.0, size.height - 60),
                );
              });
            },
            onPanEnd: (_) => setState(() => _isDragging = false),
            child: AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.bgPrimary,
                    border: Border.all(
                      color: stateColor,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: stateColor.withOpacity(_pulseAnimation.value),
                        blurRadius: 15,
                        spreadRadius: 3,
                      ),
                      BoxShadow(
                        color: stateColor.withOpacity(0.2),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // 进度环
                      SizedBox(
                        width: 50,
                        height: 50,
                        child: CustomPaint(
                          painter: _BallProgressPainter(
                            progress: timer.progress,
                            color: stateColor,
                          ),
                        ),
                      ),
                      // 时间显示
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _formatTime(timer.remainingSeconds),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: stateColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            timer.stateLabel,
                            style: TextStyle(
                              color: stateColor.withOpacity(0.7),
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      final mins = minutes % 60;
      return '${hours}h${mins}m';
    }
    return '${minutes}:${secs.toString().padLeft(2, '0')}';
  }

  Color _getStateColor(TimerState state) {
    switch (state) {
      case TimerState.idle:
        return AppColors.neonCyan.withOpacity(0.7);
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

/// 浮动球进度条绘制器
class _BallProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  _BallProgressPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 4) / 2;

    // 背景圆环
    final bgPaint = Paint()
      ..color = AppColors.bgBorder
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, bgPaint);

    // 进度弧
    if (progress > 0) {
      final progressPaint = Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      
      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawArc(
        rect,
        -3.14159 / 2, // 从顶部开始
        2 * 3.14159 * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BallProgressPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

/// 浮动球界面（全屏透明背景）
class FloatingBallScreen extends StatelessWidget {
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const FloatingBallScreen({
    super.key,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          FloatingBall(
            onTap: onTap,
            onLongPress: onLongPress,
          ),
        ],
      ),
    );
  }
}