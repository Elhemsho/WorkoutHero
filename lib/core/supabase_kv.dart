import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseKV {
  static SupabaseClient get _client => Supabase.instance.client;

  static Future<dynamic> _getRaw(String key) async {
    final res = await _client
        .from('user_data')
        .select('value')
        .eq('user_id', _client.auth.currentUser!.id)
        .eq('key', key)
        .maybeSingle();
    return res?['value'];
  }

  static Future<void> _setRaw(String key, dynamic value) async {
    await _client.from('user_data').upsert({
      'user_id': _client.auth.currentUser!.id,
      'key': key,
      'value': value,
      'updated_at': DateTime.now().toIso8601String(),
    }, onConflict: 'user_id,key');
  }

  static Future<void> remove(String key) async {
    await _client
        .from('user_data')
        .delete()
        .eq('user_id', _client.auth.currentUser!.id)
        .eq('key', key);
  }

  static Future<bool> containsKey(String key) async {
    final v = await _getRaw(key);
    return v != null;
  }

  static Future<String?> getString(String key) async {
    final v = await _getRaw(key);
    return v as String?;
  }

  static Future<void> setString(String key, String value) => _setRaw(key, value);

  static Future<int?> getInt(String key) async {
    final v = await _getRaw(key);
    if (v == null) return null;
    return (v as num).toInt();
  }

  static Future<void> setInt(String key, int value) => _setRaw(key, value);

  static Future<double?> getDouble(String key) async {
    final v = await _getRaw(key);
    if (v == null) return null;
    return (v as num).toDouble();
  }

  static Future<void> setDouble(String key, double value) => _setRaw(key, value);

  static Future<bool?> getBool(String key) async {
    final v = await _getRaw(key);
    return v as bool?;
  }

  static Future<void> setBool(String key, bool value) => _setRaw(key, value);

  static Future<List<String>?> getStringList(String key) async {
    final v = await _getRaw(key);
    if (v == null) return null;
    return (v as List).map((e) => e as String).toList();
  }

  static Future<void> setStringList(String key, List<String> value) =>
      _setRaw(key, value);
}