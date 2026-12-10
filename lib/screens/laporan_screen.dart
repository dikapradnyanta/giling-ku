import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/milling_rules.dart';
import '../models/transaksi_gabah.dart';
import '../state/app_state.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';
import '../widgets/app_screen_header.dart';
import '../widgets/bar_chart_simple.dart';
import '../widgets/hero_summary_card.dart';
import '../widgets/state_views.dart';
import '../widgets/status_chip.dart';

class LaporanScreen extends StatelessWidget {
  const LaporanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final selesai = state.hariIni
        .where((t) => t.status == StatusTransaksi.selesai)
        .toList();
    final grafik = _grafik7Hari(state);

    return AppPage(
      header: AppScreenHeader(
        title: 'Laporan Harian',
        subtitle: 'Hari Ini • Penggilingan Padi',
        subtitleIcon: Icons.calendar_today_rounded,
        onNotification: () {},
      ),
      children: [
        HeroSummaryCard(
          label: 'Pendapatan Ongkos Uang',
          value: 'Rp ${MillingRules.formatAngka(state.totalOngkosUang)}',
          pillLabel:
              'Natura ${MillingRules.formatAngka(state.totalOngkosNatura)} kg',
          footer: Text(
            'Total Gabah Digiling: '
            '${MillingRules.formatAngka(state.totalGabah)} kg '
            '(${state.jumlahBatchSelesai} batch selesai)',
            style: AppText.caption.copyWith(color: AppColors.onPrimary),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Hasil Beras (62%)',
                value: '${MillingRules.formatAngka(state.totalBeras)} kg',
              ),
            ),
            const SizedBox(width: AppSizes.cardGap),
            Expanded(
              child: StatCard(
                label: 'Stok Dedak (8%)',
                value: '${MillingRules.formatAngka(state.totalDedak)} kg',
              ),
            ),
          ],
        ),
        if (state.jumlahGabahDitolak > 0)
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Gabah Ditolak', style: AppText.caption),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${state.jumlahGabahDitolak} catatan • '
                        '${MillingRules.formatAngka(state.totalGabahDitolak)} kg',
                        style: AppText.body.copyWith(color: AppColors.errorFg),
                      ),
                    ],
                  ),
                ),
                const StatusChip(status: 'ditolak'),
              ],
            ),
          ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Grafik Hasil Beras', style: AppText.heading),
                      const SizedBox(height: AppSpacing.xs),
                      Text('7 hari terakhir (kg)', style: AppText.caption),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      'Avg ${MillingRules.formatAngka(_rataRata(grafik))} kg',
                      style: AppText.caption,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.cardGap),
              Container(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: BarChartSimple(values: grafik),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Rincian Hari Ini', style: AppText.heading),
            const SizedBox(height: AppSizes.cardGap),
            if (state.status == StatusData.loading)
              const LoadingView()
            else if (selesai.isEmpty)
              const EmptyState(
                title: 'Belum Ada Transaksi Selesai',
                message:
                    'Laporan harian akan terisi setelah ada gabah yang selesai digiling.',
                icon: Icons.bar_chart_rounded,
                assetPath:
                    'assets/images/illustrations/empty_laporan_illustration.jpg',
              )
            else
              CardList(
                children: [for (final t in selesai) _RincianCard(transaksi: t)],
              ),
          ],
        ),
      ],
    );
  }

  /// Total beras per hari untuk 7 hari terakhir (hari ini di kolom terakhir).
  List<double> _grafik7Hari(AppState state) {
    final now = DateTime.now();
    final hasil = <double>[];
    for (var i = 6; i >= 0; i--) {
      final hari = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: i));
      final total = state.daftarTransaksi
          .where(
            (t) =>
                t.status != StatusTransaksi.ditolak &&
                t.tanggal.year == hari.year &&
                t.tanggal.month == hari.month &&
                t.tanggal.day == hari.day,
          )
          .fold<double>(0, (sum, t) => sum + t.hasilBeras);
      hasil.add(total);
    }
    return hasil;
  }

  double _rataRata(List<double> grafik) {
    if (grafik.isEmpty) return 0;
    return grafik.reduce((a, b) => a + b) / grafik.length;
  }
}

/// Kartu statistik ringkas untuk dua angka kunci laporan.
class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.caption),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: AppText.title.copyWith(color: AppColors.primary)),
        ],
      ),
    );
  }
}

class _RincianCard extends StatelessWidget {
  const _RincianCard({required this.transaksi});

  final TransaksiGabah transaksi;

  @override
  Widget build(BuildContext context) {
    final natura = transaksi.metode == MetodeOngkos.natura;
    return AppCard(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(transaksi.petaniNama, style: AppText.heading),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${MillingRules.formatAngka(transaksi.beratGabah)} kg gabah • '
                      '${natura ? 'Bayar Natura' : 'Bayar Uang'}',
                      style: AppText.caption,
                    ),
                  ],
                ),
              ),
              const StatusChip(status: 'selesai'),
            ],
          ),
          const SizedBox(height: AppSizes.cardGap),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Mini(
                    label: 'Beras',
                    value:
                        '${MillingRules.formatAngka(transaksi.berasDibawaPetani)} kg',
                  ),
                ),
                Expanded(
                  child: _Mini(
                    label: 'Dedak',
                    value: '${MillingRules.formatAngka(transaksi.dedak)} kg',
                  ),
                ),
                Expanded(
                  child: _Mini(
                    label: 'Ongkos',
                    value: natura
                        ? '${MillingRules.formatAngka(transaksi.ongkosNatura)} kg'
                        : 'Rp ${MillingRules.formatAngka(transaksi.ongkosUang)}',
                    alignEnd: true,
                    valueColor: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  const _Mini({
    required this.label,
    required this.value,
    this.alignEnd = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool alignEnd;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.caption),
        const SizedBox(height: AppSpacing.xs),
        Text(value, style: AppText.body.copyWith(color: valueColor)),
      ],
    );
  }
}
