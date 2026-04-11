# Flutter Assignment

Offline-first Flutter application built with Clean Architecture, Cubit, Dio, Drift, GetIt, CachedNetworkImage, and WorkManager.

## What It Does

- Fetches a paginated user list from ReqRes.
- Lets you create users with `name` and `job`.
- Stores newly created users locally when offline.
- Automatically syncs unsynced users when connectivity returns.
- Opens a user-scoped movie list from the user screen.
- Fetches paginated trending movies from TMDB.
- Opens a movie detail screen with poster, release date, and description.
- Supports offline bookmarking tied to a specific local user.
- Simulates 30% random GET failures and silently retries with exponential backoff.
- Shows a subtle reconnecting banner instead of intrusive failure screens during retries.

## Architecture

- `presentation/`: screens, widgets, Cubits, state classes
- `domain/`: entities and repository contracts
- `data/`: API services, Drift database, repository implementations
- `core/`: networking, retry/failure simulation, sync helpers, constants
- `di/`: GetIt registrations

## Setup

This project needs API keys for both user and movie APIs.

### 1. ReqRes API Key

ReqRes currently requires the `x-api-key` header for the public endpoints used by this assignment.

Set the key in [api_constants.dart](/Users/jitendrasingh/Desktop/movie%20system/lib/core/constants/api_constants.dart).

### 2. TMDB API Key

The movie list and movie detail screens use TMDB.

Set the movie API key in [api_constants.dart](/Users/jitendrasingh/Desktop/movie%20system/lib/core/constants/api_constants.dart).

## Run

Install packages:

```bash
flutter pub get
```

Generate Drift files:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Launch:

```bash
flutter run
```

## Verification

```bash
flutter analyze
flutter test
```

## Assumptions

- Bookmarking is fully offline and relationship-safe in the local database.
- ReqRes provides user creation endpoints, but it does not provide a bookmark API. Because of that, bookmark persistence is kept locally while user syncing is automated.
- WorkManager is initialized for Android and iOS. For desktop runs, the app also triggers sync on reconnect so the offline-first flow remains testable during local development.
# flutter_assignment_manish
# flutter_assignment_manish
# flutter_assignment_manish
