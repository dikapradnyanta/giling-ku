import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Kartu ringkasan besar dengan latar primer (kartu hero Beranda / Laporan).
/// Dua tombol aksi di dalamnya sudah bergaya pasti (pill oranye + pill putih).
class HeroSummaryCard extends StatelessWidget {
  const HeroSummaryCard({
    super.key,
    required this.label,
    required this.value,
    required this.pillLabel,
    this.footer,
    this.primaryAction,
    this.secondaryAction,
  });

  final String label;
  final String value;
  final String pillLabel;
  final Widget? footer;

  /// Aksi utama (oranye), mis. "Terima Gabah".
  final ({String label, IconData icon, VoidCallback onPressed})? primaryAction;

  /// Aksi kedua (putih), mis. "Laporan".
  final ({String label, IconData icon, VoidCallback onPressed})?
  secondaryAction;

  @override
  Widget build(BuildContext context) {
    final aksi = [primaryAction, secondaryAction]
        .whereType<({String label, IconData icon, VoidCallback onPressed})>()
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppText.caption.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      value,
                      style: AppText.number.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(pillLabel, style: AppText.caption),
              ),
            ],
          ),
          if (footer != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0x33FFFFFF), width: 1),
                ),
              ),
              child: footer,
            ),
          ],
          if (aksi.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                for (var i = 0; i < aksi.length; i++) ...[
                  Expanded(
                    child: _HeroActionButton(
                      label: aksi[i].label,
                      icon: aksi[i].icon,
                      onPressed: aksi[i].onPressed,
                      accent: i == 0,
                    ),
                  ),
                  if (i < aksi.length - 1) const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroActionButton extends StatelessWidget {
  const _HeroActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.accent,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.minTap),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: accent ? AppColors.accent : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: accent ? AppColors.onAccent : AppColors.textPrimary,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption.copyWith(
                  color: accent ? AppColors.onAccent : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
