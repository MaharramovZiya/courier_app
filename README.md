# Courier App (`courier_app`)

A clean, modular Flutter portfolio MVP for courier delivery tracking and order status management. Built with **Material 3** and **Provider** (`ChangeNotifier`) using local mock data—no paid APIs or backend setup required.

## Features

- **Summary Dashboard:** Live counters for **Total**, **Active**, and **Delivered** orders.
- **Search & Status Filters:** Filter deliveries by **All**, **Active**, or **Delivered**, and search in real time by tracking code or recipient name.
- **Delivery Status Workflow:** Open any delivery to inspect full order details, view a visual progress timeline, and advance its status (`Pending` → `Picked Up` → `On the Way` → `Delivered`).
- **Complete UI States:** Dedicated **Loading**, **Empty**, and **Error** views (with pull-to-refresh and a built-in *"Simulate Network Error"* menu option to test retry handling).
- **Responsive Material 3 UI:** Adapts cleanly across mobile, tablet, and desktop layouts with light and dark theme support.

## Architecture

The project follows a straightforward, predictable separation of concerns:

- **Models (`lib/models/`)**: Immutable domain entities (`DeliveryOrder`, `DeliveryStatus`) with status progression helpers.
- **Services (`lib/services/`)**: Mock `CourierService` simulating network latency, status updates, and error scenarios.
- **Providers (`lib/providers/`)**: `DeliveryProvider` (`ChangeNotifier`) managing view state (`initial`, `loading`, `loaded`, `error`), search/filter logic, and status updates.
- **Screens & Widgets (`lib/screens/`, `lib/widgets/`)**: Thin, declarative UI components that react to provider state.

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
    ├── state_views.dart
    ├── status_badge.dart
    └── summary_cards.dart
```

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3+)

### Run Locally

```bash
flutter pub get
flutter run
```

### Verify Code Quality & Tests

```bash
flutter analyze
flutter test
```

## Screenshots

> Add screenshots of the app here once captured.

| Home Dashboard | Delivery Details | Error / Retry State |
| :---: | :---: | :---: |
| ![Home Dashboard](docs/screenshots/home.png) | ![Delivery Details](docs/screenshots/details.png) | ![Error State](docs/screenshots/error.png) |
