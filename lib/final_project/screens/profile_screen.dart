import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileState();
}

class _ProfileState extends State<ProfileScreen> {
  final auth = AuthService();
  final form = GlobalKey<FormState>();
  final username = TextEditingController();
  final password = TextEditingController();
  String? user, error;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    request(auth.restore);
  }

  @override
  void dispose() {
    username.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> request(Future<String?> Function() action) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final result = await action();
      if (mounted) {
        user = result;
        password.clear();
      }
    } catch (_) {
      error =
          'Account unavailable. Check your connection and demo credentials.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ThemeProvider>();
    final count = context.watch<CartProvider>().totalQuantity;
    final saved = context.watch<FavoritesProvider>().favorites.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: headline),
                Text('$saved favorites    ·    $count in cart'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Form(
            child: Builder(
              builder: (context) {
                String name = profile.name;
                return TextFormField(
                  initialValue: name,
                  maxLength: 40,
                  validator: (v) => (v ?? '').trim().length < 2
                      ? 'Enter at least two characters'
                      : null,
                  onSaved: (v) => profile.rename(v ?? ''),
                  decoration: InputDecoration(
                    labelText: 'Display name',
                    suffixIcon: IconButton(
                      tooltip: 'Save name',
                      icon: const Icon(Icons.check),
                      onPressed: () {
                        final form = Form.of(context);
                        if (form.validate()) {
                          form.save();
                          FocusScope.of(context).unfocus();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Name saved')),
                          );
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Dark Mode'),
            value: profile.isDarkMode,
            onChanged: profile.setDarkMode,
          ),
          const Divider(height: 32),
          if (busy)
            const LinearProgressIndicator()
          else if (user != null) ...[
            Text('Signed in as $user'),
            OutlinedButton(
              onPressed: () => request(() async {
                await auth.logout();
                return null;
              }),
              child: const Text('Sign out'),
            ),
          ] else
            Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Demo sign in', style: headline),
                  const Text(
                    'Use DummyJSON test credentials only. Your cart stays on this device.',
                  ),
                  for (final field in [username, password])
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: TextFormField(
                        controller: field,
                        obscureText: field == password,
                        autocorrect: false,
                        decoration: InputDecoration(
                          labelText: field == username
                              ? 'Username'
                              : 'Password',
                        ),
                        validator: (value) =>
                            (value ?? '').trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      if (form.currentState?.validate() == true) {
                        request(
                          () => auth.login(username.text.trim(), password.text),
                        );
                      }
                    },
                    child: const Text('Sign in'),
                  ),
                ],
              ),
            ),
          if (error != null)
            Text(
              error ?? '',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 28),
          const Text(
            'CHIC  /  Women’s fashion\nDemo store powered by DummyJSON. Prices in USD.',
          ),
        ],
      ),
    );
  }
}
