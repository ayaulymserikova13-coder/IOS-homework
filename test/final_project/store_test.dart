import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:ios_homework/final_project/screens/link_screen.dart';
import 'package:ios_homework/final_project/screens/product_detail_screen.dart';
import 'package:ios_homework/final_project/models/cart_item.dart';
import 'package:image/image.dart' as img;
import 'package:ios_homework/final_project/services/thumbnail_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ios_homework/final_project/main.dart';
import 'package:ios_homework/final_project/models/store_order.dart';
import 'package:ios_homework/final_project/models/account.dart';
import 'package:ios_homework/final_project/providers/account_provider.dart';
import 'package:ios_homework/final_project/services/auth_service.dart';
import 'package:ios_homework/final_project/screens/profile_screen.dart';
import 'package:ios_homework/final_project/screens/main_screen.dart';
import 'package:ios_homework/final_project/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:ios_homework/final_project/models/product.dart';
import 'package:ios_homework/final_project/providers/cart_provider.dart';
import 'package:ios_homework/final_project/providers/favorites_provider.dart';
import 'package:ios_homework/final_project/providers/theme_provider.dart';
import 'package:ios_homework/final_project/services/api_service.dart';
import 'package:ios_homework/final_project/services/storage_service.dart';
import 'package:ios_homework/final_project/widgets/product_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

Product dress(num price) => Product.fromJson({
  'id': 177,
  'title': 'Black evening gown with a very long product title and satin trim',
  'price': price,
  'category': 'womens-dresses',
  'rating': 4.83,
});

class SampleApi extends ApiService {
  @override
  Future<List<Product>> fetchProducts() async => [dress(12.25)];
}

class SortApi extends ApiService {
  @override
  Future<List<Product>> fetchProducts() async => [
    for (final (id, title, category, price, rating) in [
      (1, 'Silk dress', 'womens-dresses', 129, 4),
      (2, 'Silk top', 'tops', 12, 5),
      (3, 'Black dress', 'womens-dresses', 22, 5),
      (4, 'Silk gown', 'womens-dresses', 79.99, 5),
    ])
      Product.fromJson({
        'id': id,
        'title': title,
        'category': category,
        'price': price,
        'rating': rating,
      }),
  ];
}

class SampleAuth extends AuthService {
  Account? restored;
  SampleAuth([this.restored]);
  @override
  Future<Account?> restore() async => restored;
  @override
  Future<Account> login(String username, String password) async =>
      restored = Account(
        int.parse(username),
        'Test Customer $username',
        'test$username@example.org',
      );
  @override
  Future<void> logout() async {
    restored = null;
  }
}

void main() {
  late StorageService storage;
  final p = dress(12.25);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    storage = await StorageService.open();
  });
  test('integer price', () => expect(dress(12).price, 12.0));
  test(
    'restart after saving merged cart finishes guest cleanup exactly once',
    () async {
      final guest = jsonEncode([CartItem(p, 'M')]);
      final merged = jsonEncode([CartItem(p, 'M', 3)]);
      SharedPreferences.setMockInitialValues({
        'chic.cart.guest': guest,
        'chic.cart.1': merged,
        'chic.transfer': jsonEncode({
          'key': 'cart.1',
          'guest': guest,
          'merged': merged,
        }),
      });
      final recovered = await StorageService.open();
      expect(CartProvider(recovered).items, isEmpty);
      expect(CartProvider(recovered, owner: '1').totalQuantity, 3);
      expect(recovered.read('transfer'), isEmpty);
      CartProvider(recovered).addItem(p, 'M');
      await recovered.pending;
      expect(CartProvider(await StorageService.open()).totalQuantity, 1);
    },
  );
  test(
    'legacy shopping data migrates only once to missing guest keys',
    () async {
      SharedPreferences.setMockInitialValues({
        'chic.cart': jsonEncode([CartItem(p, 'S', 2)]),
        'chic.favorites': jsonEncode([p]),
        'chic.favorites.guest': '[]',
      });
      final migrated = await StorageService.open();
      expect(CartProvider(migrated).totalQuantity, 2);
      expect(FavoritesProvider(migrated).favorites, isEmpty);
      expect(CartProvider(migrated, owner: '1').items, isEmpty);
      CartProvider(migrated).clearCart();
      await migrated.pending;
      expect(CartProvider(await StorageService.open()).items, isEmpty);
      expect(migrated.read('cart'), isNotEmpty);
    },
  );
  test('guest and two accounts keep separate bags, favorites and names after restart', () async {
    final account = AccountProvider(storage, SampleAuth());
    await account.restore();
    final other = (await SortApi().fetchProducts()).first;
    account.cart.addItem(p, 'M');
    account.favorites.toggleFavorite(p);
    await account.login('1', 'sample');
    expect(account.cart.items, isEmpty);
    expect(account.favorites.favorites, isEmpty);
    account.rename('Emily');
    account.cart
      ..addItem(other, 'S')
      ..addItem(other, 'S');
    account.favorites.toggleFavorite(other);
    await account.logout();
    expect(account.cart.items.single.size, 'M');
    expect(account.favorites.favorites.single.id, p.id);
    await account.login('2', 'sample');
    expect(account.cart.items, isEmpty);
    expect(account.favorites.favorites, isEmpty);
    account.rename('Sam');
    account.cart.addItem(p, 'L');
    await account.logout();
    await account.login('1', 'sample');
    expect(account.displayName, 'Emily');
    expect(account.cart.totalQuantity, 2);
    expect(account.favorites.favorites.single.id, other.id);
    await storage.prefs?.reload();
    final restarted = AccountProvider(
      await StorageService.open(),
      SampleAuth(account.user),
    );
    await restarted.restore();
    expect(restarted.displayName, 'Emily');
    expect(restarted.cart.totalQuantity, 2);
    expect(restarted.favorites.favorites.single.id, other.id);
    await restarted.login('2', 'sample');
    expect(restarted.displayName, 'Sam');
    expect(restarted.cart.items.single.size, 'L');
  });
  test(
    'merge adds quantities by product and size without re-importing',
    () async {
      final account = AccountProvider(storage, SampleAuth());
      await account.restore();
      account.cart
        ..addItem(p, 'M')
        ..addItem(p, 'M')
        ..addItem(p, 'S');
      account.favorites.toggleFavorite(p);
      await account.login('1', 'sample');
      account.cart.addItem(p, 'M');
      expect(await account.cart.addGuestItems(), isTrue);
      expect(account.cart.items.map((line) => line.quantity), [3, 1]);
      expect(account.cart.totalPrice, 49);
      expect(account.favorites.favorites, isEmpty);
      await account.logout();
      expect(account.cart.items, isEmpty);
      expect(account.favorites.isFavorite(p.id), isTrue);
      await account.login('1', 'sample');
      expect(await account.cart.addGuestItems(), isFalse);
      expect(account.cart.totalQuantity, 4);
    },
  );
  test('USD prices have a dollar sign and two decimal places', () {
    expect(money(79.99), r'$79.99');
    expect(money(49.99), r'$49.99');
    expect(money(129), r'$129.00');
    expect(money(15999.99), r'$15999.99');
  });
  testWidgets('ProductCard renders a dollar price', (tester) async {
    await tester.pumpWidget(ChicApp(storage, SampleApi()));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(ProductCard),
        matching: find.text(r'$12.25'),
      ),
      findsOneWidget,
    );
  });
  test('thumbnail removes only transparent margins', () {
    final sample = img.Image(width: 80, height: 80, numChannels: 4);
    img.fillRect(
      sample,
      x1: 24,
      y1: 12,
      x2: 55,
      y2: 67,
      color: img.ColorRgba8(0, 0, 0, 255),
    );
    final result = img.decodePng(trimThumbnail(img.encodePng(sample)))!;
    expect(result.width, lessThan(80));
    expect(result.where((pixel) => pixel.a > 0).length, 32 * 56);
  });
  test('orders are separate snapshots, even after reload', () async {
    final cart = CartProvider(storage)
      ..addItem(p, 'S')
      ..addItem(p, 'S');
    final order = StoreOrder.snapshot(cart.items);
    expect(await storage.saveOrder('guest', order), isTrue);
    cart.clearCart();
    cart.addItem(p, 'M');
    expect(
      await storage.saveOrder('2', StoreOrder.snapshot(cart.items)),
      isTrue,
    );
    await storage.pending;
    await storage.prefs?.reload();
    final saved = storage.orders('guest').single;
    expect(saved.number, order.number);
    expect(saved.date, order.date);
    expect(saved.items.single.quantity, 2);
    expect(saved.items.single.size, 'S');
    expect(saved.total, 24.5);
    expect(storage.orders('2').single.items.single.size, 'M');
    expect(storage.orders('3'), isEmpty);
    expect(await StorageService(null).saveOrder('guest', order), isFalse);
  });
  testWidgets('guest, sign in, private name and logout at 320 in dark mode', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 650));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final account = AccountProvider(storage, SampleAuth());
    await account.restore();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: account),
          ChangeNotifierProvider(create: (_) => ThemeProvider(storage)),
          ChangeNotifierProvider(create: (_) => CartProvider(storage)),
          ChangeNotifierProvider(create: (_) => FavoritesProvider(storage)),
        ],
        child: MaterialApp(theme: chicTheme(true), home: const ProfileScreen()),
      ),
    );
    expect(find.text('Shopping as a guest'), findsOneWidget);
    expect(find.text('Welcome to CHIC'), findsOneWidget);
    for (final label in [
      'My orders',
      'Personal information',
      'My favorites',
      'Shopping cart',
      'Sign out',
    ]) {
      expect(find.text(label), findsNothing);
    }
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.enterText(find.byType(TextFormField).first, '1');
    await tester.enterText(find.byType(TextFormField).last, 'sample');
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Hide password'), findsOneWidget);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Test Customer 1'), findsOneWidget);
    expect(find.text('test1@example.org'), findsOneWidget);
    expect(find.text('My orders'), findsOneWidget);
    expect(find.text('Personal information'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
    account.rename('Private name');
    await tester.pumpAndSettle();
    expect(find.text('Private name'), findsOneWidget);
    expect(find.text('PN'), findsOneWidget);
    expect(find.text('Test Customer 1'), findsNothing);
    expect(find.text('test1@example.org'), findsOneWidget);
    await tester.ensureVisible(find.text('Sign out'));
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Shopping as a guest'), findsOneWidget);
    expect(find.text('test1@example.org'), findsNothing);
    expect(find.text('My orders'), findsNothing);
    await account.login('2', 'sample');
    await tester.pumpAndSettle();
    expect(find.text('Private name'), findsNothing);
    expect(account.owner, '2');
  });
  testWidgets('guest navigation, empty lists and banner search', (
    tester,
  ) async {
    await tester.pumpWidget(ChicApp(storage, SampleApi()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shop dresses →'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Shop dresses →'), findsNothing);
    await tester.enterText(find.byType(TextField), 'absent');
    await tester.pump(const Duration(milliseconds: 410));
    await tester.pumpAndSettle();
    expect(find.text('No matching pieces'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductCard), findsOneWidget);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Your wishlist is empty'), findsOneWidget);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
  });
  test('decimal price', () => expect(p.price, 12.25));
  testWidgets(
    'sorting respects search and category and restores original order',
    (tester) async {
      await tester.pumpWidget(ChicApp(storage, SortApi()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dresses'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'SILK');
      await tester.pump(const Duration(milliseconds: 410));
      await tester.pumpAndSettle();
      for (final (label, first) in [
        ('Price: Low to High', 4),
        ('Price: High to Low', 1),
        ('Highest Rated', 4),
        ('Recommended', 1),
      ]) {
        await tester.tap(find.text('Sort'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        final cards = tester.widgetList<ProductCard>(find.byType(ProductCard));
        expect(cards.length, 2);
        expect(cards.first.product.id, first);
      }
    },
  );
  test('combine same size and separate other sizes', () {
    final cart = CartProvider(storage)
      ..addItem(p, 'M')
      ..addItem(p, 'M')
      ..addItem(p, 'S');
    expect(cart.items.length, 2);
    expect(cart.totalQuantity, 3);
    expect(cart.totalPrice, 36.75);
  });
  test('quantity stops at one and removal updates total', () {
    final cart = CartProvider(storage)..addItem(p, 'M');
    cart.increaseQuantity(cart.items.first);
    expect(cart.totalQuantity, 2);
    for (int i = 0; i < 2; i++) {
      cart.decreaseQuantity(cart.items.first);
    }
    expect(cart.totalQuantity, 1);
    cart.removeItem(cart.items.first);
    expect(cart.totalPrice, 0);
  });
  test('favorites match by id', () {
    final saved = FavoritesProvider(storage)..toggleFavorite(p);
    expect(saved.isFavorite(177), true);
    saved.toggleFavorite(dress(20));
    expect(saved.favorites, isEmpty);
  });
  test('recreate providers after rapid edits without API', () async {
    CartProvider(storage)
      ..addItem(p, 'S')
      ..addItem(p, 'S');
    FavoritesProvider(storage).toggleFavorite(p);
    ThemeProvider(storage).setDarkMode(true);
    final account = AccountProvider(storage, SampleAuth());
    await account.restore();
    await account.login('1', 'sample');
    account.rename('Alex');
    await storage.pending;
    await storage.prefs?.reload();
    final restored = await StorageService.open();
    final cart = CartProvider(restored);
    expect(cart.items.single.size, 'S');
    expect(cart.totalQuantity, 2);
    expect(cart.totalPrice, 24.5);
    expect(FavoritesProvider(restored).favorites.single.title, p.title);
    final reopened = AccountProvider(restored, SampleAuth(account.user));
    await reopened.restore();
    expect(reopened.displayName, 'Alex');
    expect(ThemeProvider(restored).isDarkMode, true);
  });
  test('broken JSON is ignored', () async {
    await storage.prefs?.setString('chic.cart.guest', '{');
    expect(CartProvider(storage).items, isEmpty);
  });
  for (final width in [320, 360, 390, 430, 768]) {
    testWidgets('catalog and cart at $width', (tester) async {
      await tester.binding.setSurfaceSize(Size(width.toDouble(), 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ChicApp(storage, SampleApi()));
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsOneWidget);
      await tester.tap(find.byType(ProductCard));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to Cart'));
      await tester.pumpAndSettle();
      expect(find.text('Please select a size first.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('M'),
        160,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('M'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to Cart'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cart'));
      await tester.pumpAndSettle();
      expect(find.text('Size  M'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  Future<void> openBag(
    WidgetTester tester,
    AccountProvider account,
    CartProvider cart,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: account),
          ChangeNotifierProvider.value(value: cart),
          ChangeNotifierProvider(create: (_) => ThemeProvider(storage)),
          ChangeNotifierProvider.value(value: account.favorites),
        ],
        child: MaterialApp(
          theme: chicTheme(false),
          home: MainScreen(SampleApi()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();
  }

  testWidgets('Keep separate switches badges and leaves guest lists intact', (
    tester,
  ) async {
    final account = AccountProvider(storage, SampleAuth());
    await account.restore();
    account.cart
      ..addItem(p, 'M')
      ..addItem(p, 'M');
    account.favorites.toggleFavorite(p);
    await openBag(tester, account, account.cart);
    await tester.enterText(find.byType(TextFormField).first, '1');
    await tester.enterText(find.byType(TextFormField).last, 'sample');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep separate'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Enter your delivery details'), findsNothing);
    expect(
      tester
          .widgetList<Badge>(find.byType(Badge))
          .where((b) => b.isLabelVisible),
      isEmpty,
    );
    await account.logout();
    await tester.pumpAndSettle();
    expect(account.cart.totalQuantity, 2);
    expect(account.favorites.isFavorite(p.id), isTrue);
    expect(
      tester
          .widgetList<Badge>(find.byType(Badge))
          .where((b) => b.isLabelVisible)
          .length,
      2,
    );
  });
  testWidgets(
    'offline bag remains available but checkout waits for verification',
    (tester) async {
      final auth = SampleAuth(const Account(1, 'Local customer', ''))
        ..offline = true;
      final account = AccountProvider(storage, auth);
      await account.restore();
      account.cart.addItem(p, 'S');
      await openBag(tester, account, account.cart);
      expect(find.text('Enter your delivery details'), findsNothing);
      expect(find.text('Shopping bag'), findsOneWidget);
      expect(account.cart.totalQuantity, 1);
      expect(account.verified, isFalse);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      auth.offline = false;
      await tester.tap(find.text('Checkout'));
      await tester.pumpAndSettle();
      expect(account.verified, isTrue);
      expect(find.text('Enter your delivery details'), findsOneWidget);
      expect(find.text(r'Total   $12.25'), findsOneWidget);
      account.cart.addItem(p, 'S');
      await tester.pumpAndSettle();
      expect(find.text(r'Total   $24.50'), findsOneWidget);
    },
  );
  testWidgets('cancel checkout sign-in without changing bag or sizes', (
    tester,
  ) async {
    final account = AccountProvider(storage, SampleAuth());
    await account.restore();
    final cart = account.cart
      ..addItem(p, 'M')
      ..addItem(p, 'M')
      ..addItem(p, 'S');
    await openBag(tester, account, cart);
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Shopping bag'), findsOneWidget);
    expect(cart.items.map((item) => item.size), ['M', 'S']);
    expect(cart.items.map((item) => item.quantity), [2, 1]);
    expect(find.text(r'$36.75'), findsWidgets);
    expect(storage.orders('guest'), isEmpty);
  });
  testWidgets(
    'signed in checkout skips login, preserves previous orders and returns home',
    (tester) async {
      final account = AccountProvider(storage, SampleAuth());
      await account.restore();
      await account.login('2', 'sample');
      account.rename('Updated name');
      final cart = account.cart..addItem(p, 'S');
      final old = StoreOrder.snapshot(cart.items);
      await storage.saveOrder('guest', old);
      await storage.saveOrder('2', old);
      await openBag(tester, account, cart);
      expect(find.text('Enter your delivery details'), findsOneWidget);
      expect(find.text('Updated name'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(1), '123456789');
      await tester.enterText(find.byType(TextFormField).at(2), 'Example road');
      await tester.tap(find.text('Review order'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Order #CH-1002'), findsOneWidget);
      expect(storage.orders('2').last.number, old.number);
      expect(storage.orders('2').first.number, isNot(old.number));
      expect(storage.orders('guest').single.number, old.number);
      expect(storage.orders('1'), isEmpty);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Continue shopping'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('The Edit'), findsOneWidget);
    },
  );
  testWidgets(
    'checkout resumes after sign-in and requires confirmation before clearing the cart',
    (tester) async {
      final account = AccountProvider(storage, SampleAuth());
      await account.restore();
      final cart = account.cart..addItem(p, 'S');
      await openBag(tester, account, cart);
      expect(find.text('Welcome back'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '1');
      await tester.enterText(find.byType(TextFormField).last, 'sample');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(
        find.text('Add guest items to your shopping bag?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Add items'));
      await tester.pumpAndSettle();
      expect(CartProvider(storage).items, isEmpty);
      expect(find.text('Test Customer 1'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '');
      await tester.tap(find.text('Review order'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your name'), findsOneWidget);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Alex');
      await tester.enterText(fields.at(1), '123456789');
      await tester.enterText(fields.at(2), 'Demo street');
      await tester.tap(find.text('Review order'));
      await tester.pumpAndSettle();
      expect(cart.totalQuantity, 1);
      expect(storage.orders('1'), isEmpty);
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(cart.items, isEmpty);
      expect(find.text('Order confirmed'), findsOneWidget);
      expect(storage.orders('1').single.total, 12.25);
      expect(storage.orders('guest'), isEmpty);
      expect(storage.orders('2'), isEmpty);
      await tester.tap(find.text('My orders'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Order #CH-1001'));
      await tester.pumpAndSettle();
      expect(find.text('Order confirmed'), findsOneWidget);
      expect(find.text('Total'), findsOneWidget);
      expect(find.text(r'$12.25'), findsNWidgets(2));
      expect(find.textContaining('Size S'), findsOneWidget);
      expect(find.textContaining('123456789'), findsNothing);
      expect(find.textContaining('Demo street'), findsNothing);
    },
  );
  test('parse full and warm product links and reject malformed addresses', () {
    for (final id in [162, 172, 177, 190]) {
      expect(productIdFromLink('chic://store/product/$id'), id);
      expect(productIdFromLink('/product/$id'), id);
    }
    for (final bad in [
      '',
      '/product/0',
      '/product/-1',
      '/product/0x20',
      'chic://other/product/1',
      'https://store/product/1',
      '//bad/product/1',
      '/product/1/2',
    ]) {
      expect(productIdFromLink(bad), isNull);
    }
  });
  testWidgets('Repeated product links return to the catalog in one step', (
    tester,
  ) async {
    await tester.pumpWidget(ChicApp(storage, SortApi()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    for (final id in [2, 4, 4]) {
      navigator.pushNamed('/product/$id');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ProductDetailScreen>(find.byType(ProductDetailScreen))
            .product
            .id,
        id,
      );
    }
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('The Edit'), findsOneWidget);
    navigator.pushNamed('/product/99999');
    await tester.pumpAndSettle();
    expect(find.text('Product not found'), findsOneWidget);
  });
  testWidgets('open a product from a cold start and reject an invalid link', (
    tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        'chic://store/product/177';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await tester.pumpWidget(ChicApp(storage, SampleApi()));
    await tester.pumpAndSettle();
    expect(find.text('Add to Cart'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/product/177');
    await tester.pumpAndSettle();
    expect(find.text('Add to Cart'), findsOneWidget);
    navigator.pop();
    await tester.pumpAndSettle();
    navigator.pushNamed('/product/x');
    await tester.pumpAndSettle();
    expect(find.text('Product not found'), findsOneWidget);
  });
}
