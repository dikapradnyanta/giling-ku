import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../logic/milling_rules.dart';
import '../state/app_state.dart';
import '../state/home_tabs.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/app_form_scaffold.dart';
import '../widgets/info_row.dart';
import '../widgets/progress_track.dart';
import '../widgets/status_chip.dart';

/// Ringkasan hasil akhir setelah gabah selesai digiling.
class GilingSelesaiScreen extends StatelessWidget {
  const GilingSelesaiScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final daftar = state.daftarTransaksi.where((t) => t.id == id);
    if (daftar.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Giling Selesai')),
        body: const Center(
          child: Text('Data transaksi tidak ditemukan.', style: AppText.body),
        ),
      );
    }
    final t = daftar.first;

    return AppFormScaffold.plain(
      title: 'Giling Selesai',
      subtitle: 'Hasil Akhir',
      actionLabel: 'Kembali ke Beranda',
      secondaryActionLabel: 'Lihat Daftar Gabah',
      onBack: () => context.pop(),
      onAction: () => context.go('/'),
      onSecondaryAction: () {
        context.read<HomeTabs>().goto(2);
        context.go('/');
      },
      children: [
        AppCard(
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kode Gabah', style: AppText.caption),
                        const SizedBox(height: AppSpacing.xs),
                        Text(t.kode, style: AppText.heading),
                      ],
                    ),
                  ),
                  const StatusChip(status: 'selesai'),
                ],
              ),
              const SizedBox(height: AppSizes.cardGap),
              const ProgressTrack(
                labels: ['Diterima', 'Proses Giling', 'Selesai'],
                activeStep: 2,
              ),
              const SizedBox(height: AppSizes.cardGap),
              Container(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Penggilingan gabah milik ${t.petaniNama} telah selesai '
                    'dan beras siap diserahkan ke petani.',
                    style: AppText.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        AppCard(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Hasil Akhir Giling', style: AppText.heading),
              ),
              const SizedBox(height: AppSizes.cardGap),
              Container(
                padding: const EdgeInsets.only(bottom: AppSizes.cardGap),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Beras Dibawa Petani', style: AppText.caption),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${MillingRules.formatAngka(t.berasDibawaPetani)} kg',
                            style: AppText.number,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Dedak Pabrik', style: AppText.caption),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${MillingRules.formatAngka(t.dedak)} kg',
                          style: AppText.number.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.cardGap),
              InfoRow(label: 'Petani', value: t.petaniNama),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(label: 'Subak', value: t.petaniSubak),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(
                label: 'Berat Gabah Awal',
                value: '${MillingRules.formatAngka(t.beratGabah)} kg',
              ),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(
                label: 'Ongkos Giling',
                value: t.metode == MetodeOngkos.uang
                    ? 'Rp ${MillingRules.formatAngka(t.ongkosUang)}'
                    : '${MillingRules.formatAngka(t.ongkosNatura)} kg beras',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
