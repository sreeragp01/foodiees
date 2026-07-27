import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/network/auth_provider.dart';
import '../../../../l10n/app_localizations.dart';

// ─── Register ────────────────────────────────────────────────────
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() { _nameCtrl.dispose(); _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authProvider.notifier).register(
      _nameCtrl.text.trim(), _emailCtrl.text.trim(), _passCtrl.text,
    );
    if (ok && mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l    = AppLocalizations.of(context);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.register)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.joinFoody, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(l.registerSub, style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 28),

              if (auth.errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.errorLight, borderRadius: BorderRadius.circular(12)),
                  child: Text(auth.errorMessage!,
                      style: const TextStyle(color: AppColors.error, fontFamily: 'Poppins', fontSize: 13)),
                ),
                const SizedBox(height: 16),
              ],

              _lbl(context, l.name),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameCtrl,
                style: const TextStyle(fontFamily: 'Poppins'),
                decoration: InputDecoration(hintText: l.nameHint,
                    prefixIcon: const Icon(Icons.person_outline, size: 18, color: AppColors.textHint)),
                validator: (v) => (v == null || v.isEmpty) ? 'Enter your name' : null,
              ),
              const SizedBox(height: 14),

              _lbl(context, l.email),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(fontFamily: 'Poppins'),
                decoration: InputDecoration(hintText: l.emailHint,
                    prefixIcon: const Icon(Icons.email_outlined, size: 18, color: AppColors.textHint)),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter email';
                  if (!v.contains('@')) return 'Invalid email';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              _lbl(context, l.password),
              const SizedBox(height: 8),
              TextFormField(
                controller: _passCtrl,
                obscureText: _obscure,
                style: const TextStyle(fontFamily: 'Poppins'),
                decoration: InputDecoration(
                  hintText: l.passwordHint,
                  prefixIcon: const Icon(Icons.lock_outline, size: 18, color: AppColors.textHint),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 18, color: AppColors.textHint),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) => (v == null || v.length < 6) ? 'Min 6 characters' : null,
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: auth.isLoading ? null : _register,
                child: auth.isLoading
                    ? const SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : Text(l.register),
              ),
              const SizedBox(height: 20),

              Center(
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(l.alreadyHaveAccount,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Text(l.signIn,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lbl(BuildContext context, String t) =>
      Text(t, style: Theme.of(context).textTheme.labelLarge);
}

// ─── Forgot Password ─────────────────────────────────────────────
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ctrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: Text(l.forgotPassword)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reset your password',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Enter your email and we\'ll send you a reset link.',
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            Text(l.email, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(fontFamily: 'Poppins'),
              decoration: InputDecoration(
                hintText: l.emailHint,
                prefixIcon: const Icon(Icons.email_outlined, size: 18, color: AppColors.textHint),
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Reset link sent! Check your inbox.'),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: AppColors.success,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
                context.pop();
              },
              child: const Text('Send Reset Link'),
            ),
          ],
        ),
      ),
    );
  }
}
