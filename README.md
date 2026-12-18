# HabitSync

HabitSync is a cross-platform habit-tracking application built with Flutter and Dart. It helps users build and maintain daily routines with visual progress tracking, a dark-mode interface, and flexible local and cloud data storage.

## Key Features

- **Habit Tracking:** Create, manage, and check off daily habits across multiple platforms.
- **Dual Storage:** Supports both **SQLite** for local persistence and **Firebase** for cloud storage and synchronization.
- **Progress Charts:** Visual charts to monitor consistency and track habit streaks over time.
- **Dark Mode:** Built-in dark theme for comfortable daily use.
- **Automated Testing:** Includes a dedicated test suite (`test/`) covering database operations.
- **Data Export Script:** Includes a helper shell script (`pull_excel.sh`) for exporting or pulling data into Excel format.

## Project Structure

```text
HabitSync/
├── android/            # Android platform files
├── ios/                # iOS platform files
├── linux/              # Linux desktop platform files
├── macos/              # macOS desktop platform files
├── windows/            # Windows desktop platform files
├── assets/             # Images, icons, and other static assets
├── lib/                # Main Dart & Flutter application source code
├── test/               # Automated unit and database tests
├── DATABASE_INFO.md    # Database schema and storage documentation
├── pull_excel.sh       # Shell script for pulling/exporting data
├── pubspec.yaml        # Flutter dependencies and asset configuration
└── analysis_options.yaml # Dart analyzer and lint rules
