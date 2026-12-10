# Architecture Trace

## Catalogue search

1. The user enters a book title.
2. The catalogue screen requests a state update.
3. The notifier delegates the search to the repository.
4. ApiClient sends an HTTP GET request to Open Library.
5. JSON data is converted into Dart models.
6. The notifier updates the application state.
7. Provider rebuilds the affected UI.

## Personal bookshelf

- GET: retrieve saved books.
- POST: create a collection entry.
- PUT: update reading progress and ratings.
- DELETE: remove a collection entry.

## Offline behaviour

The catalogue repository uses file-based caching.
Cached catalogue data can be displayed when the network
is unavailable.

## Fake mode

USE_FAKES=true selects deterministic fake repositories
for offline demonstrations and testing.

## Error handling

ApiClient maps HTTP and network failures into typed
exceptions. The presentation layer displays appropriate
loading, error, empty or content states.

## Separation of concerns

UI components handle presentation.
Notifiers manage state.
Repositories abstract data sources.
ApiClient handles network communication.
Models represent application data.
