import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_logo.dart';
import '../widgets/app_text_field.dart';
import '../widgets/illustration_placeholder.dart';
import '../widgets/primary_button.dart';

/// Onboarding sekali jalan (2 langkah, sesuai desain Stitch):
/// 1. Sambutan aplikasi + tombol "Mulai Sekarang".
/// 2. Isi nama operator (+ nama penggilingan opsional) + pratinjau sapaan.
/// Setelah disimpan, layar ini tidak muncul lagi.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nama = TextEditingController();
  final _penggilingan = TextEditingController();

  /// 0 = sambutan, 1 = nama operator.
  int _langkah = 0;
  String? _err;

  @override
  void dispose() {
    _nama.dispose();
    _penggilingan.dispose();
    super.dispose();
  }

  Future<void> _mulai() async {
    final nama = _nama.text.trim();
    if (nama.length < 3) {
      setState(() => _err = 'Masukkan nama operator minimal 3 huruf.');
      return;
    }
    await context.read<AppState>().simpanNamaOperator(
      nama,
      penggilingan: _penggilingan.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _langkah == 0 ? _sambutan() : _namaOperator();
  }

  // --- Langkah 1: sambutan ---
  Widget _sambutan() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Ilustrasi hero penggilingan padi (assets/images/illustrations/)
          const Positioned(
            left: 0,
            right: 0,
            bottom: 110,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: IllustrationPlaceholder(
                size: 320,
                assetPath: 'assets/images/illustrations/gabah_illustration.svg',
              ),
            ),
          ),
          // Kabut atas supaya judul tetap kontras di atas ilustrasi.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 320,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background,
                    AppColors.background.withValues(alpha: 0.95),
                    AppColors.background.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: AppSizes.logoMark,
                        height: AppSizes.logoMark,
                        padding: const EdgeInsets.all(AppSpacing.xs),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const AppLogo.blueOrange(size: 32),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text('GilingKu', style: AppText.heading),
                    ],
                  ),
                  const SizedBox(height: AppSizes.sectionGap),
                  Text(
                    'Kelola Penggilingan Padi Lebih Cepat & Rapi',
                    style: AppText.title,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Catat gabah masuk, cek batas kadar air 14%, serta hitung '
                    'hasil beras dan ongkos giling otomatis.',
                    style: AppText.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  _TombolMulai(onPressed: () => setState(() => _langkah = 1)),
                  const SizedBox(height: AppSizes.screenPadding),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Langkah 2: nama operator ---
  Widget _namaOperator() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _headerLangkah(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Siapa Nama Anda?', style: AppText.title),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Nama operator akan tampil di halaman beranda dan catatan '
                      'transaksi penggilingan harian.',
                      style: AppText.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.sectionGap),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSizes.cardPadding),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          AppTextField(
                            label: 'Nama Operator',
                            controller: _nama,
                            hint: 'Contoh: I Komang Dika',
                            errorText: _err,
                            onChanged: (_) => setState(() => _err = null),
                          ),
                          const SizedBox(height: AppSizes.sectionGap),
                          AppTextField(
                            label: 'Nama Penggilingan (Opsional)',
                            controller: _penggilingan,
                            hint: 'Contoh: Penggilingan Padi Suka Maju',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.sectionGap),
                    _pratinjauSapaan(),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                AppSpacing.sm,
                AppSizes.screenPadding,
                AppSizes.screenPadding,
              ),
              child: PrimaryButton(
                label: 'Masuk ke Beranda',
                onPressed: _mulai,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Header langkah: tombol kembali, indikator 2 langkah, dan counter.
  Widget _headerLangkah() {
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
            onPressed: () => setState(() => _langkah = 0),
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
          Expanded(
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 24,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Container(
                    width: 40,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Text('2/2', style: AppText.caption),
        ],
      ),
    );
  }

  /// Pratinjau sapaan di halaman beranda.
  Widget _pratinjauSapaan() {
    final nama = _nama.text.trim();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.primarySoft.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: AppSizes.avatar,
            height: AppSizes.avatar,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            // TODO(asset): Ganti ikon dengan foto operator saat aset foto tersedia
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSizes.cardGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pratinjau Sapaan Beranda', style: AppText.caption),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Halo, ${nama.isEmpty ? 'Operator' : nama}',
                  style: AppText.heading,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol pill gradien seperti desain Stitch.
class _TombolMulai extends StatelessWidget {
  const _TombolMulai({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.surface,
                AppColors.background,
                AppColors.primarySoft,
              ],
            ),
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(color: AppColors.surface),
            boxShadow: AppShadows.nav,
          ),
          child: Center(child: Text('Mulai Sekarang', style: AppText.heading)),
        ),
      ),
    );
  }
}
