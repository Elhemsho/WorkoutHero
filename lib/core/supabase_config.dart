import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const url = 'https://fgccpopvfxtxnumwfcez.supabase.co';
  static const anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZnY2Nwb3B2Znh0eG51bXdmY2V6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODcwODAyOTUsImV4cCI6MjEwMjY1NjI5NX0.CRBGpSotCn3SvsDxs3KI5qp9TwhGi8u76qkkeOEHHjU';

  static Future<void> init() async {
    await Supabase.initialize(url: url, publishableKey: anonKey);
  }

  static SupabaseClient get client => Supabase.instance.client;
}