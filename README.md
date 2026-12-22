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

## Push this project to GitHub

This project is already connected to `https://github.com/Alfred-Em/DIGITAL-SCHOOL-ATTENDANCE-MANAGEMENT-SYSTEM.git` as the `origin` remote, and its local branch is `main`. Do not run `git init`, `git remote add origin`, or create another initial commit.

Run each command separately in PowerShell. First authenticate with GitHub CLI:

```powershell
& 'C:\Program Files\GitHub CLI\gh.exe' auth login
```

Choose GitHub.com and HTTPS, then finish the browser sign-in. After authentication completes, publish the branch:

```powershell
git push -u origin main
```

For later updates, use `git push`. To check the configured remote, run `git remote -v`. Never share your password or access token in chat.
