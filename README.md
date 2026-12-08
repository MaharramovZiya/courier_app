# Courier App (`courier_app`)

A clean, modular, offline-capable Flutter portfolio application for courier delivery tracking and order management. Built with **Material 3**, **Provider** (`ChangeNotifier`), and **SharedPreferences**—no paid APIs or external backend required.

## Features

- **Offline Local Persistence:** All deliveries, newly created orders, status updates, and deletions are persisted locally via `shared_preferences` (JSON-encoded) and survive app restarts.
- **Create & Delete Deliveries:** Add new deliveries through a validated Material 3 bottom sheet (recipient, address, ETA preset, fee `> 0`, auto-generated unique `TRK-XXXX` code) and delete orders with confirmation dialogs and `SnackBar` feedback.
- **Reset Demo Data:** Safely restore the initial mock dataset anytime from the AppBar menu with confirmation.
- **Summary Dashboard & Live Filters:** Real-time counters for **Total**, **Active**, and **Delivered** orders, search by tracking code or recipient name, and status filter chips (`All`, `Active`, `Delivered`).
- **Safe Status Progression & Timestamps:** Step-by-step delivery workflow (`Pending` → `Picked Up` → `On the Way` → `Delivered`) that prevents invalid regressions and records `createdAt` / `updatedAt` timestamps.
- **Complete UI States:** Dedicated **Loading**, **Empty** (with **Clear filters** action), and **Error** views (with pull-to-refresh and a *"Simulate Network Error"* menu option).
- **Responsive Material 3 UI:** Adapts cleanly across mobile, tablet, and desktop layouts with light and dark theme support.

## Architecture

- **Models (`lib/models/`)**: Immutable `DeliveryOrder` and `DeliveryStatus` with JSON serialization, transition guards, and timestamps.
- **Services (`lib/services/`)**: `DeliveryLocalStorage` (SharedPreferences JSON layer) cleanly separated from `CourierService` (demo seed data, tracking code generation, validation, and simulated latency).
- **Providers (`lib/providers/`)**: `DeliveryProvider` (`ChangeNotifier`) managing view state (`initial`, `loading`, `loaded`, `error`), search/filter logic, CRUD operations, and dispose safety.
- **Screens & Widgets (`lib/screens/`, `lib/widgets/`)**: Declarative UI components with `context.mounted` guards after async operations.

## Folder Structure

```text
lib/
├── main.dart
├── models/
│   └── delivery_order.dart
├── providers/
│   └── delivery_provider.dart
├── screens/
│   ├── delivery_detail_screen.dart
│   └── home_screen.dart
├── services/
│   └── courier_service.dart
└── widgets/
    ├── delivery_card.dart
    ├── new_delivery_sheet.dart
    ├── state_views.dart
    ├── status_badge.dart
    └── summary_cards.dart

test/
├── models/
│   └── delivery_order_test.dart
├── providers/
│   └── delivery_provider_test.dart
└── widget_test.dart
```

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3+)

### Install & Run

```bash
flutter pub get
flutter run
```

### Static Analysis & Tests

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

## Pre-Commit Git Checklist

Before committing changes to a public repository, verify:

1. Run `git status` and confirm no build outputs (`build/`, `.dart_tool/`, `.pub-cache/`), IDE metadata (`.idea/`, `*.iml`), or environment/secret files (`.env`, `key.properties`, `*.jks`) are staged.
2. Run `dart format lib test`, `flutter analyze` (expect **0 issues**), and `flutter test` (expect **all tests passing**).
3. Keep `.gitignore` intact so platform build artifacts remain untracked.

## Screenshots

> Screenshots coming soon — place images in `docs/screenshots/` and link them below.

| Home Dashboard | New Delivery Sheet | Delivery Details |
| :---: | :---: | :---: |
| *Home screen screenshot* | *New delivery form screenshot* | *Detail screen screenshot* |
