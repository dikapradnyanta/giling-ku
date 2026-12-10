import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'illustration_placeholder.dart';

/// Kondisi kosong: ilustrasi + judul + keterangan + aksi opsional.
/// Tampil sebagai kartu mandiri (bukan di dalam kartu lain).
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_rounded,
    this.action,
    this.assetPath,
  });

  final String title;
  final String? message;
  final IconData icon;
  final Widget? action;

  /// Ilustrasi SVG asli (assets/images/illustrations/). Kalau null dipakai ikon.
  final String? assetPath;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IllustrationPlaceholder(
            icon: icon,
            size: AppSizes.illustrationWidth,
            height: AppSizes.illustrationHeight,
            assetPath: assetPath,
          ),
          const SizedBox(height: AppSizes.cardGap),
          Text(title, style: AppText.heading, textAlign: TextAlign.center),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              message!,
              style: AppText.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: AppSizes.sectionGap),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Kondisi memuat: pratinjau skeleton + progress bar + keterangan.
class LoadingView extends StatefulWidget {
  const LoadingView({
    super.key,
    this.message = 'Mengambil catatan petani dan transaksi dari perangkat.',
  });

  final String message;

  @override
  State<LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<LoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kendali = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _kendali.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 220,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 10,
                            width: 120,
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(
                                AppRadius.full,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Container(
                            height: 8,
                            width: 80,
                            decoration: BoxDecoration(
                              color: AppColors.border,
                              borderRadius: BorderRadius.circular(
                                AppRadius.full,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: AnimatedBuilder(
                    animation: _kendali,
                    builder: (context, _) => LinearProgressIndicator(
                      value: 0.3 + 0.7 * _kendali.value,
                      minHeight: 6,
                      backgroundColor: AppColors.border,
                      valueColor: const AlwaysStoppedAnimation(
                        AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.cardGap),
          Text('Memuat Data...', style: AppText.heading),
          const SizedBox(height: AppSpacing.xs),
          Text(
            widget.message,
            style: AppText.caption.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Kondisi error.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    this.onRetry,
    this.retryLabel = 'Coba Lagi',
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.errorBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IllustrationPlaceholder(
                icon: Icons.report_gmailerrorred_rounded,
                size: AppSizes.illustrationWidth,
                height: AppSizes.illustrationHeight,
                assetPath:
                    'assets/images/illustrations/error_gabah_illustration.jpg',
              ),
              const SizedBox(height: AppSizes.cardGap),
              Text(
                'Gagal Memuat Data',
                style: AppText.heading.copyWith(color: AppColors.errorFg),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                style: AppText.body.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: AppSizes.sectionGap),
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(retryLabel),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.errorBg,
                    foregroundColor: AppColors.errorFg,
                    minimumSize: const Size(0, AppSizes.minTap),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    side: const BorderSide(color: AppColors.errorBorder),
                    shape: const StadiumBorder(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
