import 'package:flutter/material.dart';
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
  @override
  Future<Account?> restore() async => null;
  @override
  Future<Account> login(String username, String password) async => Account(
    int.parse(username),
    'Test Customer $username',
    'test$username@example.org',
  );
  @override
  Future<void> logout() async {}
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
        child: MaterialApp(theme: chicTheme(true), home: ProfileScreen((_) {})),
      ),
    );
    expect(find.text('Shopping as a guest'), findsOneWidget);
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
    account.rename('Private name');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sign out'));
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Shopping as a guest'), findsOneWidget);
    await account.login('2', 'sample');
    await tester.pumpAndSettle();
    expect(find.text('Private name'), findsNothing);
    expect(account.owner, '2');
  });
  testWidgets('profile shortcuts, empty lists and banner search', (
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
    await tester.tap(find.text('My favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Your wishlist is empty'), findsOneWidget);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shopping cart'));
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
    ThemeProvider(storage)
      ..setDarkMode(true)
      ..rename('Alex');
    await storage.pending;
    await storage.prefs?.reload();
    final restored = await StorageService.open();
    final cart = CartProvider(restored);
    expect(cart.items.single.size, 'S');
    expect(cart.totalQuantity, 2);
    expect(cart.totalPrice, 24.5);
    expect(FavoritesProvider(restored).favorites.single.title, p.title);
    expect(ThemeProvider(restored).name, 'Alex');
    expect(ThemeProvider(restored).isDarkMode, true);
  });
  test('broken JSON is ignored', () async {
    await storage.prefs?.setString('chic.cart', '{');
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
  testWidgets('checkout requires confirmation before clearing the cart', (
    tester,
  ) async {
    await tester.runAsync(() async {
      CartProvider(storage).addItem(p, 'S');
      await storage.pending;
    });
    await tester.pumpWidget(ChicApp(storage, SampleApi()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review order'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your name'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Alex');
    await tester.enterText(fields.at(1), '123456789');
    await tester.enterText(fields.at(2), 'Demo street');
    await tester.tap(find.text('Review order'));
    await tester.pumpAndSettle();
    expect(CartProvider(storage).totalQuantity, 1);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(storage.orders('guest').single.total, 12.25);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My orders'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Order #'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Size S'), findsOneWidget);
    expect(find.textContaining('123456789'), findsNothing);
    expect(find.textContaining('Demo street'), findsNothing);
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
