@echo off
setlocal

echo Building FocusClock Desktop Application...
echo.

:: 检查是否安装了dotnet
where /q dotnet
if ERRORLEVEL 1 (
    echo Error: .NET SDK is not installed or not in PATH.
    echo Please install .NET 6 SDK or later from https://dotnet.microsoft.com/download
    exit /b 1
)

:: 恢复NuGet包
echo Restoring packages...
dotnet restore
if ERRORLEVEL 1 (
    echo Error: Failed to restore packages.
    exit /b 1
)

:: 构建项目
echo Building project...
dotnet build --configuration Release
if ERRORLEVEL 1 (
    echo Error: Build failed.
    exit /b 1
)

:: 发布独立应用
echo Publishing standalone application...
dotnet publish --configuration Release --runtime win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true
if ERRORLEVEL 1 (
    echo Error: Publish failed.
    exit /b 1
)

echo.
echo Build completed successfully!
echo The executable is located at: bin\Release\net6.0\win-x64\publish\FocusClock.exe
echo.

pause