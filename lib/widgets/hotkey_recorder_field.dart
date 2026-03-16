import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/colors.dart';
import '../theme/text_styles.dart';

/// 快捷键录入组件
/// 点击进入录入模式，按下键组合后自动保存；Escape 或 5 秒超时取消
class HotkeyRecorderField extends StatefulWidget {
  /// 当前存储的快捷键字符串（如 "ctrl+shift+f"），null 表示未设置
  final String? value;

  /// 值变更回调：传入新的快捷键字符串，传入 null 表示清除
  final ValueChanged<String?>? onChanged;

  const HotkeyRecorderField({
    super.key,
    this.value,
    this.onChanged,
  });

  @override
  State<HotkeyRecorderField> createState() => _HotkeyRecorderFieldState();
}

class _HotkeyRecorderFieldState extends State<HotkeyRecorderField> {
  final FocusNode _focusNode = FocusNode();
  bool _isRecording = false;
  Timer? _autoStopTimer;

  @override
  void dispose() {
    _autoStopTimer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  void _startRecording() {
    setState(() => _isRecording = true);
    _focusNode.requestFocus();
    _autoStopTimer?.cancel();
    _autoStopTimer = Timer(const Duration(seconds: 5), _stopRecording);
  }

  void _stopRecording() {
    _autoStopTimer?.cancel();
    if (mounted) {
      setState(() => _isRecording = false);
      _focusNode.unfocus();
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (!_isRecording) return KeyEventResult.ignored;
    if (event is! KeyDownEvent) return KeyEventResult.handled;

    // 忽略纯修饰键
    final modifierKeys = <LogicalKeyboardKey>{
      LogicalKeyboardKey.control,
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.controlRight,
      LogicalKeyboardKey.shift,
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.shiftRight,
      LogicalKeyboardKey.alt,
      LogicalKeyboardKey.altLeft,
      LogicalKeyboardKey.altRight,
      LogicalKeyboardKey.meta,
      LogicalKeyboardKey.metaLeft,
      LogicalKeyboardKey.metaRight,
      LogicalKeyboardKey.capsLock,
      LogicalKeyboardKey.numLock,
    };

    if (modifierKeys.contains(event.logicalKey)) {
      return KeyEventResult.handled;
    }

    // Escape：取消录入
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _stopRecording();
      return KeyEventResult.handled;
    }

    // 构建快捷键字符串
    final parts = <String>[];
    if (HardwareKeyboard.instance.isControlPressed) parts.add('ctrl');
    if (HardwareKeyboard.instance.isAltPressed) parts.add('alt');
    if (HardwareKeyboard.instance.isShiftPressed) parts.add('shift');
    if (HardwareKeyboard.instance.isMetaPressed) parts.add('meta');

    final keyString = _logicalKeyToString(event.logicalKey);
    if (keyString == null) {
      // 不支持的键，忽略
      return KeyEventResult.handled;
    }

    parts.add(keyString);
    final hotkeyString = parts.join('+');

    widget.onChanged?.call(hotkeyString);
    _stopRecording();
    return KeyEventResult.handled;
  }

  /// 将 LogicalKeyboardKey 转换为存储格式字符串
  static String? _logicalKeyToString(LogicalKeyboardKey key) {
    final specialKeys = <LogicalKeyboardKey, String>{
      LogicalKeyboardKey.space: 'space',
      LogicalKeyboardKey.enter: 'enter',
      LogicalKeyboardKey.tab: 'tab',
      LogicalKeyboardKey.backspace: 'backspace',
      LogicalKeyboardKey.delete: 'delete',
      LogicalKeyboardKey.home: 'home',
      LogicalKeyboardKey.end: 'end',
      LogicalKeyboardKey.pageUp: 'pageup',
      LogicalKeyboardKey.pageDown: 'pagedown',
      LogicalKeyboardKey.arrowUp: 'up',
      LogicalKeyboardKey.arrowDown: 'down',
      LogicalKeyboardKey.arrowLeft: 'left',
      LogicalKeyboardKey.arrowRight: 'right',
      LogicalKeyboardKey.f1: 'f1',
      LogicalKeyboardKey.f2: 'f2',
      LogicalKeyboardKey.f3: 'f3',
      LogicalKeyboardKey.f4: 'f4',
      LogicalKeyboardKey.f5: 'f5',
      LogicalKeyboardKey.f6: 'f6',
      LogicalKeyboardKey.f7: 'f7',
      LogicalKeyboardKey.f8: 'f8',
      LogicalKeyboardKey.f9: 'f9',
      LogicalKeyboardKey.f10: 'f10',
      LogicalKeyboardKey.f11: 'f11',
      LogicalKeyboardKey.f12: 'f12',
    };

    if (specialKeys.containsKey(key)) return specialKeys[key];

    // 字母键和数字键：使用 keyLabel 的小写形式
    final label = key.keyLabel;
    if (label.length == 1) return label.toLowerCase();

    return null;
  }

  /// 将存储格式转换为显示格式（如 "ctrl+shift+f" → "Ctrl+Shift+F"）
  static String _formatDisplay(String hotkeyString) {
    return hotkeyString.split('+').map((part) {
      switch (part.toLowerCase()) {
        case 'ctrl':
          return 'Ctrl';
        case 'shift':
          return 'Shift';
        case 'alt':
          return 'Alt';
        case 'meta':
          return 'Win';
        default:
          return part.toUpperCase();
      }
    }).join('+');
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = widget.value != null && widget.value!.isNotEmpty;
    final displayText = _isRecording
        ? '请按下键组合...'
        : (hasValue ? _formatDisplay(widget.value!) : '点击录入');

    final borderColor = _isRecording
        ? AppColors.neonCyan
        : (hasValue ? AppColors.neonCyan.withOpacity(0.5) : AppColors.bgBorder);

    return Focus(
      focusNode: _focusNode,
      onKeyEvent: _handleKeyEvent,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _isRecording ? _stopRecording : _startRecording,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              constraints: const BoxConstraints(minWidth: 120),
              decoration: BoxDecoration(
                color: _isRecording
                    ? AppColors.neonCyan.withOpacity(0.08)
                    : AppColors.bgCard,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: borderColor,
                  width: _isRecording ? 1.5 : 1.0,
                ),
              ),
              child: Text(
                displayText,
                style: AppTextStyles.body.copyWith(
                  color: _isRecording
                      ? AppColors.neonCyan
                      : (hasValue ? AppColors.textPrimary : AppColors.textDim),
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          // 清除按钮（仅在有值时显示）
          if (hasValue && !_isRecording) ...[
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () => widget.onChanged?.call(null),
              child: Icon(
                Icons.close,
                size: 14,
                color: AppColors.textDim,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
