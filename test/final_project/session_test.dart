import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ios_homework/final_project/models/product.dart';
import 'package:ios_homework/final_project/providers/account_provider.dart';
import 'package:ios_homework/final_project/services/auth_service.dart';
import 'package:ios_homework/final_project/services/storage_service.dart';

void main() {
  late StorageService storage;
  int? status;
  int id = 1;
  final item = Product.fromJson({
    'id': 177,
    'title': 'Gown',
    'price': 129,
    'category': 'womens-dresses',
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    storage = await StorageService.open();
    id = 1;
    status = 200;
  });
  http.Client server() => MockClient((request) async {
    if (status == null) throw http.ClientException('offline');
    return http.Response(
      jsonEncode({
        'id': id,
        'firstName': 'Test',
        'lastName': 'User',
        'email': 'test@example.org',
        if (request.method == 'POST') 'accessToken': 'sample-session',
      }),
      status!,
    );
  });
  Future<AccountProvider> reopen() async {
    await storage.pending;
    await storage.prefs?.reload();
    final account = AccountProvider(await StorageService.open(), AuthService());
    await http.runWithClient(account.restore, server);
    return account;
  }

  Future<void> seed() async {
    final account = await reopen();
    account.cart.addItem(item, 'M');
    await http.runWithClient(() => account.login('test', 'example'), server);
    account.cart.addItem(item, 'S');
    account.favorites.toggleFavorite(item);
    account.rename('Local name');
    await account.storage.pending;
  }

  test(
    'verified restore, offline lists, blocked actions and online retry',
    () async {
      await seed();
      final online = await reopen();
      expect(online.verified, isTrue);
      expect(online.cart.items.single.size, 'S');
      for (final error in [null, 503]) {
        status = error;
        final offline = await reopen();
        expect(offline.verified, isFalse);
        expect(offline.cart.items.single.size, 'S');
        expect(offline.favorites.isFavorite(177), isTrue);
        expect(offline.displayName, 'Local name');
        expect(
          await http.runWithClient(() => offline.verify(), server),
          isFalse,
        );
        offline.rename('Blocked');
        expect(offline.displayName, 'Local name');
        status = 200;
        expect(
          await http.runWithClient(() => offline.verify(), server),
          isTrue,
        );
      }
    },
  );
  for (final code in [401, 403]) {
    test('HTTP $code removes the session but keeps local lists', () async {
      await seed();
      status = code;
      final guest = await reopen();
      expect(guest.user, isNull);
      expect(guest.cart.items.single.size, 'M');
      expect(guest.favorites.favorites, isEmpty);
      expect(await AuthService.vault.read(key: AuthService.key), isNull);
      expect(storage.read('cart.1'), isNotEmpty);
    });
  }
  test(
    'logout while offline removes secure account and restores guest',
    () async {
      await seed();
      status = null;
      final account = await reopen();
      await account.logout();
      expect((await reopen()).owner, 'guest');
      expect(await AuthService.vault.read(key: AuthService.key), isNull);
    },
  );
  test('a different server account cannot inherit local data', () async {
    await seed();
    id = 2;
    final account = await reopen();
    expect(account.owner, 'guest');
    expect(account.cart.items.single.size, 'M');
    expect(account.verified, isFalse);
  });
  test('a missing token cannot unlock cached account lists', () async {
    await seed();
    await AuthService.vault.write(
      key: AuthService.key,
      value: jsonEncode({'id': 1, 'name': 'Test', 'email': 'test@example.org'}),
    );
    status = null;
    expect((await reopen()).owner, 'guest');
  });
  test('legacy token only gains offline access after verification', () async {
    await AuthService.vault.write(key: AuthService.key, value: 'legacy');
    status = null;
    expect((await reopen()).owner, 'guest');
    status = 200;
    expect((await reopen()).verified, isTrue);
    status = null;
    expect((await reopen()).owner, '1');
  });
}
