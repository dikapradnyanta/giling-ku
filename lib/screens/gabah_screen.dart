import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../logic/milling_rules.dart';
import '../models/transaksi_gabah.dart';
import '../state/app_state.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/app_page.dart';
import '../widgets/app_screen_header.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/filter_chip_row.dart';
import '../widgets/primary_button.dart';
import '../widgets/secondary_button.dart';
import '../widgets/state_views.dart';
import '../widgets/status_chip.dart';
import '../widgets/tertiary_button.dart';

class GabahScreen extends StatefulWidget {
  const GabahScreen({super.key});

  @override
  State<GabahScreen> createState() => _GabahScreenState();
}

class _GabahScreenState extends State<GabahScreen> {
  String _cari = '';
  String _filter = 'Semua';

  static const _filterItems = ['Semua', 'Diterima', 'Selesai', 'Ditolak'];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final daftar = state.daftarTransaksi.where((t) {
      final cocokCari =
          _cari.isEmpty ||
          t.kode.toLowerCase().contains(_cari) ||
          t.petaniNama.toLowerCase().contains(_cari);
      final cocokFilter = switch (_filter) {
        'Diterima' => t.status == StatusTransaksi.diterima,
        'Selesai' => t.status == StatusTransaksi.selesai,
        'Ditolak' => t.status == StatusTransaksi.ditolak,
        _ => true,
      };
      return cocokCari && cocokFilter;
    }).toList();

    return AppPage(
      header: AppScreenHeader(
        title: 'Daftar Gabah',
        subtitle:
            '${state.daftarTransaksi.length} Transaksi • Batas Kadar Air 14%',
        subtitleIcon: Icons.grain_rounded,
        onNotification: () {},
      ),
      children: [
        AppSearchBar.accent(
          hint: 'Cari kode gabah atau petani...',
          actionIcon: Icons.add_rounded,
          onAction: () => context.push('/gabah/terima'),
          onChanged: (v) => setState(() => _cari = v.toLowerCase()),
        ),
        FilterChipRow(
          items: _filterItems,
          selected: _filter,
          onSelected: (v) => setState(() => _filter = v),
        ),
        if (state.status == StatusData.loading)
          const LoadingView()
        else if (daftar.isEmpty && state.daftarTransaksi.isNotEmpty)
          EmptyState(
            title: 'Data Tidak Ditemukan',
            message:
                'Coba ubah kata kunci pencarian atau pilih filter status lainnya.',
            icon: Icons.search_off_rounded,
            assetPath:
                'assets/images/illustrations/empty_search_illustration.jpg',
            action: TertiaryButton(
              label: 'Reset Filter',
              icon: Icons.restart_alt_rounded,
              onPressed: () => setState(() {
                _cari = '';
                _filter = 'Semua';
              }),
            ),
          )
        else if (daftar.isEmpty)
          EmptyState(
            title: 'Belum Ada Data Gabah',
            message:
                'Catat gabah yang masuk hari ini untuk mulai menghitung hasil beras dan dedak.',
            icon: Icons.grain_rounded,
            assetPath: 'assets/images/illustrations/empty_gabah_illustration.jpg',
            action: PrimaryButton(
              label: 'Terima Gabah',
              icon: Icons.add_rounded,
              onPressed: () => context.push('/gabah/terima'),
            ),
          )
        else
          CardList(
            children: [for (final t in daftar) _TransaksiCard(transaksi: t)],
          ),
      ],
    );
  }
}

class _TransaksiCard extends StatelessWidget {
  const _TransaksiCard({required this.transaksi});

  final TransaksiGabah transaksi;

  @override
  Widget build(BuildContext context) {
    final ditolak = transaksi.status == StatusTransaksi.ditolak;
    final selesai = transaksi.status == StatusTransaksi.selesai;
    final natura = transaksi.metode == MetodeOngkos.natura;
    final statusLabel = switch (transaksi.status) {
      StatusTransaksi.diterima => 'diterima',
      StatusTransaksi.selesai => 'selesai',
      StatusTransaksi.ditolak => 'ditolak',
    };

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
                    Text(
                      '${transaksi.kode} • Hari Ini',
                      style: AppText.caption,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(transaksi.petaniNama, style: AppText.heading),
                  ],
                ),
              ),
              StatusChip(status: statusLabel),
            ],
          ),
          const SizedBox(height: AppSizes.cardGap),
          if (ditolak)
            Container(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Text(
                MillingRules.pesanKadarAir(transaksi.kadarAir) ?? '',
                style: AppText.body.copyWith(color: AppColors.errorFg),
              ),
            )
          else ...[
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
                        Text(
                          selesai ? 'Dibawa Petani' : 'Gabah & Kadar Air',
                          style: AppText.caption,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          selesai
                              ? '${MillingRules.formatAngka(transaksi.berasDibawaPetani)} kg beras'
                              : '${MillingRules.formatAngka(transaksi.beratGabah)} kg • '
                                    '${MillingRules.formatAngka(transaksi.kadarAir)}%',
                          style: AppText.body,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        selesai
                            ? (natura ? 'Ongkos Natura' : 'Ongkos Uang')
                            : 'Estimasi Beras',
                        style: AppText.caption,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        selesai
                            ? (natura
                                  ? '${MillingRules.formatAngka(transaksi.ongkosNatura)} kg beras'
                                  : 'Rp ${MillingRules.formatAngka(transaksi.ongkosUang)}')
                            : '${MillingRules.formatAngka(transaksi.hasilBeras)} kg',
                        style: AppText.body,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!selesai) ...[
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
                    onPressed: () =>
                        context.push('/gabah/${transaksi.id}/detail'),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
