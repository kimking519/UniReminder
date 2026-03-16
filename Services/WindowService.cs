using Avalonia;
using Avalonia.Controls;
using System;
using System.Linq;

namespace FocusClock.Desktop.Services
{
    /// <summary>
    /// 窗口服务 - 处理窗口相关的操作
    /// </summary>
    public interface IWindowService
    {
        void SetAlwaysOnTop(Window window, bool alwaysOnTop);
        void SnapToEdge(Window window);
        void EnterMiniMode(Window window);
        void ExitMiniMode(Window window);
        void CenterWindow(Window window);
        void MinimizeToTray(Window window);
    }

    public class WindowService : IWindowService
    {
        private PixelPoint _originalPosition;
        private Size _originalSize;
        private bool _isInMiniMode = false;

        public void SetAlwaysOnTop(Window window, bool alwaysOnTop)
        {
            window.Topmost = alwaysOnTop;
        }

        public void SnapToEdge(Window window)
        {
            var screens = window.Screens;
            var currentScreen = screens.ScreenFromPoint(window.Position);

            // 如果无法确定当前屏幕，使用第一个可用屏幕作为备选
            if (currentScreen == null && screens.All.Count > 0)
            {
                currentScreen = screens.All[0];
            }

            if (currentScreen != null)
            {
                var pos = window.Position;
                var screenWidth = currentScreen.Bounds.Width;
                var screenHeight = currentScreen.Bounds.Height;

                // 获取屏幕工作区（排除任务栏等）
                var workArea = currentScreen.WorkingArea;

                // 确定窗口边界
                var windowRight = pos.X + (int)window.Width;
                var windowBottom = pos.Y + (int)window.Height;

                // 左右边缘吸附
                if (Math.Abs(pos.X) <= 20) // 左边缘
                {
                    pos = pos.WithX(workArea.X);
                }
                else if (Math.Abs(workArea.Right - windowRight) <= 20) // 右边缘
                {
                    pos = pos.WithX(workArea.Right - (int)window.Width);
                }

                // 上下边缘吸附
                if (Math.Abs(pos.Y) <= 20) // 上边缘
                {
                    pos = pos.WithY(workArea.Y);
                }
                else if (Math.Abs(workArea.Bottom - windowBottom) <= 20) // 下边缘
                {
                    pos = pos.WithY(workArea.Bottom - (int)window.Height);
                }

                // 应用新位置
                window.Position = pos;
            }
        }

        public void EnterMiniMode(Window window)
        {
            if (_isInMiniMode) return;

            // 保存原始状态
            _originalPosition = window.Position;
            _originalSize = new Size(window.Width, window.Height);

            // 设置迷你模式尺寸
            window.Width = 200;
            window.Height = 200;

            // 居中显示
            var screens = window.Screens;
            var screen = screens.ScreenFromPoint(window.Position);

            // 如果无法确定当前屏幕，使用第一个可用屏幕作为备选
            if (screen == null && screens.All.Count > 0)
            {
                screen = screens.All[0];
            }

            if (screen != null)
            {
                var centerX = screen.WorkingArea.X + (screen.WorkingArea.Width - 200) / 2;
                var centerY = screen.WorkingArea.Y + (screen.WorkingArea.Height - 200) / 2;
                window.Position = new PixelPoint(centerX, centerY);
            }

            _isInMiniMode = true;
        }

        public void ExitMiniMode(Window window)
        {
            if (!_isInMiniMode) return;

            // 恢复原始状态
            window.Position = _originalPosition;
            window.Width = _originalSize.Width;
            window.Height = _originalSize.Height;

            _isInMiniMode = false;
        }

        public void CenterWindow(Window window)
        {
            var screens = window.Screens;
            var screen = screens.ScreenFromPoint(window.Position);

            // 如果无法确定当前屏幕，使用第一个可用屏幕作为备选
            if (screen == null && screens.All.Count > 0)
            {
                screen = screens.All[0];
            }

            if (screen != null)
            {
                var centerX = screen.WorkingArea.X + (screen.WorkingArea.Width - (int)window.Width) / 2;
                var centerY = screen.WorkingArea.Y + (screen.WorkingArea.Height - (int)window.Height) / 2;
                window.Position = new PixelPoint(centerX, centerY);
            }
        }

        public void MinimizeToTray(Window window)
        {
            // Avalonia没有内置的系统托盘功能，这需要第三方库
            // 这里只最小化到任务栏
            window.WindowState = WindowState.Minimized;
        }
    }
}