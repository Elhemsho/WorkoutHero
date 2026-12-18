import 'package:flutter/material.dart';
import 'app.dart';
import 'core/supabase_config.dart';
import 'core/l10n.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.init();
  await L10n.load();
  runApp(const AeternaApp());
}
