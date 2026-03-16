import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';

/// 控制按钮组组件
/// 开始/暂停/重置/跳过 按钮
class ControlButtons extends StatelessWidget {
  /// 是否正在运行
  final bool isRunning;
  
  /// 是否暂停
  final bool isPaused;
  
  /// 按钮颜色
  final Color color;
  
  /// 开始按钮回调
  final VoidCallback? onStart;
  
  /// 暂停按钮回调
  final VoidCallback? onPause;
  
  /// 继续按钮回调
  final VoidCallback? onResume;
  
  /// 重置按钮回调
  final VoidCallback? onReset;
  
  /// 跳过按钮回调
  final VoidCallback? onSkip;
  
  /// 按钮尺寸
  final double buttonSize;

  const ControlButtons({
    super.key,
    required this.isRunning,
    required this.isPaused,
    required this.color,
    this.onStart,
    this.onPause,
    this.onResume,
    this.onReset,
    this.onSkip,
    this.buttonSize = 56,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 重置按钮
        _ControlButton(
          key: const ValueKey('reset'),
          icon: Icons.refresh,
          onPressed: onReset,
          color: AppColors.textDim,
          size: buttonSize * 0.7,
          tooltip: '重置',
        ),
        
        const SizedBox(width: 16),
        
        // 主按钮（开始/暂停/继续）
        _buildMainButton(),
        
        const SizedBox(width: 16),
        
        // 跳过按钮（始终渲染，用 Opacity 控制可见性，避免 widget 类型切换导致的灰闪）
        Opacity(
          opacity: (isRunning || isPaused) ? 1.0 : 0.0,
          child: IgnorePointer(
            ignoring: !(isRunning || isPaused),
            child: _ControlButton(
              key: const ValueKey('skip'),
              icon: Icons.skip_next,
              onPressed: onSkip,
              color: color.withOpacity(0.7),
              size: buttonSize * 0.7,
              tooltip: '跳过',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMainButton() {
    IconData icon;
    VoidCallback? onPressed;
    Color buttonColor = color;

    if (isRunning) {
      icon = Icons.pause;
      onPressed = onPause;
    } else if (isPaused) {
      icon = Icons.play_arrow;
      onPressed = onResume;
    } else {
      icon = Icons.play_arrow;
      onPressed = onStart;
    }

    return _ControlButton(
      key: const ValueKey('main'),
      icon: icon,
      onPressed: onPressed,
      color: buttonColor,
      size: buttonSize,
      isPrimary: true,
      tooltip: isRunning ? '暂停' : (isPaused ? '继续' : '开始'),
    );
  }
}

/// 单个控制按钮
class _ControlButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color color;
  final double size;
  final bool isPrimary;
  final String? tooltip;

  const _ControlButton({
    super.key,
    required this.icon,
    this.onPressed,
    required this.color,
    required this.size,
    this.isPrimary = false,
    this.tooltip,
  });

  @override
  State<_ControlButton> createState() => _ControlButtonState();
}

class _ControlButtonState extends State<_ControlButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip ?? '',
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _isHovered
                  ? widget.color.withOpacity(0.15)
                  : Colors.transparent,
              border: Border.all(
                color: widget.color.withOpacity(_isHovered ? 0.8 : 0.5),
                width: widget.isPrimary ? 2 : 1.5,
              ),
              boxShadow: widget.isPrimary && _isHovered
                  ? [
                      BoxShadow(
                        color: widget.color.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              widget.icon,
              size: widget.size * 0.5,
              color: widget.color,
            ),
          ),
        ),
      ),
    );
  }
}

/// 迷你模式控制按钮
class ControlButtonsMini extends StatelessWidget {
  final bool isRunning;
  final bool isPaused;
  final Color color;
  final VoidCallback? onStart;
  final VoidCallback? onPause;
  final VoidCallback? onResume;
  final VoidCallback? onReset;

  const ControlButtonsMini({
    super.key,
    required this.isRunning,
    required this.isPaused,
    required this.color,
    this.onStart,
    this.onPause,
    this.onResume,
    this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isRunning && !isPaused)
          IconButton(
            icon: const Icon(Icons.play_arrow),
            color: color,
            iconSize: 24,
            onPressed: onStart,
            tooltip: '开始',
          ),
        if (isRunning)
          IconButton(
            icon: const Icon(Icons.pause),
            color: color,
            iconSize: 24,
            onPressed: onPause,
            tooltip: '暂停',
          ),
        if (isPaused)
          IconButton(
            icon: const Icon(Icons.play_arrow),
            color: color,
            iconSize: 24,
            onPressed: onResume,
            tooltip: '继续',
          ),
        IconButton(
          icon: const Icon(Icons.refresh),
          color: AppColors.textDim,
          iconSize: 20,
          onPressed: onReset,
          tooltip: '重置',
        ),
      ],
    );
  }
}