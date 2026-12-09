import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Placeholder terstruktur untuk area ilustrasi (banner, kartu, empty state).
/// TODO(asset): Ganti placeholder dengan ilustrasi final
class IllustrationPlaceholder extends StatelessWidget {
  const IllustrationPlaceholder({
    super.key,
    this.icon = Icons.rice_bowl_rounded,
    this.size = 72,
  });

  final IconData icon;

  /// Lebar area ilustrasi. Tinggi mengikuti isi.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size * 0.75,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Icon(icon, size: size * 0.4, color: AppColors.primary),
    );
  }
}
