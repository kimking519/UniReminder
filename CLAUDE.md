# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**FocusClock** is a cyberpunk-themed Pomodoro focus timer desktop application for Windows 10/11 (64-bit), built with Flutter 3.10+ / Dart 3.0+. The UI and documentation are primarily in Chinese.

## Commands

```bash
# Install dependencies
flutter pub get

# Run in development (Windows)
flutter run -d windows

# Build release executable
flutter build windows
# Output: build/windows/x64/runner/Release/focusclock.exe

# Run tests
flutter test

# Run a single test file
flutter test test/widget_test.dart

# Lint
flutter analyze
```

## Architecture

The app uses **Provider-based state management** with a **Service layer** for platform integration.

### Data Flow
```
main.dart → Services (init) → MultiProvider → Screens → Widgets
```

### Layers

**Services** (`lib/services/`) — initialized at app startup in `main.dart`, injected as singletons:
- `audio_service.dart` — sound playback (work/break/done/alarm/tick/snap + ambient sounds)
- `window_service.dart` — always-on-top, edge snapping, mini/floating-ball mode
- `storage_service.dart` — persistence via `shared_preferences`
- `notification_service.dart` — Windows native notifications
- `tray_service.dart` — system tray icon and context menu

**Providers** (`lib/providers/`) — state management consumed by screens:
- `timer_provider.dart` — core Pomodoro logic (focus/break states, progress, cycle tracking)
- `settings_provider.dart` — user preferences (delegates persistence to `StorageService`)
- `alarm_provider.dart` — alarm scheduling with repeat patterns
- `stats_provider.dart` — session history, daily stats, streak tracking

**Models** (`lib/models/`):
- `app_settings.dart` — centralized settings model (timer durations, sound paths, theme)
- `alarm.dart` — alarm with repeat enum (once, daily, weekdays, weekends)
- `session_record.dart` / `daily_stats.dart` — focus history

**Screens** (`lib/screens/`) — 4 top-level pages navigated from `main.dart`:
- `main_screen.dart` — primary timer UI with cyberpunk animations and service calls
- `settings_screen.dart` — preference configuration
- `stats_screen.dart` — heatmap and streak dashboard
- `alarm_screen.dart` — alarm CRUD

**Widgets** (`lib/widgets/`) — reusable UI components including `floating_ball.dart` (mini mode), `ring_progress.dart`, `particle_background.dart`, `scanline_overlay.dart`, `clock_display.dart`, `sound_picker_widget.dart`.

**Theme & Utils**:
- `lib/theme/colors.dart` — neon color schemes (cyan/green/purple)
- `lib/utils/storage_keys.dart` — all `shared_preferences` key constants
- `lib/utils/sounds.dart` — sound file path management

## Key Behaviors

- **Floating ball mode**: a mini overlay (`FloatingBall` widget) that replaces the main window; managed by `WindowService`
- **Edge snapping**: window snaps to screen edges, controlled by `WindowService`
- **Custom audio**: users can pick their own audio files; paths stored in `AppSettings`
- **Ambient sound**: background loop (rain/ocean/cafe) runs independently from timer sounds via `AudioService`
- **Session persistence**: all timer state and settings survive app restarts through `StorageService`

## Regression Testing

See `REGRESSION_TEST.md` for the 17-point manual test checklist covering timer colors, custom sounds, floating ball mode, and system tray.
