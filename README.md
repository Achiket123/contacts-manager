# Contacts Manager

An offline-first Contacts Manager Flutter application built with Clean Architecture, `flutter_bloc` (Bloc/Cubit), and `go_router`.

## Project Status

**Day 1 — Presentation Layer Only**

- Complete UI shell, brutalist black theme, routing (`go_router`), and `flutter_bloc` Blocs/Cubits wired to **hardcoded sample data**.
- **Domain layer** contains the immutable `Contact` entity and the abstract `ContactsRepository` interface.
- **Data layer** is intentionally stubbed (`lib/features/contacts/data/README.md`) — no networking (`dio`), no local database (`drift`), and no repository implementation yet.
- All sample data and stub boundaries are marked with `TODO(developer)`.

**Target SDK:** Flutter `stable` (exact Flutter/Dart version to be recorded here after first `flutter --version` / `flutter run`).

---

## Architecture

Clean Architecture with unidirectional dependencies (`presentation -> domain <- data`). State management uses `flutter_bloc` (Bloc/Cubit) because its explicit event/state flow fits an offline-first sync queue cleanly: mutations become events and sync status becomes state.

```text
+-------------------------------------------------------------------+
|                        PRESENTATION LAYER                         |
|  Screens (List, Detail, Form) + Widgets                           |
|  flutter_bloc (ContactsListBloc, ContactDetailCubit,              |
|                ContactFormCubit) + GoRouter                       |
+-------------------------------------------------------------------+
                                  |
                                  v
+-------------------------------------------------------------------+
|                           DOMAIN LAYER                            |
|  Entities (Contact, SyncStatus)                                   |
|  Repositories (abstract ContactsRepository)                       |
|  [Later: Use-cases]                                               |
+-------------------------------------------------------------------+
                                  ^
                                  | (implements)
+-------------------------------------------------------------------+
|                            DATA LAYER                             |
|  [Later: ContactsRepositoryImpl]                                  |
|  [Later: RemoteDataSource (dummyjson.com/users via dio)]          |
|  [Later: LocalDataSource (SQLite via drift) - Source of Truth]    |
|  [Later: SyncQueue Worker with Exponential Backoff]               |
+-------------------------------------------------------------------+
```

---

## Design Rules

Strict brutalist-simple aesthetic:

- **Black Theme:** Pure black background (`#000000`), dark grey surfaces (`#111111` / `#1A1A1A`), high-contrast white text (`#FFFFFF`).
- **Accent Color:** Solid Cyan (`#00E5FF`) for primary actions, active focus borders, and highlights.
- **Status Colors (solid):** Synced (`#00E676`), Pending (`#FFB300`), Failed / Destructive (`#FF3D3D`).
- **Zero Gradients:** Solid flat fills only.
- **Zero Rounded Edges:** `BorderRadius.zero` everywhere — cards, buttons, inputs, dialogs, square initial-block avatars, and sync badges.
- **Blocky & Flat:** `1px–1.5px` solid borders, zero elevation, zero drop shadows, monospace typography for IDs, phone numbers, counts, and status labels.

---

## Setup Steps

> Note: Platform folders (`android/`, `ios/`, etc.) are not committed yet. Generate them locally with `flutter create .`.

1. Regenerate Flutter platform runners (without overwriting `lib/` or `pubspec.yaml`):
   ```bash
   flutter create . --project-name contacts_manager
   ```
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run static analysis:
   ```bash
   flutter analyze
   ```
4. Launch the app:
   ```bash
   flutter run
   ```

---

## Folder Map

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── router/
│   │   └── app_router.dart
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   └── app_theme.dart
│   └── widgets/
│       ├── block_button.dart
│       ├── block_text_field.dart
│       ├── state_views.dart
│       └── sync_badge.dart
└── features/
    └── contacts/
        ├── data/
        │   └── README.md
        ├── domain/
        │   ├── entities/
        │   │   └── contact.dart
        │   └── repositories/
        │       └── contacts_repository.dart
        └── presentation/
            ├── bloc/
            │   ├── contact_detail_cubit.dart
            │   ├── contact_detail_state.dart
            │   ├── contact_form_cubit.dart
            │   ├── contact_form_state.dart
            │   ├── contacts_list_bloc.dart
            │   ├── contacts_list_event.dart
            │   ├── contacts_list_state.dart
            │   └── sample_contacts.dart
            ├── screens/
            │   ├── contact_detail_screen.dart
            │   ├── contact_form_screen.dart
            │   └── contacts_list_screen.dart
            └── widgets/
                ├── contact_tile.dart
                ├── delete_confirmation_dialog.dart
                ├── loading_footer.dart
                └── search_bar.dart
```

---

## What Comes Next (Day 2+)

1. **Data Sources:**
   - Remote data source using `dio` against `https://dummyjson.com/users` (paginated `limit`/`skip` + `/users/search?q=`).
   - Local SQLite schema and DAO using `drift` as the single source of truth.
2. **Repository & Offline-First Sync Queue:**
   - Implement `ContactsRepository` combining local DB streams with background remote sync.
   - Pending-sync queue tracking create/update/delete operations with exponential backoff retries and per-row `SyncStatus` (`synced`, `pending`, `failed`).
3. **Domain Use-Cases (Optional) & Bloc/Cubit Wiring:**
   - Replace `TODO(developer)` sample-data store usage in `ContactsListBloc`, `ContactDetailCubit`, and `ContactFormCubit` with `ContactsRepository` calls/streams via `RepositoryProvider`.
4. **Tests:**
   - Unit tests for repository, sync queue backoff, and Blocs/Cubits (`bloc_test`); widget tests for list, detail, and form screens.
