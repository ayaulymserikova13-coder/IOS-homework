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

class ChicApp extends StatelessWidget {
  final StorageService storage;
  final ApiService api;
  const ChicApp(this.storage, this.api, {super.key});
  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(
        lazy: false,
        create: (_) => AccountProvider(storage, AuthService())..restore(),
      ),
      ChangeNotifierProvider(create: (_) => ThemeProvider(storage)),
      ChangeNotifierProvider(create: (_) => CartProvider(storage)),
      ChangeNotifierProvider(create: (_) => FavoritesProvider(storage)),
    ],
    child: Builder(
      builder: (context) => MaterialApp(
        title: 'CHIC',
        debugShowCheckedModeBanner: false,
        theme: chicTheme(false),
        darkTheme: chicTheme(true),
        themeMode: context.watch<ThemeProvider>().isDarkMode
            ? ThemeMode.dark
            : ThemeMode.light,
        routes: {'/': (_) => MainScreen(api)},
        onGenerateInitialRoutes: (name) => [
          MaterialPageRoute(
            settings: const RouteSettings(name: '/'),
            builder: (_) => MainScreen(api),
          ),
          if (name != '/')
            MaterialPageRoute(
              settings: RouteSettings(name: name),
              builder: (_) => LinkScreen(name, api),
            ),
        ],
        onGenerateRoute: (settings) => MaterialPageRoute(
          settings: settings,
          builder: (_) => LinkScreen(settings.name ?? '', api),
        ),
      ),
    ),
  );
}
