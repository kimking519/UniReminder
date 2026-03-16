import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../theme/colors.dart';
import '../theme/text_styles.dart';
import '../models/alarm.dart';
import '../widgets/alarm_card.dart';

/// 闹钟管理面板
class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  final List<Alarm> _alarms = [];
  final Uuid _uuid = const Uuid();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Column(
        children: [
          // 标题栏
          _buildHeader(context),
          
          // 闹钟列表
          Expanded(
            child: _alarms.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _alarms.length,
                    itemBuilder: (context, index) {
                      final alarm = _alarms[index];
                      return AlarmCard(
                        label: alarm.label,
                        time: alarm.timeString,
                        repeatText: alarm.repeatDescription,
                        enabled: alarm.enabled,
                        onToggle: () => _toggleAlarm(alarm.id),
                        onEdit: () => _editAlarm(alarm),
                        onDelete: () => _deleteAlarm(alarm.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      
      // 添加按钮
      floatingActionButton: FloatingActionButton(
        onPressed: _addAlarm,
        backgroundColor: AppColors.neonCyan,
        child: const Icon(Icons.add, color: AppColors.bgPrimary),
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
          Text('闹钟管理', style: AppTextStyles.titleMedium),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.alarm,
            size: 64,
            color: AppColors.textDim,
          ),
          const SizedBox(height: 16),
          Text(
            '暂无闹钟',
            style: AppTextStyles.titleMedium.copyWith(color: AppColors.textDim),
          ),
          const SizedBox(height: 8),
          Text(
            '点击右下角按钮添加闹钟',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  void _addAlarm() {
    _showAlarmDialog(null);
  }

  void _editAlarm(Alarm alarm) {
    _showAlarmDialog(alarm);
  }

  void _toggleAlarm(String id) {
    setState(() {
      final index = _alarms.indexWhere((a) => a.id == id);
      if (index != -1) {
        _alarms[index] = _alarms[index].copyWith(
          enabled: !_alarms[index].enabled,
        );
      }
    });
  }

  void _deleteAlarm(String id) {
    setState(() {
      _alarms.removeWhere((a) => a.id == id);
    });
  }

  void _showAlarmDialog(Alarm? alarm) {
    final isEditing = alarm != null;
    final labelController = TextEditingController(text: alarm?.label ?? '提醒');
    TimeOfDay selectedTime = alarm?.time ?? TimeOfDay.now();
    AlarmRepeat selectedRepeat = alarm?.repeat ?? AlarmRepeat.once;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.bgCard,
              title: Text(
                isEditing ? '编辑闹钟' : '添加闹钟',
                style: AppTextStyles.titleMedium,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 标签输入
                  TextField(
                    controller: labelController,
                    style: AppTextStyles.body,
                    decoration: InputDecoration(
                      labelText: '标签',
                      labelStyle: AppTextStyles.bodySmall,
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: AppColors.bgBorder),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: AppColors.neonCyan),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // 时间选择
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('时间', style: AppTextStyles.body),
                    trailing: Text(
                      '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                      style: AppTextStyles.statsMedium.copyWith(
                        color: AppColors.neonCyan,
                      ),
                    ),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: selectedTime,
builder: (context, child) {
                          return Theme(
                            data: ThemeData.dark().copyWith(
                              colorScheme: ThemeData.dark().colorScheme.copyWith(
                                primary: AppColors.neonCyan,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (time != null) {
                        setDialogState(() => selectedTime = time);
                      }
                    },
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // 重复选项
                  DropdownButtonFormField<AlarmRepeat>(
                    value: selectedRepeat,
                    style: AppTextStyles.body,
                    dropdownColor: AppColors.bgCard,
                    decoration: InputDecoration(
                      labelText: '重复',
                      labelStyle: AppTextStyles.bodySmall,
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: AppColors.bgBorder),
                      ),
                    ),
                    items: AlarmRepeat.values.map((repeat) {
                      return DropdownMenuItem(
                        value: repeat,
                        child: Text(_getRepeatText(repeat)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selectedRepeat = value);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    '取消',
                    style: AppTextStyles.body.copyWith(color: AppColors.textDim),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final newAlarm = Alarm(
                      id: alarm?.id ?? _uuid.v4(),
                      label: labelController.text,
                      time: selectedTime,
                      repeat: selectedRepeat,
                      enabled: alarm?.enabled ?? true,
                    );
                    
                    setState(() {
                      if (isEditing) {
                        final index = _alarms.indexWhere((a) => a.id == alarm.id);
                        if (index != -1) {
                          _alarms[index] = newAlarm;
                        }
                      } else {
                        _alarms.add(newAlarm);
                      }
                    });
                    
                    Navigator.pop(context);
                  },
                  child: Text(
                    isEditing ? '保存' : '添加',
                    style: AppTextStyles.body.copyWith(color: AppColors.neonCyan),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _getRepeatText(AlarmRepeat repeat) {
    switch (repeat) {
      case AlarmRepeat.once:
        return '单次';
      case AlarmRepeat.daily:
        return '每天';
      case AlarmRepeat.weekdays:
        return '工作日';
      case AlarmRepeat.weekends:
        return '周末';
    }
  }
}