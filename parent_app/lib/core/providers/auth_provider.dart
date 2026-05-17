import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final authStateProvider = StreamProvider<AuthState>((ref) {
  try {
    return Supabase.instance.client.auth.onAuthStateChange;
  } catch (_) {
    return const Stream.empty();
  }
});

final userProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  try {
    return authState.value?.session?.user ??
        Supabase.instance.client.auth.currentUser;
  } catch (_) {
    return authState.value?.session?.user;
  }
});
