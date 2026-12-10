import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../logic/milling_rules.dart';
import '../models/petani.dart';
import '../state/app_state.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/app_dialog.dart';
import '../widgets/app_page.dart';
import '../widgets/app_screen_header.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/primary_button.dart';
import '../widgets/secondary_button.dart';
import '../widgets/state_views.dart';
import '../widgets/tertiary_button.dart';

class PetaniScreen extends StatefulWidget {
  const PetaniScreen({super.key});

  @override
  State<PetaniScreen> createState() => _PetaniScreenState();
}

class _PetaniScreenState extends State<PetaniScreen> {
  String _cari = '';
  UrutanPilihan _urutan = const UrutanPilihan();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final bobot = state.gabahPerPetani;
    final transaksi = state.transaksiPerPetani;
    final daftar = state.daftarPetani
        .where(
          (p) =>
              _cari.isEmpty ||
              p.nama.toLowerCase().contains(_cari) ||
              p.subak.toLowerCase().contains(_cari),
        )
        .toList()
      ..sort((a, b) {
        switch (_urutan.opsi) {
          case UrutkanPetani.nama:
            final banding = a.nama.toLowerCase().compareTo(
              b.nama.toLowerCase(),
            );
            return _urutan.turun ? -banding : banding;
          case UrutkanPetani.gabah:
            return (bobot[b.id ?? 0] ?? 0).compareTo(bobot[a.id ?? 0] ?? 0);
          case UrutkanPetani.transaksi:
            return (transaksi[b.id ?? 0] ?? 0).compareTo(
              transaksi[a.id ?? 0] ?? 0,
            );
          case UrutkanPetani.terbaru:
            return (b.id ?? 0).compareTo(a.id ?? 0);
        }
      });

    return AppPage(
      header: AppScreenHeader(
        title: 'Daftar Petani',
        subtitle: '${state.daftarPetani.length} Petani Terdaftar',
        subtitleIcon: Icons.groups_rounded,
        onNotification: () {},
      ),
      children: [
        AppSearchBar(
          hint: 'Cari nama petani atau subak...',
          actionIcon: Icons.sort_rounded,
          onChanged: (v) => setState(() => _cari = v.toLowerCase()),
          onAction: () async {
            final hasil = await showUrutkanPetaniSheet(context, awal: _urutan);
            if (hasil != null) setState(() => _urutan = hasil);
          },
        ),
        PrimaryButton(
          label: 'Tambah Petani',
          icon: Icons.person_add_rounded,
          onPressed: () => context.push('/petani/tambah'),
        ),
        if (state.status == StatusData.loading)
          const LoadingView()
        else if (daftar.isEmpty && _cari.isNotEmpty)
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
              onPressed: () => setState(() => _cari = ''),
            ),
          )
        else if (daftar.isEmpty)
          EmptyState(
            title: 'Belum Ada Data Petani',
            message:
                'Tambahkan data petani agar pencatatan gabah masuk lebih cepat.',
            icon: Icons.groups_rounded,
            assetPath:
                'assets/images/illustrations/empty_petani_illustration.jpg',
            action: SecondaryButton(
              label: 'Tambah Petani',
              icon: Icons.person_add_rounded,
              onPressed: () => context.push('/petani/tambah'),
            ),
          )
        else
          CardList(
            children: [
              for (final p in daftar)
                _PetaniCard(
                  petani: p,
                  totalGabah: bobot[p.id ?? 0] ?? 0,
                  jumlahTransaksi: transaksi[p.id ?? 0] ?? 0,
                  onUbah: () => context.push('/petani/${p.id}/ubah'),
                  onHapus: () => _konfirmasiHapus(context, p),
                ),
            ],
          ),
      ],
    );
  }

  Future<void> _konfirmasiHapus(BuildContext context, Petani petani) async {
    final state = context.read<AppState>();
    final boleh = await showAppConfirmDialog(
      context,
      title: 'Hapus Data Petani?',
      message: 'Data berikut akan dihapus permanen dari daftar.',
      highlight: petani.nama,
      cancelLabel: 'Tidak, Simpan',
      confirmLabel: 'Ya, Hapus!',
      destructive: true,
      emblemAsset: 'assets/images/dialogs/emblem_danger.svg',
    );
    if (boleh && petani.id != null) {
      await state.hapusPetani(petani.id!);
    }
  }
}

class _PetaniCard extends StatelessWidget {
  const _PetaniCard({
    required this.petani,
    required this.totalGabah,
    required this.jumlahTransaksi,
    required this.onUbah,
    required this.onHapus,
  });

  final Petani petani;
  final double totalGabah;
  final int jumlahTransaksi;
  final VoidCallback onUbah;
  final VoidCallback onHapus;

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
                    Text(petani.nama, style: AppText.heading),
                    const SizedBox(height: AppSpacing.xs),
                    Text(petani.subak, style: AppText.caption),
                  ],
                ),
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
                  '${MillingRules.formatAngka(totalGabah)} kg',
                  style: AppText.caption,
                ),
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
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('No. Telepon', style: AppText.caption),
                      const SizedBox(height: AppSpacing.xs),
                      Text(petani.telepon, style: AppText.body),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Transaksi', style: AppText.caption),
                    const SizedBox(height: AppSpacing.xs),
                    Text('$jumlahTransaksi kali', style: AppText.body),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.cardGap),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconAction(
                  icon: Icons.edit_rounded,
                  label: 'Ubah data petani',
                  onTap: onUbah,
                ),
                const SizedBox(width: AppSpacing.sm),
                IconAction(
                  icon: Icons.delete_rounded,
                  label: 'Hapus data petani',
                  onTap: onHapus,
                  background: AppColors.errorBg,
                  foreground: AppColors.errorFg,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol ikon untuk aksi kartu (ubah / hapus).
class IconAction extends StatelessWidget {
  const IconAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          width: AppSizes.minTap,
          height: AppSizes.minTap,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background ?? AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(
            icon,
            size: 20,
            color: foreground ?? AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
