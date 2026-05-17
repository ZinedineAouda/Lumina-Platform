import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'database_repository.dart';
import 'supabase_database_repository.dart';
import 'supabase_message_repository.dart';

/// Database provider — Section 3.2 Backend Architecture
///
/// Switches between Supabase and Mock implementation.
final databaseRepositoryProvider = Provider<DatabaseRepository>((ref) {
  final repo = SupabaseDatabaseRepository();
  repo.initialize();
  return repo;
});

final messageRepositoryProvider = Provider<IMessageRepository>((ref) {
  return SupabaseMessageRepository(Supabase.instance.client);
});
