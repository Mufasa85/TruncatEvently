import 'dart:math';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/routes.dart';
import '../data/app_state.dart';
import '../widgets/animations.dart';
import '../widgets/logo.dart';
import '../widgets/primary_button.dart';
import '../widgets/toast.dart';
import 'main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool _success = false;

  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _shake.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      _shake.forward(from: 0);
      AppToast.show(
        context,
        ToastType.error,
        'Champs requis',
        message: 'Entrez votre email/téléphone et votre mot de passe.',
      );
      return;
    }
    final app = AppScope.of(context);
    setState(() => _loading = true);
    // TODO: remplacer par ton appel d'authentification.
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    app.signIn();
    setState(() {
      _loading = false;
      _success = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(fadeScaleRoute(const MainShell()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Décor : coins dégradés
          Positioned(
            top: -70,
            right: -70,
            child: Container(
              width: 190,
              height: 190,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.brandWarm,
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -60,
            child: Container(
              width: 190,
              height: 190,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.brand,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 16,
                ),
                child: Column(
                  children: [
                    Reveal(scaleFrom: 0.7, child: const EventlyLogo(size: 84)),
                    const SizedBox(height: 14),
                    const Reveal(
                      delay: Duration(milliseconds: 100),
                      child: Text(
                        'Bienvenue !',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Reveal(
                      delay: const Duration(milliseconds: 160),
                      child: Text(
                        'Connectez-vous pour accéder\nà votre espace',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: context.ev.muted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    AnimatedBuilder(
                      animation: _shake,
                      builder: (context, child) => Transform.translate(
                        offset: Offset(
                          sin(_shake.value * pi * 6) * 9 * (1 - _shake.value),
                          0,
                        ),
                        child: child,
                      ),
                      child: Column(
                        children: [
                          Reveal(
                            delay: const Duration(milliseconds: 220),
                            child: _Field(
                              controller: _email,
                              hint: 'Email ou téléphone',
                              icon: Icons.mail_outline_rounded,
                              keyboard: TextInputType.emailAddress,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Reveal(
                            delay: const Duration(milliseconds: 290),
                            child: _Field(
                              controller: _password,
                              hint: 'Mot de passe',
                              icon: Icons.lock_outline_rounded,
                              obscure: _obscure,
                              suffix: IconButton(
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                                icon: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  transitionBuilder: (c, a) =>
                                      ScaleTransition(scale: a, child: c),
                                  child: Icon(
                                    _obscure
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    key: ValueKey(_obscure),
                                    size: 20,
                                    color: context.ev.muted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Reveal(
                      delay: const Duration(milliseconds: 360),
                      child: PrimaryButton(
                        label: 'Se connecter',
                        loading: _loading,
                        success: _success,
                        onPressed: _submit,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Reveal(
                      delay: const Duration(milliseconds: 420),
                      child: Row(
                        children: [
                          Expanded(child: Divider(color: context.ev.border)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'ou',
                              style: TextStyle(color: context.ev.muted),
                            ),
                          ),
                          Expanded(child: Divider(color: context.ev.border)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Reveal(
                      delay: const Duration(milliseconds: 480),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _Social(
                            child: const Text(
                              'G',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFEA4335),
                              ),
                            ),
                            onTap: () => _social('Google'),
                          ),
                          const SizedBox(width: 14),
                          _Social(
                            child: const Icon(
                              Icons.facebook_rounded,
                              color: Color(0xFF1877F2),
                              size: 28,
                            ),
                            onTap: () => _social('Facebook'),
                          ),
                          const SizedBox(width: 14),
                          _Social(
                            child: Icon(
                              Icons.apple_rounded,
                              color: context.onSurface,
                              size: 28,
                            ),
                            onTap: () => _social('Apple'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Reveal(
                      delay: const Duration(milliseconds: 540),
                      child: GestureDetector(
                        onTap: () => AppToast.show(
                          context,
                          ToastType.info,
                          'Création de compte',
                          message: 'Bientôt disponible.',
                        ),
                        child: Text.rich(
                          TextSpan(
                            text: 'Pas de compte ? ',
                            style: TextStyle(
                              color: context.ev.muted,
                              fontSize: 13,
                            ),
                            children: const [
                              TextSpan(
                                text: 'Créer un compte',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _social(String name) {
    AppToast.show(
      context,
      ToastType.info,
      'Connexion $name',
      message: 'Bientôt disponible.',
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.suffix,
    this.keyboard,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      cursorColor: AppColors.primary,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: context.ev.muted),
        prefixIcon: Icon(icon, color: context.ev.muted, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: context.ev.surfaceHigh,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
      ),
    );
  }
}

class _Social extends StatelessWidget {
  const _Social({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      radius: 16,
      onTap: onTap,
      child: Container(
        width: 64,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.ev.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.ev.border),
        ),
        child: child,
      ),
    );
  }
}
