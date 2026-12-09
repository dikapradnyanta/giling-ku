import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_tokens.dart';

/// Area ilustrasi. Kalau [assetPath] diisi, gambar SVG asli yang dipakai;
/// kalau tidak, tampil kotak placeholder berisi ikon Material.
/// TODO(asset): Sisa layar yang belum punya ilustrasi final memakai kotak ikon ini.
class IllustrationPlaceholder extends StatelessWidget {
  const IllustrationPlaceholder({
    super.key,
    this.icon = Icons.rice_bowl_rounded,
    this.size = 72,
    this.assetPath,
  });

  final IconData icon;

  /// Lebar area ilustrasi. Tinggi mengikuti isi.
  final double size;

  /// Path berkas SVG ilustrasi di assets/images/illustrations/.
  final String? assetPath;

  @override
  Widget build(BuildContext context) {
    final asset = assetPath;
    if (asset != null) {
      return SizedBox(
        width: size,
        child: SvgPicture.asset(asset, fit: BoxFit.contain),
      );
    }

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
