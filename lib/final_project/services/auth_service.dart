import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../models/account.dart';

class AuthService {
  static const vault = FlutterSecureStorage();
  static const key = 'chic.access';
  bool offline = false;

  // Keep the token and its confirmed owner in a single secure record.
  Future<void> _save(String token, Account account) async {
    await vault.write(
      key: key,
      value: jsonEncode({
        'accessToken': token,
        'id': account.id,
        'name': account.name,
        'email': account.email,
      }),
    );
  }

  Future<Account?> restore() async {
    final raw = await vault.read(key: key);
    offline = false;
    if (raw == null || raw.isEmpty) return null;
    // Earlier installations stored a token alone. Only /auth/me can identify it.
    String token = raw;
    Account? cached;
    if (raw.trimLeft().startsWith('{')) {
      try {
        final data = jsonDecode(raw);
        token = data['accessToken'] as String;
        cached = Account(
          data['id'] as int,
          data['name'] as String,
          data['email'] as String,
        );
        if (token.trim().isEmpty || cached.id <= 0) return null;
      } catch (_) {
        return null;
      }
    }
    final http.Response response;
    try {
      response = await http
          .get(
            Uri.parse('https://dummyjson.com/auth/me'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 3));
    } on Exception {
      offline = cached != null;
      return cached;
    }
    if (await vault.read(key: key) != raw) return null;
    if (response.statusCode == 401 || response.statusCode == 403) {
      await logout();
      return null;
    }
    if (response.statusCode != 200) {
      offline = cached != null;
      return cached;
    }
    final confirmed = Account.fromJson(jsonDecode(response.body));
    if (cached != null && cached.id != confirmed.id) {
      await logout();
      return null;
    }
    if (cached == null) await _save(token, confirmed);
    return confirmed;
  }

  Future<Account> login(String username, String password) async {
    final response = await http
        .post(
          Uri.parse('https://dummyjson.com/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'username': username, 'password': password}),
        )
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) throw const FormatException();
    final data = jsonDecode(response.body);
    final token = data['accessToken'] as String;
    if (token.isEmpty) throw const FormatException();
    final account = Account.fromJson(data);
    await _save(token, account);
    offline = false;
    return account;
  }

  Future<void> logout() async {
    await vault.delete(key: key);
    offline = false;
  }
}
