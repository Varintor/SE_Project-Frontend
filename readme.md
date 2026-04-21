# SE Project Frontend

Flutter frontend prepared to connect with a backend service through a small,
replaceable data layer.

Package name:

`se_project_frontend`

## Structure

- `lib/src/core/config/` app-level configuration such as backend URLs
- `lib/src/core/network/` shared HTTP client and API error handling
- `lib/src/core/di/` dependency wiring for repositories and controllers
- `lib/src/features/` feature-based modules ready to grow per endpoint/domain

## Backend configuration

Default values:

- `API_BASE_URL=http://localhost:8080/api`
- `API_HEALTH_PATH=/health`

Run with custom backend values:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://localhost:8080/api \
  --dart-define=API_HEALTH_PATH=/health
```

## Recommended pattern

1. Keep all HTTP calls inside `data/` repositories.
2. Parse backend payloads into domain models before they reach UI widgets.
3. Inject repositories/controllers from `core/di/` so widget tests stay simple.

## Commands

```bash
flutter pub get
dart analyze
flutter test
flutter run
```
