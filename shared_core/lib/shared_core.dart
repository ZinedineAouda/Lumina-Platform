/// Shared Core — Autism Support System
///
/// Single barrel import for all shared models, repositories, and theme.
///
/// Usage in child_app and parent_app:
///   import 'package:shared_core/shared_core.dart';
library;

// ── Theme Engine ──────────────────────────────────────────────────────────────
export 'theme/gentle_sanctuary_theme.dart';
export 'theme/app_language.dart';

// ── Data Models ───────────────────────────────────────────────────────────────
export 'models/child.dart';
export 'models/action_item.dart';
export 'models/communication_tile.dart';
export 'models/app_error.dart';

// ── Repository Interfaces ─────────────────────────────────────────────────────
export 'repositories/database_repository.dart';
export 'repositories/i_child_repository.dart';
export 'repositories/i_action_repository.dart';
export 'repositories/i_tile_repository.dart';
export 'repositories/supabase_database_repository.dart';
export 'repositories/supabase_message_repository.dart';
export 'repositories/providers.dart';
// ── Services ──────────────────────────────────────────────────────────────────
export 'services/analysis_engine.dart';
export 'services/notification_service.dart';
