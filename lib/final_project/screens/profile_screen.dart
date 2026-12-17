import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/account_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../theme/app_theme.dart';
import 'sign_in_screen.dart';
import 'orders_screen.dart';

class ProfileScreen extends StatelessWidget {
  final ValueChanged<int> selectTab;
  const ProfileScreen(this.selectTab, {super.key});
  Future<void> editName(BuildContext context) async {
    final account = context.read<AccountProvider>();
    final theme = context.read<ThemeProvider>();
    final guest = account.user == null;
    final initial = guest
        ? (theme.name == 'Guest' ? '' : theme.name)
        : account.displayName;
    final form = GlobalKey<FormState>();
    String name = initial;
    final result = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          22,
          24,
          22,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SafeArea(
          child: Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Personal information', style: headline),
                const SizedBox(height: 18),
                TextFormField(
                  initialValue: initial,
                  maxLength: 40,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Display name'),
                  onChanged: (v) => name = v.trim(),
                  validator: (v) => (v ?? '').trim().length < 2
                      ? 'Enter at least two characters'
                      : null,
                ),
                FilledButton(
                  onPressed: () {
                    if (form.currentState?.validate() == true) {
                      Navigator.pop(context, name);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result == null || !context.mounted) return;
    if (guest) {
      theme.rename(result);
    } else {
      account.rename(result);
    }
  }

  Future<void> signOut(BuildContext context) async {
    try {
      await context.read<AccountProvider>().logout();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not sign out. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final account = context.watch<AccountProvider>();
    final user = account.user;
    final colors = Theme.of(context).colorScheme;
    final saved = context.watch<FavoritesProvider>().favorites.length;
    final count = context.watch<CartProvider>().totalQuantity;
    Widget entry(IconData icon, String label, VoidCallback tap, {int? value}) =>
        ListTile(
          contentPadding: EdgeInsets.zero,
          minVerticalPadding: 12,
          leading: Icon(icon, color: colors.onSurface),
          title: Text(label),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value != null)
                Badge.count(
                  count: value,
                  backgroundColor: colors.secondaryContainer,
                  textColor: colors.onSurface,
                ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right),
            ],
          ),
          onTap: tap,
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          if (account.restoring)
            const LinearProgressIndicator()
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: MediaQuery.sizeOf(context).width < 360 ? 35 : 44,
                  backgroundColor: colors.secondaryContainer,
                  child: Icon(
                    Icons.person_outline,
                    size: 46,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        user != null
                            ? account.displayName
                            : theme.name == 'Guest'
                            ? 'Welcome to CHIC'
                            : 'Welcome, ${theme.name}',
                        style: headline.copyWith(fontSize: 24),
                      ),
                      const SizedBox(height: 6),
                      if (user == null)
                        const Text('Shopping as a guest')
                      else if (user.email.isNotEmpty)
                        Text(user.email),
                      if (user == null) ...[
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SignInScreen(),
                            ),
                          ),
                          child: const Text('Sign in'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: 32),
          const Divider(),
          entry(
            Icons.favorite_border,
            'My favorites',
            () => selectTab(1),
            value: saved,
          ),
          const Divider(),
          entry(
            Icons.shopping_bag_outlined,
            'Shopping cart',
            () => selectTab(2),
            value: count,
          ),
          const Divider(),
          if (!account.restoring) ...[
            entry(
              Icons.receipt_long_outlined,
              'My orders',
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrdersScreen()),
              ),
            ),
            const Divider(),
            entry(
              Icons.person_outline,
              'Personal information',
              () => editName(context),
            ),
            const Divider(),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(Icons.dark_mode_outlined, color: colors.onSurface),
            title: const Text('Dark mode'),
            value: theme.isDarkMode,
            onChanged: theme.setDarkMode,
          ),
          const Divider(),
          entry(
            Icons.info_outline,
            'About CHIC',
            () => showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('About CHIC', style: headline),
                content: const Text(
                  'CHIC is a women’s fashion demo store. Products and test accounts come from DummyJSON. Prices are in USD. Orders stay on this device. No payments or deliveries are made.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          if (user != null)
            TextButton(
              onPressed: () => signOut(context),
              child: const Text('Sign out'),
            ),
        ],
      ),
    );
  }
}
