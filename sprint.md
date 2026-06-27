# Sprint Log

## 2026-06-26
- Reviewed the project idea and implementation plan.
- Located Flutter 3.44.4 (Dart 3.12.2) at C:\Users\karth\flutter\flutter\bin.
- Added http, html, fl_chart, screenshot, path_provider, sqflite, path, and share_plus dependencies to pubspec.yaml.
- Configured Android minSdk to 34 for Android 14 support.
- Created database_helper.dart for SQLite alerts and message log storage.
- Created remote_data_service.dart to parse Yahoo Finance and mfapi.in API responses.
- Created market_repository.dart to orchestrate active alert scanning and trigger evaluation.

## 2026-06-27
- Added chart view for real‑time stock trends using fl_chart and an MF performance heatmap.
- Implemented background fetch to update prices and MF data daily without user opening the app.
- Added customizable alert threshold UI for price or fund‑performance triggers.
- Built Material 3 UI screens for stock/MF alert creation, active triggers, and notification history log.
- Resolved web database compatibility with in-memory fallbacks and fixed Flutter 3.44 theme types.
- Exported production application build into Output_app directory and synced git repository.
- Designed and implemented dynamic futuristic Material 3 Landing Page with live price simulator, marquee ticker strip, and Light/Dark theme toggle.



