import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import '../models/app_settings.dart';

/// 音效播放服务
/// 管理所有应用内音效，支持默认音效和自定义文件路径
class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  /// 主播放器（用于提示音）
  final AudioPlayer _player = AudioPlayer();
  
  /// 氛围音播放器（用于背景音）
  final AudioPlayer _ambientPlayer = AudioPlayer();
  
  /// 音量 (0.0 ~ 1.0)
  double _volume = 0.8;
  double get volume => _volume;
  
  /// 是否静音
  bool _muted = false;
  bool get muted => _muted;
  
  /// 氛围音是否播放中
  bool _ambientPlaying = false;
  bool get ambientPlaying => _ambientPlaying;
  
  /// 氛围音类型
  String _ambientType = 'rain';
  
  /// 自定义音效路径映射
  Map<String, String> _customSoundPaths = {};

  /// 初始化
  Future<void> init({
    double volume = 0.8,
    bool muted = false,
  }) async {
    _volume = volume;
    _muted = muted;
    await _player.setVolume(_muted ? 0 : _volume);
    await _ambientPlayer.setVolume(_muted ? 0 : _volume * 0.3);
  }

  /// 设置自定义音效路径
  void setCustomSounds(AppSettings settings) {
    _customSoundPaths = {
      'work_end': settings.customWorkEnd ?? '',
      'break_end': settings.customBreakEnd ?? '',
      'done': settings.customDone ?? '',
      'alarm': settings.customAlarm ?? '',
      'snap': settings.customSnap ?? '',
      'tick': settings.customTick ?? '',
    };
    
    // 清理空值
    _customSoundPaths.removeWhere((key, value) => value.isEmpty);
  }

  /// 设置音量
  Future<void> setVolume(double value) async {
    _volume = value.clamp(0.0, 1.0);
    if (!_muted) {
      await _player.setVolume(_volume);
    }
  }

  /// 设置静音
  Future<void> setMuted(bool value) async {
    _muted = value;
    await _player.setVolume(_muted ? 0 : _volume);
    await _ambientPlayer.setVolume(_muted ? 0 : _volume * 0.3);
  }

  /// 播放音效
  /// [soundName] 音效名称
  /// [customPath] 可选的自定义路径，优先级高于存储的自定义路径
  Future<void> play(String soundName, {String? customPath}) async {
    if (_muted) return;
    
    try {
      await _player.stop();
      
      // 优先级：传入的自定义路径 > 存储的自定义路径 > 默认音效
      String? pathToPlay;
      
      if (customPath != null && customPath.isNotEmpty) {
        pathToPlay = customPath;
      } else if (_customSoundPaths.containsKey(soundName)) {
        pathToPlay = _customSoundPaths[soundName];
      }
      
      if (pathToPlay != null && pathToPlay.isNotEmpty) {
        // 检查文件是否存在
        final file = File(pathToPlay);
        if (await file.exists()) {
          await _player.play(DeviceFileSource(pathToPlay));
        } else {
          // 文件不存在，使用默认音效
          await _playDefault(soundName);
        }
      } else {
        // 使用默认音效
        await _playDefault(soundName);
      }
    } catch (e) {
      // 尝试使用默认音效作为后备
      try {
        await _playDefault(soundName);
      } catch (_) {
        // 忽略所有播放错误
      }
    }
  }

  /// 播放默认音效
  Future<void> _playDefault(String soundName) async {
    try {
      await _player.play(AssetSource('sounds/$soundName.mp3'));
    } catch (e) {
      // 忽略播放错误
    }
  }

  /// 播放工作结束音效
  Future<void> playWorkEnd({String? customPath}) => play('work_end', customPath: customPath);

  /// 播放休息结束音效
  Future<void> playBreakEnd({String? customPath}) => play('break_end', customPath: customPath);

  /// 播放完成音效
  Future<void> playDone({String? customPath}) => play('done', customPath: customPath);

  /// 播放闹钟音效
  Future<void> playAlarm({String? customPath}) => play('alarm', customPath: customPath);

  /// 播放吸附音效
  Future<void> playSnap({String? customPath}) => play('snap', customPath: customPath);

  /// 播放滴答声
  Future<void> playTick({String? customPath}) => play('tick', customPath: customPath);

  // ==================== 氛围音 ====================

  /// 开始播放氛围音
  Future<void> startAmbient(String type) async {
    if (_muted) return;
    
    _ambientType = type;
    _ambientPlaying = true;
    
    try {
      await _ambientPlayer.setReleaseMode(ReleaseMode.loop);
      await _ambientPlayer.setVolume(_volume * 0.3);
      await _ambientPlayer.play(AssetSource('sounds/ambient/$type.mp3'));
    } catch (e) {
      _ambientPlaying = false;
    }
  }

  /// 停止氛围音
  Future<void> stopAmbient() async {
    _ambientPlaying = false;
    await _ambientPlayer.stop();
  }

  /// 切换氛围音
  Future<void> toggleAmbient(String? type) async {
    if (_ambientPlaying) {
      await stopAmbient();
    } else if (type != null) {
      await startAmbient(type);
    }
  }

  /// 设置氛围音量
  Future<void> setAmbientVolume(double value) async {
    if (!_muted && _ambientPlaying) {
      await _ambientPlayer.setVolume(value.clamp(0.0, 1.0) * _volume);
    }
  }

  /// 释放资源
  Future<void> dispose() async {
    await _player.dispose();
    await _ambientPlayer.dispose();
  }
}