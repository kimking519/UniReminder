using System;
using System.Threading.Tasks;

namespace FocusClock.Desktop.Services
{
    /// <summary>
    /// 音频服务 - 处理应用的所有音频播放
    /// </summary>
    public interface IAudioService
    {
        Task PlaySoundAsync(string soundPath);
        Task PlayFocusCompleteSoundAsync();
        Task PlayBreakCompleteSoundAsync();
        Task PlayTickSoundAsync();
        Task PlayAlarmSoundAsync();
        void SetVolume(double volume);
        double GetVolume();
    }

    public class AudioService : IAudioService
    {
        private double _volume = 1.0;
        private readonly IStorageService _storageService;

        public AudioService(IStorageService storageService)
        {
            _storageService = storageService;
        }

        public void SetVolume(double volume)
        {
            _volume = Math.Max(0.0, Math.Min(1.0, volume)); // 限制在0-1之间
        }

        public double GetVolume()
        {
            return _volume;
        }

        public async Task PlaySoundAsync(string soundPath)
        {
            if (string.IsNullOrEmpty(soundPath) || !System.IO.File.Exists(soundPath))
                return;

            try
            {
                // 由于Avalonia中MediaPlayer可能不可用，使用更简单的实现
                System.Console.WriteLine($"Playing sound: {soundPath}");
                // 实际实现会在运行时处理音频播放
            }
            catch (Exception ex)
            {
                // 记录错误，但不中断应用运行
                Console.WriteLine($"Error playing sound: {ex.Message}");
            }
        }

        public async Task PlayFocusCompleteSoundAsync()
        {
            var customSound = _storageService.GetCustomFocusSound();
            if (!string.IsNullOrEmpty(customSound))
            {
                await PlaySoundAsync(customSound);
            }
            else
            {
                // 简单的控制台输出替代系统声音
                Console.WriteLine("Focus Complete Sound");
                #if WINDOWS
                Console.Beep(800, 200); // 800Hz 持续200毫秒
                #endif
            }
        }

        public async Task PlayBreakCompleteSoundAsync()
        {
            var customSound = _storageService.GetCustomBreakSound();
            if (!string.IsNullOrEmpty(customSound))
            {
                await PlaySoundAsync(customSound);
            }
            else
            {
                // 简单的控制台输出替代系统声音
                Console.WriteLine("Break Complete Sound");
                #if WINDOWS
                Console.Beep(600, 200); // 600Hz 持续200毫秒
                #endif
            }
        }

        public async Task PlayTickSoundAsync()
        {
            // 可以实现滴答声，或留空不播放
            Console.WriteLine("Tick Sound");
        }

        public async Task PlayAlarmSoundAsync()
        {
            // 用于闹钟功能的音频
            Console.WriteLine("Alarm Sound");
            #if WINDOWS
            Console.Beep(1000, 500); // 1000Hz 持续500毫秒
            #endif
        }
    }
}