# Bookie — Lab 2

## APIs
- Catalogue: Open Library, https://openlibrary.org/search.json
- Collection: MockAPI, https://6b1a4a7c9db001fe3a893f65.mockapi.io/api/v1/books
- Authentication: demo-only, no real accounts; shared mock collection is not private user storage.

## Owners
Fill in actual partner/owner/reviewer details before submission; do not invent reviews or contributions.

## Workflow
Use feature branches, reviewed pull requests and descriptive commits. Record actual workflow.

## Contributions
Paste actual `git shortlog -sn` at defence.

## Decisions
- Use Open Library server-side query and nested edition data.
- Use MockAPI for persisted shelf CRUD.
- Use deterministic fakes for offline defence.
- Store demo session in secure storage, settings in preferences and catalogue cache in documents.
- Keep the signing key outside the repository.
