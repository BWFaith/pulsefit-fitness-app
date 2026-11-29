import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../providers/auth_provider.dart';
import 'auth_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Clear stale errors from other auth screens.
    Future.microtask(() => ref.read(authProvider.notifier).clearError());
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref.read(authProvider.notifier).signIn(_email.text, _password.text);
    // Navigation is handled by the router redirect once auth state changes.
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final theme = Theme.of(context);

    return AuthScaffold(
      title: 'Welcome back',
      subtitle: 'Log in to continue your streak.',
      onBack: () => context.go(Routes.welcome),
      children: [
        if (auth.error != null) ErrorBanner(message: auth.error!),
        ScrollReveal(
          delay: const Duration(milliseconds: 150),
          child: AppCard(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  AppTextField(
                    label: 'Email',
                    hint: 'you@example.com',
                    icon: Icons.mail_outline_rounded,
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    validator: validateEmail,
                    autofillHints: const [AutofillHints.email],
                  ),
                  const SizedBox(height: 18),
                  AppTextField(
                    label: 'Password',
                    hint: 'At least 6 characters',
                    icon: Icons.lock_outline_rounded,
                    controller: _password,
                    obscure: true,
                    validator: validatePassword,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Password reset email sent (demo).')),
                      ),
                      child: const Text('Forgot password?'),
                    ),
                  ),
                  const SizedBox(height: 4),
                  GradientButton(
                    label: 'Log in',
                    loading: auth.loading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
        const OrDivider(),
        ScrollReveal(
          delay: const Duration(milliseconds: 250),
          child: GoogleButton(
            loading: auth.loading,
            onPressed: () => ref.read(authProvider.notifier).signInWithGoogle(),
          ),
        ),
        const SizedBox(height: 28),
        const BenefitRow(),
        const SizedBox(height: 24),
        Center(
          child: TextButton(
            onPressed: () => context.go(Routes.signup),
            child: Text.rich(
              TextSpan(
                text: 'New here? ',
                style: theme.textTheme.bodyMedium,
                children: [
                  TextSpan(
                    text: 'Create an account',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(color: theme.colorScheme.primary),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Demo: any email + 6 char password. Use admin@pulsefit.app for the admin panel.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
