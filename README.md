# FocusClock Desktop Application

A cyberpunk-themed Pomodoro timer application built with Avalonia UI framework, replacing the original Flutter implementation.

## Features

- **Cyberpunk UI Design**: Neon green/magenta theme with glowing effects and scanline animation
- **Pomodoro Timer**: Focus/Break cycle timing with customizable durations
- **Visual Progress**: Circular progress ring with gradient colors
- **Mini Mode**: Compact floating ball mode for minimal workspace footprint
- **Custom Sounds**: Support for custom audio alerts
- **Edge Snapping**: Window snaps to screen edges
- **Always-on-top**: Option to keep the window above other applications

## Prerequisites

- .NET 6 SDK or later
- Visual Studio 2022 or VS Code with C# extension

## Building and Running

### Method 1: Using .NET CLI

```bash
# Navigate to the project directory
cd FocusClock

# Restore packages
dotnet restore

# Build the project
dotnet build

# Run the application
dotnet run
```

### Method 2: Using Visual Studio

1. Open `FocusClock.sln` in Visual Studio
2. Press F5 to build and run

## Architecture

The application follows MVVM (Model-View-ViewModel) pattern:

- **Views**: XAML files defining the UI
- **ViewModels**: C# classes managing the UI state and logic
- **Services**: Business logic and platform-specific functionality
  - StorageService: Handles data persistence
  - AudioService: Manages sound playback
  - WindowService: Handles window behavior

## Technology Stack

- **Framework**: Avalonia UI (cross-platform XAML framework)
- **Language**: C# 10+
- **Architecture**: MVVM with ReactiveUI
- **Persistence**: JSON files in user's AppData folder

## Customization

The application supports customization through settings:

- Focus duration (default: 25 minutes)
- Break duration (default: 5 minutes)
- Long break duration (default: 15 minutes)
- Cycles before long break (default: 4)

## File Structure

```
FocusClock/
├── App.axaml          # Application definition and styles
├── MainWindow.axaml   # Main window UI
├── Program.cs         # Entry point
├── Services/          # Platform services
│   ├── StorageService.cs
│   ├── AudioService.cs
│   └── WindowService.cs
├── ViewModels/        # MVVM ViewModels
│   └── MainWindowViewModel.cs
└── Themes/            # Custom styles
    └── CyberpunkStyles.axaml
```

## Benefits Over Original Flutter Implementation

1. **Better Debugging Experience**: Full Visual Studio debugging capabilities
2. **Smaller Footprint**: Native application without embedded browser
3. **Better Performance**: Direct OS integration
4. **Improved System Integration**: Better access to Windows features

## Contributing

Pull requests are welcome. For major changes, please open an issue first to discuss what you would like to change.

## License

MIT