import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../logic/milling_rules.dart';
import '../models/transaksi_gabah.dart';
import '../state/app_state.dart';
import '../state/home_tabs.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';
import '../widgets/app_screen_header.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/hero_summary_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/progress_track.dart';
import '../widgets/secondary_button.dart';
import '../widgets/state_views.dart';
import '../widgets/status_chip.dart';

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  String _cari = '';
  GabahFilter _filter = const GabahFilter();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    bool cocok(TransaksiGabah t) {
      if (!(_cari.isEmpty ||
          t.kode.toLowerCase().contains(_cari) ||
          t.petaniNama.toLowerCase().contains(_cari))) {
        return false;
      }
      // Filter dari pop-up filter (tunha status + kadar air).
      if (_filter.kadarAir == 'Kering ≤ 14%' && t.kadarAir > 14) return false;
      if (_filter.kadarAir == 'Basah > 14%' && t.kadarAir <= 14) return false;
      return true;
    }

    // Status filter memilih bagian mana yang tampil.
    final tampilAntrean = _filter.status == 'Semua' || _filter.status == 'Diterima';
    final tampilAktivitas = _filter.status == 'Semua' || _filter.status == 'Selesai';

    final antrean = state.daftarTransaksi
        .where((t) => t.status == StatusTransaksi.diterima && cocok(t))
        .toList();
    final aktivitas = state.daftarTransaksi
        .where((t) => t.status == StatusTransaksi.selesai && cocok(t))
        .toList();

    return AppPage(
      header: AppScreenHeader(
        title:
            'Halo, ${state.namaOperator.isEmpty ? 'Operator' : state.namaOperator}',
        subtitle:
            '${state.namaPenggilingan.isEmpty ? 'Penggilingan Padi' : state.namaPenggilingan} • Hari Ini',
        subtitleIcon: Icons.location_on_rounded,
        onNotification: () {},
        onAvatarTap: () => context.push('/profil'),
      ),
      children: [
        HeroSummaryCard(
          label: 'Total Beras Hari Ini',
          value: '${MillingRules.formatAngka(state.totalBeras)} kg',
          pillLabel: 'Dedak ${MillingRules.formatAngka(state.totalDedak)} kg',
          primaryAction: (
            label: 'Terima Gabah',
            icon: Icons.add_rounded,
            onPressed: () => context.push('/gabah/terima'),
          ),
          secondaryAction: (
            label: 'Laporan',
            icon: Icons.bar_chart_rounded,
            onPressed: () => context.read<HomeTabs>().goto(3),
          ),
        ),
        AppSearchBar(
          hint: 'Cari petani atau kode gabah...',
          actionIcon: Icons.tune_rounded,
          onChanged: (v) => setState(() => _cari = v.toLowerCase()),
          onAction: () async {
            final hasil = await showFilterGabahSheet(context, awal: _filter);
            if (hasil != null) setState(() => _filter = hasil);
          },
        ),
        if (state.status == StatusData.loading)
          const LoadingView()
        else ...[
          if (tampilAntrean)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Antrean Giling', style: AppText.heading),
                const SizedBox(height: AppSizes.cardGap),
                if (antrean.isEmpty)
                  EmptyState(
                    title: 'Belum Ada Antrean Giling',
                    message:
                        'Catat gabah yang masuk hari ini untuk mulai menghitung hasil beras dan dedak.',
                    icon: Icons.grain_rounded,
                    assetPath:
                        'assets/images/illustrations/empty_gabah_illustration.jpg',
                    action: PrimaryButton(
                      label: 'Terima Gabah',
                      icon: Icons.add_rounded,
                      onPressed: () => context.push('/gabah/terima'),
                    ),
                  )
                else
                  CardList(
                    children: [
                      for (final t in antrean) _AntreanCard(transaksi: t),
                    ],
                  ),
              ],
            ),
          if (tampilAktivitas)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Aktivitas Terbaru', style: AppText.heading),
                    InkWell(
                      onTap: () => context.read<HomeTabs>().goto(2),
                      child: Text('Lihat Semua', style: AppText.caption),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.cardGap),
                if (aktivitas.isEmpty)
                  const EmptyState(
                    title: 'Belum Ada Aktivitas',
                    message:
                        'Gabah yang sudah selesai digiling akan muncul di sini beserta ongkosnya.',
                    icon: Icons.history_rounded,
                    assetPath:
                        'assets/images/illustrations/empty_aktivitas_illustration.jpg',
                  )
                else
                  CardList(
                    children: [
                      for (final t in aktivitas.take(3))
                        _AktivitasCard(transaksi: t),
                    ],
                  ),
              ],
            ),
        ],
      ],
    );
  }
}

class _AntreanCard extends StatelessWidget {
  const _AntreanCard({required this.transaksi});

  final TransaksiGabah transaksi;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                    Text(
                      '${transaksi.kode} • ${transaksi.petaniNama}',
                      style: AppText.heading,
                    ),
                  ],
                ),
              ),
              const StatusChip(status: 'diterima'),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Gabah & Kadar Air', style: AppText.caption),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${MillingRules.formatAngka(transaksi.beratGabah)} kg • '
                        '${MillingRules.formatAngka(transaksi.kadarAir)}%',
                        style: AppText.body,
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Estimasi Beras', style: AppText.caption),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${MillingRules.formatAngka(transaksi.hasilBeras)} kg',
                      style: AppText.body,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.cardGap),
          const ProgressTrack(
            labels: ['Diterima', 'Siap Giling', 'Selesai'],
            activeStep: 0,
          ),
          const SizedBox(height: AppSizes.cardGap),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Align(
              alignment: Alignment.centerRight,
              child: SecondaryButton(
                label: 'Proses Giling',
                onPressed: () => context.push('/gabah/${transaksi.id}/detail'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AktivitasCard extends StatelessWidget {
  const _AktivitasCard({required this.transaksi});

  final TransaksiGabah transaksi;

  @override
  Widget build(BuildContext context) {
    final ongkos = transaksi.metode == MetodeOngkos.uang
        ? 'Rp ${MillingRules.formatAngka(transaksi.ongkosUang)}'
        : '${MillingRules.formatAngka(transaksi.ongkosNatura)} kg beras';
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Petani', style: AppText.caption),
                    const SizedBox(height: AppSpacing.xs),
                    Text(transaksi.petaniNama, style: AppText.body),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Hasil Beras', style: AppText.caption),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${MillingRules.formatAngka(transaksi.berasDibawaPetani)} kg',
                    style: AppText.body,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSizes.cardGap),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const StatusChip(status: 'selesai'),
                Text('Ongkos $ongkos', style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
