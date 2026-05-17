import 'package:supabase/supabase.dart';

void main() async {
  // Using the anon key to select fcm_tokens (if RLS allows)
  final client = SupabaseClient('https://ckfqpfvacorodsjxckja.supabase.co', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNrZnFwZnZhY29yb2Rzanhja2phIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY3NDgyNDUsImV4cCI6MjA5MjMyNDI0NX0.7x0vMnZdrZ1p-lDkSxEzc0hChsDeh_pae2CXH430iSA');
  
  try {
    final response = await client.from('fcm_tokens').select();
    print('FCM Tokens: $response');
  } catch(e) {
    print('Error: $e');
  }
}
