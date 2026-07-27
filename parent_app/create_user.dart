import 'package:supabase/supabase.dart';

void main() async {
  final client = SupabaseClient('https://ckfqpfvacorodsjxckja.supabase.co', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNrZnFwZnZhY29yb2Rzanhja2phIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY3NDgyNDUsImV4cCI6MjA5MjMyNDI0NX0.7x0vMnZdrZ1p-lDkSxEzc0hChsDeh_pae2CXH430iSA');
  
  try {
    final response = await client.auth.signUp(
      email: 'admin@nabra.com',
      password: 'Password123!',
    );
    
    if (response.user != null) {
      print('Successfully created account!');
      print('Email: admin@nabra.com');
      print('Password: Password123!');
      print('User ID: ${response.user!.id}');
    } else {
      print('Sign up completed, but no user returned. It might require email verification depending on your Supabase settings.');
    }
  } catch (e) {
    print('Failed to create account: $e');
  }
}
