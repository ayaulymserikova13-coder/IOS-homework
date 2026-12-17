import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ios_homework/final_project/main.dart';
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

void main() {
  late StorageService storage;
  final p = dress(12.25);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    storage = await StorageService.open();
  });
  test('integer price', () => expect(dress(12).price, 12.0));
  test('decimal price', () => expect(p.price, 12.25));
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
