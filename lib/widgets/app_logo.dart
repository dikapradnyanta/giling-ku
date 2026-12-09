import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_tokens.dart';

/// Logo GilingKu (SVG). Warna asli dipakai kalau [color] null,
/// kalau diisi maka logo dirender satu warna (mis. putih di splash).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = AppSizes.logoLarge, this.color});

  final double size;

  /// Warna tunggal untuk logo. null = warna asli berkas SVG.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.asset(
        'assets/images/gilingku_logo.svg',
        fit: BoxFit.contain,
        colorFilter: color == null
            ? null
            : ColorFilter.mode(color!, BlendMode.srcIn),
      ),
    );
  }
}
