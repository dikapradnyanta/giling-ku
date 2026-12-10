import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Tombol aksi tersier (putih, garis border, teks biru) untuk aksi pelengkap.
class TertiaryButton extends StatelessWidget {
  const TertiaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.border),
          shape: const StadiumBorder(),
          textStyle: AppText.heading.copyWith(color: AppColors.primary),
        ),
        child: icon == null
            ? Text(label)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20),
                  const SizedBox(width: AppSpacing.xs),
                  Text(label),
                ],
              ),
      ),
    );
  }
}
