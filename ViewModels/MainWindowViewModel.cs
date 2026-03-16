using Avalonia.Controls;
using Avalonia.Threading;
using ReactiveUI;
using System;
using System.Reactive;
using System.Reactive.Linq;

namespace FocusClock.Desktop.ViewModels
{
    public enum TimerState
    {
        Focus,
        Break,
        LongBreak
    }

    public class MainWindowViewModel : ReactiveObject
    {
        private readonly Services.IStorageService _storageService;
        private readonly Services.IAudioService _audioService;

        private int _minutesRemaining;
        private int _secondsRemaining;
        private TimerState _currentState;
        private bool _isRunning;
        private bool _isInMiniMode;
        private int _currentCycle;
        private int _focusDuration;
        private int _breakDuration;
        private int _longBreakDuration;
        private int _cyclesBeforeLongBreak;
        private double _progress;
        private string _timeDisplay;
        private string _statusDisplay;
        private string _cycleDisplay;

        public MainWindowViewModel(Services.IStorageService storageService, Services.IAudioService audioService)
        {
            _storageService = storageService;
            _audioService = audioService;

            // 加载设置
            LoadSettings();

            // 初始化属性
            _minutesRemaining = _focusDuration;
            _secondsRemaining = 0;
            _currentState = TimerState.Focus;
            _currentCycle = 1;

            UpdateDisplays();

            // 初始化命令
            StartCommand = ReactiveCommand.Create(StartTimer);
            PauseCommand = ReactiveCommand.Create(PauseTimer);
            ResetCommand = ReactiveCommand.Create(ResetTimer);
            MiniModeCommand = ReactiveCommand.Create(ToggleMiniMode);

            // 设置定时器
            _timer = new DispatcherTimer();
            _timer.Interval = TimeSpan.FromSeconds(1);
            _timer.Tick += OnTimerTick;

            _scanLineTimer = new DispatcherTimer();
            _scanLineTimer.Interval = TimeSpan.FromMilliseconds(50);
            _scanLineTimer.Tick += OnScanLineTick;
        }

        // 定时器
        private DispatcherTimer _timer;
        private DispatcherTimer _scanLineTimer;
        private bool _isScanLineMoving;

        // 属性
        public int MinutesRemaining
        {
            get => _minutesRemaining;
            private set => this.RaiseAndSetIfChanged(ref _minutesRemaining, value);
        }

        public int SecondsRemaining
        {
            get => _secondsRemaining;
            private set => this.RaiseAndSetIfChanged(ref _secondsRemaining, value);
        }

        public TimerState CurrentState
        {
            get => _currentState;
            private set => this.RaiseAndSetIfChanged(ref _currentState, value);
        }

        public bool IsRunning
        {
            get => _isRunning;
            private set => this.RaiseAndSetIfChanged(ref _isRunning, value);
        }

        public bool IsInMiniMode
        {
            get => _isInMiniMode;
            private set => this.RaiseAndSetIfChanged(ref _isInMiniMode, value);
        }

        public double Progress
        {
            get => _progress;
            private set => this.RaiseAndSetIfChanged(ref _progress, value);
        }

        public string TimeDisplay
        {
            get => _timeDisplay;
            private set => this.RaiseAndSetIfChanged(ref _timeDisplay, value);
        }

        public string StatusDisplay
        {
            get => _statusDisplay;
            private set => this.RaiseAndSetIfChanged(ref _statusDisplay, value);
        }

        public string CycleDisplay
        {
            get => _cycleDisplay;
            private set => this.RaiseAndSetIfChanged(ref _cycleDisplay, value);
        }

        // 命令
        public ReactiveCommand<Unit, Unit> StartCommand { get; }
        public ReactiveCommand<Unit, Unit> PauseCommand { get; }
        public ReactiveCommand<Unit, Unit> ResetCommand { get; }
        public ReactiveCommand<Unit, Unit> MiniModeCommand { get; }

        // 方法
        private void LoadSettings()
        {
            _focusDuration = _storageService.GetValue("FocusDuration", 25);
            _breakDuration = _storageService.GetValue("BreakDuration", 5);
            _longBreakDuration = _storageService.GetValue("LongBreakDuration", 15);
            _cyclesBeforeLongBreak = _storageService.GetValue("CyclesBeforeLongBreak", 4);
        }

        private void StartTimer()
        {
            IsRunning = true;
            _timer.Start();
            _isScanLineMoving = true;
            _scanLineTimer?.Start();
        }

        private void PauseTimer()
        {
            IsRunning = false;
            _timer.Stop();
            _isScanLineMoving = false;
            _scanLineTimer?.Stop();
        }

        private void ResetTimer()
        {
            PauseTimer();

            switch (CurrentState)
            {
                case TimerState.Focus:
                    MinutesRemaining = _focusDuration;
                    break;
                case TimerState.Break:
                case TimerState.LongBreak:
                    MinutesRemaining = CurrentState == TimerState.LongBreak ? _longBreakDuration : _breakDuration;
                    break;
            }

            SecondsRemaining = 0;
            UpdateDisplays();
            CalculateProgress();
        }

        private void ToggleMiniMode()
        {
            IsInMiniMode = !IsInMiniMode;
            // 这里需要与视图层协调处理窗口尺寸变化
        }

        private void OnTimerTick(object sender, EventArgs e)
        {
            if (IsRunning && (MinutesRemaining > 0 || SecondsRemaining > 0))
            {
                if (SecondsRemaining == 0)
                {
                    if (MinutesRemaining == 0)
                    {
                        // 时间结束了，处理状态转换
                        OnTimerCompleted();
                        return;
                    }

                    MinutesRemaining--;
                    SecondsRemaining = 59;
                }
                else
                {
                    SecondsRemaining--;
                }

                UpdateDisplays();
                CalculateProgress();
            }
        }

        private void OnScanLineTick(object sender, EventArgs e)
        {
            // 扫描线逻辑，可以通过事件发送到视图层
        }

        private void OnTimerCompleted()
        {
            _audioService.PlayFocusCompleteSoundAsync().ContinueWith(_ => { });

            // 根据当前状态决定下一个状态
            switch (CurrentState)
            {
                case TimerState.Focus:
                    // 完成了一个专注周期
                    _currentCycle++;

                    if (_currentCycle > _cyclesBeforeLongBreak)
                    {
                        // 需要长休息
                        CurrentState = TimerState.LongBreak;
                        MinutesRemaining = _longBreakDuration;
                        _currentCycle = 0; // 重置周期计数
                    }
                    else
                    {
                        // 短休息
                        CurrentState = TimerState.Break;
                        MinutesRemaining = _breakDuration;
                    }
                    break;

                case TimerState.Break:
                case TimerState.LongBreak:
                    // 休息结束，回到专注
                    CurrentState = TimerState.Focus;
                    MinutesRemaining = _focusDuration;
                    break;
            }

            SecondsRemaining = 0;
            UpdateDisplays();
            CalculateProgress();
        }

        private void UpdateDisplays()
        {
            TimeDisplay = $"{MinutesRemaining:D2}:{SecondsRemaining:D2}";

            StatusDisplay = CurrentState switch
            {
                TimerState.Focus => "FOCUS",
                TimerState.Break => "SHORT BREAK",
                TimerState.LongBreak => "LONG BREAK",
                _ => "UNKNOWN"
            };

            CycleDisplay = $"Cycle {_currentCycle}/{_cyclesBeforeLongBreak}";
        }

        private void CalculateProgress()
        {
            double totalTimeInSeconds = CurrentState switch
            {
                TimerState.Focus => _focusDuration * 60,
                TimerState.Break => _breakDuration * 60,
                TimerState.LongBreak => _longBreakDuration * 60,
                _ => _focusDuration * 60
            };

            double remainingTime = MinutesRemaining * 60 + SecondsRemaining;
            double elapsed = totalTimeInSeconds - remainingTime;

            Progress = totalTimeInSeconds > 0 ? elapsed / totalTimeInSeconds : 0;
        }
    }
}