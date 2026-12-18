import '../models/cart_item.dart';

import 'dart:convert';

import '../models/store_order.dart';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  final SharedPreferences? prefs;
  StorageService(this.prefs);
  static Future<StorageService> open() async {
    try {
      final store = StorageService(await SharedPreferences.getInstance());
      await store.migrateGuest();
      await store.finishTransfer();
      return store;
    } catch (_) {
      return StorageService(null);
    }
  }

  // A transfer may be interrupted between the two preferences writes.
  // Only clear the original guest bag if the account already holds the result.
  Future<bool> finishTransfer() async {
    final store = prefs;
    if (store == null) return false;
    final raw = read('transfer');
    if (raw.isEmpty) return true;
    try {
      final data = jsonDecode(raw);
      if (read(data['key']) == data['merged'] &&
          read('cart.guest') == data['guest']) {
        if (!await store.setString('chic.cart.guest', '[]')) return false;
      }
      return await store.remove('chic.transfer');
    } catch (_) {
      debugPrint('Could not finish bag transfer');
      return false;
    }
  }

  Future<bool> transfer(String owner, List<CartItem> merged) async {
    final store = prefs;
    if (store == null || owner == 'guest') return false;
    final key = 'cart.$owner';
    final result = jsonEncode(merged);
    try {
      final marker = jsonEncode({
        'key': key,
        'merged': result,
        'guest': read('cart.guest'),
      });
      if (!await store.setString('chic.transfer', marker)) return false;
      if (await store.setString('chic.$key', result) &&
          await finishTransfer()) {
        return true;
      }
    } catch (_) {
      debugPrint('Could not transfer bag');
    }
    try {
      await store.reload();
    } catch (_) {
      debugPrint('Cannot reload preferences');
    }
    return false;
  }

  Future<void> migrateGuest() async {
    final store = prefs;
    if (store == null) return;
    for (final key in ['cart', 'favorites']) {
      final target = 'chic.$key.guest';
      final legacy = read(key);
      if (legacy.isNotEmpty && !store.containsKey(target)) {
        try {
          await store.setString(target, legacy);
        } catch (_) {
          debugPrint('Could not migrate $key');
        }
      }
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

  List<StoreOrder> orders(String owner) =>
      items('orders.$owner', StoreOrder.fromJson);
  Future<bool> saveOrder(String owner, StoreOrder order) async {
    final store = prefs;
    if (store == null || order.items.isEmpty) return false;
    final key = 'chic.orders.$owner';
    try {
      final data = jsonEncode([order, ...orders(owner)]);
      if (await store.setString(key, data)) return true;
    } catch (_) {
      debugPrint('Order could not be saved');
    }
    // SharedPreferences updates its cache before the platform write finishes.
    try {
      await store.reload();
    } catch (_) {
      debugPrint('Could not reload preferences');
    }
    return false;
  }

  Future<void>? _pending;
  Future<void> get pending => _pending ?? Future.value();
  void save(String key, Object value) {
    final data = value is List ? jsonEncode(value) : value;
    _pending = pending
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
