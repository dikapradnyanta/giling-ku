import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_tokens.dart';

/// Logo GilingKu (SVG).
/// Gunakan [AppLogo.white] untuk latar biru, [AppLogo.blueOrange] untuk latar terang,
/// atau isi [color] untuk warna tunggal khusus.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = AppSizes.logoLarge,
    this.color,
    this.assetPath = 'assets/images/logo/gilingku_logo_blue_orange.svg',
  });

  /// Logo putih untuk splash screen tahap 1 (latar biru).
  const AppLogo.white({super.key, this.size = AppSizes.logoLarge})
    : color = null,
      assetPath = 'assets/images/logo/gilingku_logo_white.svg';

  /// Logo biru + oranye untuk splash screen tahap 2 dan latar terang.
  const AppLogo.blueOrange({super.key, this.size = AppSizes.logoHero})
    : color = null,
      assetPath = 'assets/images/logo/gilingku_logo_blue_orange.svg';

  final double size;

  /// Warna tunggal untuk logo. null = warna asli berkas SVG.
  final Color? color;

  /// Path berkas SVG logo di assets/images/logo/.
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.asset(
        assetPath,
        fit: BoxFit.contain,
        colorFilter: color == null
            ? null
            : ColorFilter.mode(color!, BlendMode.srcIn),
      ),
    );
  }
}
