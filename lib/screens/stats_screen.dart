import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import '../widgets/alarm_card.dart';

/// 统计面板
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Column(
        children: [
          // 标题栏
          _buildHeader(context),
          
          // 统计内容
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 总览卡片
                _buildOverviewCards(),
                
                const SizedBox(height: 24),
                
                // 热力图
                _buildHeatmap(),
                
                const SizedBox(height: 24),
                
                // 统计数据
                _buildStatsGrid(),
                
                const SizedBox(height: 24),
                
                // 最近记录
                _buildRecentSessions(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.bgBorder),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            color: AppColors.textPrimary,
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Text('专注统计', style: AppTextStyles.titleMedium),
        ],
      ),
    );
  }

  Widget _buildOverviewCards() {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            label: '今日专注',
            value: '0h 0m',
            icon: Icons.today,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            label: '本周专注',
            value: '0h 0m',
            icon: Icons.weekend,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            label: '累计专注',
            value: '0h 0m',
            icon: Icons.all_inclusive,
          ),
        ),
      ],
    );
  }

  Widget _buildHeatmap() {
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
          Text(
            '过去7天热力图',
            style: AppTextStyles.titleSmall,
          ),
          const SizedBox(height: 16),
          const StatsHeatmap(
            dailyMinutes: [0, 0, 0, 0, 0, 0, 0],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            label: '连续专注',
            value: '0 天',
            icon: Icons.local_fire_department,
            accentColor: AppColors.neonOrange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            label: '最长单次',
            value: '0m',
            icon: Icons.emoji_events,
            accentColor: AppColors.neonPurple,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            label: '完成率',
            value: '0%',
            icon: Icons.check_circle,
            accentColor: AppColors.neonGreen,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentSessions() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.bgBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '最近记录',
              style: AppTextStyles.titleSmall,
            ),
          ),
          
          // 空状态
          Padding(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.history,
                    size: 48,
                    color: AppColors.textDim,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '暂无专注记录',
                    style: AppTextStyles.bodyDim,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '开始你的第一个专注周期吧！',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}