# TDB Shuttle

Pilgrim shuttle-bus seat booking for the Travancore Devaswom Board.

During the festival season the board runs shuttle buses between the base camps and the temple. Each trip has a departure time and a fixed number of seats. The same seats are sold in this app and at the bus-stand counters.

This repository is the Grade I (Flutter / Dart) assessment submission. State is managed with **Riverpod**. Navigation uses **go_router**. Local persistence uses **shared_preferences**.

## Stack

- Flutter 3.x (stable) and Dart 3
- Riverpod for state
- go_router for navigation and deep links
- shared_preferences for selected route, date, and language
- In-app mock API (`lib/api/`) — no backend to run

## Run the app

```bash
flutter pub get
flutter run
```

The mock API keeps data in memory, waits 200–1500 ms per call, and fails about 20% of calls. Restarting the app reseeds trips.

A known trip used in tests: **Nilakkal – Pamba**, tomorrow at **09:00 IST**, starts with **10 seats remaining**.

## Tests

```bash
flutter analyze
flutter test
```

## Deep links

```bash
# Android
adb shell am start -a android.intent.action.VIEW \
  -d "tdbshuttle://trips?route=NLK-PMB&date=2026-12-27"

# iOS Simulator
xcrun simctl openurl booted "tdbshuttle://trips?route=NLK-PMB&date=2026-12-27"
```

The date in the link is an IST calendar date.

## Pull requests

Work landed as five reviewed pull requests, in order:

1. P1 — Trip list and booking form
2. P2 — Deep links and state restoration
3. P3 — Safe submit
4. P4 — My bookings and cancellation
5. P5 — Accessibility and Malayalam

PR links are added here after each merge.
