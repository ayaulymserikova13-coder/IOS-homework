import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/account_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import 'sign_in_screen.dart';
import 'orders_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  Future<void> editName(BuildContext context) async {
    if (!await checkSession(context) || !context.mounted) return;
    final account = context.read<AccountProvider>();
    final user = account.user;
    if (user == null) return;
    final initial = account.displayName;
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
    if (account.user?.id == user.id) account.rename(result);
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
    Widget entry(IconData icon, String label, VoidCallback tap) => ListTile(
      contentPadding: EdgeInsets.zero,
      minVerticalPadding: 12,
      leading: Icon(icon, color: colors.onSurface),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right),
      onTap: tap,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            children: [
              if (account.restoring)
                const LinearProgressIndicator()
              else if (user == null) ...[
                const SizedBox(height: 18),
                Center(
                  child: CircleAvatar(
                    radius: 42,
                    backgroundColor: colors.secondaryContainer,
                    child: Icon(
                      Icons.person_outline,
                      size: 44,
                      color: colors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Welcome to CHIC',
                  textAlign: TextAlign.center,
                  style: headline,
                ),
                const SizedBox(height: 8),
                Text(
                  'Shopping as a guest',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SignInScreen()),
                  ),
                  child: const Text('Sign in'),
                ),
                const SizedBox(height: 40),
              ] else ...[
                Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: colors.secondaryContainer,
                      child: Text(
                        account.displayName
                            .trim()
                            .split(RegExp(r'\s+'))
                            .where((word) => word.isNotEmpty)
                            .take(2)
                            .map((word) => word.characters.first)
                            .join()
                            .toUpperCase(),
                        style: headline.copyWith(
                          fontSize: 22,
                          color: colors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            account.displayName,
                            style: headline.copyWith(fontSize: 24),
                          ),
                          if (!account.verified) const Text('Offline'),
                          if (user.email.isNotEmpty)
                            Text(
                              user.email,
                              style: TextStyle(color: colors.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const Divider(),
                entry(
                  Icons.person_outline,
                  'Personal information',
                  () => editName(context),
                ),
                const Divider(),
                entry(Icons.receipt_long_outlined, 'My orders', () async {
                  if (!await checkSession(context) || !context.mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const OrdersScreen()),
                  );
                }),
              ],
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(
                  Icons.dark_mode_outlined,
                  color: colors.onSurface,
                ),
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
                      "CHIC is a contemporary women's fashion store. Discover clothing, shoes and accessories in one place.\n\nPowered by DummyJSON. Orders are stored locally. No payments or deliveries are processed.",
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
        ),
      ),
    );
  }
}
