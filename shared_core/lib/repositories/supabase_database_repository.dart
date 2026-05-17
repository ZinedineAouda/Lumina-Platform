import 'dart:math';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/child.dart';
import '../models/action_item.dart';
import 'database_repository.dart';
import 'i_child_repository.dart';
import 'i_action_repository.dart';
import 'i_tile_repository.dart';
import '../models/communication_tile.dart';
import '../models/app_error.dart';

/// Concrete Supabase implementation of the Database Facade.
class SupabaseDatabaseRepository implements DatabaseRepository {
  SupabaseClient get _client {
    try {
      return Supabase.instance.client;
    } catch (e) {
      debugPrint('Supabase client accessed before initialization: $e');
      rethrow; // Or handle more gracefully if we want to allow partial boot
    }
  }

  static final uuidRegex = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$', caseSensitive: false);

  @override
  late final IChildRepository children = _SupabaseChildRepository(_client);

  @override
  late final IActionRepository actions = _SupabaseActionRepository(_client);

  @override
  late final ITileRepository tiles = _SupabaseTileRepository(_client);

  bool _isReady = false;

  @override
  bool get isReady => _isReady;

  @override
  Future<void> initialize() async {
    // Already initialized via Supabase.initialize() in main.dart
    _isReady = true;
  }

  @override
  Future<void> dispose() async {
    // Supabase handles its own disposal, optionally strip realtime streams.
    await _client.removeAllChannels();
  }

  @override
  Future<void> setFcmToken(String token) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      debugPrint('[DB] FCM registration skipped: No user session');
      return;
    }

    debugPrint('[DB] Registering FCM token for user: ${user.id}');
    debugPrint('[DB] Token prefix: ${token.substring(0, 10)}...');

    // Strategy: Try upsert first. If it fails for any reason,
    // fall back to delete-then-insert for maximum reliability.
    try {
      await _client.from('fcm_tokens').upsert({
        'user_id': user.id,
        'token': token,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'user_id, token');
      debugPrint('[DB] FCM token upsert SUCCESS');
      return;
    } catch (e) {
      debugPrint('[DB] FCM upsert failed ($e), trying delete+insert fallback...');
    }

    // Fallback: delete old tokens for this user, then insert fresh
    try {
      await _client.from('fcm_tokens').delete().eq('user_id', user.id);
      debugPrint('[DB] Deleted old tokens for user');
      
      await _client.from('fcm_tokens').insert({
        'user_id': user.id,
        'token': token,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
      debugPrint('[DB] FCM token insert SUCCESS (fallback)');
    } catch (e) {
      debugPrint('[DB] FCM registration FAILED completely: $e');
      rethrow;
    }
  }
}

// ── Supabase Child Implementation ───────────────────────────────────────
class _SupabaseChildRepository implements IChildRepository {
  final SupabaseClient _client;
  _SupabaseChildRepository(this._client);

  @override
  Future<Child?> findByQrToken(String qrToken) async {
    final response = await _client
        .from('children')
        .select()
        .eq('qr_token', qrToken)
        .maybeSingle();
    return response != null ? Child.fromJson(response) : null;
  }

  @override
  Future<Child?> getChild(String childId) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) return null;
    final response = await _client
        .from('children')
        .select()
        .eq('id', childId)
        .maybeSingle();
    return response != null ? Child.fromJson(response) : null;
  }

  @override
  Future<Child?> findByPairingCode(String pairingCode) async {
    final response = await _client
        .from('children')
        .select()
        .eq('pairing_code', pairingCode)
        .maybeSingle();
    return response != null ? Child.fromJson(response) : null;
  }

  @override
  Future<List<Child>> getChildrenByParentId(String parentId) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(parentId)) return [];
    
    final response = await _client
        .from('children')
        .select()
        .eq('parent_id', parentId)
        .order('created_at');
    return response.map((json) => Child.fromJson(json)).toList();
  }

  @override
  Future<Child> createChild(Child child) async {
    // In Supabase, if ID is empty string, we let DB generate it.
    // However, Child model has non-nullable ID.
    final data = child.toJson();
    if (child.id.isEmpty) {
      data.remove('id');
    }
    
    final response = await _client
        .from('children')
        .insert(data)
        .select()
        .single();
    return Child.fromJson(response);
  }

  @override
  Future<Child> updateChild(Child child) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(child.id)) {
      throw ArgumentError('Invalid child ID format');
    }
    final response = await _client
        .from('children')
        .update(child.toJson())
        .eq('id', child.id)
        .select()
        .single();
    return Child.fromJson(response);
  }

  @override
  Future<void> deleteChild(String childId) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) return;
    await _client.from('children').delete().eq('id', childId);
  }

  @override
  Future<void> updateSensorySettings(String childId, {bool? isHighContrast, bool? isReducedMotion}) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) return;
    
    final updates = <String, dynamic>{};
    if (isHighContrast != null) updates['is_high_contrast'] = isHighContrast;
    if (isReducedMotion != null) updates['is_reduced_motion'] = isReducedMotion;
    
    if (updates.isNotEmpty) {
      await _client
          .from('children')
          .update(updates)
          .eq('id', childId);
    }
  }

  @override
  Future<void> updateLastSeen(String childId) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) return;

    await _client
        .from('children')
        .update({'last_seen_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', childId);
  }

  @override
  Stream<Child?> watchChild(String childId) {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) {
      return Stream.value(null);
    }

    return _client
        .from('children')
        .stream(primaryKey: ['id'])
        .eq('id', childId)
        .map((e) => e.isNotEmpty ? Child.fromJson(e.first) : null);
  }

  @override
  Stream<List<Child>> watchChildrenByParentId(String parentId) {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(parentId)) {
      return Stream.value([]);
    }
    
    return _client
        .from('children')
        .stream(primaryKey: ['id'])
        .eq('parent_id', parentId)
        .map((list) => list.map((e) => Child.fromJson(e)).toList());
  }

  @override
  Future<String> generatePairingCode() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('Not authenticated');

    // Generate a random 6-digit code
    final random = Random();
    final code = (random.nextInt(900000) + 100000).toString();
    
    await _client.from('pairing_codes').insert({
      'code': code,
      'parent_id': userId,
      'expires_at': DateTime.now().add(const Duration(minutes: 10)).toIso8601String(),
    });

    return code;
  }

  @override
  Future<Child?> verifyAndLinkCode(String code, String childName, {String? deviceId}) async {
    debugPrint('[DB] verifyAndLinkCode START: code=$code, name=$childName, deviceId=$deviceId');

    // 1. Verify code exists and is valid
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      debugPrint('[DB] Step 1: SELECT from pairing_codes where code=$code, is_used=false, expires_at>$now');
      
      final pairingData = await _client
          .from('pairing_codes')
          .select()
          .eq('code', code)
          .eq('is_used', false)
          .gt('expires_at', now)
          .maybeSingle();

      debugPrint('[DB] Step 1 result: $pairingData');

      if (pairingData == null) {
        debugPrint('[DB] Step 1 FAILED: No matching pairing code found');
        throw AppException(AppErrorCode.invalidPairingCode, customMessage: 'No matching pairing code found or code expired.');
      }

      final pairingId = pairingData['id'];
      final parentId = pairingData['parent_id'];
      debugPrint('[DB] Step 1 OK: pairingId=$pairingId, parentId=$parentId');

      // 1.5. If deviceId is provided, check if this tablet is already linked to this parent
      if (deviceId != null) {
        debugPrint('[DB] Step 1.5: Checking for existing device linking for deviceId=$deviceId');
        final existingChild = await _client
            .from('children')
            .select()
            .eq('device_id', deviceId)
            .maybeSingle();
            
        if (existingChild != null) {
          debugPrint('[DB] Step 1.5 OK: Found existing child profile, RE-LINKING.');
          
          // Update the existing record with the new pairing code and name
          await _client.from('children').update({
            'parent_id': parentId,
            'pairing_code': code,
            'name': childName,
            'last_seen_at': DateTime.now().toUtc().toIso8601String(),
          }).eq('id', existingChild['id']);

          // Mark code as used anyway
          await _client.from('pairing_codes').update({'is_used': true}).eq('id', pairingId);
          
          return Child.fromJson({
            ...existingChild,
            'pairing_code': code,
            'name': childName,
          });
        }
      }

      // 2. Mark code as used
      debugPrint('[DB] Step 2: UPDATE pairing_codes set is_used=true where id=$pairingId');
      await _client
          .from('pairing_codes')
          .update({'is_used': true})
          .eq('id', pairingId);
      debugPrint('[DB] Step 2 OK: Code marked as used');

      // 3. Create child profile – use raw insert to avoid model serialization issues
      final qrToken = '${Random().nextInt(0xFFFFFFFF).toRadixString(16)}-${Random().nextInt(0xFFFF).toRadixString(16)}';
      final insertData = {
        'parent_id': parentId,
        'name': childName,
        'avatar_url': '',
        'pairing_code': code,
        'qr_token': qrToken,
        'theme_color': '#10B981',
        'device_id': deviceId,
      };
      debugPrint('[DB] Step 3: INSERT into children: $insertData');

      final response = await _client
          .from('children')
          .insert(insertData)
          .select()
          .single();

      debugPrint('[DB] Step 3 OK: response=$response');
      final child = Child.fromJson(response);
      debugPrint('[DB] verifyAndLinkCode SUCCESS: child=${child.id}');
      return child;
    } catch (e, stackTrace) {
        debugPrint('[DB] verifyAndLinkCode EXCEPTION: $e');
        debugPrint('[DB] stackTrace: $stackTrace');
        if (e is AppException) rethrow;
        throw AppException(AppErrorCode.unknown, originalError: e, stackTrace: stackTrace);
      }
  }
}

/// Helper for generating UUIDs if not using a dedicated package
class Guid {
  static String get newGuid => 
      '${(Random().nextInt(0xFFFFFFFF)).toRadixString(16).padLeft(8, '0')}-${(Random().nextInt(0xFFFF)).toRadixString(16).padLeft(4, '0')}-${(Random().nextInt(0xFFFF)).toRadixString(16).padLeft(4, '0')}-${(Random().nextInt(0xFFFF)).toRadixString(16).padLeft(4, '0')}-${(Random().nextInt(0xFFFFFFFF)).toRadixString(16).padLeft(8, '0')}';
}

// ── Supabase Action Implementation ──────────────────────────────────────
class _SupabaseActionRepository implements IActionRepository {
  final SupabaseClient _client;
  _SupabaseActionRepository(this._client);

  @override
  Future<ActionItem> logAction(ActionItem action) async {
    final response = await _client
        .from('actions')
        .insert(action.toJson())
        .select()
        .single();
    return ActionItem.fromJson(response);
  }

  @override
  Future<List<ActionItem>> getRecentActions(String childId, {int limit = 20}) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) return [];
    
    final response = await _client
        .from('actions')
        .select()
        .eq('child_id', childId)
        .order('created_at', ascending: false)
        .limit(limit);
    return response.map((json) => ActionItem.fromJson(json)).toList();
  }

  @override
  Future<void> acknowledgeAction(String actionId) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(actionId)) return;
    await _client
        .from('actions')
        .update({'is_acknowledged': true})
        .eq('id', actionId);
  }

  @override
  Stream<ActionItem> watchChildActions(String childId) {
    // Validate UUID to prevent 22P02 error
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) {
      return const Stream.empty();
    }

    late final RealtimeChannel channel;
    final controller = StreamController<ActionItem>(
      onCancel: () => channel.unsubscribe(),
    );
    
    // Use Supabase realtime channel to push action inserts directly into stream.
    channel = _client.channel('public:actions:$childId').onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'actions',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq, 
        column: 'child_id', 
        value: childId
      ),
      callback: (payload) {
        controller.add(ActionItem.fromJson(payload.newRecord));
      },
    )..subscribe();

    return controller.stream;
  }
  
  @override
  Stream<List<ActionItem>> watchRecentActions(String childId, {int limit = 20}) {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) {
      return Stream.value([]);
    }

    return _client
        .from('actions')
        .stream(primaryKey: ['id'])
        .eq('child_id', childId)
        .order('created_at', ascending: false)
        .limit(limit)
        .map((list) => list.map((e) => ActionItem.fromJson(e)).toList());
  }

  @override
  Future<int> getUnacknowledgedCount(String childId) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) return 0;
    
    final countResponse = await _client
        .from('actions')
        .select('id')
        .eq('child_id', childId)
        .eq('is_acknowledged', false)
        .count(CountOption.exact);
    return countResponse.count;
  }

  @override
  Future<Map<String, int>> getAggregatedStats(String childId) async {
    // Validate UUID
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) return {};

    final response = await _client
        .from('actions')
        .select('category')
        .eq('child_id', childId);

    final Map<String, int> stats = {};
    for (var row in response) {
      final cat = row['category'] as String;
      stats[cat] = (stats[cat] ?? 0) + 1;
    }
    return stats;
  }

  @override
  Future<Map<String, int>> getStatsByPeriod(String childId, DateTime start, DateTime end) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) return {};
    
    final response = await _client
        .from('actions')
        .select('category')
        .eq('child_id', childId)
        .gte('created_at', start.toUtc().toIso8601String())
        .lte('created_at', end.toUtc().toIso8601String());

    final Map<String, int> stats = {};
    for (var row in response) {
      final cat = row['category'] as String;
      stats[cat] = (stats[cat] ?? 0) + 1;
    }
    return stats;
  }

  @override
  Future<void> clearHistory(String childId) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) return;
    await _client.from('actions').delete().eq('child_id', childId);
  }

  @override
  Future<List<ActionItem>> getActionsByRange(String childId, DateTime start, DateTime end) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) return [];
    
    final response = await _client
        .from('actions')
        .select()
        .eq('child_id', childId)
        .gte('created_at', start.toUtc().toIso8601String())
        .lte('created_at', end.toUtc().toIso8601String())
        .order('created_at', ascending: true);
    return response.map((json) => ActionItem.fromJson(json)).toList();
  }
}

// ── Supabase Tile Implementation ───────────────────────────────────────
class _SupabaseTileRepository implements ITileRepository {
  final SupabaseClient _client;
  _SupabaseTileRepository(this._client);

  @override
  Future<List<CommunicationTile>> getTilesByChildId(String childId, TileCategory category) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) {
      // Return defaults if childId is invalid
      switch (category) {
        case TileCategory.need: return CommunicationTile.needs;
        case TileCategory.feeling: return CommunicationTile.feelings;
        case TileCategory.solution: return CommunicationTile.solutions;
        case TileCategory.support: return CommunicationTile.supports;
      }
    }

    final response = await _client
        .from('custom_tiles')
        .select()
        .eq('child_id', childId)
        .eq('category', category.name)
        .order('sort_order');

    final List<CommunicationTile> defaults;
    switch (category) {
      case TileCategory.need: defaults = CommunicationTile.needs; break;
      case TileCategory.feeling: defaults = CommunicationTile.feelings; break;
      case TileCategory.solution: defaults = CommunicationTile.solutions; break;
      case TileCategory.support: defaults = CommunicationTile.supports; break;
    }

    if (response.isEmpty) return defaults;

    final customTiles = response.map((json) => CommunicationTile.fromJson(json)).toList();
    
    // Merge: Custom tiles override defaults if they share the same ID.
    // Otherwise, custom tiles are appended.
    final Map<String, CommunicationTile> merged = {
      for (var t in defaults) t.id: t,
    };
    
    for (var t in customTiles) {
      merged[t.id] = t;
    }

    return merged.values.toList();
  }

  @override
  Stream<List<CommunicationTile>> watchTiles(String childId, TileCategory category) {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) {
      final List<CommunicationTile> defaults;
      switch (category) {
        case TileCategory.need: defaults = CommunicationTile.needs; break;
        case TileCategory.feeling: defaults = CommunicationTile.feelings; break;
        case TileCategory.solution: defaults = CommunicationTile.solutions; break;
        case TileCategory.support: defaults = CommunicationTile.supports; break;
      }
      return Stream.value(defaults);
    }

    return _client
        .from('custom_tiles')
        .stream(primaryKey: ['id'])
        .eq('child_id', childId)
        .order('sort_order')
        .map((response) {
          final customJson = response.where((json) => json['category'] == category.name).toList();
          final customTiles = customJson.map((json) => CommunicationTile.fromJson(json)).toList();

          final List<CommunicationTile> defaults;
          switch (category) {
            case TileCategory.need: defaults = CommunicationTile.needs; break;
            case TileCategory.feeling: defaults = CommunicationTile.feelings; break;
            case TileCategory.solution: defaults = CommunicationTile.solutions; break;
            case TileCategory.support: defaults = CommunicationTile.supports; break;
          }

          final Map<String, CommunicationTile> merged = {
            for (var t in defaults) t.id: t,
          };
          
          for (var t in customTiles) {
            if (t.originalTileId != null) {
              merged[t.originalTileId!] = t;
            } else {
              merged[t.id] = t;
            }
          }

          return merged.values.toList();
        });
  }

  @override
  Stream<List<CommunicationTile>> watchAllTiles(String childId) {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) {
      return Stream.value([
        ...CommunicationTile.needs,
        ...CommunicationTile.feelings,
        ...CommunicationTile.solutions,
        ...CommunicationTile.supports,
      ]);
    }

    return _client
        .from('custom_tiles')
        .stream(primaryKey: ['id'])
        .eq('child_id', childId)
        .order('sort_order')
        .map((response) {
          final customTiles = response.map((json) => CommunicationTile.fromJson(json)).toList();

          final List<CommunicationTile> defaults = [
            ...CommunicationTile.needs,
            ...CommunicationTile.feelings,
            ...CommunicationTile.solutions,
            ...CommunicationTile.supports,
          ];

          final Map<String, CommunicationTile> merged = {
            for (var t in defaults) t.id: t,
          };
          
          for (var t in customTiles) {
            if (t.originalTileId != null) {
              merged[t.originalTileId!] = t;
            } else {
              merged[t.id] = t;
            }
          }

          return merged.values.toList();
        });
  }

  @override
  Future<List<CommunicationTile>> getSubTiles(String childId, String parentTileId) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) return [];

    final response = await _client
        .from('custom_tiles')
        .select()
        .eq('child_id', childId)
        .eq('parent_tile_id', parentTileId)
        .order('sort_order');

    return (response as List).map((json) => CommunicationTile.fromJson(json)).toList();
  }

  @override
  Stream<List<CommunicationTile>> watchSubTiles(String childId, String parentTileId) {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) {
      return Stream.value(CommunicationTile.defaultSolutions[parentTileId] ?? []);
    }

    return _client
        .from('custom_tiles')
        .stream(primaryKey: ['id'])
        .eq('child_id', childId)
        .order('sort_order')
        .map((response) {
          final customSubTiles = response
              .where((json) => json['parent_tile_id'] == parentTileId)
              .map((json) => CommunicationTile.fromJson(json))
              .toList();

          final defaults = CommunicationTile.defaultSolutions[parentTileId] ?? [];
          
          final Map<String, CommunicationTile> merged = {
            for (var t in defaults) t.id: t,
          };
          
          for (var t in customSubTiles) {
            if (t.originalTileId != null) {
              merged[t.originalTileId!] = t;
            } else {
              merged[t.id] = t;
            }
          }

          return merged.values.toList();
        });
  }



  @override
  Future<CommunicationTile> createTile(String childId, CommunicationTile tile) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) {
      throw ArgumentError('Invalid childId format');
    }
    
    final data = tile.toJson();
    data['child_id'] = childId;
    if (tile.id.isEmpty) data.remove('id');

    final response = await _client
        .from('custom_tiles')
        .insert(data)
        .select()
        .single();
    return CommunicationTile.fromJson(response);
  }

  @override
  Future<CommunicationTile> updateTile(CommunicationTile tile) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(tile.id)) {
      throw ArgumentError('Invalid tile ID format');
    }
    final response = await _client
        .from('custom_tiles')
        .update(tile.toJson())
        .eq('id', tile.id)
        .select()
        .single();
    return CommunicationTile.fromJson(response);
  }

  @override
  Future<void> deleteTile(String tileId) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(tileId)) return;
    await _client.from('custom_tiles').delete().eq('id', tileId);
  }

  @override
  Future<void> resetToDefaults(String childId) async {
    if (!SupabaseDatabaseRepository.uuidRegex.hasMatch(childId)) return;
    await _client.from('custom_tiles').delete().eq('child_id', childId);
  }

  @override
  Future<String> uploadTileImage(String fileName, List<int> bytes) async {
    final path = 'public/$fileName';
    await _client.storage.from('tiles').uploadBinary(
      path,
      Uint8List.fromList(bytes),
      fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
    );
    return _client.storage.from('tiles').getPublicUrl(path);
  }

  @override
  Future<String> uploadAudio(String fileName, List<int> bytes) async {
    final path = 'public/$fileName';
    await _client.storage.from('audio').uploadBinary(
      path,
      Uint8List.fromList(bytes),
      fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
    );
    return _client.storage.from('audio').getPublicUrl(path);
  }
}
