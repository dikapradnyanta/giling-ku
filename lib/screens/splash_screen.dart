import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../widgets/app_logo.dart';

/// Splash dua tahap (sesuai desain Stitch):
/// - Tahap 1: latar biru, logo putih, spinner "Memuat data penggilingan...".
/// - Tahap 2: lingkaran putih melebar dari tengah, lalu logo berwarna di atasnya.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.siap, required this.onSelesai});

  /// Data lokal sudah siap dibaca. Spinner tampil sampai nilai ini true.
  final bool siap;

  /// Dipanggil setelah transisi tahap 2 selesai.
  final VoidCallback onSelesai;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kendali = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  Timer? _jam;
  bool _minimalTerbaca = false;
  bool _transisiMulai = false;

  @override
  void initState() {
    super.initState();
    // Splash minimal 1,2 detik supaya sempat terbaca.
    _jam = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _minimalTerbaca = true);
      _cekTransisi();
    });
  }

  @override
  void didUpdateWidget(covariant SplashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.siap != oldWidget.siap) _cekTransisi();
  }

  void _cekTransisi() {
    if (_transisiMulai || !_minimalTerbaca || !widget.siap) return;
    _transisiMulai = true;
    _kendali.forward().whenComplete(() {
      if (mounted) widget.onSelesai();
    });
  }

  @override
  void dispose() {
    _jam?.cancel();
    _kendali.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lingkaran = CurvedAnimation(
      parent: _kendali,
      curve: const Interval(0, 0.62, curve: Curves.easeOutCubic),
    );
    final panggungDua = CurvedAnimation(
      parent: _kendali,
      curve: const Interval(0.45, 0.85, curve: Curves.easeOut),
    );

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          _tahapSatu(),
          // Lingkaran putih melebar dari tengah.
          Positioned.fill(
            child: AnimatedBuilder(
              animation: lingkaran,
              builder: (context, _) => Center(
                child: Transform.scale(
                  scale: 0.05 + 3.2 * lingkaran.value,
                  child: Container(
                    width: AppSizes.splashCircle,
                    height: AppSizes.splashCircle,
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Tahap 2: logo berwarna di atas latar putih.
          FadeTransition(opacity: panggungDua, child: _tahapDua()),
        ],
      ),
    );
  }

  Widget _tahapSatu() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          children: [
            const Spacer(),
            // TODO(asset): Ganti placeholder dengan logo resmi GilingKu
            const AppLogo(size: AppSizes.logoLarge, color: AppColors.onPrimary),
            const SizedBox(height: AppSizes.sectionGap),
            Text(
              'GilingKu',
              style: AppText.title.copyWith(color: AppColors.onPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Catat gabah, beras, dedak, dan ongkos giling harian.',
              style: AppText.body.copyWith(color: AppColors.onPrimary),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                color: AppColors.onPrimary,
                strokeWidth: 2.5,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Memuat data penggilingan...',
              style: AppText.caption.copyWith(color: AppColors.onPrimary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tahapDua() {
    return Container(
      color: AppColors.surface,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // TODO(asset): Ganti placeholder dengan logo resmi GilingKu
          const AppLogo(size: AppSizes.logoHero),
          const SizedBox(height: AppSizes.sectionGap),
          Text('GilingKu', style: AppText.title, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Catat gabah, beras, dedak, dan ongkos giling harian.',
            style: AppText.body.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
