import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'animated_tap.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppTheme.accent;
    return AnimatedTap(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          color: filled ? accent : Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: accent,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
              color: filled ? Colors.white : accent,
            ),
          ),
        ),
      ),
    );
  }
}

