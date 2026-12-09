import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_tokens.dart';

/// Area ilustrasi. Kalau [assetPath] diisi, gambar asli yang dipakai
/// (SVG lewat flutter_svg, JPG/PNG lewat Image.asset); kalau tidak, tampil
/// kotak placeholder berisi ikon Material.
/// TODO(asset): Sisa layar yang belum punya ilustrasi final memakai kotak ikon ini.
class IllustrationPlaceholder extends StatelessWidget {
  const IllustrationPlaceholder({
    super.key,
    this.icon = Icons.rice_bowl_rounded,
    this.size = 72,
    this.assetPath,
    this.height,
  });

  final IconData icon;

  /// Lebar area ilustrasi. Tinggi mengikuti isi.
  final double size;

  /// Path berkas ilustrasi di assets/images/illustrations/.
  final String? assetPath;

  /// Tinggi area ilustrasi. null = mengikuti rasio gambar.
  final double? height;

  @override
  Widget build(BuildContext context) {
    final asset = assetPath;
    if (asset != null) {
      final gambar = asset.endsWith('.svg')
          ? SvgPicture.asset(asset, fit: BoxFit.contain)
          : Image.asset(asset, fit: BoxFit.contain);
      return SizedBox(width: size, height: height, child: gambar);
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
