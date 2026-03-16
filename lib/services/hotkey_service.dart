import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';

import '../models/app_settings.dart';
import 'window_service.dart';

/// 全局热键服务
/// 管理「呼出窗口」的全局热键（通过 hotkey_manager 注册到系统）
/// 其他快捷键（开始/暂停/设置/最小化）为窗口内快捷键，由 main_screen.dart 处理
class HotkeyService {
  static final HotkeyService _instance = HotkeyService._internal();
  factory HotkeyService() => _instance;
  HotkeyService._internal();

  HotKey? _summonHotKey;

  /// 初始化：清理旧注册，注册当前设置中的呼出热键
  Future<void> init(AppSettings settings) async {
    await hotKeyManager.unregisterAll();
    _summonHotKey = null;
    if (settings.hotkeySummon != null) {
      await _registerSummon(settings.hotkeySummon!);
    }
  }

  /// 更新呼出热键（用户在设置中修改时调用）
  Future<void> updateSummonHotkey(String? hotkeyString) async {
    if (_summonHotKey != null) {
      await hotKeyManager.unregister(_summonHotKey!);
      _summonHotKey = null;
    }
    if (hotkeyString != null && hotkeyString.isNotEmpty) {
      await _registerSummon(hotkeyString);
    }
  }

  /// 释放所有已注册的全局热键（应在 App 退出时调用）
  Future<void> dispose() async {
    await hotKeyManager.unregisterAll();
    _summonHotKey = null;
  }

  // ==================== 私有方法 ====================

  Future<void> _registerSummon(String hotkeyString) async {
    final hotKey = _parseHotkeyString(hotkeyString);
    if (hotKey == null) return;
    _summonHotKey = hotKey;
    await hotKeyManager.register(
      hotKey,
      keyDownHandler: (_) async {
        await WindowService().show();
      },
    );
  }

  /// 将存储格式字符串（如 "ctrl+shift+f"）解析为 HotKey 对象
  HotKey? _parseHotkeyString(String s) {
    final parts = s.toLowerCase().split('+');
    if (parts.isEmpty) return null;

    final keyString = parts.last;
    final modifierStrings = parts.sublist(0, parts.length - 1);

    final logicalKey = stringToLogicalKey(keyString);
    if (logicalKey == null) return null;

    final modifiers = modifierStrings
        .map(_stringToHotKeyModifier)
        .whereType<HotKeyModifier>()
        .toList();

    return HotKey(
      key: logicalKey,
      modifiers: modifiers.isNotEmpty ? modifiers : null,
      scope: HotKeyScope.system,
    );
  }

  static HotKeyModifier? _stringToHotKeyModifier(String s) {
    switch (s) {
      case 'ctrl':
        return HotKeyModifier.control;
      case 'shift':
        return HotKeyModifier.shift;
      case 'alt':
        return HotKeyModifier.alt;
      case 'meta':
        return HotKeyModifier.meta;
      default:
        return null;
    }
  }

  /// 将存储格式的键名（如 "f", "f1", "space"）转换为 LogicalKeyboardKey
  /// 供 HotkeyService（全局热键）和 main_screen.dart（窗口内快捷键）共用
  static LogicalKeyboardKey? stringToLogicalKey(String s) {
    const map = <String, LogicalKeyboardKey>{
      // 字母键
      'a': LogicalKeyboardKey.keyA,
      'b': LogicalKeyboardKey.keyB,
      'c': LogicalKeyboardKey.keyC,
      'd': LogicalKeyboardKey.keyD,
      'e': LogicalKeyboardKey.keyE,
      'f': LogicalKeyboardKey.keyF,
      'g': LogicalKeyboardKey.keyG,
      'h': LogicalKeyboardKey.keyH,
      'i': LogicalKeyboardKey.keyI,
      'j': LogicalKeyboardKey.keyJ,
      'k': LogicalKeyboardKey.keyK,
      'l': LogicalKeyboardKey.keyL,
      'm': LogicalKeyboardKey.keyM,
      'n': LogicalKeyboardKey.keyN,
      'o': LogicalKeyboardKey.keyO,
      'p': LogicalKeyboardKey.keyP,
      'q': LogicalKeyboardKey.keyQ,
      'r': LogicalKeyboardKey.keyR,
      's': LogicalKeyboardKey.keyS,
      't': LogicalKeyboardKey.keyT,
      'u': LogicalKeyboardKey.keyU,
      'v': LogicalKeyboardKey.keyV,
      'w': LogicalKeyboardKey.keyW,
      'x': LogicalKeyboardKey.keyX,
      'y': LogicalKeyboardKey.keyY,
      'z': LogicalKeyboardKey.keyZ,
      // 数字键
      '0': LogicalKeyboardKey.digit0,
      '1': LogicalKeyboardKey.digit1,
      '2': LogicalKeyboardKey.digit2,
      '3': LogicalKeyboardKey.digit3,
      '4': LogicalKeyboardKey.digit4,
      '5': LogicalKeyboardKey.digit5,
      '6': LogicalKeyboardKey.digit6,
      '7': LogicalKeyboardKey.digit7,
      '8': LogicalKeyboardKey.digit8,
      '9': LogicalKeyboardKey.digit9,
      // 功能键
      'f1': LogicalKeyboardKey.f1,
      'f2': LogicalKeyboardKey.f2,
      'f3': LogicalKeyboardKey.f3,
      'f4': LogicalKeyboardKey.f4,
      'f5': LogicalKeyboardKey.f5,
      'f6': LogicalKeyboardKey.f6,
      'f7': LogicalKeyboardKey.f7,
      'f8': LogicalKeyboardKey.f8,
      'f9': LogicalKeyboardKey.f9,
      'f10': LogicalKeyboardKey.f10,
      'f11': LogicalKeyboardKey.f11,
      'f12': LogicalKeyboardKey.f12,
      // 特殊键
      'space': LogicalKeyboardKey.space,
      'enter': LogicalKeyboardKey.enter,
      'tab': LogicalKeyboardKey.tab,
      'backspace': LogicalKeyboardKey.backspace,
      'delete': LogicalKeyboardKey.delete,
      'home': LogicalKeyboardKey.home,
      'end': LogicalKeyboardKey.end,
      'pageup': LogicalKeyboardKey.pageUp,
      'pagedown': LogicalKeyboardKey.pageDown,
      'up': LogicalKeyboardKey.arrowUp,
      'down': LogicalKeyboardKey.arrowDown,
      'left': LogicalKeyboardKey.arrowLeft,
      'right': LogicalKeyboardKey.arrowRight,
    };
    return map[s.toLowerCase()];
  }
}
