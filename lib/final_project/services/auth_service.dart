import '../models/account.dart';

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const vault = FlutterSecureStorage();
  static const key = 'chic.access';
  Future<Account?> restore() async {
    final token = await vault.read(key: key);
    if (token == null) return null;
    final response = await http
        .get(
          Uri.parse('https://dummyjson.com/auth/me'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode == 401 || response.statusCode == 403) {
      await logout();
      return null;
    }
    if (response.statusCode != 200) throw const FormatException();
    return Account.fromJson(jsonDecode(response.body));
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
    await vault.write(key: key, value: token);
    return account;
  }

  Future<void> logout() => vault.delete(key: key);
}
