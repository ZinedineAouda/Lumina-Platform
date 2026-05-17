import '../models/child.dart';

/// Abstract repository interface for child data operations.
/// Implements vendor-agnostic repository pattern (Section 3.2 blueprint).
/// Concrete implementations will swap Supabase → mock for testing.
abstract class IChildRepository {
  /// Fetches a child profile by its QR pairing token.
  /// Used during the zero-typing kiosk pairing flow.
  Future<Child?> findByQrToken(String qrToken);

  /// Fetches a child profile by ID.
  Future<Child?> getChild(String childId);

  /// Fetches a child profile by its pairing code.
  Future<Child?> findByPairingCode(String pairingCode);

  /// Fetches all children belonging to a parent.
  Future<List<Child>> getChildrenByParentId(String parentId);

  /// Creates a new child profile and returns the created record.
  Future<Child> createChild(Child child);

  /// Updates an existing child profile.
  Future<Child> updateChild(Child child);

  /// Deletes a child profile by ID.
  Future<void> deleteChild(String childId);

  /// Streams real-time updates for a specific child.
  /// The Supabase implementation uses Postgres realtime channels.
  Stream<Child?> watchChild(String childId);

  /// Streams all children belonging to a parent in real-time.
  Stream<List<Child>> watchChildrenByParentId(String parentId);

  /// Updates the last_seen_at timestamp for a child.
  Future<void> updateLastSeen(String childId);

  /// Generates a 6-digit pairing code for the current user.
  Future<String> generatePairingCode();

  /// Updates sensory settings for a child profile.
  Future<void> updateSensorySettings(String childId, {bool? isHighContrast, bool? isReducedMotion});

  /// Verifies a 6-digit pairing code and links the device.
  /// Returns the linked child if successful.
  Future<Child?> verifyAndLinkCode(String code, String childName, {String? deviceId});
}
