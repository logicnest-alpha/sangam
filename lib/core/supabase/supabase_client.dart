import 'package:supabase_flutter/supabase_flutter.dart';

const String _supabaseUrl = 'https://dwpkaxnoyyjdyktfvpvo.supabase.co';
const String _supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImR3cGtheG5veXlqZHlrdGZ2cHZvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODI5MjI0OTgsImV4cCI6MjA5ODQ5ODQ5OH0.Xt8-Y6wV65Xg-7ude5oG6q6j8tSfoSWEJjk-ENJ72og';

class SupabaseManager {
  static Future<void> init() async {
    await Supabase.initialize(
      url: _supabaseUrl,
      anonKey: _supabaseAnonKey,
    );
  }
}
