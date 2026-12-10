// lib/theme/app_tokens.dart
// SATU-SATUNYA tempat nilai desain (warna, jarak, ukuran, font).
// Aturan: jangan menulis angka/warna langsung di widget. Selalu pakai token ini.
// Sumber desain: Stitch project "Mobile UI Design System" (GilingKu).
import 'package:flutter/material.dart';

/// Warna. Aturan 60-30-10: 60% netral, 30% primer, 10% aksen.
class AppColors {
  AppColors._();

  // Netral (60%)
  static const background = Color(0xFFF2F7FC); // biru muda, latar layar
  static const surface = Color(0xFFFFFFFF); // kartu
  static const primarySoft = Color(
    0xFFD6E6FA,
  ); // latar item aktif / chip lembut
  static const border = Color(0xFFDCE6F2); // garis tipis / pemisah

  // Teks
  static const textPrimary = Color(0xFF14233B);
  static const textSecondary = Color(0xFF52627D);

  // Primer (30%)
  static const primary = Color(0xFF1E6FD9); // biru
  static const onPrimary = Color(0xFFFFFFFF);

  // Aksen (10%): hanya untuk 1 aksi utama / angka penting per layar
  static const accent = Color(0xFFF58220); // oranye
  static const onAccent = Color(0xFF14233B); // teks gelap di atas oranye

  // Status (selalu dipasangkan dengan teks, bukan warna saja)
  static const successBg = Color(0xFFE3F1E4);
  static const successFg = Color(0xFF1B6B33); // Selesai
  static const pendingBg = Color(0xFFFDEBD6);
  static const pendingFg = Color(0xFF7A3E00); // Diterima
  static const errorBg = Color(0xFFFBE3E1);
  static const errorFg = Color(0xFF7A130D); // Ditolak / pesan error
  static const error = Color(0xFFB3261E); // garis field error
  static const errorBorder = Color(0x33B3261E); // garis error 20%
}

/// Jarak: kelipatan 4. Hanya 6 nilai ini.
class AppSpacing {
  AppSpacing._();
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0; // padding dalam kartu
  static const xl = 20.0; // padding tepi layar
  static const xxl = 32.0;
}

/// Sudut membulat.
class AppRadius {
  AppRadius._();
  static const sm = 8.0; // chip kecil, field
  static const md = 14.0; // tombol kecil di dalam kartu
  static const lg = 16.0; // kartu
  static const header = 28.0; // lengkung bawah header / AppBar
  static const full = 999.0; // pill (tombol besar, chip, search bar)
  static const button = full; // tombol aksi utama & sekunder
}

/// Ukuran tetap.
class AppSizes {
  AppSizes._();
  static const minTap = 48.0; // area sentuh minimum
  static const chipHeight = 40.0; // chip di dalam pop-up filter
  static const buttonHeight = 52.0;
  static const screenPadding = AppSpacing.xl;
  static const avatar = 44.0; // foto operator di header

  // Ukuran semantik layout (dipakai semua layar agar seragam)
  static const headerTop = AppSpacing.xl; // jarak atas header
  static const headerBottom = AppSpacing.md; // jarak bawah header
  static const cardPadding = AppSpacing.lg; // padding dalam kartu
  static const cardGap = AppSpacing.md; // jarak antar kartu
  static const sectionGap = AppSpacing.lg; // jarak antar bagian
  static const screenGap = AppSpacing.xl; // jarak antar bagian besar
  static const contentBottom =
      navHeight + AppSpacing.xl; // ruang bawah agar nav tidak menutupi
  static const navHeight = 64.0; // tinggi navigasi bawah melayang
  static const progressDot = 16.0; // titik progress
  static const progressDotInner = 6.0; // titik dalam progress
  static const progressLine = 2.0; // garis penghubung progress

  // Logo GilingKu (SVG di assets/images/logo/)
  static const logoMark = 40.0; // logo di badge brand (onboarding)
  static const logoLarge = 96.0; // logo di splash tahap 1
  static const logoHero = 112.0; // logo di splash tahap 2
  static const splashCircle = 384.0; // diameter lingkaran transisi putih
  static const illustrationWidth = 192.0; // lebar ilustrasi empty state
  static const illustrationHeight = 144.0; // tinggi ilustrasi empty state
}

/// Tipografi: hanya 5 gaya, pakai font bawaan Material.
class AppText {
  AppText._();
  static const number = TextStyle(
    fontSize: 32,
    height: 38 / 32,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w800,
    color: AppColors.primary,
  );
  static const title = TextStyle(
    fontSize: 24,
    height: 30 / 24,
    letterSpacing: -0.25,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const heading = TextStyle(
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const body = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );
  static const caption = TextStyle(
    fontSize: 13,
    height: 18 / 13,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );
}

/// Bayangan: satu jenis saja, tipis.
class AppShadows {
  AppShadows._();
  static const card = [
    BoxShadow(color: Color(0x1F14233B), blurRadius: 4, offset: Offset(0, 1)),
  ];

  /// Bayangan kartu form (tipis, lebih lembut).
  static const cardSoft = [
    BoxShadow(color: Color(0x0F14233B), blurRadius: 14, offset: Offset(0, 4)),
  ];

  /// Bayangan tombol aksen.
  static const accent = [
    BoxShadow(color: Color(0x47F58220), blurRadius: 14, offset: Offset(0, 4)),
  ];

  /// Bayangan navigasi bawah melayang.
  static const nav = [
    BoxShadow(color: Color(0x1A14233B), blurRadius: 24, offset: Offset(0, 8)),
  ];
}

/// Tema global. Dipasang sekali di MaterialApp(theme: AppTheme.light()).
class AppTheme {
  AppTheme._();

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.accent,
      onSecondary: AppColors.onAccent,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.error,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        centerTitle: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(AppRadius.header),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primarySoft,
      ),
    );
  }
}
