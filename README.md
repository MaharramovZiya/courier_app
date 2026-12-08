# Courier App (`courier_app`)

An interview-ready, offline-capable Flutter portfolio application for courier delivery tracking, operational reporting, JSON backup/restore, and bilingual (EN / AZ) order management. Built with **Material 3**, **Provider** (`ChangeNotifier`), **flutter_localizations**, and **SharedPreferences**, backed by automated unit/E2E widget tests and **GitHub Actions CI**.

## Portfolio Highlights

- **Bilingual Localization (EN / AZ):** Type-safe `AppLocalizations` with persisted language preference (`LocaleProvider`) and instant `EN` / `AZ` switching from the AppBar.
- **Offline-First + Validated JSON Backup & Restore:** Persists deliveries, status history, notes, theme mode, and locale via `shared_preferences`. Supports exporting Text/CSV/JSON summaries and restoring backups from JSON with strict schema, fee, status, and uniqueness validation.
- **Accessibility (`Semantics`) & Zero-Overflow Responsive UI:** Explicit semantic labels/hints on interactive controls and automated `320px / 1.3x` text-scale widget tests across light and dark Material 3 themes.
- **CI-Ready Quality Gate:** Zero `flutter analyze` warnings, strict `dart format` enforcement, and 35+ automated unit and end-to-end widget tests running on GitHub Actions.

## Feature Checklist

- [x] Bilingual **English (`en`) & Azerbaijani (`az`)** UI with persisted switcher
- [x] Live summary dashboard (**Total**, **Active**, **Delivered**)
- [x] Operational summary modal (**Total Fees**, **Average Fee**, **Status Breakdown**)
- [x] **Export & Backup:** Copy Formatted Report, CSV, or JSON to clipboard + **Restore from JSON** with strict schema validation
- [x] Create new deliveries (`GlobalKey<FormState>` validation, auto-generated `TRK-XXXX` codes)
- [x] Quick status advance directly on delivery cards (`Pending` → `Picked Up` → `On the Way` → `Delivered`)
- [x] Duplicate existing orders for repeat deliveries
- [x] Add/edit delivery notes & view timestamped **Activity History** timeline
- [x] Search, filter presets (`All`, `Active`, `Delivered`, `High Fee ($5+)`), and sorting (`Newest First`, `Highest Fee`, `Status Priority`)
- [x] Persisted **System / Light / Dark** Material 3 theme toggle
- [x] Dedicated **Loading**, **Empty**, and **Error** views + **Reset Demo Data**

## Folder Structure

```text
.github/
└── workflows/
    └── flutter_ci.yml              # CI: pub get, dart format, flutter analyze, flutter test

lib/
├── main.dart                       # MultiProvider + MaterialApp (EN/AZ + Light/Dark/System)
├── l10n/
│   └── app_localizations.dart      # Type-safe EN / AZ localizations & delegate
├── models/
│   ├── delivery_order.dart         # DeliveryOrder, DeliveryStatus, DeliveryHistoryEntry
│   └── delivery_summary.dart       # Operational metrics & Text/CSV/JSON formatters
├── providers/
│   ├── delivery_provider.dart      # Orders state, search, filter, sort, CRUD, backup/restore
│   ├── locale_provider.dart        # Persisted EN / AZ Locale state
│   └── theme_provider.dart         # Persisted ThemeMode state
├── screens/
│   ├── delivery_detail_screen.dart
│   └── home_screen.dart
├── services/
│   └── courier_service.dart        # DeliveryLocalStorage + CourierService + JSON schema validator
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
│   ├── locale_provider_test.dart
│   └── theme_provider_test.dart
└── widget_test.dart
```

## How to Run Locally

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
- **Resetting local demo data:** Open the top-right **More options (`⋮`)** menu and select **Reset Demo Data**.
- **Restoring a JSON backup:** Open the **Operational Summary** icon in the AppBar → **Restore JSON** → paste exported JSON (either a `[...]` array or `{ "orders": [...] }` backup object).

## Releasing `v1.1.0` on GitHub

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test

git add .
git commit -m "feat(release): v1.1.0 — EN/AZ localization, JSON backup/restore, Semantics, and E2E tests"
git tag -a v1.1.0 -m "v1.1.0 — Localization (EN/AZ), JSON backup/restore, accessibility, and E2E tests"
git push origin main --tags
```

## Screenshots & Demo

> Place captured screenshots or demo GIFs in `docs/screenshots/` and link them below.

| Home Dashboard (EN / AZ) | Operational Summary & JSON Restore | Delivery Details & History |
| :---: | :---: | :---: |
| *Home screen screenshot / GIF* | *Summary metrics & backup/restore* | *Timeline, notes & quick actions* |
