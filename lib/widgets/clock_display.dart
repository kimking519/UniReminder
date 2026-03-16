import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';

/// 单个数字组件，使用 AnimatedSwitcher 确保无重叠
class _AnimatedDigit extends StatefulWidget {
  final String digit;
  final Color color;
  final double fontSize;

  const _AnimatedDigit({
    required this.digit,
    required this.color,
    required this.fontSize,
  });

  @override
  State<_AnimatedDigit> createState() => _AnimatedDigitState();
}

class _AnimatedDigitState extends State<_AnimatedDigit> {
  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 150),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      // 关键：layoutBuilder 只显示当前子组件，不重叠
      layoutBuilder: (currentChild, previousChildren) {
        return currentChild ?? const SizedBox.shrink();
      },
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.2),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Text(
        widget.digit,
        // 关键：ValueKey 确保每个数字值对应唯一组件
        key: ValueKey(widget.digit),
        style: AppTextStyles.clockDisplay.copyWith(
          fontSize: widget.fontSize,
          color: widget.color,
          shadows: [
            Shadow(color: widget.color, blurRadius: 10),
            Shadow(color: widget.color, blurRadius: 30),
            Shadow(color: widget.color.withValues(alpha: 0.5), blurRadius: 60),
          ],
        ),
      ),
    );
  }
}

/// 数字时钟显示组件
/// 每个数字独立动画，避免整体切换的重叠问题
class ClockDisplay extends StatefulWidget {
  /// 时间字符串 (MM:SS)
  final String timeString;

  /// 文字颜色
  final Color color;

  /// 是否显示 Glitch 效果
  final bool showGlitch;

  /// 字体大小
  final double fontSize;

  const ClockDisplay({
    super.key,
    required this.timeString,
    required this.color,
    this.showGlitch = false,
    this.fontSize = 72,
  });

  @override
  State<ClockDisplay> createState() => _ClockDisplayState();
}

class _ClockDisplayState extends State<ClockDisplay>
    with SingleTickerProviderStateMixin {
  late AnimationController _glitchController;
  int _glitchCount = 0;

  // 添加防抖变量，避免状态快速变化
  String _lastTimeString = '';
  bool _lastShowGlitch = false;

  // 添加更新节流机制
  DateTime? _lastUpdateTime;

  @override
  void initState() {
    super.initState();
    _glitchController = AnimationController(
      duration: const Duration(milliseconds: 50),
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(ClockDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 添加防抖机制 - 防止更新过于频繁
    final now = DateTime.now();
    if (_lastUpdateTime != null) {
      final timeDiff = now.difference(_lastUpdateTime!).inMilliseconds;
      // 如果距离上次更新小于 50ms，则忽略本次更新
      if (timeDiff < 50) {
        return;
      }
    }

    _lastUpdateTime = now;

    if (widget.showGlitch && !oldWidget.showGlitch) {
      if(mounted) {
        // 使用WidgetsBinding.scheduleFrameCallback而不是scheduleMicrotask
        WidgetsBinding.instance.scheduleFrameCallback((_) {
          if (mounted) {
            _startGlitch();
          }
        });
      }
    } else if (!widget.showGlitch && oldWidget.showGlitch) {
      // 如果新状态不显示glitch，停止动画
      _glitchController.stop();
      _glitchController.reset();
    }

    // 更新记录的值
    _lastTimeString = widget.timeString;
    _lastShowGlitch = widget.showGlitch;
  }

  void _startGlitch() {
    _glitchCount = 0;
    _runGlitch();
  }

  void _runGlitch() {
    if (_glitchCount >= 40 || !widget.showGlitch || _glitchController.isAnimating) return; // 2秒 (40 * 50ms)

    _glitchController.forward().then((_) {
      _glitchController.reset();
      _glitchCount++;
      if (widget.showGlitch && mounted && _glitchCount < 40) {
        // 使用addPostFrameCallback替代scheduleMicrotask
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _runGlitch();
          }
        });
      }
    }).catchError((error) {
      // 处理可能的动画错误
      print('Glitch animation error: $error');
    });
  }

  @override
  void dispose() {
    // 确保动画控制器被正确释放
    _glitchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 解析时间字符串，处理各种边界情况
    List<String> timeParts = widget.timeString.split(':');
    String minutes = timeParts.length > 0 ? timeParts[0] : '00';
    String seconds = timeParts.length > 1 ? timeParts[1] : '00';

    // 确保分钟和秒钟字符串至少有2位数字
    if (minutes.length < 2) minutes = '0${minutes.padLeft(1, '0')}';
    if (seconds.length < 2) seconds = '0${seconds.padLeft(1, '0')}';

    if (widget.showGlitch && _glitchController.isAnimating) {
      return _buildGlitchDisplay(minutes, seconds);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        // 分钟十位
        _AnimatedDigit(
          digit: minutes.length > 0 ? minutes[0] : '0',
          color: widget.color,
          fontSize: widget.fontSize,
        ),
        // 分钟个位
        _AnimatedDigit(
          digit: minutes.length > 1 ? minutes[1] : (minutes.length > 0 ? minutes[0] : '0'),
          color: widget.color,
          fontSize: widget.fontSize,
        ),
        _buildColon(),
        // 秒钟十位
        _AnimatedDigit(
          digit: seconds.length > 0 ? seconds[0] : '0',
          color: widget.color,
          fontSize: widget.fontSize,
        ),
        // 秒钟个位
        _AnimatedDigit(
          digit: seconds.length > 1 ? seconds[1] : (seconds.length > 0 ? seconds[0] : '0'),
          color: widget.color,
          fontSize: widget.fontSize,
        ),
      ],
    );
  }

  Widget _buildColon() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        ':',
        style: AppTextStyles.clockDisplay.copyWith(
          fontSize: widget.fontSize,
          color: widget.color,
          shadows: [
            Shadow(color: widget.color, blurRadius: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildGlitchDisplay(String minutes, String seconds) {
    // 随机偏移产生 Glitch 效果
    final randomOffset = (DateTime.now().microsecondsSinceEpoch % 6) - 3.0;

    // 确保时间字符串不是空的，避免索引错误
    final safeMinutes = minutes.isNotEmpty ? minutes : '00';
    final safeSeconds = seconds.isNotEmpty ? seconds : '00';

    return Stack(
      children: [
        // 红色色差层
        Transform.translate(
          offset: Offset(randomOffset - 2, 0),
          child: Text(
            '$safeMinutes:$safeSeconds',
            style: AppTextStyles.clockDisplay.copyWith(
              fontSize: widget.fontSize,
              color: AppColors.neonRed.withValues(alpha: 0.7),
            ),
          ),
        ),
        // 青色色差层
        Transform.translate(
          offset: Offset(randomOffset + 2, 0),
          child: Text(
            '$safeMinutes:$safeSeconds',
            style: AppTextStyles.clockDisplay.copyWith(
              fontSize: widget.fontSize,
              color: AppColors.neonCyan.withValues(alpha: 0.7),
            ),
          ),
        ),
        // 主文字
        Transform.translate(
          offset: Offset(randomOffset, 0),
          child: Row(
            key: ValueKey('${widget.timeString}_glitch'),
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              _AnimatedDigit(
                digit: safeMinutes.length > 0 ? safeMinutes[0] : '0',
                color: widget.color,
                fontSize: widget.fontSize,
              ),
              _AnimatedDigit(
                digit: safeMinutes.length > 1 ? safeMinutes[1] : (safeMinutes.length > 0 ? safeMinutes[0] : '0'),
                color: widget.color,
                fontSize: widget.fontSize,
              ),
              _buildColon(),
              _AnimatedDigit(
                digit: safeSeconds.length > 0 ? safeSeconds[0] : '0',
                color: widget.color,
                fontSize: widget.fontSize,
              ),
              _AnimatedDigit(
                digit: safeSeconds.length > 1 ? safeSeconds[1] : (safeSeconds.length > 0 ? safeSeconds[0] : '0'),
                color: widget.color,
                fontSize: widget.fontSize,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 迷你模式时钟显示
class ClockDisplayMini extends StatelessWidget {
  final String timeString;
  final Color color;

  const ClockDisplayMini({
    super.key,
    required this.timeString,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      timeString,
      style: AppTextStyles.clockDisplayMini.copyWith(
        color: color,
        shadows: [
          Shadow(color: color, blurRadius: 8),
        ],
      ),
    );
  }
}