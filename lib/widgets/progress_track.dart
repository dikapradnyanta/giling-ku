import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Progress track 3 tahap: Diterima → Proses Giling → Selesai.
class ProgressTrack extends StatelessWidget {
  const ProgressTrack({
    super.key,
    required this.labels,
    required this.activeStep,
  });

  /// Label tiap tahap, misal `['Diterima', 'Proses Giling', 'Selesai']`.
  final List<String> labels;

  /// Tahap yang sedang berjalan (0..2). Tahap <= activeStep sudah terisi.
  final int activeStep;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              _Dot(done: i <= activeStep),
              if (i < labels.length - 1)
                Expanded(
                  child: Container(
                    height: AppSizes.progressLine,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    color: i < activeStep
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: Text(
                  labels[i],
                  textAlign: i == 0
                      ? TextAlign.left
                      : i == labels.length - 1
                      ? TextAlign.right
                      : TextAlign.center,
                  style: AppText.caption.copyWith(
                    color: i <= activeStep
                        ? (i == activeStep
                              ? AppColors.primary
                              : AppColors.textPrimary)
                        : AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.progressDot,
      height: AppSizes.progressDot,
      decoration: BoxDecoration(
        color: done ? AppColors.primary : AppColors.border,
        shape: BoxShape.circle,
      ),
      child: done
          ? Container(
              width: AppSizes.progressDotInner,
              height: AppSizes.progressDotInner,
              margin: EdgeInsets.all(
                (AppSizes.progressDot - AppSizes.progressDotInner) / 2,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }
}
