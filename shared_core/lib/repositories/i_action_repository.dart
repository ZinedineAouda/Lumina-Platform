import '../models/action_item.dart';

/// Abstract repository interface for action item operations.
/// Concrete implementations will use Supabase for production.
abstract class IActionRepository {
  /// Logs a child's communication action and returns the created record.
  Future<ActionItem> logAction(ActionItem action);

  /// Fetches recent actions for a child (most recent first).
  Future<List<ActionItem>> getRecentActions(
    String childId, {
    int limit = 20,
  });

  /// Marks an action as acknowledged by the parent.
  Future<void> acknowledgeAction(String actionId);

  /// Streams real-time actions for a child.
  /// Parent dashboard subscribes to this for live notifications.
  Stream<ActionItem> watchChildActions(String childId);

  /// Streams a list of recent actions for a child.
  Stream<List<ActionItem>> watchRecentActions(String childId, {int limit = 20});

  /// Fetches unacknowledged count for badge display in parent app.
  Future<int> getUnacknowledgedCount(String childId);

  /// Fetches aggregated communication stats (counts per category).
  Future<Map<String, int>> getAggregatedStats(String childId);

  /// Fetches aggregated stats for a specific time period.
  Future<Map<String, int>> getStatsByPeriod(String childId, DateTime start, DateTime end);

  /// Clears all action history for a child.
  Future<void> clearHistory(String childId);

  /// Fetches all actions for a child within a time range.
  Future<List<ActionItem>> getActionsByRange(String childId, DateTime start, DateTime end);
}
