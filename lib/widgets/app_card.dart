import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Kartu putih: satu kartu satu topik.
/// Padding, radius, border, dan bayangan sudah ditentukan token — tidak ada override per pemakaian.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap})
    : elevated = false;

  /// Kartu dengan bayangan lembut, dipakai pada blok form.
  const AppCard.elevated({super.key, required this.child, this.onTap})
    : elevated = true;

  final Widget child;
  final VoidCallback? onTap;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: elevated ? AppShadows.cardSoft : null,
      ),
      child: child,
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: content,
    );
  }
}
