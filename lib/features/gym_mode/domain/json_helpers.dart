import 'dart:convert';

Map<String, dynamic> jsonDecodeSafe(String s) => jsonDecode(s) as Map<String, dynamic>;
String jsonEncodeSafe(Map<String, dynamic> m) => jsonEncode(m);