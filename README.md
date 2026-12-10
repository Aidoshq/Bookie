# Bookie ♡

Bookie is a Flutter application for discovering books
and managing a personal reading collection.

## Features

- Book discovery through Open Library API
- Personal bookshelf with REST CRUD operations
- Reading progress tracking
- Book ratings and reviews
- Search and filtering
- Demo authentication
- Offline catalogue caching
- Light and dark themes
- Persistent settings
- Fake mode for offline demonstration
- Custom app icon and splash screen

## Technology Stack

- Flutter and Dart
- Provider and ChangeNotifier
- HTTP REST API
- Flutter Secure Storage
- SharedPreferences
- MockAPI
- Material Design

## APIs

- Catalogue: https://openlibrary.org/search.json
- Collection: MockAPI REST service

Authentication is for demonstration purposes.
The mock collection is shared, not private user storage.

## Architecture

UI → ChangeNotifier → Repository → ApiClient → REST API

- core/api: HTTP client and typed exceptions
- features/auth: authentication and session management
- features/catalogue: book discovery and caching
- features/shelf: collection CRUD
- features/settings: profile and preferences
- features/shared: reusable UI components

## Run in Fake Mode

    flutter pub get
    flutter run --dart-define=USE_FAKES=true

## Run in Production Mode

    flutter run --dart-define-from-file=env/prod.json

## Quality Assurance

    flutter analyze
    flutter test

Version 1.0.0: 18 automated tests passed.

## Releases

- v1.0.0 — Initial release
- v1.0.1 — Second release

Download:
https://github.com/Aidoshq/Bookie/releases

## Developer

Aidana Mukhadilova

## Project

Lab 02 — A Production-Ready REST API Client
