import 'package:supabase/supabase.dart';

void main() async {
  final client = SupabaseClient('https://ckfqpfvacorodsjxckja.supabase.co', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNrZnFwZnZhY29yb2Rzanhja2phIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY3NDgyNDUsImV4cCI6MjA5MjMyNDI0NX0.7x0vMnZdrZ1p-lDkSxEzc0hChsDeh_pae2CXH430iSA');
  
  try {
    print('Signing up test user...');
    final authResponse = await client.auth.signUp(
      email: 'test_fcm_${DateTime.now().millisecondsSinceEpoch}@example.com',
      password: 'password123',
    );
    
    final user = authResponse.user;
    if (user != null) {
      print('Signed up successfully: ${user.id}');
      
      print('Testing FCM upsert...');
      await client.from('fcm_tokens').upsert({
        'user_id': user.id,
        'token': 'test_token_123',
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'user_id, token');
      
      print('Upsert SUCCESS!');
      
      print('Verifying in DB...');
      final rows = await client.from('fcm_tokens').select();
      print('Rows: $rows');
    }
  } catch(e) {
    print('Error: $e');
  }
}
