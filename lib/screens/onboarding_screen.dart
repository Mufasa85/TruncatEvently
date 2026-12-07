import 'dart:math';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/routes.dart';
import '../widgets/primary_button.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  double _page = 0;

  static const _pages = [
    _Page(
      'Ne manquez\naucun événement',
      'Concerts, conférences, sorties, et bien plus encore près de chez vous.',
      _Kind.calendar,
    ),
    _Page(
      'Réservez facilement',
      'Achetez vos billets en quelques clics et vivez des expériences inoubliables.',
      _Kind.ticket,
    ),
    _Page(
      'Vivez l\'instant',
      'Gagnez des badges, partagez vos sorties et retrouvez tous vos billets au même endroit.',
      _Kind.party,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pc.addListener(() => setState(() => _page = _pc.page ?? 0));
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _finish() {
    Navigator.of(context).pushReplacement(fadeScaleRoute(const LoginScreen()));
  }

  void _next() {
    final i = _page.round();
    if (i >= _pages.length - 1) {
      _finish();
    } else {
      _pc.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _page.round();
    final last = current == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pc,
                itemCount: _pages.length,
                itemBuilder: (context, i) {
                  final delta = (_page - i).clamp(-1.0, 1.0);
                  return Opacity(
                    opacity: 1 - delta.abs() * 0.8,
                    child: Transform.translate(
                      offset: Offset(delta * -40, 0),
                      child: _OnboardingPage(
                        page: _pages[i],
                        active: i == current,
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _pages.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == current ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == current
                          ? AppColors.primary
                          : context.ev.border,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: PrimaryButton(
                label: last ? 'Commencer' : 'Suivant',
                onPressed: _next,
              ),
            ),
            const SizedBox(height: 6),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: last ? 0 : 1,
              child: TextButton(
                onPressed: last ? null : _finish,
                child: Text(
                  'Passer',
                  style: TextStyle(
                    color: context.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

enum _Kind { calendar, ticket, party }

class _Page {
  const _Page(this.title, this.body, this.kind);
  final String title;
  final String body;
  final _Kind kind;
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.page, required this.active});

  final _Page page;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            flex: 5,
            child: Center(child: _Illustration(kind: page.kind)),
          ),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w900,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            page.body,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: context.ev.muted,
            ),
          ),
          const Spacer(flex: 1),
        ],
      ),
    );
  }
}

/// Illustrations flottantes composées d'icônes (aucun asset requis).
class _Illustration extends StatefulWidget {
  const _Illustration({required this.kind});
  final _Kind kind;

  @override
  State<_Illustration> createState() => _IllustrationState();
}

class _IllustrationState extends State<_Illustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _float(double phase, [double amp = 8]) =>
      sin(_c.value * 2 * pi + phase) * amp;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return SizedBox(
          width: 260,
          height: 260,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(
                    alpha: context.isDark ? 0.10 : 0.07,
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(0, _float(0)),
                child: _main(context),
              ),
              ..._extras(),
            ],
          ),
        );
      },
    );
  }

  Widget _main(BuildContext context) {
    switch (widget.kind) {
      case _Kind.calendar:
        return Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            color: context.ev.surface,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: context.ev.shadow,
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: GridView.count(
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 4,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 1.25,
                    children: [
                      for (var i = 0; i < 12; i++)
                        Container(
                          decoration: BoxDecoration(
                            color: i == 5
                                ? AppColors.secondary
                                : context.ev.surfaceHigh,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      case _Kind.ticket:
        return Container(
          width: 120,
          height: 190,
          decoration: BoxDecoration(
            color: context.ev.surface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: context.ev.border, width: 3),
            boxShadow: [
              BoxShadow(
                color: context.ev.shadow,
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Center(
            child: Transform.rotate(
              angle: -0.35,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: AppColors.brand,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.star_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ),
          ),
        );
      case _Kind.party:
        return Container(
          width: 150,
          height: 150,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.brandWarm,
          ),
          child: const Icon(
            Icons.emoji_events_rounded,
            color: Colors.white,
            size: 80,
          ),
        );
    }
  }

  List<Widget> _extras() {
    switch (widget.kind) {
      case _Kind.calendar:
        return [
          Positioned(
            right: 20,
            bottom: 34 + _float(1.5, 6),
            child: Transform.rotate(
              angle: sin(_c.value * 2 * pi * 2) * 0.25,
              child: const Icon(
                Icons.notifications_active_rounded,
                color: AppColors.accent,
                size: 58,
              ),
            ),
          ),
        ];
      case _Kind.ticket:
        return [
          Positioned(
            left: 30,
            top: 40 + _float(0.5, 7),
            child: const Icon(
              Icons.favorite_rounded,
              color: AppColors.primary,
              size: 26,
            ),
          ),
          Positioned(
            right: 26,
            top: 70 + _float(2.0, 7),
            child: const Icon(
              Icons.favorite_rounded,
              color: AppColors.secondary,
              size: 20,
            ),
          ),
          Positioned(
            left: 40,
            bottom: 50 + _float(3.0, 6),
            child: const Icon(
              Icons.favorite_rounded,
              color: AppColors.primary,
              size: 18,
            ),
          ),
        ];
      case _Kind.party:
        return [
          Positioned(
            left: 24,
            top: 36 + _float(0.4, 8),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.accent,
              size: 30,
            ),
          ),
          Positioned(
            right: 28,
            top: 50 + _float(1.8, 8),
            child: const Icon(
              Icons.star_rounded,
              color: AppColors.secondary,
              size: 26,
            ),
          ),
          Positioned(
            right: 40,
            bottom: 40 + _float(2.8, 8),
            child: const Icon(
              Icons.celebration_rounded,
              color: AppColors.primary,
              size: 34,
            ),
          ),
        ];
    }
  }
}
