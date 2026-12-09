import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Header layar utama: avatar operator + judul + keterangan + tombol notifikasi.
class AppScreenHeader extends StatelessWidget {
  const AppScreenHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.subtitleIcon = Icons.circle,
    this.onNotification,
  });

  final String title;
  final String subtitle;
  final IconData subtitleIcon;
  final VoidCallback? onNotification;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          // TODO(asset): Ganti avatar placeholder dengan foto operator
          Container(
            width: AppSizes.avatar,
            height: AppSizes.avatar,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.heading),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(
                      subtitleIcon,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        subtitle,
                        style: AppText.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onNotification != null)
            IconButton(
              onPressed: onNotification,
              icon: const Icon(Icons.notifications_rounded),
              tooltip: 'Notifikasi penggilingan',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.border),
                shape: const CircleBorder(),
                minimumSize: const Size(AppSizes.minTap, AppSizes.minTap),
              ),
            ),
        ],
      ),
    );
  }
}
