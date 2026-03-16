@echo off
echo 正在启动 FocusClock (Flutter版) 应用程序...
echo.

REM 检查是否存在Flutter构建的可执行文件
if exist "build\windows\x64\runner\Release\focusclock.exe" (
    echo 找到Flutter版本: build\windows\x64\runner\Release\focusclock.exe
    echo 启动FocusClock...
    "build\windows\x64\runner\Release\focusclock.exe"
) else (
    echo 错误: 未找到Flutter构建的可执行文件
    echo 请先运行 'flutter build windows' 构建项目
    pause
    exit /b 1
)

echo.
echo 应用程序已退出
pause