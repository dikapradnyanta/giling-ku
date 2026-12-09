import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'primary_button.dart';
import 'tertiary_button.dart';

/// Kerangka layar form: header, isi yang bisa digulir, dan tombol aksi di dasar layar.
/// Tanpa navigasi bawah.
///
/// Dua varian header sudah pasti:
/// - [AppFormScaffold] untuk form input (header biru filled).
/// - [AppFormScaffold.plain] untuk layar detail (header netral).
class AppFormScaffold extends StatelessWidget {
  const AppFormScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.children,
    this.onBack,
    this.onAction,
    this.actionIcon,
  }) : plainHeader = false,
       secondaryActionLabel = null,
       onSecondaryAction = null;

  /// Varian header netral (putih) dengan judul di tengah.
  const AppFormScaffold.plain({
    super.key,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.children,
    this.onBack,
    this.onAction,
    this.actionIcon,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  }) : plainHeader = true;

  final String title;
  final String subtitle;
  final String actionLabel;
  final List<Widget> children;
  final VoidCallback? onBack;
  final VoidCallback? onAction;
  final IconData? actionIcon;

  /// Aksi tambahan (terier) di bawah tombol utama, mis. "Lihat Daftar Gabah".
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final bool plainHeader;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (plainHeader)
              AppPlainHeader(title: title, onBack: onBack)
            else
              AppFormHeader(title: title, subtitle: subtitle, onBack: onBack),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < children.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSizes.sectionGap),
                      children[i],
                    ],
                  ],
                ),
              ),
            ),
            AppFormFooter(
              label: actionLabel,
              icon: actionIcon,
              onPressed: onAction,
              secondaryLabel: secondaryActionLabel,
              onSecondaryPressed: onSecondaryAction,
            ),
          ],
        ),
      ),
    );
  }
}

/// Header biru dengan tombol kembali, untuk layar form.
class AppFormHeader extends StatelessWidget {
  const AppFormHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.onBack,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.header),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Kembali',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.primary,
              minimumSize: const Size(AppSizes.minTap, AppSizes.minTap),
            ),
          ),
          const SizedBox(width: AppSizes.cardGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subtitle,
                  style: AppText.caption.copyWith(color: AppColors.onPrimary),
                ),
                Text(
                  title,
                  style: AppText.title.copyWith(color: AppColors.onPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Header netral (latar halaman) dengan tombol kembali, untuk layar detail.
class AppPlainHeader extends StatelessWidget {
  const AppPlainHeader({super.key, required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.screenPadding,
        AppSizes.headerTop,
        AppSizes.screenPadding,
        AppSizes.headerBottom,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Kembali',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: AppColors.border),
              shape: const CircleBorder(),
              minimumSize: const Size(AppSizes.minTap, AppSizes.minTap),
            ),
          ),
          const SizedBox(width: AppSizes.cardGap),
          Expanded(child: Text(title, style: AppText.heading)),
        ],
      ),
    );
  }
}

/// Area tombol aksi di dasar layar form.
class AppFormFooter extends StatelessWidget {
  const AppFormFooter({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.secondaryLabel,
    this.onSecondaryPressed,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.screenPadding,
        AppSpacing.sm,
        AppSizes.screenPadding,
        AppSizes.screenPadding,
      ),
      child: Column(
        children: [
          PrimaryButton(label: label, icon: icon, onPressed: onPressed),
          if (secondaryLabel != null) ...[
            const SizedBox(height: AppSpacing.sm),
            TertiaryButton(label: secondaryLabel!, onPressed: onSecondaryPressed),
          ],
        ],
      ),
    );
  }
}
