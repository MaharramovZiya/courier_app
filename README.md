# Courier App (`courier_app`)

A showcase-ready, offline-capable Flutter portfolio application for courier delivery tracking, operational reporting, and order management. Built with **Material 3**, **Provider** (`ChangeNotifier`), and **SharedPreferences**, backed by automated unit/widget tests and **GitHub Actions CI**.

## Portfolio Highlights

- **Clean, Modular Architecture:** Clear separation between domain models, local JSON persistence, state providers, and thin reusable widgets (`lib/models`, `lib/services`, `lib/providers`, `lib/screens`, `lib/widgets`).
- **Offline-First Resilience:** Persists deliveries, status history, notes, and theme preferences via `shared_preferences` with graceful recovery if corrupted storage is encountered.
- **Zero-Overflow Responsive UI:** Verified with automated widget tests on narrow `320px` viewports at `1.3x` text scale across light and dark Material 3 themes.
- **CI-Ready Quality Gate:** Zero `flutter analyze` warnings, strict `dart format` enforcement, and comprehensive unit + widget test coverage running automatically on GitHub Actions.

## Feature Checklist

- [x] Live summary dashboard (**Total**, **Active**, **Delivered**)
- [x] Operational summary modal (**Total Fees**, **Average Fee**, **Status Breakdown**)
- [x] One-tap **Export Summary** to clipboard (**Formatted Report**, **CSV**, **JSON**)
- [x] Create new deliveries with `GlobalKey<FormState>` validation and auto-generated `TRK-XXXX` codes
- [x] Quick status advance directly on delivery cards (`Pending` → `Picked Up` → `On the Way` → `Delivered`)
- [x] Duplicate existing orders for repeat deliveries
- [x] Add/edit delivery notes & view timestamped **Activity History** timeline
- [x] Search by tracking code/recipient, filter presets (`All`, `Active`, `Delivered`, `High Fee ($5+)`), and sorting (`Newest First`, `Highest Fee`, `Status Priority`)
- [x] Persisted **System / Light / Dark** Material 3 theme toggle
- [x] Dedicated **Loading**, **Empty** (with **Clear filters**), and **Error** views + **Reset Demo Data**

## Folder Structure

```text
.github/
└── workflows/
    └── flutter_ci.yml              # CI: pub get, dart format, flutter analyze, flutter test

lib/
├── main.dart                       # MultiProvider + MaterialApp (light/dark/system themes)
├── models/
│   ├── delivery_order.dart         # DeliveryOrder, DeliveryStatus, DeliveryHistoryEntry
│   └── delivery_summary.dart       # Operational metrics & Text/CSV/JSON export formatters
├── providers/
│   ├── delivery_provider.dart      # Orders state, search, filter, sort, CRUD, duplication
│   └── theme_provider.dart         # Persisted ThemeMode state
├── screens/
│   ├── delivery_detail_screen.dart
│   └── home_screen.dart
├── services/
│   └── courier_service.dart        # DeliveryLocalStorage + CourierService
└── widgets/
    ├── delivery_card.dart
    ├── delivery_filter_bar.dart
    ├── delivery_notes_card.dart
    ├── delivery_timeline_card.dart
    ├── new_delivery_sheet.dart
    ├── state_views.dart
    ├── status_badge.dart
    ├── summary_cards.dart
    └── summary_report_sheet.dart

test/
├── models/
│   ├── delivery_order_test.dart
│   └── delivery_summary_test.dart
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

## Testing & CI Verification

Run the exact checks executed by `.github/workflows/flutter_ci.yml`:

```bash
dart format .
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

## Troubleshooting

- **Missing packages / analyzer errors after clone:** Run `flutter pub get` (or `flutter clean && flutter pub get`).
- **Resetting local demo data:** Open the top-right **More options (`⋮`)** menu and select **Reset Demo Data** to restore the original sample orders cleanly.
- **Formatting failure in CI:** Run `dart format .` locally and commit the formatted files.

## Publishing `v1.0.0` on GitHub

1. Ensure the working tree is clean and all checks pass:
   ```bash
   dart format --output=none --set-exit-if-changed .
   flutter analyze
   flutter test
   ```
2. Commit final changes, create an annotated `v1.0.0` tag, and push both branch and tag:
   ```bash
   git add .
   git commit -m "chore(release): prepare v1.0.0 showcase release"
   git tag -a v1.0.0 -m "v1.0.0 — Initial portfolio release of courier_app"
   git push origin main --tags
   ```
3. On GitHub, open **Releases → Draft a new release**, select tag `v1.0.0`, title it `v1.0.0 — Courier Tracker`, and publish the release notes.

## Screenshots & Demo

> Place captured screenshots or demo GIFs in `docs/screenshots/` and link them below.

| Home Dashboard (Light / Dark) | Operational Summary & Export | Delivery Details & History |
| :---: | :---: | :---: |
| *Home screen screenshot / GIF* | *Summary metrics & Text/CSV/JSON export* | *Timeline, notes & quick actions* |
