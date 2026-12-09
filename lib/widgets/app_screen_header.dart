import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'operator_avatar.dart';

/// Header layar utama: avatar operator + judul + keterangan + tombol notifikasi.
class AppScreenHeader extends StatelessWidget {
  const AppScreenHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.subtitleIcon = Icons.circle,
    this.onNotification,
    this.onAvatarTap,
  });

  final String title;
  final String subtitle;
  final IconData subtitleIcon;
  final VoidCallback? onNotification;
  final VoidCallback? onAvatarTap;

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
          if (onAvatarTap == null)
            const OperatorAvatar()
          else
            InkWell(
              onTap: onAvatarTap,
              customBorder: const CircleBorder(),
              child: const OperatorAvatar(),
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
