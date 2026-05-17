# 🧠 AGENT KNOWLEDGE BASE — Lumina Platform

> **⚠️ MANDATORY: Every agent MUST read this file FIRST before making any changes.**
> **⚠️ MANDATORY: Every agent MUST append to the CHANGELOG at the bottom after making changes.**

---

## 1. PROJECT OVERVIEW

**Lumina** (formerly Spectrum Voice) is a dual-app autism communication platform for parent-child interaction:
- **Parent App** (`parent_app/`) — Lumina Dashboard, reports, tile customization, pairing, alerts
- **Child App** (`child_app/`) — Lumina Connect AAC communication board with needs, feelings, solutions
- **Shared Core** (`shared_core/`) — Models, repositories, themes, services (shared between both apps)
- **Backend** — Supabase (Postgres DB, Realtime, Storage, Edge Functions)

**Supabase Project ID:** `ckfqpfvacorodsjxckja`  
**Region:** `eu-central-2`  
**Postgres:** v17  

---

## 2. ARCHITECTURE

```
┌─────────────────┐     ┌─────────────────┐
│   LUMINA PARENT │     │   LUMINA CHILD  │
│  (Flutter)      │     │  (Flutter)      │
│                 │     │                 │
│ Dashboard       │◄────┤ ActionGrid      │
│ Reports         │ RT  │ NeedsScreen     │
│ TileManagement  │     │ FeelingsScreen  │
│ Pairing         │     │ SolutionsScreen │
│ Settings        │     │ SplashScreen    │
└───────┬─────────┘     └───────┬─────────┘
        │                       │
        └───────┬───────────────┘
                │
        ┌───────▼───────┐
        │  SHARED CORE  │
        │               │
        │ Models        │
        │ Repositories  │
        │ Themes        │
        │ Services      │
        └───────┬───────┘
                │
        ┌───────▼───────┐
        │   SUPABASE    │
        │               │
        │ DB (Postgres) │
        │ Realtime      │
        │ Storage       │
        │ Edge Funcs    │
        └───────────────┘
```

### State Management
- **Riverpod** (flutter_riverpod) for all state management
- `ConsumerWidget` / `ConsumerStatefulWidget` everywhere
- `StreamProvider` for real-time data
- `StateNotifierProvider` for local app state

### Navigation
- **go_router** in both apps
- Parent: `parentRouterProvider` → `core/router/parent_router.dart`
- Child: `childRouterProvider` → `core/router/child_router.dart`

---

## 3. FILE MAP — CRITICAL FILES

### shared_core/lib/

| File | Purpose |
|------|---------|
| `shared_core.dart` | Barrel export file — exports all models, repos, services, themes |
| `models/communication_tile.dart` | CommunicationTile model (700+ lines), icon mapping, toJson/fromJson, copyWith |
| `models/action_item.dart` | ActionItem model — logged when child taps a tile |
| `models/child.dart` | Child model — linked to parent via parent_id |
| `models/app_error.dart` | AppErrorCode enum + AppException class — standardized error catalog |
| `repositories/database_repository.dart` | Abstract DatabaseRepository facade — aggregates all sub-repos |
| `repositories/supabase_database_repository.dart` | **THE MAIN REPO** — all Supabase queries, 748 lines |
| `repositories/i_action_repository.dart` | Interface for action CRUD + realtime streams |
| `repositories/i_child_repository.dart` | Interface for child CRUD + realtime streams |
| `repositories/i_tile_repository.dart` | Interface for tile CRUD + storage uploads |
| `repositories/providers.dart` | `databaseRepositoryProvider` — the global Riverpod provider |
| `services/notification_service.dart` | Firebase push notifications + local notifications |
| `services/analysis_engine.dart` | Behavioral analytics engine |
| `theme/gentle_sanctuary_theme.dart` | **Primary theme** — colors, shadows, decorations, lightTheme |
| `theme/claymorphism_theme.dart` | Alt theme (claymorphic style) |
| `theme/app_language.dart` | AppLanguage enum (en, ar, dz) |

### parent_app/lib/

| File | Purpose |
|------|---------|
| `main.dart` | App entry — Supabase init, FCM init, `RealtimeActionObserver` in builder |
| `core/router/parent_router.dart` | GoRouter config + route constants (ParentRoutes) |
| `core/providers/auth_provider.dart` | `userProvider` — current Supabase auth user |
| `core/providers/language_provider.dart` | `languageProvider` — current AppLanguage |
| `core/localization/parent_strings.dart` | All localized strings (EN, AR, DZ) — 750+ lines |
| `features/dashboard/dashboard_screen.dart` | **Main dashboard** — 1368 lines, providers for children/activity/stats/insights |
| `features/dashboard/history_screen.dart` | Action history list |
| `features/settings/tile_management_screen.dart` | **Tile CRUD UI** — image picker, audio recorder, save/edit/delete |
| `features/settings/account_screen.dart` | User settings (language, notifications) |
| `features/pairing/parent_pairing_screen.dart` | QR code pairing flow |
| `features/reports/reports_screen.dart` | Weekly/monthly reports |
| `features/reports/insights_screen.dart` | AI behavioral insights |
| `features/auth/login_screen.dart` | Parent auth login |
| `shared/widgets/realtime_action_observer.dart` | **Global RT listener** — overlay notifications when child taps tiles |

### child_app/lib/

| File | Purpose |
|------|---------|
| `main.dart` | App entry — Supabase init, kiosk mode |
| `core/router/child_router.dart` | GoRouter config for child screens |
| `core/providers/pairing_provider.dart` | `pairingStateProvider` — stores childId after pairing |
| `core/providers/sensory_settings_provider.dart` | Reduced motion, high contrast toggles |
| `core/providers/language_provider.dart` | Language selection |
| `features/communication/home_screen.dart` | Main child home — category selection |
| `features/communication/needs_screen.dart` | Needs tile grid |
| `features/communication/feelings_screen.dart` | Feelings tile grid |
| `features/communication/solutions_screen.dart` | Solutions tile grid |
| `features/communication/splash_screen.dart` | Splash / onboarding |
| `features/communication/tiles_provider.dart` | Tiles data provider (fetches from Supabase) |
| `features/pairing/child_pairing_screen.dart` | QR scan pairing |
| `shared/widgets/action_grid.dart` | **Core interaction widget** — tile grid, audio playback, action logging |
| `shared/widgets/action_confirmation_popup.dart` | Visual confirmation overlay after tile tap |
| `shared/widgets/glassmorphic_speech_bar.dart` | Speech bar showing last tapped label |
| `shared/widgets/hold_to_confirm_button.dart` | Long-press confirmation button |
| `shared/widgets/animated_background.dart` | Gentle animated background |
| `shared/widgets/kiosk_wrapper.dart` | Kiosk mode enforcement |

---

## 4. DATA FLOW — CRITICAL PATHS

### 🔵 Child Taps a Tile → Parent Gets Alert

```
1. Child taps tile in ActionGrid._handleTileTap()
2. ActionItem created with childId, category, label, icon, color
3. repo.actions.logAction(action) → INSERT into 'actions' table
4. Supabase Realtime detects INSERT

   PATH A — RealtimeActionObserver (overlay):
   5a. watchChildActions() channel fires callback
   6a. _showActionOverlay() → Overlay popup in parent app

   PATH B — Dashboard activityFeedProvider (snackbar + system notif):
   5b. watchRecentActions() .stream() emits new list
   6b. ref.listen() in DashboardScreen.build() detects new first action
   7b. _showActionAlert() → SnackBar
   8b. NotificationService().showNotification() → system notification
```

### 🟢 Parent Saves Custom Tile

```
1. Parent opens _AddTileSheet (edit or create)
2. Picks image (ImagePicker) or audio (FilePicker/AudioRecorder)
3. _save() called:
   a. Upload image bytes → repo.tiles.uploadTileImage() → Supabase Storage 'tiles' bucket
   b. Upload audio bytes → repo.tiles.uploadAudio() → Supabase Storage 'audio' bucket
   c. Create/Update tile → repo.tiles.createTile() or repo.tiles.updateTile()
4. Tile stored in 'custom_tiles' table with public URLs
5. Child app fetches tiles via tiles_provider → includes custom tiles
```

### 🟡 Pairing Flow

```
1. Parent generates pairing code → stored in DB
2. Child scans QR / enters code
3. Child validates code → gets parentId
4. Child record created with parent_id link
5. Both apps detect pairing via watchChildrenByParentId()
```

---

## 5. DATABASE TABLES

| Table | Key Columns | Purpose |
|-------|-------------|---------|
| `actions` | id, child_id, category, icon_name, color_hex, label_key, intensity, is_acknowledged, created_at, image_url, audio_url | Child communication logs |
| `custom_tiles` | id, child_id, label, label_ar, label_dz, icon_name, background_color, foreground_color, category, image_url, audio_url, is_custom, original_tile_id | Custom/edited tiles |
| `children` | id, parent_id, name, avatar_url, last_seen_at | Paired children |
| `profiles` | id, email, display_name, fcm_token | User profiles |
| `pairing_codes` | code, parent_id, expires_at, used | Temporary pairing codes |

### Storage Buckets
- `tiles` — Custom tile images (public/)
- `audio` — Custom tile audio recordings (public/)

### Realtime
- `actions` table has Realtime enabled for INSERT events
- `children` table has Realtime for status updates

---

## 6. KEY PATTERNS & CONVENTIONS

### Error Handling
- Use `AppException(AppErrorCode.xxx, customMessage: '...')` — **NOT `message:`**
- `AppErrorCode` enum in `shared_core/lib/models/app_error.dart`
- Available codes: `noInternet`, `timeout`, `serverError`, `badRequest`, `invalidCredentials`, `userNotFound`, `weakPassword`, `unauthorized`, `loginFailed`, `invalidPairingCode`, `expiredPairingCode`, `dataNotFound`, `loadingFailed`, `invalidFormat`, `dataSaveFailed`, `missingFields`, `invalidInput`, `unknown`

### UUID Validation
- **ALL repository methods** validate UUIDs with `SupabaseDatabaseRepository.uuidRegex` before querying
- This prevents PostgreSQL `22P02` (invalid input syntax for type uuid) errors
- Pattern: `if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(id)) return [];`

### Image/Audio URL Handling
- URLs from Supabase Storage start with `http`
- Local file paths do NOT start with `http`
- **Always check** `path.startsWith('http')` before using `Image.network()` vs `Image.file()`
- Same for audio: `UrlSource()` vs `DeviceFileSource()`

### Localization
- 3 languages: English (`en`), Arabic (`ar`), Darja (`dz`)
- Strings in `parent_strings.dart` (parent) and `child_strings.dart` (child)
- Tile labels: `label` (EN), `label_ar` (AR), `label_dz` (DZ)
- Use `tile.getLocalizedLabel(languageCode)` for display

### Theme
- Primary theme: `GentleSanctuaryTheme` — soft, sensory-safe colors
- Key colors: `.primary`, `.secondary`, `.success`, `.tertiary`, `.error`, `.surface`, `.onSurface`
- Shadows: `.ambientShadow`
- Decorations: `.bubblyDecoration()`

### Audio in Child App
- Tile audio plays **2 times** on tap (`_playTwice()`)
- Uses `audioplayers` for custom audio, `flutter_tts` for TTS fallback
- TTS language set based on `languageProvider`

### Audio Recording in Parent App
- Uses `record` package (`AudioRecorder`) for `.m4a` AAC recording
- Uses `permission_handler` for microphone permission
- Recordings saved to `path_provider` app documents directory
- Recording bytes uploaded to Supabase `audio` bucket on save

---

## 7. KNOWN GOTCHAS

| Gotcha | Details |
|--------|---------|
| `RealtimeActionObserver` must be INSIDE `MaterialApp` | It uses `Overlay.of(context)` which requires MaterialApp ancestor. It's in `MaterialApp.router(builder:)` |
| `AppException` uses `customMessage:`, NOT `message:` | Common mistake — the named param is `customMessage` |
| Don't use `context.go('/root')` after tile taps in child | This causes instant redirect. Child should stay on current screen after tile interaction |
| `Image.file()` doesn't work for HTTP URLs | Always check `startsWith('http')` — use `Image.network()` for URLs |
| `_save()` needs a single try/catch | Upload errors + DB errors must all be caught in one block to show SnackBar |
| UUID validation is mandatory | Every repo method must validate UUID format before querying Supabase |
| `flutter_tts` is in BOTH apps | Parent has it too (added 2026-04-23) for tile preview |
| `record` package is in parent_app only | For recording custom tile audio |
| Supabase Realtime channels need unique names | Channel name pattern: `public:actions:$childId` |

---

## 8. DEPENDENCIES (KEY PACKAGES)

### Both Apps
- `flutter_riverpod` — State management
- `go_router` — Navigation
- `supabase_flutter` — Backend
- `shared_core` (path dep) — Shared logic
- `audioplayers` — Audio playback
- `material_symbols_icons` — Icons
- `google_fonts` — Typography
- `uuid` — ID generation
- `cached_network_image` — Image caching
- `flutter_launcher_icons` — Icon generation

### Parent App Only
- `image_picker` — Camera/gallery image selection
- `file_picker` — Audio file selection
- `record` — Native audio recording
- `permission_handler` — Microphone permissions
- `path_provider` — Temp file storage
- `mobile_scanner` — QR code scanning
- `firebase_messaging` — Push notifications
- `flutter_local_notifications` — Local notifications
- `fl_chart` — Report charts
- `flutter_tts` — Text-to-speech preview

### Child App Only
- `flutter_tts` — Text-to-speech for tiles
- `cached_network_image` — Tile images

---

## 9. BUILD & RUN

```bash
# Parent App
cd parent_app
flutter pub get
flutter run                    # Debug
flutter build apk --release    # Release APK

# Child App
cd child_app
flutter pub get
flutter run
flutter build apk --release

# Analyze (check for errors)
flutter analyze --no-fatal-infos --no-fatal-warnings
```

**APK Locations:**
- Parent: `parent_app/build/app/outputs/flutter-apk/app-release.apk`
- Child: `child_app/build/app/outputs/flutter-apk/app-release.apk`

---

## 10. CHANGELOG

> **RULE: Every agent MUST append an entry here after making changes.**
> **Format: `### [DATE] — [AGENT/SESSION] — [SUMMARY]`**
> **List every file changed with a one-line description.**

---

### 2026-04-23 Session A — Initial Platform Build
**Agent:** Gemini  
**Scope:** Full platform creation from scratch

- Created entire project structure (parent_app, child_app, shared_core)
- Implemented Supabase backend integration
- Built all communication screens with tile grids
- Implemented pairing flow (QR code)
- Created dashboard with real-time activity feed
- Built reporting and insights screens
- Implemented notification service (Firebase + local)
- Created sensory-safe theme (GentleSanctuaryTheme)
- Added localization (EN, AR, DZ)
- Built kiosk mode for child app

---

### 2026-04-23 Session B — Stabilization & Real-time Fixes
**Agent:** Gemini  
**Scope:** UUID validation, StreamProvider refactoring, real-time fixes

- Added UUID regex validation to ALL repository methods
- Refactored dashboard providers to StreamProviders
- Fixed PostgreSQL 22P02 errors
- Implemented RealtimeActionObserver for parent overlay alerts
- Fixed action logging in child app
- Added error code catalog (AppErrorCode enum)

---

### 2026-04-23 Session C — Tile Save & Voice Recording
**Agent:** Claude Opus 4.6  
**Scope:** Fix tile save, add voice recording, fix child navigation, fix alerts

**Files Changed:**

| File | Change |
|------|--------|
| `shared_core/lib/models/app_error.dart` | Added `badRequest`, `loginFailed`, `dataSaveFailed` error codes |
| `parent_app/lib/features/settings/tile_management_screen.dart` | Fixed `_save()`: single try/catch, correct `customMessage:` param, URL-aware image display, added audio recorder UI with `record` package |
| `parent_app/lib/main.dart` | Moved `RealtimeActionObserver` from wrapping `MaterialApp` to inside `builder:` — fixes `Overlay.of(context)` crash |
| `child_app/lib/shared/widgets/action_grid.dart` | Removed `context.go('/root')` after tile tap — child no longer auto-redirects to home |
| `parent_app/pubspec.yaml` | Added `record`, `permission_handler`, `flutter_tts` dependencies |

**Bugs Fixed:**
1. Save button not working → `_save()` had unhandled exceptions + wrong `AppException` param name
2. Tile images not displaying → used `Image.file()` for HTTP URLs, now uses `Image.network()`
3. Child redirecting to home after tile tap → removed forced `context.go('/root')`
4. Parent not receiving alerts → `RealtimeActionObserver` had no `Overlay` ancestor

---

---

### 2026-04-23 Session D — Rebranding to Lumina
**Agent:** Antigravity (Google DeepMind)
**Scope:** Complete platform rebranding, icon generation, string replacement, and bug fixes.

**Files Changed:**

| File | Change |
|------|--------|
| `parent_app/pubspec.yaml` | Updated description, added `flutter_launcher_icons` config. |
| `child_app/pubspec.yaml` | Updated description, added `flutter_launcher_icons` config. |
| `parent_app/android/app/src/main/AndroidManifest.xml` | Updated label to "Lumina". |
| `child_app/android/app/src/main/AndroidManifest.xml` | Updated label to "Lumina Connect". |
| `shared_core/lib/services/notification_service.dart` | Updated notification title to "Lumina". |
| `parent_app/lib/core/localization/parent_strings.dart` | Updated all strings to "Lumina", renamed `aboutSpectrumVoice` to `aboutLumina`, restored missing `learningBehavior`. |
| `child_app/lib/core/localization/child_strings.dart` | Updated all strings to "Lumina". |
| `parent_app/lib/features/dashboard/dashboard_screen.dart` | Updated UI logo and history messages. |
| `child_app/lib/features/communication/splash_screen.dart` | Updated splash text to "Lumina Connect". |
| `parent_app/lib/shared/widgets/realtime_action_observer.dart` | Fixed invalid import and method name mismatch. |
| `shared_core/lib/services/analysis_engine.dart` | Restored missing `AnalysisTrend` enum. |
| `AGENT_KNOWLEDGE.md` | Renamed platform and updated architecture diagrams. |

**Bugs Fixed:**
1. Realtime observer import error → removed invalid package import.
2. Realtime observer method mismatch → renamed `_showNotificationOverlay` to `_showActionOverlay`.
3. Icon branding → Generated and deployed premium glassmorphism icons for both apps.
4. Build errors → Fixed missing analysis members and localization strings.
 
---

### 2026-04-29 Session E - Analytics, Prediction Alerts, Gestures, Admin Access
**Agent:** Codex
**Scope:** Full-history analytics cache, 3-day prediction alerts, child scroll safety, admin access, connectivity hardening.

**Files Changed:**

| File | Change |
|------|--------|
| `shared_core/lib/services/analysis_engine.dart` | Added all-category counts, full-history metadata, 3-day forecasts, sequence forecast preservation, and stronger sensory/biological detection. |
| `shared_core/lib/services/notification_service.dart` | Added scheduled prediction notification support and cancellation by child. |
| `shared_core/pubspec.yaml` | Added direct `timezone` dependency for scheduled notifications. |
| `parent_app/lib/core/services/analytics_cache_service.dart` | Added local per-child analytics action cache and prediction-alert preference storage. |
| `parent_app/lib/core/providers/analytics_provider.dart` | Added full-history analytics provider with cached-first display and live refresh. |
| `parent_app/lib/features/dashboard/dashboard_screen.dart` | Added prediction alerts toggle/card, local scheduling integration, cached analytics display, stream error tolerance, and fixed activity header overflow. |
| `parent_app/lib/features/reports/reports_screen.dart` | Switched reports to full-history cached analytics, all-time default, full category breakdowns, and calculation explanation. |
| `parent_app/lib/features/reports/insights_screen.dart` | Switched insights to cached full-history analytics and 3-day forecasts. |
| `parent_app/lib/core/providers/auth_provider.dart` | Made auth providers tolerate uninitialized Supabase in tests/offline startup. |
| `parent_app/lib/core/localization/parent_strings.dart` | Added prediction, cache, and analytics explanation copy. |
| `parent_app/lib/core/utils/pdf_generator.dart` | Exported the full activity log instead of limiting to 50 rows. |
| `child_app/lib/shared/widgets/action_grid.dart` | Replaced raw pointer-up activation with tap gestures so scrolling does not send requests. |
| `child_app/lib/features/admin/admin_config.dart` | Changed admin PIN to `2468`. |
| `child_app/lib/shared/widgets/admin_access_gate.dart` | Added reusable long-press admin access dialog. |
| `child_app/lib/features/communication/home_screen.dart` | Reused shared admin access gate on the Lumina title. |
| `child_app/lib/features/pairing/pairing_screen.dart` | Added Lumina/admin long-press access on the pairing screen. |
| `child_app/lib/core/providers/pairing_provider.dart` | Made pairing heartbeat and verification resilient to temporary connection loss. |
| `child_app/lib/features/communication/tiles_provider.dart` | Added default-tile fallbacks when live tile streams fail. |

**Verification:**
- `flutter test` passed in `shared_core`, `parent_app`, and `child_app`.
- `flutter analyze --no-fatal-infos --no-fatal-warnings` completed successfully in `shared_core`, `parent_app`, and `child_app` with existing non-fatal warnings remaining.
