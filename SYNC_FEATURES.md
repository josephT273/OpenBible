# Note & Bookmark Synchronization Status

This document accurately describes what is **currently implemented** in OpenBible versus what is **planned** for future cloud synchronization.

## Current Implementation Status

Cloud synchronization (Supabase client, authentication, and background network sync) is **not yet implemented** in the application runtime.

### Implemented Locally (Offline Persistence)

1. **Local Storage & Persistence Contracts**
   - **Native (Android, iOS, Linux, macOS, Windows):** Drift/SQLite (`lib/database/app_database_native.dart`, schema v4).
   - **Web:** In-memory `AppDatabase` (`lib/database/app_database_web.dart`, non-persistent across page reloads).
   - Shared persistence interfaces are defined in `lib/repositories/persistence_contracts.dart` (`NoteStore`, `SettingsStore`, `InstalledDatabaseStore`) and `lib/database/bookmark_database.dart` (`BookmarkDatabase`).
   - Legacy Hive boxes are migrated into SQLite via `MigrationService` (`lib/services/migration_service.dart`).

2. **Sync-Ready Data Models & Queues**
   - `Note` (`lib/models/notes.dart`) includes `id` (remote ID), `localId`, `userId`, `lastModified`, and `isLocalOnly`.
   - `VerseBookmark` (`lib/models/verse_bookmark.dart`) preserves `id` (local ID), `remoteId`, `color`, and all metadata across JSON serialization.
   - `NoteDatabase` (`lib/database/note_database.dart`) tracks pending local-only/unsynced notes (`getPendingSyncNotes()`) and queues deleted remote note IDs in the `DeletedNotes` table (`deleteNoteById`, `clearDeletedIds`).

3. **Backend Schema (`database.sql`)**
   - `database.sql` defines PostgreSQL tables `public.notes` and `public.verse_bookmarks` for Supabase with Row Level Security (RLS) enabled and policies enforcing `auth.uid() = user_id` for `SELECT`, `INSERT`, `UPDATE`, and `DELETE`.
   - **Known Schema Gap:** `public.verse_bookmarks` in `database.sql` does not yet include the `color INT` column present in the Dart `VerseBookmark` model and local Drift schema.

### Planned / Not Yet Implemented

- `SyncService` (`lib/services/sync_service.dart`) and automatic/manual cloud sync triggers.
- Supabase SDK (`supabase_flutter`) integration and user authentication flow.
- Network connectivity monitoring (`connectivity_plus`) and retry/backoff sync queue execution.
- Conflict resolution between local and remote changes.
- Sync status indicators in `NotesScreen`.
- Web persistent storage (e.g., IndexedDB / `drift/wasm` or `localStorage` backing for `app_database_web.dart`).
