# Bookie ♡ — a Flutter REST client

Discover books and track reading progress in a personal shelf (educational shared mock backend).

## Run it

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/prod.json
```

## Architecture
- `core/api`: shared HTTP client and typed errors.
- `features/catalogue`: search, nested editions, cache and detail.
- `features/shelf`: CRUD, progress and form.
- `features/auth` and `features/settings`: demo session, profile and preferences.
- `test`: offline reference tests. Actual results pending.

## Evidence / release
Add actual Postman captures, list and offline screenshots, test/analyze outputs, signed release and checklist after verifying them. Team details and decisions in TEAM.md. Do not mark unperformed checks as complete.
