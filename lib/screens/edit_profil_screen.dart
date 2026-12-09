import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/app_form_scaffold.dart';
import '../widgets/app_text_field.dart';
import '../widgets/operator_avatar.dart';

/// Edit Profil: ubah nama operator, nama penggilingan, lokasi, dan telepon.
class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({super.key});

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final _nama = TextEditingController();
  final _penggilingan = TextEditingController();
  final _lokasi = TextEditingController();
  final _telepon = TextEditingController();

  String? _errNama;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _nama.text = state.namaOperator;
    _penggilingan.text = state.namaPenggilingan;
    _lokasi.text = state.lokasi;
    _telepon.text = state.teleponOperator;
  }

  @override
  void dispose() {
    _nama.dispose();
    _penggilingan.dispose();
    _lokasi.dispose();
    _telepon.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final nama = _nama.text.trim();
    setState(() {
      _errNama = nama.length < 3 ? 'Nama operator wajib diisi.' : null;
    });
    if (_errNama != null) return;

    await context.read<AppState>().simpanProfil(
      nama: nama,
      penggilingan: _penggilingan.text.trim(),
      lokasi: _lokasi.text.trim(),
      telepon: _telepon.text.trim(),
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return AppFormScaffold.plain(
      title: 'Edit Profil',
      subtitle: 'Data Operator',
      actionLabel: 'Simpan Perubahan',
      onBack: () => context.pop(),
      onAction: _simpan,
      children: [
        AppCard(
          child: Row(
            children: [
              const OperatorAvatar(size: 64),
              const SizedBox(width: AppSizes.cardGap),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Foto Operator', style: AppText.caption),
                  const SizedBox(height: AppSpacing.xs),
                  // TODO(asset): ganti foto operator dari galeri saat ada fitur picker gambar.
                  Text('Foto bawaan aplikasi', style: AppText.body),
                ],
              ),
            ],
          ),
        ),
        AppCard(
          child: Column(
            children: [
              AppTextField(
                label: 'Nama Operator',
                controller: _nama,
                hint: 'Contoh: I Komang Dika',
                errorText: _errNama,
                onChanged: (_) => setState(() => _errNama = null),
              ),
              const SizedBox(height: AppSizes.sectionGap),
              AppTextField(
                label: 'Nama Penggilingan',
                controller: _penggilingan,
                hint: 'Contoh: Penggilingan Padi Suka Maju',
              ),
              const SizedBox(height: AppSizes.sectionGap),
              AppTextField(
                label: 'Lokasi / Wilayah',
                controller: _lokasi,
                hint: 'Contoh: Tabanan, Bali',
              ),
              const SizedBox(height: AppSizes.sectionGap),
              AppTextField(
                label: 'No. Telepon Operator',
                controller: _telepon,
                hint: 'Contoh: 081234567890',
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
