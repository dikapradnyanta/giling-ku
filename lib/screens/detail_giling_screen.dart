import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../logic/milling_rules.dart';
import '../models/transaksi_gabah.dart';
import '../state/app_state.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/app_dialog.dart';
import '../widgets/app_form_scaffold.dart';
import '../widgets/error_banner.dart';
import '../widgets/info_row.dart';
import '../widgets/metode_ongkos_toggle.dart';
import '../widgets/progress_track.dart';
import '../widgets/status_chip.dart';

/// Detail proses giling: pilih ongkos, konfirmasi, lalu selesaikan.
class DetailGilingScreen extends StatefulWidget {
  const DetailGilingScreen({super.key, required this.id});

  final int id;

  @override
  State<DetailGilingScreen> createState() => _DetailGilingScreenState();
}

class _DetailGilingScreenState extends State<DetailGilingScreen> {
  /// Kosong = pakai metode dari transaksi (pilihan di form Terima Gabah).
  MetodeOngkos? _metode;

  TransaksiGabah? _cari() {
    final state = context.read<AppState>();
    final daftar = state.daftarTransaksi.where((t) => t.id == widget.id);
    return daftar.isEmpty ? null : daftar.first;
  }

  @override
  Widget build(BuildContext context) {
    final transaksi = _cari();
    if (transaksi == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Proses Giling')),
        body: const Center(
          child: Text('Data transaksi tidak ditemukan.', style: AppText.body),
        ),
      );
    }

    final metode = _metode ?? transaksi.metode;

    // Gabah ditolak (kadar air di atas batas) tidak bisa masuk proses giling.
    if (transaksi.status == StatusTransaksi.ditolak) {
      return AppFormScaffold.plain(
        title: 'Gabah Ditolak',
        subtitle: 'Tidak Bisa Digiling',
        actionLabel: 'Kembali',
        onBack: () => context.pop(),
        onAction: () => context.pop(),
        children: [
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
                        Text(transaksi.kode, style: AppText.heading),
                        const SizedBox(height: AppSpacing.xs),
                        Text(transaksi.petaniNama, style: AppText.caption),
                      ],
                    ),
                    const StatusChip(status: 'ditolak'),
                  ],
                ),
                const SizedBox(height: AppSizes.cardGap),
                ErrorBanner(
                  message: MillingRules.pesanKadarAir(transaksi.kadarAir) ?? '',
                ),
                const SizedBox(height: AppSizes.cardGap),
                InfoRow(
                  label: 'Berat Gabah',
                  value: '${MillingRules.formatAngka(transaksi.beratGabah)} kg',
                ),
                const SizedBox(height: AppSpacing.sm),
                InfoRow(
                  label: 'Kadar Air',
                  value: '${MillingRules.formatAngka(transaksi.kadarAir)}%',
                  valueStyle: AppText.body.copyWith(color: AppColors.errorFg),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return AppFormScaffold.plain(
      title: 'Detail Proses Giling',
      subtitle: 'Status Antrean',
      actionLabel: 'Selesaikan Giling',
      onBack: () => context.pop(),
      onAction: () => _selesai(context, transaksi),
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
                        Text(transaksi.kode, style: AppText.heading),
                      ],
                    ),
                  ),
                  StatusChip(
                    status: transaksi.status == StatusTransaksi.selesai
                        ? 'selesai'
                        : 'diterima',
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.cardGap),
              const ProgressTrack(
                labels: ['Diterima', 'Siap Giling', 'Selesai'],
                activeStep: 1,
              ),
            ],
          ),
        ),
        AppCard(
          child: Column(
            children: [
              const DividerHeading(text: 'Rincian Giling'),
              const SizedBox(height: AppSizes.cardGap),
              InfoRow(label: 'Petani', value: transaksi.petaniNama),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(label: 'Subak', value: transaksi.petaniSubak),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(
                label: 'Berat Gabah',
                value: '${MillingRules.formatAngka(transaksi.beratGabah)} kg',
              ),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(
                label: 'Kadar Air',
                value:
                    '${MillingRules.formatAngka(transaksi.kadarAir)}% (Aman)',
                valueStyle: AppText.body.copyWith(color: AppColors.successFg),
              ),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(
                label: 'Hasil Beras (62%)',
                value: '${MillingRules.formatAngka(transaksi.hasilBeras)} kg',
                valueStyle: AppText.heading.copyWith(color: AppColors.primary),
                divided: true,
              ),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(
                label: 'Dedak Pabrik (8%)',
                value: '${MillingRules.formatAngka(transaksi.dedak)} kg',
              ),
            ],
          ),
        ),
        AppCard(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Metode Ongkos Giling', style: AppText.heading),
              ),
              const SizedBox(height: AppSizes.cardGap),
              MetodeOngkosToggle(
                value: metode == MetodeOngkos.uang ? 0 : 1,
                onChanged: (i) => setState(
                  () => _metode = i == 0
                      ? MetodeOngkos.uang
                      : MetodeOngkos.natura,
                ),
              ),
              const SizedBox(height: AppSizes.cardGap),
              Container(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: InfoGrid(
                  items: [
                    InfoItem(
                      'Ongkos Pabrik',
                      metode == MetodeOngkos.uang
                          ? 'Rp ${MillingRules.formatAngka(transaksi.ongkosUang)}'
                          : '${MillingRules.formatAngka(transaksi.ongkosNatura)} kg beras',
                    ),
                    InfoItem(
                      'Dibawa Petani',
                      '${MillingRules.formatAngka(MillingRules.berasDibawaPetani(transaksi.beratGabah, metode))} kg',
                      valueColor: AppColors.successFg,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _selesai(BuildContext context, TransaksiGabah transaksi) async {
    final state = context.read<AppState>();
    final boleh = await showAppConfirmDialog(
      context,
      title: 'Selesaikan Proses Giling?',
      message:
          'Hasil beras dan dedak akan langsung dicatat ke laporan harian.',
      highlight:
          '${MillingRules.formatAngka(transaksi.hasilBeras)} kg beras • '
          '${MillingRules.formatAngka(transaksi.dedak)} kg dedak',
      cancelLabel: 'Periksa Lagi',
      confirmLabel: 'Ya, Selesaikan',
    );
    if (!boleh || !context.mounted) return;

    try {
      await state.simpanTransaksi(
        transaksi.copyWith(
          metode: _metode ?? transaksi.metode,
          status: StatusTransaksi.selesai,
        ),
      );
    } catch (_) {
      if (context.mounted) {
        await showAppFlashDialog(
          context,
          kind: FlashKind.gagal,
          title: 'Gagal Menyimpan Data',
          message:
              'Penyimpanan perangkat tidak merespons. Periksa ruang penyimpanan lalu coba lagi.',
          actionLabel: 'Coba Lagi',
          onAction: () => _selesai(context, transaksi),
        );
      }
      return;
    }

    if (!context.mounted) return;
    await showAppFlashDialog(
      context,
      kind: FlashKind.sukses,
      title: 'Proses Giling Disimpan',
      message:
          'Hasil beras ${MillingRules.formatAngka(transaksi.hasilBeras)} kg '
          'dan ongkos giling sudah masuk ke laporan harian.',
      actionLabel: 'Lihat Hasil Giling',
      onAction: () => context.pushReplacement('/gabah/${transaksi.id}/selesai'),
    );
  }
}

/// Judul bagian dengan garis pemisah di bawah.
class DividerHeading extends StatelessWidget {
  const DividerHeading({super.key, required this.text});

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
