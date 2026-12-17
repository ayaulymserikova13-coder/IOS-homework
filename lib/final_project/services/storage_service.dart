import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  final SharedPreferences? prefs;
  StorageService(this.prefs);
  static Future<StorageService> open() async {
    try {
      return StorageService(await SharedPreferences.getInstance());
    } catch (_) {
      return StorageService(null);
    }
  }

  String read(String key) {
    final value = prefs?.get('chic.$key');
    return value is String ? value : '';
  }

  bool get dark => prefs?.get('chic.dark') == true;
  List<T> items<T>(String key, T Function(Map<String, dynamic>) decode) {
    final raw = read(key);
    if (raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List).map((entry) => decode(entry)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> pending = Future.value();
  void save(String key, Object value) {
    final data = value is List ? jsonEncode(value) : value;
    pending = pending
        .then((_) async {
          if (data is bool) {
            await prefs?.setBool('chic.$key', data);
          } else {
            await prefs?.setString('chic.$key', data.toString());
          }
        })
        .catchError((Object error) {
          debugPrint('Could not save $key');
        });
  }
}
