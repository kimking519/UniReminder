import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/colors.dart';

/// 粒子背景组件
/// Canvas 绘制浮动粒子，粒子间距小于阈值时绘制连接线
class ParticleBackground extends StatefulWidget {
  /// 粒子数量
  final int particleCount;
  
  /// 粒子颜色列表
  final List<Color> colors;
  
  /// 粒子大小范围
  final double minSize;
  final double maxSize;
  
  /// 粒子速度
  final double speed;
  
  /// 连接线最大距离
  final double connectionDistance;

  const ParticleBackground({
    super.key,
    this.particleCount = 20,
    this.colors = const [AppColors.neonCyan, AppColors.neonPurple],
    this.minSize = 1,
    this.maxSize = 3,
    this.speed = 0.5,
    this.connectionDistance = 80,
  });

  @override
  State<ParticleBackground> createState() => _ParticleBackgroundState();
}

class _ParticleBackgroundState extends State<ParticleBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<Particle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    
    _particles = [];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initParticles();
  }

  void _initParticles() {
    final size = MediaQuery.of(context).size;
    final random = math.Random();
    
    _particles = List.generate(widget.particleCount, (index) {
      return Particle(
        x: random.nextDouble() * size.width,
        y: random.nextDouble() * size.height,
        size: widget.minSize + random.nextDouble() * (widget.maxSize - widget.minSize),
        speedX: (random.nextDouble() - 0.5) * widget.speed,
        speedY: (random.nextDouble() - 0.5) * widget.speed,
        color: widget.colors[random.nextInt(widget.colors.length)],
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: ParticlePainter(
            particles: _particles,
            connectionDistance: widget.connectionDistance,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

/// 粒子数据类
class Particle {
  double x;
  double y;
  final double size;
  final double speedX;
  final double speedY;
  final Color color;

  Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speedX,
    required this.speedY,
    required this.color,
  });

  void update(double width, double height) {
    x += speedX;
    y += speedY;

    // 边界环绕
    if (x < 0) x = width;
    if (x > width) x = 0;
    if (y < 0) y = height;
    if (y > height) y = 0;
  }
}

/// 粒子绘制器
class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double connectionDistance;

  ParticlePainter({
    required this.particles,
    required this.connectionDistance,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 更新粒子位置
    for (final particle in particles) {
      particle.update(size.width, size.height);
    }

    // 绘制连接线
    for (int i = 0; i < particles.length; i++) {
      for (int j = i + 1; j < particles.length; j++) {
        final p1 = particles[i];
        final p2 = particles[j];
        
        final distance = _calculateDistance(p1.x, p1.y, p2.x, p2.y);
        
        if (distance < connectionDistance) {
          final opacity = 1 - (distance / connectionDistance);
          final paint = Paint()
            ..color = AppColors.neonCyan.withOpacity(opacity * 0.15)
            ..strokeWidth = 0.5;
          
          canvas.drawLine(
            Offset(p1.x, p1.y),
            Offset(p2.x, p2.y),
            paint,
          );
        }
      }
    }

    // 绘制粒子
    for (final particle in particles) {
      final paint = Paint()
        ..color = particle.color
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(
        Offset(particle.x, particle.y),
        particle.size,
        paint,
      );
      
      // 发光效果
      final glowPaint = Paint()
        ..color = particle.color.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      
      canvas.drawCircle(
        Offset(particle.x, particle.y),
        particle.size * 2,
        glowPaint,
      );
    }
  }

  double _calculateDistance(double x1, double y1, double x2, double y2) {
    return math.sqrt(math.pow(x2 - x1, 2) + math.pow(y2 - y1, 2));
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) => true;
}