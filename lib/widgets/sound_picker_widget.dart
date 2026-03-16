import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as path;
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import '../services/storage_service.dart';
import 'package:window_manager/window_manager.dart';

/// 音效选择器组件
/// 支持选择自定义音效文件、试听、重置为默认
class SoundPicker extends StatelessWidget {
  /// 音效名称（内部标识）
  final String soundName;
  
  /// 显示名称（中文）
  final String displayName;
  
  /// 自定义音效路径（null 表示使用默认）
  final String? customPath;
  
  /// 选择文件回调
  final Future<void> Function(String?) onPickFile;
  
  /// 试听回调
  final VoidCallback onPreview;
  
  /// 重置回调
  final VoidCallback onReset;

  const SoundPicker({
    super.key,
    required this.soundName,
    required this.displayName,
    required this.customPath,
    required this.onPickFile,
    required this.onPreview,
    required this.onReset,
  });

  /// 打开文件选择器
  Future<void> _openFilePicker() async {
    try {
      // 获取上次选择的路径
      final lastPath = StorageService().loadLastAudioPath();
      debugPrint('📁 上次音频路径: $lastPath');
      
      // 临时取消窗口置顶并让窗口失焦，让文件管理器可以前置
      final wasAlwaysOnTop = await windowManager.isAlwaysOnTop();
      
      // 1. 取消置顶
      await windowManager.setAlwaysOnTop(false);
      
      // 2. 让窗口失焦（关键：让出前台焦点）
      await windowManager.blur();
      
      // 3. 稍微延迟确保窗口状态更新
      await Future.delayed(const Duration(milliseconds: 100));
      
      // 打开文件选择器
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'ogg', 'm4a'],
        dialogTitle: '选择音效文件 - $displayName',
        initialDirectory: lastPath, // 如果为 null，file_picker 会使用默认目录
        allowCompression: false,
      );

      // 恢复窗口置顶状态
      if (wasAlwaysOnTop) {
        await windowManager.setAlwaysOnTop(true);
        await windowManager.focus();
      }

      if (result != null && result.files.single.path != null) {
        final selectedPath = result.files.single.path!;
        debugPrint('📁 选择的文件: $selectedPath');
        
        // 保存选择的目录路径（去掉文件名）
        final dirPath = path.dirname(selectedPath);
        debugPrint('📁 保存目录路径: $dirPath');
        await StorageService().saveLastAudioPath(dirPath);
        
        await onPickFile(selectedPath);
      }
    } catch (e, stackTrace) {
      // 确保出错时也恢复置顶状态
      try {
        await windowManager.setAlwaysOnTop(true);
      } catch (_) {}
      debugPrint('❌ File picker error: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCustom = customPath != null && customPath!.isNotEmpty;
    final fileName = isCustom ? path.basename(customPath!) : null;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isCustom 
              ? AppColors.neonCyan.withOpacity(0.5)
              : AppColors.bgBorder,
        ),
        boxShadow: isCustom
            ? [
                BoxShadow(
                  color: AppColors.neonCyan.withOpacity(0.1),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          // 音效名称和状态
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 第一行：名称 + 状态标签
                Row(
                  children: [
                    // 音效图标
                    Icon(
                      _getSoundIcon(),
                      size: 18,
                      color: isCustom ? AppColors.neonCyan : AppColors.textDim,
                    ),
                    const SizedBox(width: 8),
                    // 音效名称
                    Expanded(
                      child: Text(
                        displayName,
                        style: AppTextStyles.body.copyWith(
                          color: isCustom ? AppColors.textPrimary : AppColors.textDim,
                        ),
                      ),
                    ),
                    // 状态标签
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isCustom
                            ? AppColors.neonCyan.withOpacity(0.2)
                            : AppColors.bgBorder.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: isCustom
                              ? AppColors.neonCyan.withOpacity(0.5)
                              : Colors.transparent,
                        ),
                      ),
                      child: Text(
                        isCustom ? '自定义' : '默认',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: isCustom ? AppColors.neonCyan : AppColors.textDim,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                
                // 第二行：文件名（仅自定义时显示）
                if (isCustom && fileName != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const SizedBox(width: 26), // 对齐图标
                      Expanded(
                        child: Text(
                          fileName,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textDim,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          
          const SizedBox(width: 12),
          
          // 操作按钮
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 试听按钮
              _buildIconButton(
                icon: Icons.play_arrow,
                onPressed: onPreview,
                tooltip: '试听',
                color: AppColors.neonCyan,
              ),
              
              const SizedBox(width: 4),
              
              // 选择文件按钮
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _openFilePicker,
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.neonCyan.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppColors.neonCyan.withOpacity(0.5),
                      ),
                    ),
                    child: Text(
                      '选择',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.neonCyan,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 4),
              
              // 重置按钮
              _buildIconButton(
                icon: Icons.refresh,
                onPressed: isCustom ? onReset : null,
                tooltip: '重置为默认',
                color: isCustom ? AppColors.textDim : AppColors.bgBorder,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 构建图标按钮
  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required String tooltip,
    required Color color,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 18,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  /// 获取音效图标
  IconData _getSoundIcon() {
    switch (soundName) {
      case 'work_end':
        return Icons.work_history;
      case 'break_end':
        return Icons.coffee;
      case 'done':
        return Icons.celebration;
      case 'alarm':
        return Icons.alarm;
      case 'snap':
        return Icons.ads_click;
      case 'tick':
        return Icons.timer;
      default:
        return Icons.music_note;
    }
  }
}

/// 音效设置标题组件
class SoundSettingsHeader extends StatelessWidget {
  const SoundSettingsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Icon(
            Icons.music_note,
            size: 16,
            color: AppColors.neonCyan,
          ),
          const SizedBox(width: 8),
          Text(
            '音效设置',
            style: AppTextStyles.titleSmall.copyWith(color: AppColors.textDim),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 1,
              color: AppColors.bgBorder,
            ),
          ),
        ],
      ),
    );
  }
}