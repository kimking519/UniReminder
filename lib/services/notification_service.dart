import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Windows 原生通知服务
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// 初始化
  Future<void> init() async {
    if (_initialized) return;

    // 使用通用初始化设置
    const settings = InitializationSettings(
      android: null,
      iOS: null,
      macOS: null,
      linux: null,
    );

    try {
      await _plugin.initialize(
        settings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );
    } catch (e) {
      // Windows 平台可能不支持 flutter_local_notifications
      print('Notification init: $e');
    }

    _initialized = true;
  }

  /// 通知点击回调
  void Function(NotificationResponse response)? onNotificationTapped;

  void _onNotificationTapped(NotificationResponse response) {
    onNotificationTapped?.call(response);
  }

  /// 显示工作结束通知
  Future<void> showWorkEndNotice(int round) async {
    await _show(
      id: 1,
      title: '🎉 专注完成！',
      body: '第 $round 轮工作结束，休息一下吧',
    );
  }

  /// 显示休息结束通知
  Future<void> showBreakEndNotice() async {
    await _show(
      id: 2,
      title: '⚡ 准备好了吗？',
      body: '休息结束，开始新一轮专注！',
    );
  }

  /// 显示全部完成通知
  Future<void> showAllDoneNotice() async {
    await _show(
      id: 3,
      title: '🏆 太棒了！',
      body: '所有专注周期已完成，给自己一个大大的奖励吧！',
    );
  }

  /// 显示闹钟通知
  Future<void> showAlarmNotice(String label) async {
    await _show(
      id: 4,
      title: '🔔 提醒',
      body: label,
    );
  }

  /// 显示自定义通知
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {
    await _show(id: id, title: title, body: body);
  }

  /// 内部显示方法
  Future<void> _show({
    required int id,
    required String title,
    required String body,
  }) async {
    if (!_initialized) await init();

    try {
      await _plugin.show(
        id,
        title,
        body,
        const NotificationDetails(),
      );
    } catch (e) {
      // Windows 平台可能不支持通知
      print('Notification show: $e');
    }
  }

  /// 取消特定通知
  Future<void> cancel(int id) async {
    try {
      await _plugin.cancel(id);
    } catch (e) {
      print('Notification cancel: $e');
    }
  }

  /// 取消所有通知
  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (e) {
      print('Notification cancelAll: $e');
    }
  }
}