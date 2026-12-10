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
import '../widgets/app_text_field.dart';
import '../widgets/error_banner.dart';
import '../widgets/info_row.dart';
import '../widgets/metode_ongkos_toggle.dart';
import '../widgets/status_chip.dart';

/// Form penerimaan gabah + estimasi hasil giling langsung.
/// Kadar air di atas batas tetap disimpan dengan status "Ditolak".
class TerimaGabahScreen extends StatefulWidget {
  const TerimaGabahScreen({super.key});

  @override
  State<TerimaGabahScreen> createState() => _TerimaGabahScreenState();
}

class _TerimaGabahScreenState extends State<TerimaGabahScreen> {
  final _berat = TextEditingController();
  final _kadarAir = TextEditingController();

  int? _petaniId;
  MetodeOngkos _metode = MetodeOngkos.uang;
  String? _errBerat;
  String? _errKadarAir;
  String? _errPetani;

  @override
  void dispose() {
    _berat.dispose();
    _kadarAir.dispose();
    super.dispose();
  }

  double get _beratValue => double.tryParse(_berat.text.trim()) ?? 0;
  double get _kadarValue => double.tryParse(_kadarAir.text.trim()) ?? 0;

  /// Kadar air di atas batas: input sah, tapi gabah tidak boleh digiling.
  bool get _kadarAman => MillingRules.kadarAirBolehGiling(_kadarValue);

  /// Status transaksi hasil form: kadar air di atas batas -> disimpan Ditolak.
  StatusTransaksi get _status =>
      MillingRules.statusUntukKadarAir(_kadarValue);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return AppFormScaffold(
      title: 'Terima Gabah',
      subtitle: 'Transaksi Baru',
      actionLabel: _kadarAman ? 'Simpan Gabah' : 'Catat sebagai Ditolak',
      onBack: () => context.pop(),
      onAction: _simpan,
      children: [
        AppCard.elevated(
          child: Column(
            children: [
              AppSelectField(
                label: 'Petani',
                value: _petaniId,
                errorText: _errPetani,
                items: [
                  for (final p in state.daftarPetani)
                    DropdownMenuItem(
                      value: p.id,
                      child: Text(
                        '${p.nama} — ${p.subak}',
                        style: AppText.body,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _petaniId = v),
              ),
              const SizedBox(height: AppSizes.sectionGap),
              AppTextField(
                label: 'Berat Gabah (kg)',
                controller: _berat,
                hint: 'Contoh: 1000',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                errorText: _errBerat,
                helperText: 'Masukkan berat bersih gabah dalam kg',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSizes.sectionGap),
              AppTextField(
                label: 'Kadar Air (%)',
                controller: _kadarAir,
                hint: 'Maksimal 14%',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                errorText: _errKadarAir,
                helperText:
                    'Batas maksimal kadar air untuk digiling adalah 14%',
                onChanged: (_) => setState(() {}),
              ),
              if (!_kadarAman && _kadarValue > 0) ...[
                const SizedBox(height: AppSizes.sectionGap),
                ErrorBanner(
                  message: MillingRules.pesanKadarAir(_kadarValue) ?? '',
                ),
              ],
              const SizedBox(height: AppSizes.sectionGap),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Metode Ongkos Giling', style: AppText.caption),
                  const SizedBox(height: AppSpacing.sm),
                  MetodeOngkosToggle(
                    value: _metode == MetodeOngkos.uang ? 0 : 1,
                    onChanged: (i) => setState(
                      () => _metode = i == 0
                          ? MetodeOngkos.uang
                          : MetodeOngkos.natura,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        AppCard.elevated(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Estimasi Hasil', style: AppText.heading),
                  StatusChip(status: _kadarAman ? 'diterima' : 'ditolak'),
                ],
              ),
              const SizedBox(height: AppSizes.cardGap),
              InfoGrid(
                items: [
                  InfoItem(
                    'Hasil Beras (62%)',
                    '${MillingRules.formatAngka(MillingRules.hasilBeras(_beratValue))} kg',
                    valueColor: AppColors.primary,
                  ),
                  InfoItem(
                    'Dedak Pabrik (8%)',
                    '${MillingRules.formatAngka(MillingRules.dedak(_beratValue))} kg',
                  ),
                  InfoItem(
                    'Ongkos Giling',
                    _metode == MetodeOngkos.uang
                        ? 'Rp ${MillingRules.formatAngka(MillingRules.ongkosUang(_beratValue))}'
                        : '${MillingRules.formatAngka(MillingRules.ongkosNatura(MillingRules.hasilBeras(_beratValue)))} kg beras',
                  ),
                  InfoItem(
                    'Dibawa Petani',
                    '${MillingRules.formatAngka(MillingRules.berasDibawaPetani(_beratValue, _metode))} kg',
                    valueColor: AppColors.successFg,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _simpan() async {
    final state = context.read<AppState>();
    setState(() {
      _errBerat = _beratValue <= 0
          ? 'Berat gabah wajib diisi lebih dari 0 kg.'
          : null;
      // Hanya bentuk input yang divalidasi; kadar air di atas batas tetap disimpan.
      _errKadarAir = _kadarValue < 0 || _kadarValue > 100
          ? 'Masukkan kadar air antara 0 sampai 100.'
          : null;
      _errPetani = _petaniId == null
          ? 'Pilih petani pemilik gabah terlebih dahulu.'
          : null;
    });
    if (_errBerat != null || _errKadarAir != null || _errPetani != null) return;

    final kode = await state.kodeBerikutnya();
    try {
      await state.simpanTransaksi(
        TransaksiGabah(
          kode: kode,
          petaniId: _petaniId!,
          beratGabah: _beratValue,
          kadarAir: _kadarValue,
          metode: _metode,
          status: _status,
          tanggal: DateTime.now(),
        ),
      );
    } catch (_) {
      if (mounted) {
        await showAppFlashDialog(
          context,
          kind: FlashKind.gagal,
          title: 'Gagal Menyimpan Data',
          message:
              'Penyimpanan perangkat tidak merespons. Periksa ruang penyimpanan lalu coba lagi.',
          actionLabel: 'Coba Lagi',
          onAction: _simpan,
        );
      }
      return;
    }

    if (!mounted) return;
    if (_status == StatusTransaksi.ditolak) {
      await showAppFlashDialog(
        context,
        kind: FlashKind.peringatan,
        title: 'Kadar Air Melebihi 14%',
        message:
            'Kadar air tercatat ${MillingRules.formatAngka(_kadarValue)}%. '
            'Gabah sebaiknya dijemur dulu sebelum digiling.',
        actionLabel: 'Mengerti',
      );
    } else {
      await showAppFlashDialog(
        context,
        kind: FlashKind.sukses,
        title: 'Gabah Diterima',
        message:
            'Gabah ${MillingRules.formatAngka(_beratValue)} kg sudah masuk '
            'antrean giling hari ini.',
        actionLabel: 'Mengerti',
      );
    }
    if (mounted) context.pop();
  }
}
