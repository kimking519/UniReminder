# FocusClock - 番茄钟应用 (Avalonia版)

## 概述
这是一个基于 Avalonia UI 框架的桌面番茄钟应用程序，具有赛博朋克风格的用户界面。

## 如何运行
1. 双击 `FocusClock.Desktop.exe` 运行应用程序
   或
2. 运行 `启动_调试.bat` 以查看可能的错误信息

## 如果遇到闪退问题
如果应用程序闪退，请按照以下步骤解决：

### 解决方案1：安装 Visual C++ 运行时
1. 下载并安装 Microsoft Visual C++ Redistributable for Visual Studio 2015-2022 (x64)
   链接: https://docs.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist
2. 重启电脑后再试

### 解决方案2：安装 .NET Desktop Runtime
1. 访问 https://dotnet.microsoft.com/download/dotnet/6.0
2. 下载并安装 .NET Desktop Runtime 6.0.x
3. 重新启动应用程序

### 解决方案3：使用管理员权限运行
右键点击 `FocusClock.Desktop.exe`，选择"以管理员身份运行"

## 功能
- 番茄钟计时功能（专注时间/休息时间）
- 音频提示
- 窗口管理（总在最前、边缘吸附、迷你模式）
- 数据持久化
- 赛博朋克风格 UI

## 系统要求
- Windows 10/11 (64位)
- .NET 6.0 运行时（建议安装官方运行时）

## 目录说明
此文件夹包含应用程序的所有必要文件，可直接运行无需安装。

## 开发信息
此应用程序是从原来的 Flutter 版本成功重构而来，现在使用现代化的 Avalonia UI 框架，
提供了更好的桌面体验和更佳的性能。