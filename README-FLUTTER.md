# FocusClock (赛博朋克风格专注时钟) 项目说明

## 项目概述
FocusClock 是一个赛博朋克风格的 Pomodoro 专注时钟桌面应用程序，使用 Flutter 3.10+ / Dart 3.0+ 开发，主要面向 Windows 10/11 (64位) 平台。

## 技术栈澄清
此项目是一个 **Flutter** 应用程序，尽管项目目录中可能包含一些混合文件，但正确的产品是使用 Flutter 构建的。

## 如何运行应用

### 方法 1: 直接运行 (推荐)
使用我们提供的启动脚本:
```
launch_flutter_app.bat
```

### 方法 2: 开发模式运行
如果您希望在开发模式下运行:
```
flutter run -d windows
```

### 方法 3: 构建并运行发布版本
如果您想要运行优化后的发布版本:
```
flutter build windows
launch_flutter_app.bat
```

## 重要提醒
- 请勿使用 FocusClock.Desktop.exe (这是错误的Avalonia版本)
- 请使用 focusclock.exe (这是正确的Flutter版本)
- 我们提供的 launch_flutter_app.bat 脚本会自动使用正确的可执行文件

## 构建命令
- `flutter build windows` - 构建Windows版本 (输出到 build\windows\x64\runner\Release\focusclock.exe)

## 目录结构
- lib/: Flutter源代码
- build/: 构建输出目录 (包含正确的focusclock.exe)
- assets/: 资源文件
- pubspec.yaml: Flutter项目配置文件

## 解决双击启动报错问题
之前的双击启动报错是因为系统尝试运行了错误的可执行文件 (FocusClock.Desktop.exe) 或者使用了过时的启动脚本。现在您可以使用我们提供的 launch_flutter_app.bat 来确保启动正确的Flutter应用。