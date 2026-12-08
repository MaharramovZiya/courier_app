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

## Architecture & Folder Structure

Strict dependency direction: **`presentation` → `domain` / `data` → `core`** (`core/` and `shared/components/` have zero feature-specific coupling).

```text
.github/
└── workflows/
    └── flutter_ci.yml                                  # CI: pub get, dart format, analyze, test

lib/
├── main.dart                                           # Entry point
├── app/
│   └── courier_app.dart                                # Composition root (MultiProvider + MaterialApp)
├── core/
│   ├── constants/app_constants.dart                    # App-wide layout & domain thresholds
│   ├── errors/app_failure.dart                         # Unified failure/exception contract
│   ├── l10n/app_localizations.dart                     # Pure EN / AZ string catalog (zero feature imports)
│   ├── theme/app_theme.dart                            # Material 3 light/dark theme tokens
│   └── utils/
│       ├── form_validators.dart                        # Reusable input validators
│       └── formatters.dart                             # Date, currency, and CSV escaping helpers
├── shared/
│   └── components/                                     # Zero-coupling reusable UI primitives
│       ├── app_card.dart
│       ├── confirm_dialog.dart
│       ├── metric_tile.dart
│       └── state_views.dart
└── features/
    ├── settings/
    │   ├── data/settings_local_storage.dart
    │   └── presentation/providers/
    │       ├── locale_provider.dart
    │       └── theme_provider.dart
    └── deliveries/
        ├── domain/
        │   ├── entities/
        │   │   ├── delivery_order.dart
        │   │   └── delivery_summary.dart
        │   └── repositories/
        │       └── delivery_repository.dart            # Abstract repository interface
        ├── data/
        │   ├── datasources/
        │   │   ├── delivery_demo_seed.dart
        │   │   └── delivery_local_datasource.dart
        │   ├── repositories/
        │   │   └── courier_delivery_repository.dart
        │   └── validators/
        │       └── delivery_backup_validator.dart
        └── presentation/
            ├── mappers/delivery_ui_mapper.dart
            ├── providers/delivery_provider.dart
            ├── screens/
            │   ├── delivery_detail_screen.dart
            │   └── home_screen.dart
            └── widgets/
                ├── delivery_card.dart
                ├── delivery_filter_bar.dart
                ├── delivery_info_card.dart
                ├── delivery_notes_card.dart
                ├── delivery_timeline_card.dart
                ├── edit_notes_dialog.dart
                ├── import_json_dialog.dart
                ├── new_delivery_sheet.dart
                ├── status_badge.dart
                ├── summary_cards.dart
                └── summary_report_sheet.dart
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
