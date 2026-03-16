using System;
using System.Collections.Generic;
using System.IO;
using System.Text.Json;
using System.Threading.Tasks;

namespace FocusClock.Desktop.Services
{
    /// <summary>
    /// 存储服务 - 处理应用数据的持久化
    /// </summary>
    public interface IStorageService
    {
        T GetValue<T>(string key, T defaultValue = default);
        void SetValue<T>(string key, T value);
        Task SaveAsync();
        Task LoadAsync();
        void SetCustomFocusSound(string path);
        void SetCustomBreakSound(string path);
        string GetCustomFocusSound();
        string GetCustomBreakSound();
    }

    public class StorageService : IStorageService
    {
        private readonly string _configPath;
        private Dictionary<string, object> _settings;

        public StorageService()
        {
            // 确保配置目录存在
            var configDir = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData),
                "FocusClock");
            Directory.CreateDirectory(configDir);

            _configPath = Path.Combine(configDir, "settings.json");
            _settings = new Dictionary<string, object>();
        }

        public async Task LoadAsync()
        {
            if (File.Exists(_configPath))
            {
                var json = await File.ReadAllTextAsync(_configPath);
                var loadedSettings = JsonSerializer.Deserialize<Dictionary<string, JsonElement>>(json);

                _settings.Clear();
                foreach (var kvp in loadedSettings)
                {
                    _settings[kvp.Key] = ConvertFromJsonElement(kvp.Value);
                }
            }
            else
            {
                // 设置默认值
                _settings["FocusDuration"] = 25;
                _settings["BreakDuration"] = 5;
                _settings["CyclesBeforeLongBreak"] = 4;
                _settings["LongBreakDuration"] = 15;
            }
        }

        public async Task SaveAsync()
        {
            var json = JsonSerializer.Serialize(_settings, new JsonSerializerOptions { WriteIndented = true });
            await File.WriteAllTextAsync(_configPath, json);
        }

        public T GetValue<T>(string key, T defaultValue = default)
        {
            if (_settings.ContainsKey(key))
            {
                try
                {
                    return (T)Convert.ChangeType(_settings[key], typeof(T));
                }
                catch
                {
                    return defaultValue;
                }
            }
            return defaultValue;
        }

        public void SetValue<T>(string key, T value)
        {
            _settings[key] = value;
        }

        public void SetCustomFocusSound(string path)
        {
            SetValue("CustomFocusSound", path);
        }

        public void SetCustomBreakSound(string path)
        {
            SetValue("CustomBreakSound", path);
        }

        public string GetCustomFocusSound()
        {
            return GetValue<string>("CustomFocusSound", "");
        }

        public string GetCustomBreakSound()
        {
            return GetValue<string>("CustomBreakSound", "");
        }

        private object ConvertFromJsonElement(JsonElement element)
        {
            switch (element.ValueKind)
            {
                case JsonValueKind.String:
                    return element.GetString();
                case JsonValueKind.Number:
                    if (element.TryGetInt32(out int intValue))
                        return intValue;
                    return element.GetDouble();
                case JsonValueKind.True:
                    return true;
                case JsonValueKind.False:
                    return false;
                case JsonValueKind.Null:
                    return null;
                default:
                    throw new NotSupportedException($"JsonValueKind {element.ValueKind} is not supported");
            }
        }
    }
}