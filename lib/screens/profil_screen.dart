import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../logic/milling_rules.dart';
import '../state/app_state.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/app_form_scaffold.dart';
import '../widgets/info_row.dart';
import '../widgets/operator_avatar.dart';
import '../widgets/tertiary_button.dart';

/// Profil Operator: identitas, aturan hitung baku, dan info aplikasi.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppPlainHeader(title: 'Profil Operator', onBack: () => context.pop()),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                child: Column(
                  children: [
                    AppCard(
                      child: Row(
                        children: [
                          const OperatorAvatar(size: 64),
                          const SizedBox(width: AppSizes.cardGap),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.namaOperator.isEmpty
                                      ? 'Operator'
                                      : state.namaOperator,
                                  style: AppText.heading,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  state.namaPenggilingan.isEmpty
                                      ? 'Penggilingan Padi'
                                      : state.namaPenggilingan,
                                  style: AppText.caption,
                                ),
                                if (state.lokasi.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(state.lokasi, style: AppText.caption),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => context.push('/profil/ubah'),
                            icon: const Icon(Icons.edit_rounded, size: 20),
                            tooltip: 'Ubah nama operator',
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.background,
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(color: AppColors.border),
                              shape: const CircleBorder(),
                              minimumSize: const Size(
                                AppSizes.minTap,
                                AppSizes.minTap,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.sectionGap),
                    AppCard(
                      child: Column(
                        children: [
                          const _JudulCard(text: 'Aturan Hitung Baku'),
                          const SizedBox(height: AppSizes.cardGap),
                          InfoRow(
                            label: 'Batas Kadar Air',
                            value:
                                'Maksimal ${MillingRules.formatAngka(MillingRules.batasKadarAir)}%',
                            valueStyle: AppText.body.copyWith(
                              color: AppColors.successFg,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          InfoRow(
                            label: 'Rendemen Beras',
                            value:
                                '${MillingRules.formatAngka(MillingRules.rendemenBeras * 100)}% dari gabah',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          InfoRow(
                            label: 'Dedak Pabrik',
                            value:
                                '${MillingRules.formatAngka(MillingRules.rendemenDedak * 100)}% dari gabah',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          InfoRow(
                            label: 'Ongkos Bayar Uang',
                            value:
                                'Rp ${MillingRules.formatAngka(MillingRules.tarifPerKg)} / kg',
                            divided: true,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          InfoRow(
                            label: 'Ongkos Bayar Natura',
                            value:
                                '${MillingRules.formatAngka(MillingRules.tarifNatura * 100)}% hasil beras',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.sectionGap),
                    AppCard(
                      child: Column(
                        children: [
                          const _JudulCard(text: 'Aplikasi & Data'),
                          const SizedBox(height: AppSizes.cardGap),
                          const InfoRow(
                            label: 'Penyimpanan Data',
                            value: 'Lokal Perangkat',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const InfoRow(
                            label: 'Versi Aplikasi',
                            value: '1.0.0',
                          ),
                        ],
                      ),
                    ),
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
              child: TertiaryButton(
                label: 'Ganti Operator',
                onPressed: () => _gantiOperator(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _gantiOperator(BuildContext context) async {
    final boleh = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ganti operator?'),
        content: const Text(
          'Nama operator akan dikosongkan dan onboarding tampil lagi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ganti'),
          ),
        ],
      ),
    );
    if (boleh == true && context.mounted) {
      await context.read<AppState>().gantiOperator();
      if (context.mounted) context.go('/');
    }
  }
}

/// Judul kartu dengan garis pemisah di bawah.
class _JudulCard extends StatelessWidget {
  const _JudulCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Text(text, style: AppText.heading),
    );
  }
}
