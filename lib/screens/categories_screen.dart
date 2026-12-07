import 'dart:math';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../widgets/animations.dart';
import '../widgets/toast.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        title: const Text(
          'Catégories',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 19),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () => AppToast.show(
              context,
              ToastType.info,
              'Recherche',
              message: 'Choisissez une catégorie pour filtrer les événements.',
            ),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.95,
        ),
        itemCount: kCategories.length,
        itemBuilder: (context, i) {
          final c = kCategories[i];
          return Reveal(
            delay: stagger(i, stepMs: 60),
            scaleFrom: 0.8,
            child: _CategoryTile(
              category: c,
              phase: i * 0.7,
              selected: app.selectedCategory == c.id,
              onTap: () async {
                app.selectCategory(c.id);
                if (app.selectedCategory == null) return; // désélectionné
                await Future<void>.delayed(const Duration(milliseconds: 480));
                if (context.mounted) Navigator.of(context).pop(true);
              },
            ),
          );
        },
      ),
    );
  }
}

class _CategoryTile extends StatefulWidget {
  const _CategoryTile({
    required this.category,
    required this.selected,
    required this.onTap,
    required this.phase,
  });

  final EventCategory category;
  final bool selected;
  final VoidCallback onTap;
  final double phase;

  @override
  State<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<_CategoryTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.category.color;
    final sel = widget.selected;
    return Pressable(
      radius: 20,
      scale: 0.92,
      tilt: 0.006,
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: sel ? c : c.withValues(alpha: context.isDark ? 0.16 : 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: sel ? c : c.withValues(alpha: 0.25),
            width: 1.4,
          ),
          boxShadow: sel
              ? [
                  BoxShadow(
                    color: c.withValues(alpha: 0.45),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : const [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BounceOnActive(
              active: sel,
              child: AnimatedBuilder(
                animation: _idle,
                builder: (context, child) => Transform.translate(
                  offset: Offset(
                    0,
                    sin(_idle.value * 2 * pi + widget.phase) * 3,
                  ),
                  child: child,
                ),
                child: Icon(
                  widget.category.icon,
                  size: 36,
                  color: sel ? Colors.white : c,
                ),
              ),
            ),
            const SizedBox(height: 10),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: sel ? Colors.white : context.onSurface,
              ),
              child: Text(widget.category.label),
            ),
          ],
        ),
      ),
    );
  }
}
