import 'package:supabase/supabase.dart';
import 'dart:math';

void main() async {
  final client = SupabaseClient('https://ckfqpfvacorodsjxckja.supabase.co', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNrZnFwZnZhY29yb2Rzanhja2phIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY3NDgyNDUsImV4cCI6MjA5MjMyNDI0NX0.7x0vMnZdrZ1p-lDkSxEzc0hChsDeh_pae2CXH430iSA');
  
  try {
    final code = Random().nextInt(900000) + 100000;
    
    final childResp = await client.from('children').insert({
      'name': 'Test Child',
      'pairing_code': code.toString(),
      'qr_token': 'TEST-QR-TOKEN-${code}',
    }).select().single();
    
    print('Inserted child: $childResp');
    
    final childId = childResp['id'];
    
    final actions = [
      {
        'child_id': childId,
        'category': 'need',
        'icon_name': 'water',
        'color_hex': '#3498db',
        'label_key': 'Water',
        'intensity': 'medium'
      },
      {
        'child_id': childId,
        'category': 'feeling',
        'icon_name': 'happy',
        'color_hex': '#f1c40f',
        'label_key': 'Happy',
        'intensity': 'high'
      }
    ];
    
    final actResp = await client.from('actions').insert(actions).select();
    print('Inserted actions: $actResp');
    
  } catch(e) {
    print('Error: $e');
  }
}
