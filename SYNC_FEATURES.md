# Note Synchronization Features

This document describes the note synchronization functionality implemented in the OpenBible app.

## Overview

The app now supports seamless synchronization of notes between local storage and remote Supabase database, with full offline support.

## Key Features

### 1. **Offline-First Architecture**
- Notes are stored locally using Hive database
- All operations work offline
- Changes are queued for sync when network becomes available

### 2. **Automatic Synchronization**
- Syncs automatically on app startup (if online)
- Syncs when network connection is restored
- Periodic sync every 5 minutes when online
- Manual sync button available in the UI

### 3. **Network Monitoring**
- Real-time network connectivity monitoring
- Visual indicators for online/offline status
- Automatic sync trigger when going online

### 4. **Sync Status Indicators**
- Visual sync status in the app bar
- Error messages for sync failures
- Offline mode notifications
- Local-only note indicators

### 5. **Conflict Resolution**
- Remote changes take precedence (simple strategy)
- Local changes are preserved and uploaded
- Deleted notes are properly synchronized

## Technical Implementation

### Components

1. **SyncService** (`lib/services/sync_service.dart`)
   - Manages synchronization logic
   - Handles network monitoring
   - Provides sync status updates

2. **Enhanced Note Model** (`lib/models/notes.dart`)
   - Added `lastModified` timestamp
   - Added `isLocalOnly` flag for unsynced notes

3. **Enhanced NoteDatabase** (`lib/database/note_database.dart`)
   - Tracks pending sync operations
   - Manages local-only notes
   - Handles deleted note tracking

4. **Updated NotesScreen** (`lib/pages/notes_screen.dart`)
   - Integrated with SyncService
   - Shows sync status and offline indicators
   - Manual sync functionality

### Sync Strategy

1. **Upload Phase**: Send local changes to remote
   - New notes (without remote ID)
   - Updated existing notes
   - Deleted notes (marked for deletion)

2. **Download Phase**: Fetch remote changes
   - Merge remote notes with local notes
   - Remote changes override local conflicts
   - Preserve local-only notes

### Network Handling

- Uses `connectivity_plus` package for reliable network monitoring
- Graceful degradation when offline
- Automatic retry when network returns

## User Experience

### Visual Indicators

- **Sync Status Icons**:
  - 🔄 Syncing (blue)
  - ✅ Success (green)
  - ❌ Error (red)
  - 📶 Offline (orange)
  - ☁️ Idle (grey)

- **Note Status**:
  - 📝 Regular notes (synced)
  - ☁️ Local-only notes (orange icon)

### Error Handling

- Clear error messages for sync failures
- Offline mode notifications
- Retry mechanisms for failed operations

## Usage

1. **Creating Notes**: Works offline, syncs when online
2. **Editing Notes**: Changes are saved locally immediately
3. **Deleting Notes**: Marked for deletion, synced when online
4. **Manual Sync**: Tap sync button in app bar
5. **Status Monitoring**: Check app bar for sync status

## Dependencies Added

- `connectivity_plus: ^6.0.5` - Network connectivity monitoring

## Future Enhancements

- Conflict resolution strategies (last-write-wins, merge, etc.)
- Sync progress indicators
- Batch sync operations
- Sync history and logs
- Selective sync (sync specific notes)