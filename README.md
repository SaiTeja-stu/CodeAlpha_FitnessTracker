# Fitness Tracker App

A modern, production-ready, responsive Flutter application designed to manually log daily fitness activities and monitor progress through an attractive dashboard and analytics interface.

---

## Key Features

1. **Home Dashboard**
   - Welcomes users dynamically based on the time of day.
   - Summarizes daily achievements: **Calories Burned**, **Workout Duration**, and **Steps walked**.
   - Displays animated progress bars towards preset daily targets (600 kcal, 45 minutes, 10,000 steps).
   - Houses a feed of today's logged workouts with quick deletion and editing.

2. **Add/Edit Activity Screen**
   - Simple forms with input validation for workout name, type, duration, calories, steps, and date.
   - Interactive, modern choice chips with icons for workout types (Walking, Running, Cycling, Gym, Yoga, Swimming, Other).
   - Fully interactive date picker for logging past workouts.
   - Dual-purpose design: handles both logging new workouts and updating existing entries.

3. **Workout History Screen**
   - Groups activities by date: showing relative groups ("Today", "Yesterday") or absolute formatted headings.
   - Allows users to review all logged workouts, tap to edit details, or press delete to erase them from SQLite.

4. **Statistics & Analytics Screen**
   - Displays lifetime metrics (total workouts, calories burned, duration active, steps walked) in high-contrast gradient cards.
   - Displays a weekly breakdown utilizing horizontal progress bars to visualize calories expended over the last 7 days.
   - Computes workout type distribution showing which exercise types dominate your routine.

---

## App Architecture

The project follows a **modular Feature-First / Clean Architecture** approach, splitting concerns cleanly between the Data, State Management, and UI Presentation layers:

```
lib/
├── main.dart                  # App bootstrap, provider setup, and MaterialApp launch
├── models/
│   └── activity.dart          # Activity entity, toMap/fromMap serializers, copyWith utility
├── services/
│   └── database_helper.dart   # SQLite database service, schema definition, and CRUD logic
├── providers/
│   └── activity_provider.dart # ChangeNotifier State Provider managing DB actions & stats
├── theme/
│   └── app_theme.dart         # Material 3 dark color scheme, fonts, custom inputs & card styles
├── screens/
│   ├── main_navigation.dart   # Shell containing BottomNavigationBar and Floating Action Button
│   ├── dashboard_screen.dart  # Active daily goal metrics and today's workout feed
│   ├── add_activity_screen.dart # Logging form for creating/updating workouts
│   ├── history_screen.dart    # List of all entries grouped by date
│   └── statistics_screen.dart # Analytics, charts, and lifetime progress indicators
└── widgets/
    ├── activity_card.dart     # Custom card displaying individual logs
    ├── stats_card.dart        # Small KPI info card with gradient backgrounds
    └── goal_progress_card.dart # Daily goal linear indicator with completion ticks
```

### Data Flow
1. **Database Layer** (`sqflite`): Interacts directly with the local SQLite database.
2. **Provider Layer** (`ChangeNotifier`): Operates as the single source of truth. When the UI triggers actions (e.g., adding, updating, deleting), the provider runs the database transaction, updates the local memory cache, and fires `notifyListeners()` to redraw the UI.
3. **UI Layer**: Composed of dumb widgets (`StatsCard`, `ActivityCard`) and smart screen layouts that read state from the `ActivityProvider`.

---

## SQLite Database Schema
Data is stored locally in `fitness_tracker.db` under the table `activities`:

| Column Name | SQLite Data Type | Description |
| :--- | :--- | :--- |
| `id` | `INTEGER` (PRIMARY KEY) | Auto-incrementing identifier |
| `name` | `TEXT` (NOT NULL) | User-defined workout name |
| `type` | `TEXT` (NOT NULL) | Exercise category (e.g. Walking, Gym) |
| `duration` | `INTEGER` (NOT NULL) | Workout duration in minutes |
| `calories` | `INTEGER` (NOT NULL) | Calories burned (kcal) |
| `steps` | `INTEGER` (NULLABLE) | Steps taken (if applicable) |
| `date` | `TEXT` (NOT NULL) | ISO-8601 formatted date (YYYY-MM-DD) |

---

## Setup & Running Instructions

### Prerequisites
1. Install [Flutter SDK (stable version)](https://docs.flutter.dev/get-started/install).
2. Set up your environment/IDE (VS Code, Android Studio, etc.) with Flutter & Dart extensions.
3. Plug in a mobile device or launch an emulator (Android / iOS) or run in desktop/web mode.

### Steps to Run
1. Clone or copy the project files to your machine.
2. Open a terminal at the project root directory.
3. Download dependencies:
   ```bash
   flutter pub get
   ```
4. Run the code analyzer to verify that there are no lints or errors:
   ```bash
   flutter analyze
   ```
5. Run the application:
   ```bash
   flutter run
   ```

---

## Technologies Used
- **Flutter Framework** - Latest Stable Release (Dart 3.x)
- **sqflite** - For local SQLite relational database storage.
- **path** - For cross-platform database path joining.
- **provider** - Simple, reactive State Management.
- **intl** - For date and time formatting.
- **google_fonts** - For loading modern typography (Outfit font).
