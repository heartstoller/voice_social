import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String url = 'https://qpxdkvfnkxurbswzkhbl.supabase.co';
  static const String anonKey =
      'sb_publishable_DpTTqZgt1dxTGUJlLGCkPg_0jeJpTbT';

  static Future<void> initialize() async {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }

  static SupabaseClient get client => Supabase.instance.client;
}
