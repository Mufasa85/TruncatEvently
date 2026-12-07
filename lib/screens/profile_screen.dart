import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/routes.dart';
import '../core/theme_controller.dart';
import '../data/app_state.dart';
import '../widgets/animations.dart';
import '../widgets/toast.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final shell = ShellScope.maybeOf(context);
    final user = app.user;

    final items = <_MenuItem>[
      _MenuItem(
        Icons.favorite_rounded,
        AppColors.primary,
        'Mes favoris',
        () => shell?.goToTab(2),
      ),
      _MenuItem(
        Icons.confirmation_number_rounded,
        AppColors.accent,
        'Mes billets',
        () => shell?.goToTab(3),
      ),
      _MenuItem(
        Icons.settings_rounded,
        AppColors.secondary,
        'Paramètres',
        () => showThemeSheet(context),
      ),
      _MenuItem(
        Icons.headset_mic_rounded,
        AppColors.info,
        'Aide & Support',
        () => AppToast.show(
          context,
          ToastType.info,
          'Aide & Support',
          message: 'support@evently.app',
        ),
      ),
      _MenuItem(Icons.info_outline_rounded, context.ev.muted, 'À propos', () {
        showAboutDialog(
          context: context,
          applicationName: 'Evently',
          applicationVersion: '1.0.0',
          children: const [Text('Découvrez. Participez. Profitez.')],
        );
      }),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            children: [
              const Expanded(
                child: Reveal(
                  child: Text(
                    'Profil',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => showThemeSheet(context),
                icon: const Icon(Icons.settings_rounded),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Reveal(
            delay: const Duration(milliseconds: 80),
            scaleFrom: 0.8,
            child: Center(
              child: _Avatar(
                initial: user.name.isEmpty ? '?' : user.name.substring(0, 1),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Reveal(
            delay: const Duration(milliseconds: 140),
            child: Column(
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  style: TextStyle(color: context.ev.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Reveal(
            delay: const Duration(milliseconds: 200),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: context.ev.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: context.ev.border),
              ),
              child: Row(
                children: [
                  // « Événements » : valeur de démonstration, à brancher sur tes données.
                  const Expanded(child: _Stat(value: 12, label: 'Événements')),
                  _divider(context),
                  Expanded(
                    child: _Stat(value: app.favorites.length, label: 'Favoris'),
                  ),
                  _divider(context),
                  Expanded(
                    child: _Stat(value: app.tickets.length, label: 'Billets'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Reveal(
                delay: Duration(milliseconds: 260 + i * 60),
                child: _MenuTile(item: items[i]),
              ),
            ),
          const SizedBox(height: 8),
          Reveal(
            delay: const Duration(milliseconds: 600),
            child: Pressable(
              radius: 16,
              onTap: () {
                app.signOut();
                Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                  fadeScaleRoute(const LoginScreen()),
                  (route) => false,
                );
              },
              child: Container(
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.5),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Se déconnecter',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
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

  Widget _divider(BuildContext context) =>
      Container(width: 1, height: 34, color: context.ev.border);
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial});
  final String initial;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 108,
          height: 108,
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.brandWarm,
          ),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.ev.surfaceHigh,
            ),
            alignment: Alignment.center,
            child: Text(
              initial.toUpperCase(),
              style: const TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w900,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 2,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).scaffoldBackgroundColor,
                width: 3,
              ),
            ),
            child: const Icon(
              Icons.edit_rounded,
              size: 14,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          key: ValueKey(value),
          tween: Tween(begin: 0, end: value.toDouble()),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => Text(
            '${v.round()}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 12, color: context.ev.muted)),
      ],
    );
  }
}

class _MenuItem {
  const _MenuItem(this.icon, this.color, this.label, this.onTap);
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.item});
  final _MenuItem item;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      radius: 16,
      scale: 0.98,
      onTap: item.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: context.ev.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.ev.border),
        ),
        child: Row(
          children: [
            Icon(item.icon, color: item.color, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: context.ev.muted),
          ],
        ),
      ),
    );
  }
}

/// Feuille de choix du thème : Système (auto) / Clair / Sombre.
void showThemeSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => const _ThemeSheet(),
  );
}

class _ThemeSheet extends StatelessWidget {
  const _ThemeSheet();

  @override
  Widget build(BuildContext context) {
    final ctrl = ThemeController.instance;
    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        return Container(
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
          decoration: BoxDecoration(
            color: context.ev.surface,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Apparence',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                'Suivre le système ou choisir un thème.',
                style: TextStyle(color: context.ev.muted, fontSize: 13),
              ),
              const SizedBox(height: 16),
              _ThemeOption(
                icon: Icons.brightness_auto_rounded,
                label: 'Automatique (système)',
                selected: ctrl.mode == ThemeMode.system,
                onTap: () => ctrl.setMode(ThemeMode.system),
              ),
              const SizedBox(height: 10),
              _ThemeOption(
                icon: Icons.light_mode_rounded,
                label: 'Clair',
                selected: ctrl.mode == ThemeMode.light,
                onTap: () => ctrl.setMode(ThemeMode.light),
              ),
              const SizedBox(height: 10),
              _ThemeOption(
                icon: Icons.dark_mode_rounded,
                label: 'Sombre',
                selected: ctrl.mode == ThemeMode.dark,
                onTap: () => ctrl.setMode(ThemeMode.dark),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      radius: 16,
      scale: 0.98,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.12)
              : context.ev.surfaceHigh,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 1.6,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? AppColors.primary : context.ev.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            AnimatedScale(
              scale: selected ? 1 : 0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
