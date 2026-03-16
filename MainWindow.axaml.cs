using Avalonia;
using Avalonia.Controls;
using Avalonia.Media;
using Avalonia.Media.Transformation;
using Avalonia.Threading;
using System;

namespace FocusClock.Desktop
{
    public partial class MainWindow : Window
    {
        private DispatcherTimer _scanLineTimer;
        private ViewModels.MainWindowViewModel _viewModel;

        public MainWindow()
        {
            InitializeComponent();
            _viewModel = new ViewModels.MainWindowViewModel(
                new Services.StorageService(),
                new Services.AudioService(new Services.StorageService())
            );
            this.DataContext = _viewModel;

            InitializeScanLineAnimation();
        }

        private void InitializeScanLineAnimation()
        {
            _scanLineTimer = new DispatcherTimer();
            _scanLineTimer.Interval = TimeSpan.FromMilliseconds(50);
            _scanLineTimer.Tick += ScanLineTimer_Tick;
            _scanLineTimer.Start();
        }

        private void ScanLineTimer_Tick(object? sender, EventArgs e)
        {
            var scanLine = this.FindControl<Avalonia.Controls.Shapes.Rectangle>("ScanLine");
            var transform = scanLine.RenderTransform as Transform;

            if (transform is TranslateTransform translateTransform)
            {
                var newY = translateTransform.Y + 2;
                if (newY > Bounds.Height)
                {
                    newY = -30; // 重置到顶部
                }
                // 重新创建 TranslateTransform 因为它是不可变的
                scanLine.RenderTransform = new TranslateTransform(translateTransform.X, newY);
            }
        }
    }
}