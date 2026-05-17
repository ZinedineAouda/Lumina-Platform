import 'i_child_repository.dart';
import 'i_action_repository.dart';
import 'i_tile_repository.dart';

/// DatabaseRepository — The Unified Repository Facade
///
/// Per blueprint Section 3.1:
/// "The UI only talks to a generic DatabaseRepository.
///  Supabase handles the actual implementation, making the
///  database 100% swappable without rewriting UI code."
///
/// Concrete implementations:
///   - SupabaseDatabaseRepository (production)
///   - MockDatabaseRepository (unit testing / CI)
///   - HiveDatabaseRepository (offline-first local variant)
abstract class DatabaseRepository {
  /// Child profile operations.
  IChildRepository get children;

  /// Action item / communication log operations.
  IActionRepository get actions;

  /// Customizable communication tiles.
  ITileRepository get tiles;

  /// Initialize repositories (open connections, authenticate).
  Future<void> initialize();

  /// Dispose / clean up connections and streams.
  Future<void> dispose();

  /// Update or register the FCM token for the current user.
  Future<void> setFcmToken(String token);

  /// Whether all repository connections are ready.
  bool get isReady;
}
