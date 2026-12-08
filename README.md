# Courier App (`courier_app`)

A clean, modular, offline-capable Flutter portfolio application for courier delivery tracking and order management. Built with **Material 3**, **Provider** (`ChangeNotifier`), and **SharedPreferences**, with automated unit/widget tests and **GitHub Actions CI**.

## Overview & Features

- **Offline Local Persistence:** Deliveries, newly created orders, status transitions, delivery notes, and theme preferences are persisted locally via `shared_preferences` (JSON-encoded) with graceful fallback if corrupted storage is encountered.
- **Create, Edit Notes & Delete Orders:**
  - Validated Material 3 bottom sheet for creating deliveries (recipient, address, ETA preset, fee `> 0`, optional delivery notes, auto-generated unique `TRK-XXXX` code).
  - Add or edit special delivery instructions (e.g., gate code, call on arrival, fragile item) directly on the detail screen.
  - Confirmation-guarded deletion and **Reset Demo Data** with `SnackBar` feedback.
- **Status Progression & Activity History:** Step-by-step workflow (`Pending` → `Picked Up` → `On the Way` → `Delivered`) that blocks invalid status regressions and records a timestamped activity log (`statusHistory`, `createdAt`, `updatedAt`).
- **Operational Dashboard, Filtering & Sorting:** Live counters (**Total**, **Active**, **Delivered**), instant search by tracking code or recipient, status filter chips (`All`, `Active`, `Delivered`), and sorting (**Newest First**, **Highest Fee**, **Status Priority**).
- **Persisted Theme Mode:** One-tap toggle between **System**, **Light**, and **Dark** Material 3 themes.
- **Complete UI States:** Dedicated **Loading**, **Empty** (with **Clear filters**), and **Error** views (with pull-to-refresh and a *"Simulate Network Error"* menu option).

## Architecture & Folder Structure

The app uses a clean, pragmatic separation between models, local persistence/service logic, state providers, and thin UI widgets:

```text
.github/
└── workflows/
    └── flutter_ci.yml          # CI: pub get, dart format, flutter analyze, flutter test

lib/
├── main.dart                   # MultiProvider + MaterialApp (light/dark/system themes)
├── models/
│   └── delivery_order.dart     # DeliveryOrder, DeliveryStatus, DeliveryHistoryEntry
├── providers/
│   ├── delivery_provider.dart  # Orders state, search, filter, sort, CRUD
│   └── theme_provider.dart     # Persisted ThemeMode state
├── screens/
│   ├── delivery_detail_screen.dart
│   └── home_screen.dart
├── services/
│   └── courier_service.dart    # DeliveryLocalStorage + CourierService
└── widgets/
    ├── delivery_card.dart
    ├── delivery_filter_bar.dart
    ├── delivery_notes_card.dart
    ├── delivery_timeline_card.dart
    ├── new_delivery_sheet.dart
    ├── state_views.dart
    ├── status_badge.dart
    └── summary_cards.dart

test/
├── models/
│   └── delivery_order_test.dart
├── providers/
│   ├── delivery_provider_test.dart
│   └── theme_provider_test.dart
└── widget_test.dart
```

## How to Run Locally

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3+)

### Install & Launch

```bash
flutter pub get
flutter run
```

## Testing & CI

Every push and pull request to `main` is verified automatically by `.github/workflows/flutter_ci.yml`.

Run the exact same checks locally before pushing:

```bash
dart format .
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

### Push Final Changes to GitHub

```bash
git status
git add .
git commit -m "feat: polish courier_app with notes, activity history, sorting, theme mode, and CI"
git push origin main
```

## Screenshots & Demo

> Place captured screenshots or demo GIFs in `docs/screenshots/` and link them below.

| Home Dashboard (Light / Dark) | Delivery Details & Activity Log | New Delivery Sheet |
| :---: | :---: | :---: |
| *Home screen screenshot / GIF* | *Detail screen + notes & timeline* | *Validated creation form* |
