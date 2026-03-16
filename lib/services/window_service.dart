import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

/// 窗口管理服务
/// 处理窗口置顶、迷你模式、浮动球模式、边缘吸附等功能
class WindowService with WindowListener {
  static final WindowService _instance = WindowService._internal();
  factory WindowService() => _instance;
  WindowService._internal();

  /// 窗口尺寸常量
  static const Size defaultSize = Size(400, 560);
  static const Size minimumSize = Size(360, 480);
  static const Size miniSize = Size(280, 160);
  static const Size floatingBallSize = Size(80, 80);
  
  /// 当前是否置顶
  bool _isAlwaysOnTop = true;
  bool get isAlwaysOnTop => _isAlwaysOnTop;
  
  /// 当前是否迷你模式
  bool _isMiniMode = false;
  bool get isMiniMode => _isMiniMode;
  
  /// 当前是否浮动球模式
  bool _isFloatingBallMode = false;
  bool get isFloatingBallMode => _isFloatingBallMode;
  
  /// 边缘吸附距离
  int _snapThreshold = 30;
  
  /// 是否正在拖拽
  bool _isDragging = false;

  /// 初始化窗口
  Future<void> init({
    bool alwaysOnTop = true,
    int snapThreshold = 30,
  }) async {
    _isAlwaysOnTop = alwaysOnTop;
    _snapThreshold = snapThreshold;
    
    await windowManager.ensureInitialized();
    
    final windowOptions = WindowOptions(
      size: defaultSize,
      minimumSize: minimumSize,
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.hidden,
      windowButtonVisibility: false,
      title: 'FocusClock',
    );
    
    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
    
    // 设置初始置顶状态
    await windowManager.setAlwaysOnTop(_isAlwaysOnTop);
    
    // 添加监听器
    windowManager.addListener(this);
  }

  /// 切换置顶状态
  Future<void> toggleAlwaysOnTop() async {
    _isAlwaysOnTop = !_isAlwaysOnTop;
    await windowManager.setAlwaysOnTop(_isAlwaysOnTop);
  }

  /// 设置置顶状态
  Future<void> setAlwaysOnTop(bool value) async {
    _isAlwaysOnTop = value;
    await windowManager.setAlwaysOnTop(value);
  }

  /// 进入迷你模式
  Future<void> enterMiniMode() async {
    _isMiniMode = true;
    _isFloatingBallMode = false;
    await windowManager.setSize(miniSize);
    await windowManager.setAlwaysOnTop(true);
    onMiniModeChanged?.call(true);
  }

  /// 退出迷你模式
  Future<void> exitMiniMode() async {
    _isMiniMode = false;
    await windowManager.setSize(defaultSize);
    await windowManager.setAlwaysOnTop(_isAlwaysOnTop);
    onMiniModeChanged?.call(false);
  }

  /// 切换迷你模式
  Future<void> toggleMiniMode() async {
    if (_isMiniMode || _isFloatingBallMode) {
      await exitMiniMode();
      await exitFloatingBallMode();
    } else {
      await enterMiniMode();
    }
  }

  /// 进入浮动球模式
  Future<void> enterFloatingBallMode() async {
    _isFloatingBallMode = true;
    _isMiniMode = false;
    // 窗口设置为全屏透明，这样浮动球可以在屏幕上自由移动
    await windowManager.setSize(const Size(2000, 2000)); // 足够大覆盖屏幕
    await windowManager.setPosition(const Offset(0, 0));
    await windowManager.setAlwaysOnTop(true);
    await windowManager.setSkipTaskbar(true); // 不显示在任务栏
    onFloatingBallModeChanged?.call(true);
  }

  /// 退出浮动球模式
  Future<void> exitFloatingBallMode() async {
    _isFloatingBallMode = false;
    await windowManager.setSize(defaultSize);
    await windowManager.center(); // 恢复到屏幕中央
    await windowManager.setAlwaysOnTop(_isAlwaysOnTop);
    await windowManager.setSkipTaskbar(false);
    onFloatingBallModeChanged?.call(false);
  }

  /// 切换浮动球模式
  Future<void> toggleFloatingBallMode() async {
    if (_isFloatingBallMode) {
      await exitFloatingBallMode();
    } else {
      await enterFloatingBallMode();
    }
  }

  /// 最小化窗口（变成浮动球）
  Future<void> minimizeToBall() async {
    await enterFloatingBallMode();
  }

  /// 最小化窗口
  Future<void> minimize() async {
    await windowManager.minimize();
  }

  /// 显示窗口（自动从最小化/托盘/浮动球模式恢复）
  Future<void> show() async {
    if (await windowManager.isMinimized()) {
      await windowManager.restore();
    }
    if (_isFloatingBallMode) {
      await exitFloatingBallMode();
    }
    await windowManager.show();
    await windowManager.focus();
  }

  /// 隐藏窗口
  Future<void> hide() async {
    await windowManager.hide();
  }

  /// 关闭窗口（最小化到托盘/浮动球或真正关闭）
  Future<void> close({
    bool minimizeToTray = true,
    bool toFloatingBall = false,
  }) async {
    if (toFloatingBall) {
      await enterFloatingBallMode();
    } else if (minimizeToTray) {
      await hide();
    } else {
      await windowManager.destroy();
    }
  }

  /// 开始拖拽
  Future<void> startDragging() async {
    _isDragging = true;
    await windowManager.startDragging();
  }

  /// 设置吸附距离
  void setSnapThreshold(int threshold) {
    _snapThreshold = threshold;
  }

  // ==================== WindowListener 回调 ====================

  @override
  void onWindowMoved() async {
    if (_isDragging) return;
    
    // 边缘吸附逻辑（非浮动球模式）
    if (_isFloatingBallMode) return;
    
    final position = await windowManager.getPosition();
    final size = await windowManager.getSize();
    
    double x = position.dx;
    double y = position.dy;
    bool snapped = false;
    
    // 屏幕尺寸假设（实际应动态获取）
    const screenWidth = 1920.0;
    const screenHeight = 1080.0;
    
    // 左边缘吸附
    if (x < _snapThreshold) {
      x = 0;
      snapped = true;
    }
    // 右边缘吸附
    if (x + size.width > screenWidth - _snapThreshold) {
      x = screenWidth - size.width;
      snapped = true;
    }
    // 上边缘吸附
    if (y < _snapThreshold) {
      y = 0;
      snapped = true;
    }
    // 下边缘吸附
    if (y + size.height > screenHeight - _snapThreshold) {
      y = screenHeight - size.height;
      snapped = true;
    }
    
    if (snapped) {
      await windowManager.setPosition(Offset(x, y));
      onWindowSnapped?.call();
    }
  }

  @override
  void onWindowClose() {
    onCloseRequested?.call();
  }

  // ==================== 回调 ====================
  
  /// 迷你模式切换回调
  void Function(bool isMini)? onMiniModeChanged;
  
  /// 浮动球模式切换回调
  void Function(bool isFloating)? onFloatingBallModeChanged;
  
  /// 窗口吸附回调
  void Function()? onWindowSnapped;
  
  /// 关闭请求回调
  void Function()? onCloseRequested;
}