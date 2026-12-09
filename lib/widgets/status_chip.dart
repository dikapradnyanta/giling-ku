import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Chip status: warna + teks (tidak pernah warna saja).
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  /// Nilai status: `diterima`, `selesai`, `ditolak`.
  final String status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, label) = switch (status) {
      'selesai' => (AppColors.successBg, AppColors.successFg, 'Selesai'),
      'ditolak' => (AppColors.errorBg, AppColors.errorFg, 'Ditolak'),
      _ => (AppColors.pendingBg, AppColors.pendingFg, 'Diterima'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: AppText.caption.copyWith(color: fg, fontSize: 12),
      ),
    );
  }
}
