@echo off
echo 正在启动 FocusClock 应用程序并记录日志...
echo.
echo 时间: %date% %time% > startup_log.txt
echo ================================ >> startup_log.txt
echo 尝试启动 FocusClock.Desktop.exe >> startup_log.txt
echo ================================ >> startup_log.txt
echo.
FocusClock.Desktop.exe >> startup_log.txt 2>&1
echo.
echo 应用程序已退出，退出码: %ERRORLEVEL% >> startup_log.txt
echo 结束时间: %date% %time% >> startup_log.txt
echo.
echo 日志已保存到 startup_log.txt
echo 按任意键查看日志内容...
pause > nul
type startup_log.txt