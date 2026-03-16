import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';

/// 自定义标题栏组件
/// 无边框窗口的拖拽标题栏
class CustomTitleBar extends StatelessWidget {
  /// 标题
  final String title;

  /// 主题颜色
  final Color accentColor;

  /// 置顶按钮回调
  final VoidCallback? onTogglePin;

  /// 是否置顶
  final bool isPinned;

  /// 统计按钮回调
  final VoidCallback? onStats;

  /// 闹钟按钮回调
  final VoidCallback? onAlarm;

  /// 设置按钮回调
  final VoidCallback? onSettings;

  /// 最小化按钮回调
  final VoidCallback? onMinimize;

  /// 关闭按钮回调
  final VoidCallback? onClose;

  /// 是否迷你模式
  final bool isMiniMode;

  /// 迷你模式切换回调
  final VoidCallback? onToggleMini;

  const CustomTitleBar({
    super.key,
    required this.title,
    required this.accentColor,
    this.onTogglePin,
    this.isPinned = true,
    this.onStats,
    this.onAlarm,
    this.onSettings,
    this.onMinimize,
    this.onClose,
    this.isMiniMode = false,
    this.onToggleMini,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: isMiniMode ? 28 : 40,
      padding: EdgeInsets.symmetric(horizontal: isMiniMode ? 8 : 12),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        border: Border(
          bottom: BorderSide(
            color: AppColors.bgBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // 左侧品牌
          if (!isMiniMode) ...[
            Icon(
              Icons.bolt,
              color: accentColor,
              size: 14,
            ),
            const SizedBox(width: 6),
            Text(
              title.toUpperCase(),
              style: AppTextStyles.titleSmall.copyWith(
                color: accentColor,
                letterSpacing: 3,
              ),
            ),
          ] else
            Icon(
              Icons.bolt,
              color: accentColor,
              size: 12,
            ),

          const Spacer(),

          // 右侧按钮
          if (isMiniMode) ...[
            _buildMiniButton(
              icon: Icons.crop_square,
              onPressed: onToggleMini,
              tooltip: '退出迷你模式',
            ),
            const SizedBox(width: 4),
            _buildMiniButton(
              icon: Icons.close,
              onPressed: onClose,
              tooltip: '关闭',
            ),
          ] else ...[
            _buildButton(
              icon: isPinned ? Icons.push_pin : Icons.push_pin_outlined,
              onPressed: onTogglePin,
              tooltip: isPinned ? '取消置顶' : '置顶',
              isActive: isPinned,
            ),
            _buildButton(
              icon: Icons.bar_chart,
              onPressed: onStats,
              tooltip: '统计',
            ),
            _buildButton(
              icon: Icons.alarm,
              onPressed: onAlarm,
              tooltip: '闹钟',
            ),
            _buildButton(
              icon: Icons.settings,
              onPressed: onSettings,
              tooltip: '设置',
            ),
            const SizedBox(width: 4),
            Container(
              width: 1,
              height: 16,
              color: AppColors.bgBorder,
            ),
            const SizedBox(width: 4),
            _buildButton(
              icon: Icons.minimize,
              onPressed: onMinimize,
              tooltip: '最小化',
            ),
            _buildButton(
              icon: Icons.close,
              onPressed: onClose,
              tooltip: '关闭',
              isClose: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    VoidCallback? onPressed,
    String? tooltip,
    bool isActive = false,
    bool isClose = false,
  }) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(4),
          child: Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 16,
              color: isClose
                  ? AppColors.neonRed
                  : isActive
                      ? accentColor
                      : AppColors.textDim,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniButton({
    required IconData icon,
    VoidCallback? onPressed,
    String? tooltip,
  }) {
    return Tooltip(
      message: tooltip ?? '',
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 12,
            color: AppColors.textDim,
          ),
        ),
      ),
    );
  }
}

/// 状态标签组件
class StatusLabel extends StatelessWidget {
  final String label;
  final Color color;
  final bool isMini;

  const StatusLabel({
    super.key,
    required this.label,
    required this.color,
    this.isMini = false,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: (isMini ? AppTextStyles.statusLabelMini : AppTextStyles.statusLabel)
          .copyWith(color: color),
    );
  }
}

/// 状态标签组件（带动画）
class AnimatedStatusLabel extends StatefulWidget {
  final String label;
  final Color color;
  final bool isMini;

  const AnimatedStatusLabel({
    super.key,
    required this.label,
    required this.color,
    this.isMini = false,
  });

  @override
  State<AnimatedStatusLabel> createState() => _AnimatedStatusLabelState();
}

class _AnimatedStatusLabelState extends State<AnimatedStatusLabel> {
  String _previousLabel = '';

  @override
  void didUpdateWidget(AnimatedStatusLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.label != widget.label) {
      _previousLabel = oldWidget.label;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 150),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (currentChild, previousChildren) {
        return currentChild ?? const SizedBox.shrink();
      },
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Text(
        widget.label,
        key: ValueKey(widget.label),
        style: (widget.isMini ? AppTextStyles.statusLabelMini : AppTextStyles.statusLabel)
            .copyWith(color: widget.color),
      ),
    );
  }
}

/// 轮次指示器
class RoundIndicator extends StatelessWidget {
  final int current;
  final int total;
  final Color color;

  const RoundIndicator({
    super.key,
    required this.current,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      '$current / $total',
      style: AppTextStyles.bodySmall.copyWith(color: color.withOpacity(0.7)),
    );
  }
}