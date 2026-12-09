import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Tombol aksi utama (oranye). Maksimal satu per layar.
/// Bentuk pill, lebar penuh, tinggi tetap — tidak ada override ukuran.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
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
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.onAccent,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.textSecondary,
          shape: const StadiumBorder(),
          textStyle: AppText.heading.copyWith(color: AppColors.onAccent),
        ),
        child: icon == null
            ? Text(label)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 22),
                  const SizedBox(width: AppSpacing.xs),
                  Text(label),
                ],
              ),
      ),
    );
  }
}
