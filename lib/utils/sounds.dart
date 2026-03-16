/// 音效文件名常量
class SoundAssets {
  SoundAssets._();

  static const String workEnd = 'work_end';
  static const String breakEnd = 'break_end';
  static const String done = 'done';
  static const String alarm = 'alarm';
  static const String snap = 'snap';
  static const String tick = 'tick';
  
  // 氛围音
  static const String rain = 'rain';
  static const String ocean = 'ocean';
  static const String cafe = 'cafe';
  static const String forest = 'forest';
  
  /// 所有氛围音类型
  static const List<String> ambientTypes = [rain, ocean, cafe, forest];
  
  /// 获取氛围音显示名称
  static String getAmbientDisplayName(String type) {
    switch (type) {
      case rain:
        return '雨声';
      case ocean:
        return '海浪';
      case cafe:
        return '咖啡馆';
      case forest:
        return '森林';
      default:
        return type;
    }
  }
}