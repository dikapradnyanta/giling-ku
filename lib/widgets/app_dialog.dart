import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_tokens.dart';

/// Jenis flash pop-up (koleksi dialog Stitch).
enum FlashKind { sukses, peringatan, gagal }

/// Dialog konfirmasi dua aksi (koleksi dialog Stitch).
///
/// Mengembalikan true kalau pengguna menekan tombol konfirmasi.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? highlight,
  String cancelLabel = 'Batal',
  String confirmLabel = 'Ya, Lanjutkan',
  bool destructive = false,
  String? emblemAsset,
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) => _AppConfirmDialog(
      title: title,
      message: message,
      highlight: highlight,
      cancelLabel: cancelLabel,
      confirmLabel: confirmLabel,
      destructive: destructive,
      emblemAsset: emblemAsset,
    ),
  );
  return hasil ?? false;
}

/// Flash pop-up satu aksi: sukses, peringatan, atau gagal.
Future<void> showAppFlashDialog(
  BuildContext context, {
  required FlashKind kind,
  required String title,
  required String message,
  String? highlight,
  String actionLabel = 'Mengerti',
  VoidCallback? onAction,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _AppFlashDialog(
      kind: kind,
      title: title,
      message: message,
      highlight: highlight,
      actionLabel: actionLabel,
      onAction: onAction,
    ),
  );
}

class _AppConfirmDialog extends StatelessWidget {
  const _AppConfirmDialog({
    required this.title,
    required this.message,
    this.highlight,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.destructive,
    this.emblemAsset,
  });

  final String title;
  final String message;
  final String? highlight;
  final String cancelLabel;
  final String confirmLabel;
  final bool destructive;
  final String? emblemAsset;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.all(AppSpacing.xl),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: _TutupDialog(
                onPressed: () => Navigator.pop(context, false),
              ),
            ),
            if (emblemAsset != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _Emblem(assetPath: emblemAsset!),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(title, style: AppText.heading, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              style: AppText.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (highlight != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                highlight!,
                style: AppText.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Container(height: 1, color: AppColors.border),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _DialogButton(
                    label: cancelLabel,
                    background: AppColors.background,
                    foreground: AppColors.textPrimary,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _DialogButton(
                    label: confirmLabel,
                    background: destructive
                        ? AppColors.error
                        : AppColors.primary,
                    foreground: AppColors.onPrimary,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AppFlashDialog extends StatelessWidget {
  const _AppFlashDialog({
    required this.kind,
    required this.title,
    required this.message,
    this.highlight,
    required this.actionLabel,
    this.onAction,
  });

  final FlashKind kind;
  final String title;
  final String message;
  final String? highlight;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final (emblem, warna, aksi) = switch (kind) {
      FlashKind.sukses => (
        'assets/images/dialogs/emblem_success.svg',
        AppColors.successFg,
        AppColors.successFg,
      ),
      FlashKind.peringatan => (
        'assets/images/dialogs/emblem_warning.svg',
        AppColors.pendingFg,
        AppColors.accent,
      ),
      FlashKind.gagal => (
        'assets/images/dialogs/emblem_error.svg',
        AppColors.errorFg,
        AppColors.error,
      ),
    };

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.all(AppSpacing.xl),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: _TutupDialog(
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _Emblem(assetPath: emblem),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: AppText.heading, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              style: AppText.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (highlight != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                highlight!,
                style: AppText.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Container(height: 1, color: AppColors.border),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: _DialogButton(
                label: actionLabel,
                background: aksi,
                foreground: AppColors.onPrimary,
                onPressed: () {
                  Navigator.pop(context);
                  onAction?.call();
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              switch (kind) {
                FlashKind.sukses => 'Data sudah tersimpan di perangkat.',
                FlashKind.peringatan => 'Periksa kembali data sebelum digiling.',
                FlashKind.gagal => 'Data belum berhasil disimpan.',
              },
              style: AppText.caption.copyWith(color: warna),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol pill di dalam dialog (netral, primer, atau bahaya).
class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.buttonHeight,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          minimumSize: const Size(0, AppSizes.minTap),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          shape: const StadiumBorder(),
          textStyle: AppText.caption.copyWith(color: foreground),
        ),
        child: Text(label),
      ),
    );
  }
}

/// Tombol tutup (X) di pojok kanan atas dialog.
class _TutupDialog extends StatelessWidget {
  const _TutupDialog({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      customBorder: const CircleBorder(),
      child: SizedBox(
        width: 28,
        height: 28,
        child: Icon(
          Icons.close_rounded,
          size: 14,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// Lambang garis (line-art) untuk dialog dengan ilustrasi.
class _Emblem extends StatelessWidget {
  const _Emblem({required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      assetPath,
      width: 116,
      height: 68,
      semanticsLabel: 'Ilustrasi dialog',
    );
  }
}
