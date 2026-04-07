import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
class SupabaseService {
  SupabaseClient get client => Supabase.instance.client;

  static Future<void> init() async {
    final url = dotenv.env['PROJECT_URL'] ?? '';
    final anonKey = dotenv.env['anonKey'] ?? '';

    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }
}