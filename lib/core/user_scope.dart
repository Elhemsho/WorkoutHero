import 'package:supabase_flutter/supabase_flutter.dart';

/// Macht aus einem globalen SharedPreferences-Key einen pro Account eigenen Key.
class UserScope {
  static String get uid =>
      Supabase.instance.client.auth.currentUser?.id ?? 'anon';

  static String key(String base) => '${uid}_$base';
}