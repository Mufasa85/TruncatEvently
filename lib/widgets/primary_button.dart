import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import 'animations.dart';

/// Bouton principal Evently : scale au clic, ripple, état de chargement et
/// état de confirmation animé.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.success = false,
    this.height = 52,
    this.icon,
    this.outlined = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool success;
  final double height;
  final IconData? icon;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final busy = loading || success;
    final bg = success ? AppColors.success : AppColors.primary;

    final Widget content = AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      transitionBuilder: (child, anim) => ScaleTransition(
        scale: anim,
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: loading
          ? const SizedBox(
              key: ValueKey('loading'),
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: Colors.white,
              ),
            )
          : success
          ? const Icon(
              Icons.check_rounded,
              key: ValueKey('success'),
              color: Colors.white,
              size: 28,
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: outlined ? null : Colors.white),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: outlined ? null : Colors.white,
                  ),
                ),
              ],
            ),
    );

    return Pressable(
      radius: 16,
      scale: 0.97,
      onTap: busy ? null : onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : bg,
          gradient: (outlined || success)
              ? null
              : const LinearGradient(
                  colors: [AppColors.primary, Color(0xFFF43F5E)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
          borderRadius: BorderRadius.circular(16),
          border: outlined
              ? Border.all(color: Theme.of(context).dividerColor, width: 1.4)
              : null,
        ),
        child: content,
      ),
    );
  }
}
