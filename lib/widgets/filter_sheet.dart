import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'primary_button.dart';

/// Filter gabah: status + kadar air (koleksi pop-up Stitch).
class GabahFilter {
  const GabahFilter({this.status = 'Semua', this.kadarAir = 'Semua'});

  final String status;
  final String kadarAir;

  GabahFilter copyWith({String? status, String? kadarAir}) => GabahFilter(
    status: status ?? this.status,
    kadarAir: kadarAir ?? this.kadarAir,
  );
}

/// Opsi urutan daftar petani.
enum UrutkanPetani { nama, gabah, transaksi, terbaru }

/// Pilihan urutan + arah (A-Z atau Z-A).
class UrutanPilihan {
  const UrutanPilihan({this.opsi = UrutkanPetani.nama, this.turun = false});

  final UrutkanPetani opsi;
  final bool turun;
}

/// Pop-up "Filter Gabah": kelompok status dan kadar air.
Future<GabahFilter?> showFilterGabahSheet(
  BuildContext context, {
  GabahFilter? awal,
}) {
  return showModalBottomSheet<GabahFilter>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    ),
    builder: (ctx) => _FilterGabahSheet(awal: awal ?? const GabahFilter()),
  );
}

/// Pop-up "Urutkan Petani": daftar pilihan urutan.
Future<UrutanPilihan?> showUrutkanPetaniSheet(
  BuildContext context, {
  UrutanPilihan? awal,
}) {
  return showModalBottomSheet<UrutanPilihan>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    ),
    builder: (ctx) => _UrutkanPetaniSheet(awal: awal ?? const UrutanPilihan()),
  );
}

class _FilterGabahSheet extends StatefulWidget {
  const _FilterGabahSheet({required this.awal});

  final GabahFilter awal;

  @override
  State<_FilterGabahSheet> createState() => _FilterGabahSheetState();
}

class _FilterGabahSheetState extends State<_FilterGabahSheet> {
  static const _statusItems = ['Semua', 'Diterima', 'Selesai', 'Ditolak'];
  static const _kadarItems = ['Semua', 'Kering ≤ 14%', 'Basah > 14%'];

  late GabahFilter _filter = widget.awal;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Filter Gabah', style: AppText.heading),
                const Spacer(),
                TextButton(
                  onPressed: () => setState(
                    () => _filter = const GabahFilter(),
                  ),
                  child: Text(
                    'Reset',
                    style: AppText.caption.copyWith(color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Status', style: AppText.caption),
            const SizedBox(height: AppSpacing.sm),
            _ChipGrup(
              items: _statusItems,
              selected: _filter.status,
              onSelected: (v) => setState(() => _filter = _filter.copyWith(status: v)),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Kadar Air', style: AppText.caption),
            const SizedBox(height: AppSpacing.sm),
            _ChipGrup(
              items: _kadarItems,
              selected: _filter.kadarAir,
              onSelected: (v) =>
                  setState(() => _filter = _filter.copyWith(kadarAir: v)),
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Terapkan Filter',
              onPressed: () => Navigator.pop(context, _filter),
            ),
          ],
        ),
      ),
    );
  }
}

class _UrutkanPetaniSheet extends StatefulWidget {
  const _UrutkanPetaniSheet({required this.awal});

  final UrutanPilihan awal;

  @override
  State<_UrutkanPetaniSheet> createState() => _UrutkanPetaniSheetState();
}

class _UrutkanPetaniSheetState extends State<_UrutkanPetaniSheet> {
  late UrutanPilihan _pilihan = widget.awal;

  static const _label = {
    UrutkanPetani.nama: 'Nama Petani (A – Z)',
    UrutkanPetani.gabah: 'Gabah Terbanyak (kg)',
    UrutkanPetani.transaksi: 'Transaksi Terbanyak',
    UrutkanPetani.terbaru: 'Terbaru Ditambahkan',
  };

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Urutkan Petani', style: AppText.heading),
                const Spacer(),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 32,
                    height: 32,
                    child: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            for (final opsi in UrutkanPetani.values)
              _BarisUrutkan(
                label: _label[opsi]!,
                aktif: _pilihan.opsi == opsi,
                withArah: opsi == UrutkanPetani.nama,
                turun: _pilihan.turun,
                onTap: () => setState(() {
                  _pilihan = UrutanPilihan(
                    opsi: opsi,
                    turun: opsi == UrutkanPetani.nama ? _pilihan.turun : false,
                  );
                }),
                onBalikArah: () => setState(
                  () => _pilihan = UrutanPilihan(
                    opsi: UrutkanPetani.nama,
                    turun: !_pilihan.turun,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Terapkan Urutan',
              onPressed: () => Navigator.pop(context, _pilihan),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarisUrutkan extends StatelessWidget {
  const _BarisUrutkan({
    required this.label,
    required this.aktif,
    required this.withArah,
    required this.turun,
    required this.onTap,
    required this.onBalikArah,
  });

  final String label;
  final bool aktif;
  final bool withArah;
  final bool turun;
  final VoidCallback onTap;
  final VoidCallback onBalikArah;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppText.body.copyWith(
                  fontWeight: aktif ? FontWeight.w700 : FontWeight.w400,
                  color: aktif ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ),
            if (withArah)
              InkWell(
                onTap: onBalikArah,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: Icon(
                    turun
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kumpulan chip pill dalam grid dua kolom.
class _ChipGrup extends StatelessWidget {
  const _ChipGrup({
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final List<String> items;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final item in items)
          InkWell(
            onTap: () => onSelected(item),
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: Container(
              height: AppSizes.chipHeight,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              decoration: BoxDecoration(
                color: item == selected
                    ? AppColors.primary
                    : AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                item,
                style: AppText.caption.copyWith(
                  color: item == selected
                      ? AppColors.onPrimary
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
