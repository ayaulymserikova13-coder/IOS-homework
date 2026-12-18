import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/account_provider.dart';
import '../theme/app_theme.dart';

Future<bool> checkSession(BuildContext context, {bool refresh = false}) async {
  final account = context.read<AccountProvider>();
  final valid = await account.verify(refresh: refresh);
  if (!context.mounted || ModalRoute.of(context)?.isCurrent == false) {
    return false;
  }
  if (!valid) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          account.user == null
              ? 'Please sign in again.'
              : 'Connect to the internet to verify your account.',
        ),
      ),
    );
  }
  return valid;
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInState();
}

class _SignInState extends State<SignInScreen> {
  final form = GlobalKey<FormState>();
  final username = TextEditingController();
  final password = TextEditingController();
  bool hidden = true, busy = false;
  String? error;
  @override
  void dispose() {
    username.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || form.currentState?.validate() != true) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await context.read<AccountProvider>().login(
        username.text.trim(),
        password.text,
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'Unable to sign in. Check your test account and connection.';
        });
      }
    }
  }

  String? requiredField(String? value) =>
      (value ?? '').trim().isEmpty ? 'Required' : null;
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('CHIC', style: logo)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Welcome back', style: headline),
                    const SizedBox(height: 12),
                    const Text('Sign in to your account'),
                    const SizedBox(height: 6),
                    Text(
                      'Test accounts only.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 28),
                    TextFormField(
                      controller: username,
                      autocorrect: false,
                      validator: requiredField,
                      decoration: const InputDecoration(labelText: 'Username'),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: password,
                      autocorrect: false,
                      enableSuggestions: false,
                      validator: requiredField,
                      obscureText: hidden,
                      onFieldSubmitted: (_) => submit(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        suffixIcon: IconButton(
                          tooltip: hidden ? 'Show password' : 'Hide password',
                          onPressed: () => setState(() => hidden = !hidden),
                          icon: Icon(
                            hidden
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                    if (error != null)
                      Text(
                        error ?? '',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: busy ? null : submit,
                      child: Text(busy ? 'Signing in…' : 'Sign in'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
