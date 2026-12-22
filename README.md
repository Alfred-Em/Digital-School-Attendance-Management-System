# Group 7 Digital School Attendance Management System

A cross-platform Flutter and Material 3 demonstration app for recording, monitoring, and reporting student attendance. It uses only Flutter/Dart SDK packages at runtime; its in-memory sample data resets when the app restarts.

## Project structure

```text
lib/
├── main.dart
├── data/
│   └── attendance_store.dart
├── models/
│   ├── attendance_record.dart
│   ├── attendance_status.dart
│   ├── student.dart
│   └── user_role.dart
├── screens/
│   ├── admin/
│   │   └── admin_dashboard_screen.dart
│   ├── reports/
│   │   └── reports_screen.dart
│   ├── students/
│   │   └── student_directory_screen.dart
│   ├── teacher/
│   │   └── teacher_attendance_screen.dart
│   └── login_screen.dart
└── widgets/
    ├── attendance_status_selector.dart
    ├── kpi_card.dart
    └── section_heading.dart
```

## Architecture and demo features

- **Models:** immutable student and attendance classes with `final` fields and `copyWith`.
- **Data:** a shared `ValueNotifier` store seeded with 12 Tanzanian students across three classes and 14 days of attendance records.
- **Screens:** validated demo role selection, teacher attendance entry, a live admin dashboard, daily/weekly/monthly reports, and searchable student histories.
- **Widgets:** reusable Material 3 status selectors, KPI cards, and section headings.
- **State:** Flutter `StatefulWidget`, `setState`, and `ValueListenableBuilder`; no state-management packages.
- **Attendance percentage:** Present and Late count as attended. Reports use rolling windows ending today: 1 day, 7 days, and 30 days.

The login is for a classroom demonstration only. Enter any name and a password of at least four characters; it does not authenticate against a server. Attendance is stored in memory only, so it is not retained after the app closes.

## Run and test

Install Flutter, then run these commands from the project directory:

```powershell
flutter pub get
flutter run
flutter test
```

Flutter supports Android, iOS, web, Windows, macOS, and Linux targets when their platform toolchains are installed.

## Link the project to GitHub

Create an empty repository on GitHub (do not add a README or license there), then replace `YOUR-USERNAME` and `YOUR-REPOSITORY` below with its details:

```powershell
git init
git add .
git commit -m "Build Group 7 attendance management app"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/YOUR-REPOSITORY.git
git push -u origin main
```

If Git already has a remote configured, inspect it with `git remote -v`; use `git remote set-url origin ...` to change the URL rather than adding a second `origin`. GitHub authentication may prompt you to sign in or use a personal access token.
