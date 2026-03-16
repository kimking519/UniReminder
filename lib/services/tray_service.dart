import 'dart:io';
import 'package:flutter/material.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'window_service.dart';

/// 系统托盘服务
class TrayService with TrayListener {
  static final TrayService _instance = TrayService._internal();
  factory TrayService() => _instance;
  TrayService._internal();

  bool _initialized = false;

  /// 菜单项点击回调
  void Function(String key)? onMenuItemClicked;

  /// 初始化托盘
  Future<void> init() async {
    if (_initialized) return;

    // 设置托盘图标
    try {
      // 获取可执行文件所在目录
      final exePath = Platform.resolvedExecutable;
      final exeDir = File(exePath).parent.path;
      
      // 检查多个可能的图标位置
      final possiblePaths = [
        '$exeDir/assets/icons/tray_icon.ico',
        '$exeDir/tray_icon.ico',
        'assets/icons/tray_icon.ico',
      ];
      
      String? iconPath;
      for (final path in possiblePaths) {
        if (await File(path).exists()) {
          iconPath = path;
          debugPrint('Found tray icon at: $path');
          break;
        }
      }
      
      if (iconPath != null) {
        await trayManager.setIcon(
          iconPath,
          isTemplate: false,
        );
      } else {
        debugPrint('Tray icon not found in any location, using app icon');
      }
    } catch (e) {
      debugPrint('Failed to set tray icon: $e');
    }

    // 设置托盘提示文本
    await trayManager.setToolTip('FocusClock');

    // 设置菜单
    await _updateMenu('READY', '00:00');

    // 添加监听器
    trayManager.addListener(this);

    _initialized = true;
  }

  /// 更新托盘菜单
  Future<void> updateStatus({
    required String state,
    required String time,
    bool isRunning = false,
    bool isPaused = false,
  }) async {
    await _updateMenu(state, time, isRunning: isRunning, isPaused: isPaused);
  }

  Future<void> _updateMenu(
    String state,
    String time, {
    bool isRunning = false,
    bool isPaused = false,
  }) async {
    final menu = Menu(
      items: [
        MenuItem(
          key: 'status',
          label: '$state · $time',
          disabled: true,
        ),
        MenuItem.separator(),
        MenuItem(
          key: 'show',
          label: '显示主窗口',
        ),
        MenuItem(
          key: 'mini',
          label: WindowService().isMiniMode ? '退出迷你模式' : '迷你模式',
        ),
        MenuItem.separator(),
        if (!isRunning && !isPaused)
          MenuItem(
            key: 'start',
            label: '▶ 开始专注',
          ),
        if (isRunning)
          MenuItem(
            key: 'pause',
            label: '⏸ 暂停',
          ),
        if (isPaused)
          MenuItem(
            key: 'resume',
            label: '▶ 继续',
          ),
        MenuItem(
          key: 'reset',
          label: '↺ 重置',
        ),
        MenuItem.separator(),
        MenuItem(
          key: 'stats',
          label: '📊 今日统计',
        ),
        MenuItem.separator(),
        MenuItem(
          key: 'quit',
          label: '✕ 退出',
        ),
      ],
    );

    await trayManager.setContextMenu(menu);

    // 更新提示文本
    await trayManager.setToolTip('FocusClock · $state $time');
  }

  /// TrayListener 回调
  @override
  void onTrayIconMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    if (menuItem.key != null) {
      onMenuItemClicked?.call(menuItem.key!);
    }
  }

  /// 销毁托盘
  Future<void> destroy() async {
    await trayManager.destroy();
  }
}