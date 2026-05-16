# Project Aether

Project Aether is a single-screen Flutter app for a live MMORPG world event. It includes a 100 ms world-boss countdown, a concurrency-safe 15-player raid signup flow, and an engagement chat UI.

## Features

- Live world-boss countdown refreshed every 100 ms
- Raid signup limited to exactly 15 players
- Transaction-based `RaidService` with constructor-injected Firestore for testing
- Real-time-style chat interface
- Strict linting and provided concurrency verification support

## Project Structure

```text
lib/
  app.dart
  main.dart
  raid_service.dart
  services/
    raid_service.dart
  features/
    chat/
    raid/
    world_event/
test/
  raid_concurrency_test.dart
  widget_test.dart
```

## Requirements

- Flutter SDK 3.35.3 or compatible
- Dart SDK 3.9.2 or compatible

## Getting Started

```bash
flutter pub get
flutter run
```

To run the app in a browser:

```bash
flutter run -d chrome
```

## Verification

Run the standard checks:

```bash
flutter analyze
flutter test
```

Run the assignment diagnostic script:

```bash
dart aether_linter.dart
```

This generates `ARCHITECTURE_REPORT.md`.

## Firebase Chat Cost Strategy

For chat at 10,000 concurrent players, I would partition messages by room and time bucket, then query only the active room's newest bounded page with `orderBy(createdAt).limit(...)` instead of attaching every client to the full collection. I would keep listeners scoped to the latest window and page older history on demand so each user pays for the messages they can actually see, not the whole firehose. For very hot rooms, I would fan out coarse aggregates such as unread counts separately from the message stream and use TTL or archival policies so cold history does not remain in the realtime query path.
