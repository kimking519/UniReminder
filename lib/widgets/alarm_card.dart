import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';

/// 闹钟卡片组件
class AlarmCard extends StatelessWidget {
  final String label;
  final String time;
  final String repeatText;
  final bool enabled;
  final VoidCallback? onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const AlarmCard({
    super.key,
    required this.label,
    required this.time,
    required this.repeatText,
    required this.enabled,
    this.onToggle,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: enabled ? AppColors.neonCyan.withOpacity(0.5) : AppColors.bgBorder,
        ),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: AppColors.neonCyan.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // 时间
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        time,
                        style: AppTextStyles.statsLarge.copyWith(
                          color: enabled ? AppColors.neonCyan : AppColors.textDim,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: AppTextStyles.body.copyWith(
                          color: enabled ? AppColors.textPrimary : AppColors.textDim,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        repeatText,
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                
                // 开关
                Switch(
                  value: enabled,
                  onChanged: (_) => onToggle?.call(),
                  activeColor: AppColors.neonCyan,
                  activeTrackColor: AppColors.neonCyan.withOpacity(0.3),
                ),
                
                // 删除按钮
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: AppColors.textDim,
                  iconSize: 20,
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 热力图组件
class StatsHeatmap extends StatelessWidget {
  final List<int> dailyMinutes;
  final int maxValue;

  const StatsHeatmap({
    super.key,
    required this.dailyMinutes,
    this.maxValue = 120,
  });

  @override
  Widget build(BuildContext context) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(7, (index) {
        final minutes = dailyMinutes.length > index ? dailyMinutes[index] : 0;
        final intensity = (minutes / maxValue).clamp(0.0, 1.0);
        
        return Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.neonCyan.withOpacity(intensity * 0.8),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: AppColors.bgBorder,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              days[index],
              style: AppTextStyles.bodySmall,
            ),
          ],
        );
      }),
    );
  }
}

/// 统计卡片组件
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? accentColor;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.bgBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, color: accentColor ?? AppColors.neonCyan, size: 20),
            const SizedBox(height: 8),
          ],
          Text(
            value,
            style: AppTextStyles.statsLarge.copyWith(
              color: accentColor ?? AppColors.neonCyan,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// 设置项组件
class SettingItem extends StatelessWidget {
  final String label;
  final Widget trailing;
  final String? subtitle;

  const SettingItem({
    super.key,
    required this.label,
    required this.trailing,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.body),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: AppTextStyles.bodySmall),
                ],
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

/// 霓虹边框容器
class NeonContainer extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const NeonContainer({
    super.key,
    required this.child,
    required this.borderColor,
    this.borderRadius = 12,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        border: Border.all(color: borderColor.withOpacity(0.8), width: 1),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: borderColor.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: borderColor.withOpacity(0.1),
            blurRadius: 40,
            spreadRadius: 8,
          ),
        ],
      ),
      child: child,
    );
  }
}