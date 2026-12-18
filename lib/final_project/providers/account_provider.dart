import 'package:flutter/foundation.dart';

import '../models/account.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import 'cart_provider.dart';
import 'favorites_provider.dart';

class AccountProvider extends ChangeNotifier {
  final StorageService storage;
  final AuthService auth;
  AccountProvider(this.storage, this.auth);
  late final CartProvider cart;
  late final FavoritesProvider favorites;
  Account? _user;
  Account? get user => _user;
  bool _restoring = true;
  bool get restoring => _restoring;
  String get owner => _user?.id.toString() ?? 'guest';
  String get nameKey => 'name.$owner';
  String _alias = '';
  String get displayName => _alias.isEmpty ? (_user?.name ?? '') : _alias;
  void _select(Account? value) {
    _user = value;
    _alias = value == null ? '' : storage.read(nameKey);
    if (_restoring) {
      cart = CartProvider(storage, owner: owner);
      favorites = FavoritesProvider(storage, owner: owner);
    } else {
      cart.selectOwner(owner);
      favorites.selectOwner(owner);
    }
  }

  Future<void> restore() async {
    try {
      _select(await auth.restore());
    } catch (_) {
      _select(null);
    }
    _restoring = false;
    notifyListeners();
  }

  Future<void> login(String username, String password) async {
    final account = await auth.login(username, password);
    await storage.pending;
    _select(account);
    notifyListeners();
  }

  Future<void> logout() async {
    await auth.logout();
    await storage.pending;
    _select(null);
    notifyListeners();
  }

  void rename(String value) {
    _alias = value.trim();
    storage.save(nameKey, _alias);
    notifyListeners();
  }

  @override
  void dispose() {
    if (!_restoring) {
      cart.dispose();
      favorites.dispose();
    }
    super.dispose();
  }
}
