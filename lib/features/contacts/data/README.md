# Data Layer (Stubbed — Day 1)

Implementation comes later (Day 2+).

Planned structure:

- `datasources/`
  - `contacts_local_data_source.dart` — Drift SQLite tables & DAOs (local DB as single source of truth) + pending-sync queue table.
  - `contacts_remote_data_source.dart` — Dio HTTP client for `https://dummyjson.com/users`.
- `models/`
  - `contact_dto.dart` — JSON serialization & mapping to/from `Contact`.
- `repositories/`
  - `contacts_repository_impl.dart` — Implements `ContactsRepository`, coordinates local cache, remote fetch, and sync queue with backoff.

> TODO(developer): Wire `ContactsRepositoryImpl` via `RepositoryProvider<ContactsRepository>` in `app.dart` and replace `SampleContactsStore` in `features/contacts/presentation/bloc/`.
