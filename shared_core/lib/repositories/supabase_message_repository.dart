import 'package:supabase_flutter/supabase_flutter.dart';

enum MessageType { text, action, reminder, info, wait, reward }

class AppMessage {
  final String id;
  final String childId;
  final String parentId;
  final String content;
  final MessageType type;
  final DateTime createdAt;
  final DateTime? readAt;

  AppMessage({
    required this.id,
    required this.childId,
    required this.parentId,
    required this.content,
    required this.type,
    required this.createdAt,
    this.readAt,
  });

  factory AppMessage.fromJson(Map<String, dynamic> json) {
    return AppMessage(
      id: json['id'],
      childId: json['child_id'],
      parentId: json['parent_id'],
      content: json['text'] ?? json['content'] ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => MessageType.info,
      ),
      createdAt: DateTime.parse(json['created_at']),
      readAt: json['read_at'] != null ? DateTime.parse(json['read_at']) : null,
    );
  }
}


abstract class IMessageRepository {
  Future<void> sendMessage(String childId, String text, MessageType type);
  Stream<List<AppMessage>> watchMessages(String childId);
  Future<void> markAsRead(String messageId);
}

class SupabaseMessageRepository implements IMessageRepository {
  final SupabaseClient _client;

  SupabaseMessageRepository(this._client);

  @override
  Future<void> sendMessage(String childId, String text, MessageType type) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Validate UUID format to prevent 22P02 Postgres error
    final uuidRegex = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$', caseSensitive: false);
    if (!uuidRegex.hasMatch(childId)) {
      throw ArgumentError('Invalid childId format: $childId');
    }

    try {
      await _client.from('messages').insert({
        'child_id': childId,
        'parent_id': user.id,
        'text': text,
        'type': type.name,
      });
    } catch (e) {
      // Re-throw with more context
      throw Exception('Failed to send message: $e');
    }
  }

  @override
  Stream<List<AppMessage>> watchMessages(String childId) {
    // Validate UUID format to prevent 22P02 Postgres error
    final uuidRegex = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$', caseSensitive: false);
    if (!uuidRegex.hasMatch(childId)) {
      return Stream.value([]);
    }

    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('child_id', childId)
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => AppMessage.fromJson(json)).toList());
  }

  @override
  Future<void> markAsRead(String messageId) async {
    // Validate UUID
    final uuidRegex = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$', caseSensitive: false);
    if (!uuidRegex.hasMatch(messageId)) return;

    await _client
        .from('messages')
        .update({'read_at': DateTime.now().toIso8601String()})
        .eq('id', messageId);
  }
}
