import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Baris pencarian pill + tombol aksi bundar.
/// Dua varian sudah pasti: biru (filter/urut) dan oranye (tambah).
class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    required this.hint,
    this.onChanged,
    this.actionIcon,
    this.onAction,
  }) : accentAction = false;

  /// Varian tombol aksi oranye, mis. untuk "Tambah gabah baru".
  const AppSearchBar.accent({
    super.key,
    required this.hint,
    this.onChanged,
    this.actionIcon,
    this.onAction,
  }) : accentAction = true;

  final String hint;
  final ValueChanged<String>? onChanged;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final bool accentAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              style: AppText.body,
              decoration: InputDecoration(
                isDense: true,
                hintText: hint,
                hintStyle: AppText.body.copyWith(
                  color: AppColors.textSecondary,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.md,
                ),
              ),
            ),
          ),
          if (actionIcon != null)
            InkWell(
              onTap: onAction,
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: Container(
                width: AppSizes.minTap,
                height: AppSizes.minTap,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accentAction ? AppColors.accent : AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  actionIcon,
                  size: 20,
                  color: accentAction
                      ? AppColors.onAccent
                      : AppColors.onPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
