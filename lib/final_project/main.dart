import 'providers/account_provider.dart';
import 'services/auth_service.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/theme_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'services/storage_service.dart';
import 'services/api_service.dart';
import 'screens/main_screen.dart';
import 'screens/link_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.open();
  runApp(ChicApp(storage, ApiService()));
}

class ChicApp extends StatefulWidget {
  final StorageService storage;
  final ApiService api;
  const ChicApp(this.storage, this.api, {super.key});
  @override
  State<ChicApp> createState() => _ChicAppState();
}

class _ChicAppState extends State<ChicApp> {
  final navigator = GlobalKey<NavigatorState>();
  final tabs = GlobalKey<MainScreenState>();
  StorageService get storage => widget.storage;
  ApiService get api => widget.api;
  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(
        lazy: false,
        create: (_) => AccountProvider(storage, AuthService())..restore(),
      ),
      ChangeNotifierProvider(create: (_) => ThemeProvider(storage)),
    ],
    child: Builder(
      builder: (context) => MaterialApp(
        title: 'CHIC',
        navigatorKey: navigator,
        builder: (context, child) {
          final account = context.watch<AccountProvider>();
          if (account.restoring) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return MultiProvider(
            providers: [
              ChangeNotifierProvider<CartProvider>.value(value: account.cart),
              ChangeNotifierProvider<FavoritesProvider>.value(
                value: account.favorites,
              ),
            ],
            child: child,
          );
        },
        debugShowCheckedModeBanner: false,
        theme: chicTheme(false),
        darkTheme: chicTheme(true),
        themeMode: context.watch<ThemeProvider>().isDarkMode
            ? ThemeMode.dark
            : ThemeMode.light,
        routes: {'/': (_) => MainScreen(api, key: tabs)},
        onGenerateInitialRoutes: (name) => [
          MaterialPageRoute(
            settings: const RouteSettings(name: '/'),
            builder: (_) => MainScreen(api, key: tabs),
          ),
          if (name != '/')
            MaterialPageRoute(
              settings: RouteSettings(name: name),
              builder: (_) => LinkScreen(name, api),
            ),
        ],
        onGenerateRoute: (settings) {
          // Keep a single product route above the catalog, including repeated links.
          navigator.currentState?.popUntil((route) => route.isFirst);
          tabs.currentState?.explore();
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => LinkScreen(settings.name ?? '', api),
          );
        },
      ),
    ),
  );
}
