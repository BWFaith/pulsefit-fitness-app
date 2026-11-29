import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../providers/auth_provider.dart';
import 'auth_widgets.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _agreed = false;
  bool _showTermsError = false;
  double _strength = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(authProvider.notifier).clearError());
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  double _score(String v) {
    var s = 0.0;
    if (v.length >= 6) s += 0.25;
    if (v.length >= 10) s += 0.25;
    if (RegExp(r'[A-Z]').hasMatch(v) && RegExp(r'[a-z]').hasMatch(v)) s += 0.25;
    if (RegExp(r'[0-9]').hasMatch(v) || RegExp(r'[^A-Za-z0-9]').hasMatch(v)) s += 0.25;
    return s;
  }

  Future<void> _submit() async {
    final valid = _formKey.currentState!.validate();
    setState(() => _showTermsError = !_agreed);
    if (!valid || !_agreed) return;
    FocusScope.of(context).unfocus();
    await ref
        .read(authProvider.notifier)
        .signUp(_name.text, _email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final theme = Theme.of(context);
    final p = context.palette;
    final strengthColor = _strength < 0.5
        ? AppColors.danger
        : (_strength < 0.8 ? AppColors.amber : AppColors.success);
    final strengthLabel = _password.text.isEmpty
        ? 'Use 10+ characters with a mix of letters and numbers'
        : (_strength < 0.5 ? 'Weak' : (_strength < 0.8 ? 'Okay' : 'Strong'));

    return AuthScaffold(
      title: 'Create account',
      subtitle: 'Start training smarter in under a minute.',
      onBack: () => context.go(Routes.welcome),
      children: [
        if (auth.error != null) ErrorBanner(message: auth.error!),
        ScrollReveal(
          delay: const Duration(milliseconds: 120),
          child: AppCard(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  AppTextField(
                    label: 'Full name',
                    hint: 'Alex Morgan',
                    icon: Icons.person_outline_rounded,
                    controller: _name,
                    validator: (v) =>
                        (v ?? '').trim().length < 2 ? 'Enter your name' : null,
                    autofillHints: const [AutofillHints.name],
                  ),
                  const SizedBox(height: 18),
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
                    icon: Icons.lock_outline_rounded,
                    controller: _password,
                    obscure: true,
                    validator: validatePassword,
                    onChanged: (v) => setState(() => _strength = _score(v)),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: _strength),
                      duration: const Duration(milliseconds: 300),
                      builder: (c, v, _) => LinearProgressIndicator(
                        value: v,
                        minHeight: 6,
                        color: strengthColor,
                        backgroundColor: p.cardAlt,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(strengthLabel, style: theme.textTheme.bodySmall),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Confirm password',
                    icon: Icons.verified_user_outlined,
                    controller: _confirm,
                    obscure: true,
                    textInputAction: TextInputAction.done,
                    validator: (v) =>
                        v != _password.text ? 'Passwords do not match' : null,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        ScrollReveal(
          delay: const Duration(milliseconds: 200),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() {
              _agreed = !_agreed;
              _showTermsError = false;
            }),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _agreed,
                    activeColor: AppColors.primary,
                    checkColor: AppColors.onPrimary,
                    onChanged: (v) => setState(() {
                      _agreed = v ?? false;
                      _showTermsError = false;
                    }),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        'I agree to the Terms of Service and Privacy Policy.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: _showTermsError ? AppColors.danger : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        GradientButton(label: 'Create account', loading: auth.loading, onPressed: _submit),
        const OrDivider(),
        GoogleButton(
          loading: auth.loading,
          onPressed: () => ref.read(authProvider.notifier).signInWithGoogle(),
        ),
        const SizedBox(height: 28),
        const BenefitRow(),
        const SizedBox(height: 20),
        Center(
          child: TextButton(
            onPressed: () => context.go(Routes.login),
            child: Text.rich(
              TextSpan(
                text: 'Already a member? ',
                style: theme.textTheme.bodyMedium,
                children: [
                  TextSpan(
                    text: 'Log in',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(color: theme.colorScheme.primary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
