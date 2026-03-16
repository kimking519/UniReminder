import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import '../widgets/alarm_card.dart';
import '../widgets/hotkey_recorder_field.dart';
import '../widgets/sound_picker_widget.dart';
import '../providers/settings_provider.dart';
import '../providers/timer_provider.dart';
import '../services/storage_service.dart';
import '../services/audio_service.dart';

/// 设置面板 - 完整版（含自定义音效选择）
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    // 从 Provider 加载当前设置
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = context.read<SettingsProvider>().settings;
      // 同步自定义音效到 AudioService
      AudioService().setCustomSounds(settings);
    });
  }

  /// 保存设置到持久化存储
  void _saveSettings() {
    final settingsProvider = context.read<SettingsProvider>();
    final timerProvider = context.read<TimerProvider>();
    
    // 保存到本地存储
    StorageService().saveSettings(settingsProvider.settings.toJson());
    
    // 同步到计时器
    timerProvider.updateSettings(settingsProvider.settings);
    
    // 同步到音效服务
    AudioService().setVolume(settingsProvider.settings.volume);
    AudioService().setMuted(settingsProvider.settings.muted);
    AudioService().setCustomSounds(settingsProvider.settings);
    
    // 显示保存提示
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('设置已保存'),
        backgroundColor: AppColors.neonCyan.withOpacity(0.8),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        final settings = settingsProvider.settings;
        
        return Scaffold(
          backgroundColor: AppColors.bgPrimary,
          body: Column(
            children: [
              // 标题栏
              _buildHeader(settingsProvider),
              
              // 设置内容
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    _buildSection('计时器', [
                      _buildNumberSetting(
                        '工作时长',
                        settings.workMinutes,
                        '分钟',
                        (v) => _updateSetting(settingsProvider, 'workMinutes', v),
                        min: 1,
                        max: 120,
                      ),
                      _buildNumberSetting(
                        '休息时长',
                        settings.breakMinutes,
                        '分钟',
                        (v) => _updateSetting(settingsProvider, 'breakMinutes', v),
                        min: 1,
                        max: 30,
                      ),
                      _buildNumberSetting(
                        '循环次数',
                        settings.totalRounds,
                        '轮',
                        (v) => _updateSetting(settingsProvider, 'totalRounds', v),
                        min: 1,
                        max: 12,
                      ),
                      _buildNumberSetting(
                        '长休息时长',
                        settings.longBreakMinutes,
                        '分钟',
                        (v) => _updateSetting(settingsProvider, 'longBreakMinutes', v),
                        min: 5,
                        max: 60,
                      ),
                      _buildNumberSetting(
                        '每N轮后长休息',
                        settings.longBreakAfter,
                        '轮',
                        (v) => _updateSetting(settingsProvider, 'longBreakAfter', v),
                        min: 2,
                        max: 8,
                      ),
                      _buildSwitchSetting(
                        '无限循环',
                        settings.infiniteLoop,
                        (v) => _updateSetting(settingsProvider, 'infiniteLoop', v),
                      ),
                    ]),
                    
                    _buildSection('声音', [
                      _buildSliderSetting(
                        '提示音量',
                        settings.volume,
                        (v) => _updateSetting(settingsProvider, 'volume', v),
                      ),
                      _buildSwitchSetting(
                        '静音模式',
                        settings.muted,
                        (v) => _updateSetting(settingsProvider, 'muted', v),
                      ),
                      _buildSwitchSetting(
                        '最后10秒滴答声',
                        settings.tickSound,
                        (v) => _updateSetting(settingsProvider, 'tickSound', v),
                      ),
                    ]),
                    
                    // 音效设置（独立section）
                    _buildSoundSettingsSection(settingsProvider),
                    
                    _buildHotkeySection(settingsProvider, settings),

                    _buildSection('窗口', [
                      _buildSwitchSetting(
                        '启动时置顶',
                        settings.alwaysOnTop,
                        (v) => _updateSetting(settingsProvider, 'alwaysOnTop', v),
                      ),
                      _buildSwitchSetting(
                        '关闭时最小化到托盘',
                        settings.minimizeToTray,
                        (v) => _updateSetting(settingsProvider, 'minimizeToTray', v),
                      ),
                      _buildSwitchSetting(
                        '开机自动启动',
                        settings.launchAtStartup,
                        (v) => _updateSetting(settingsProvider, 'launchAtStartup', v),
                      ),
                      _buildNumberSetting(
                        '边缘吸附距离',
                        settings.snapThreshold,
                        'px',
                        (v) => _updateSetting(settingsProvider, 'snapThreshold', v),
                        min: 0,
                        max: 100,
                      ),
                    ]),
                    
                    _buildSection('主题', [
                      _buildColorSchemeSetting(settingsProvider),
                      _buildSwitchSetting(
                        '粒子背景',
                        settings.particleBackground,
                        (v) => _updateSetting(settingsProvider, 'particleBackground', v),
                      ),
                      _buildSwitchSetting(
                        '扫描线效果',
                        settings.scanlineEffect,
                        (v) => _updateSetting(settingsProvider, 'scanlineEffect', v),
                      ),
                    ]),
                    
                    // 保存按钮
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: ElevatedButton(
                        onPressed: _saveSettings,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.neonCyan,
                          foregroundColor: AppColors.bgPrimary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('保存设置', style: AppTextStyles.button),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 更新设置
  void _updateSetting(SettingsProvider provider, String key, dynamic value) {
    provider.updateSetting(key: key, value: value);
  }

  Widget _buildHeader(SettingsProvider provider) {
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
            onPressed: () {
              // 返回时自动保存
              _saveSettings();
              Navigator.pop(context);
            },
          ),
          const SizedBox(width: 8),
          Text('设置', style: AppTextStyles.titleMedium),
          const Spacer(),
          TextButton(
            onPressed: _saveSettings,
            child: Text('保存', style: AppTextStyles.button.copyWith(color: AppColors.neonCyan)),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            '── $title ──',
            style: AppTextStyles.titleSmall.copyWith(color: AppColors.textDim),
          ),
        ),
        ...children,
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildSwitchSetting(String label, bool value, ValueChanged<bool> onChanged) {
    return SettingItem(
      label: label,
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.neonCyan,
        activeTrackColor: AppColors.neonCyan.withOpacity(0.3),
      ),
    );
  }

  Widget _buildNumberSetting(
    String label,
    int value,
    String unit,
    ValueChanged<int> onChanged, {
    int min = 1,
    int max = 100,
  }) {
    return GestureDetector(
      onDoubleTap: () => _showNumberEditDialog(
        context,
        label,
        value,
        min,
        max,
        onChanged,
      ),
      child: SettingItem(
        label: label,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove),
              iconSize: 18,
              color: value > min ? AppColors.textDim : AppColors.bgBorder,
              onPressed: value > min ? () => onChanged(value - 1) : null,
            ),
            Container(
              width: 48,
              alignment: Alignment.center,
              child: Text(
                '$value',
                style: AppTextStyles.statsMedium,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              iconSize: 18,
              color: value < max ? AppColors.textDim : AppColors.bgBorder,
              onPressed: value < max ? () => onChanged(value + 1) : null,
            ),
            const SizedBox(width: 8),
            Text(unit, style: AppTextStyles.bodySmall),
          ],
        ),
      ),
    );
  }

  /// 显示数字编辑对话框
  void _showNumberEditDialog(
    BuildContext context,
    String label,
    int currentValue,
    int min,
    int max,
    ValueChanged<int> onChanged,
  ) {
    final controller = TextEditingController(text: currentValue.toString());
    String? errorText;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppColors.bgCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.neonCyan.withOpacity(0.3)),
              ),
              title: Text(
                label,
                style: AppTextStyles.titleSmall.copyWith(color: AppColors.neonCyan),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '请输入 $min - $max 之间的数值',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textDim),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    style: AppTextStyles.statsMedium,
                    decoration: InputDecoration(
                      hintText: '输入数值',
                      hintStyle: TextStyle(color: AppColors.textDim),
                      errorText: errorText,
                      filled: true,
                      fillColor: AppColors.bgPrimary,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.bgBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.neonCyan),
                      ),
                    ),
                    onSubmitted: (value) {
                      _validateAndSubmit(controller, min, max, onChanged, dialogContext, (error) {
                        setState(() => errorText = error);
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text('取消', style: TextStyle(color: AppColors.textDim)),
                ),
                ElevatedButton(
                  onPressed: () {
                    _validateAndSubmit(controller, min, max, onChanged, dialogContext, (error) {
                      setState(() => errorText = error);
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.neonCyan,
                    foregroundColor: AppColors.bgPrimary,
                  ),
                  child: const Text('确定'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// 验证并提交输入
  void _validateAndSubmit(
    TextEditingController controller,
    int min,
    int max,
    ValueChanged<int> onChanged,
    BuildContext dialogContext,
    void Function(String?) setError,
  ) {
    final input = int.tryParse(controller.text);
    if (input == null) {
      setError('请输入有效的数字');
      return;
    }
    if (input < min || input > max) {
      setError('数值必须在 $min - $max 之间');
      return;
    }
    onChanged(input);
    Navigator.pop(dialogContext);
  }

  Widget _buildSliderSetting(String label, double value, ValueChanged<double> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTextStyles.body),
              Text('${(value * 100).round()}%', style: AppTextStyles.bodySmall),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppColors.neonCyan,
              inactiveTrackColor: AppColors.bgBorder,
              thumbColor: AppColors.neonCyan,
              overlayColor: AppColors.neonCyan.withOpacity(0.2),
            ),
            child: Slider(
              value: value,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorSchemeSetting(SettingsProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        children: [
          Text('配色方案', style: AppTextStyles.body),
          const SizedBox(width: 16),
          _buildColorOption(provider, 0, AppColors.neonCyan, '青色'),
          const SizedBox(width: 12),
          _buildColorOption(provider, 1, AppColors.neonGreen, '绿色'),
          const SizedBox(width: 12),
          _buildColorOption(provider, 2, AppColors.neonPurple, '紫色'),
        ],
      ),
    );
  }

  Widget _buildColorOption(SettingsProvider provider, int index, Color color, String label) {
    final isSelected = provider.settings.colorSchemeIndex == index;
    return GestureDetector(
      onTap: () => _updateSetting(provider, 'colorSchemeIndex', index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : AppColors.bgBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                color: isSelected ? color : AppColors.textDim,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 快捷键设置区域
  Widget _buildHotkeySection(SettingsProvider settingsProvider, settings) {
    return _buildSection('快捷键', [
      _buildHotkeyItem(
        '呼出窗口 (全局)',
        settings.hotkeySummon,
        (v) => _updateSetting(settingsProvider, 'hotkeySummon', v),
      ),
      _buildHotkeyItem(
        '开始/暂停',
        settings.hotkeyStart,
        (v) => _updateSetting(settingsProvider, 'hotkeyStart', v),
      ),
      _buildHotkeyItem(
        '暂停',
        settings.hotkeyPause,
        (v) => _updateSetting(settingsProvider, 'hotkeyPause', v),
      ),
      _buildHotkeyItem(
        '打开设置',
        settings.hotkeySettings,
        (v) => _updateSetting(settingsProvider, 'hotkeySettings', v),
      ),
      _buildHotkeyItem(
        '最小化',
        settings.hotkeyMinimize,
        (v) => _updateSetting(settingsProvider, 'hotkeyMinimize', v),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: Text(
          '呼出为全局热键，其余仅在窗口内生效',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textDim),
        ),
      ),
    ]);
  }

  Widget _buildHotkeyItem(
    String label,
    String? value,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.body)),
          HotkeyRecorderField(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  /// 音效设置区域（使用 SoundPicker 组件）
  Widget _buildSoundSettingsSection(SettingsProvider settingsProvider) {
    final settings = settingsProvider.settings;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 标题
        const SoundSettingsHeader(),
        
        // 工作结束音效
        SoundPicker(
          soundName: 'work_end',
          displayName: '工作结束音效',
          customPath: settings.customWorkEnd,
          onPickFile: (path) async {
            _updateSetting(settingsProvider, 'customWorkEnd', path);
          },
          onPreview: () {
            final customPath = settings.customWorkEnd;
            if (customPath != null && customPath.isNotEmpty) {
              AudioService().play('work_end', customPath: customPath);
            } else {
              AudioService().playWorkEnd();
            }
          },
          onReset: () {
            _updateSetting(settingsProvider, 'customWorkEnd', null);
          },
        ),
        
        // 休息结束音效
        SoundPicker(
          soundName: 'break_end',
          displayName: '休息结束音效',
          customPath: settings.customBreakEnd,
          onPickFile: (path) async {
            _updateSetting(settingsProvider, 'customBreakEnd', path);
          },
          onPreview: () {
            final customPath = settings.customBreakEnd;
            if (customPath != null && customPath.isNotEmpty) {
              AudioService().play('break_end', customPath: customPath);
            } else {
              AudioService().playBreakEnd();
            }
          },
          onReset: () {
            _updateSetting(settingsProvider, 'customBreakEnd', null);
          },
        ),
        
        // 完成音效
        SoundPicker(
          soundName: 'done',
          displayName: '完成音效',
          customPath: settings.customDone,
          onPickFile: (path) async {
            _updateSetting(settingsProvider, 'customDone', path);
          },
          onPreview: () {
            final customPath = settings.customDone;
            if (customPath != null && customPath.isNotEmpty) {
              AudioService().play('done', customPath: customPath);
            } else {
              AudioService().playDone();
            }
          },
          onReset: () {
            _updateSetting(settingsProvider, 'customDone', null);
          },
        ),
        
        // 闹钟音效
        SoundPicker(
          soundName: 'alarm',
          displayName: '闹钟音效',
          customPath: settings.customAlarm,
          onPickFile: (path) async {
            _updateSetting(settingsProvider, 'customAlarm', path);
          },
          onPreview: () {
            final customPath = settings.customAlarm;
            if (customPath != null && customPath.isNotEmpty) {
              AudioService().play('alarm', customPath: customPath);
            } else {
              AudioService().playAlarm();
            }
          },
          onReset: () {
            _updateSetting(settingsProvider, 'customAlarm', null);
          },
        ),
        
        // 吸附音效
        SoundPicker(
          soundName: 'snap',
          displayName: '吸附音效',
          customPath: settings.customSnap,
          onPickFile: (path) async {
            _updateSetting(settingsProvider, 'customSnap', path);
          },
          onPreview: () {
            final customPath = settings.customSnap;
            if (customPath != null && customPath.isNotEmpty) {
              AudioService().play('snap', customPath: customPath);
            } else {
              AudioService().playSnap();
            }
          },
          onReset: () {
            _updateSetting(settingsProvider, 'customSnap', null);
          },
        ),
        
        // 滴答音效
        SoundPicker(
          soundName: 'tick',
          displayName: '滴答音效',
          customPath: settings.customTick,
          onPickFile: (path) async {
            _updateSetting(settingsProvider, 'customTick', path);
          },
          onPreview: () {
            final customPath = settings.customTick;
            if (customPath != null && customPath.isNotEmpty) {
              AudioService().play('tick', customPath: customPath);
            } else {
              AudioService().playTick();
            }
          },
          onReset: () {
            _updateSetting(settingsProvider, 'customTick', null);
          },
        ),
        
        const SizedBox(height: 8),
      ],
    );
  }
}