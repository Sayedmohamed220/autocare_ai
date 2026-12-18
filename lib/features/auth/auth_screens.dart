import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers.dart';
import '../../core/app_localizations.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../notifications/notification_service.dart';
import '../settings/language_provider.dart';
import 'auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(seconds: 2), _next);
  }

  Future<void> _next() async {
    final prefs = ref.read(sharedPrefsProvider);
    if (!(prefs.getBool('asked_notif') ?? false)) {
      await prefs.setBool('asked_notif', true);
      try {
        await NotificationService.instance.requestPermission();
      } catch (_) {}
    }
    if (!mounted) return;
    context.go(ref.read(authRepositoryProvider).currentUser == null ? '/login' : '/cars');
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget dot(bool on) => Container(
          width: on ? 22 : 7,
          height: 7,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: on ? C.teal : Colors.white24,
            borderRadius: BorderRadius.circular(4),
          ),
        );
    return Scaffold(
      backgroundColor: C.navy,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 3),
            Container(
              width: 210,
              height: 210,
              decoration: const BoxDecoration(color: Color(0xFF0F3D44), shape: BoxShape.circle),
              child: const Center(child: CarArt(width: 160)),
            ),
            const SizedBox(height: 28),
            const Text('AutoCare AI',
                style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(context.tr('Your car, always one step ahead'), style: const TextStyle(color: C.mint, fontSize: 13)),
            const Spacer(flex: 3),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [dot(true), dot(false), dot(false)]),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;
  const _Field(this.label, this.hint, this.controller, {this.obscure = false, this.keyboard, this.validator});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr(label), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: C.navy)),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboard,
            validator: validator,
            decoration: InputDecoration(hintText: context.tr(hint)),
          ),
          const SizedBox(height: 14),
        ],
      );
}

String? _vRequired(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;
String? _vEmail(String? v) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim()) ? null : 'Enter a valid email';
String? _vPassword(String? v) => (v ?? '').length >= 8 ? null : 'At least 8 characters';

class _AuthPage extends StatelessWidget {
  final String title, subtitle, footerText, footerAction;
  final VoidCallback onFooter;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  const _AuthPage({
    required this.title,
    required this.subtitle,
    required this.footerText,
    required this.footerAction,
    required this.onFooter,
    required this.formKey,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 32, 24, 24),
            decoration: const BoxDecoration(
              color: C.navy,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(context.tr(title), style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
                    ),
                    Consumer(
                      builder: (context, ref, _) {
                        final language = ref.watch(languageProvider);
                        return TextButton(
                          onPressed: () => ref.read(languageProvider.notifier).setLanguage(language == 'ar' ? 'en' : 'ar'),
                          child: Text(language == 'ar' ? 'English' : 'عربي', style: const TextStyle(color: C.mint, fontWeight: FontWeight.w700)),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(context.tr(subtitle), style: const TextStyle(color: C.mint, fontSize: 13)),
                const SizedBox(height: 16),
                const Center(child: CarArt(width: 110)),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Form(key: formKey, child: Column(children: children)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(context.tr(footerText), style: const TextStyle(fontSize: 12, color: C.muted)),
                GestureDetector(
                  onTap: onFooter,
                  child: Text(context.tr(footerAction),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: C.btn)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _snack(BuildContext context, String msg) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pw = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final err = await ref.read(authRepositoryProvider).logIn(_email.text, _pw.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      _snack(context, context.tr(err));
    } else {
      context.go('/cars');
    }
  }

  @override
  Widget build(BuildContext context) => _AuthPage(
        title: 'Welcome back',
        subtitle: 'Log in to track your car',
        footerText: 'New here? ',
        footerAction: 'Create account',
        onFooter: () => context.go('/signup'),
        formKey: _form,
        children: [
          _Field('Email', 'you@example.com', _email, keyboard: TextInputType.emailAddress, validator: (v) => _vEmail(v) == null ? null : context.tr('Enter a valid email')),
          _Field('Password', '••••••••', _pw, obscure: true, validator: (v) => _vRequired(v) == null ? null : context.tr('Required')),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () => _snack(context, context.tr('Password reset needs an online account (Firebase).')),
              child: Text(context.tr('Forgot password?'),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: C.btn)),
            ),
          ),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(context.tr('Log in')),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _snack(context, context.tr('Google sign-in needs Firebase setup.')),
            child: Text(context.tr('Continue with Google')),
          ),
        ],
      );

}

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});
  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mail = TextEditingController();
  final _pw = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _mail.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final err = await ref.read(authRepositoryProvider).signUp(_name.text, _mail.text, _pw.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      _snack(context, context.tr(err));
    } else {
      context.go('/cars');
    }
  }

  @override
  Widget build(BuildContext context) => _AuthPage(
        title: 'Create account',
        subtitle: 'Maintenance made simple',
        footerText: 'Already have an account? ',
        footerAction: 'Log in',
        onFooter: () => context.go('/login'),
        formKey: _form,
        children: [
          _Field('Full name', 'Your name', _name, validator: (v) => _vRequired(v) == null ? null : context.tr('Required')),
          _Field('Email', 'you@example.com', _mail, keyboard: TextInputType.emailAddress, validator: (v) => _vEmail(v) == null ? null : context.tr('Enter a valid email')),
          _Field('Password', 'At least 8 characters', _pw, obscure: true, validator: (v) => _vPassword(v) == null ? null : context.tr('At least 8 characters')),
          const SizedBox(height: 4),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(context.tr('Create account')),
          ),
        ],
      );
}
