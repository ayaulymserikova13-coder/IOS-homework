import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import 'favorites_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  final ApiService api;
  const MainScreen(this.api, {super.key});
  @override
  State<MainScreen> createState() => _MainState();
}

class _MainState extends State<MainScreen> {
  int index = 0;
  void explore() => setState(() => index = 0);
  Widget badge(IconData icon, int count) => Badge.count(
    count: count,
    isLabelVisible: count > 0,
    backgroundColor: const Color(0xffe7dce6),
    textColor: const Color(0xff471b35),
    child: Icon(icon),
  );
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>().totalQuantity;
    final saved = context.watch<FavoritesProvider>().favorites.length;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: index,
          children: [
            HomeScreen(widget.api),
            FavoritesScreen(explore),
            CartScreen(explore),
            ProfileScreen((tab) => setState(() => index = tab)),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Theme.of(context).dividerColor),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 1),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: index,
            selectedFontSize: 12,
            onTap: (value) => setState(() => index = value),
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),

                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: badge(Icons.favorite_border, saved),
                label: 'Favorites',
              ),
              BottomNavigationBarItem(
                icon: badge(Icons.shopping_bag_outlined, cart),
                label: 'Cart',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
