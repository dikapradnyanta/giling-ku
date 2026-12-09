import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/petani.dart';
import '../state/app_state.dart';
import '../widgets/app_form_scaffold.dart';
import '../widgets/app_text_field.dart';

/// Form tambah/ubah petani. Layar form: tanpa navigasi bawah.
class FormPetaniScreen extends StatefulWidget {
  const FormPetaniScreen({super.key, this.id});

  final int? id;

  @override
  State<FormPetaniScreen> createState() => _FormPetaniScreenState();
}

class _FormPetaniScreenState extends State<FormPetaniScreen> {
  final _nama = TextEditingController();
  final _subak = TextEditingController();
  final _telepon = TextEditingController();

  String? _errNama;
  String? _errSubak;
  String? _errTelepon;

  @override
  void initState() {
    super.initState();
    if (widget.id != null) {
      final state = context.read<AppState>();
      final ada = state.daftarPetani.where((p) => p.id == widget.id);
      if (ada.isNotEmpty) {
        _nama.text = ada.first.nama;
        _subak.text = ada.first.subak;
        _telepon.text = ada.first.telepon;
      }
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _subak.dispose();
    _telepon.dispose();
    super.dispose();
  }

  bool _validasi() {
    setState(() {
      _errNama = _nama.text.trim().isEmpty
          ? 'Nama lengkap petani wajib diisi.'
          : null;
      _errSubak = _subak.text.trim().isEmpty
          ? 'Nama subak atau alamat wajib diisi.'
          : null;
      final tel = _telepon.text.trim();
      _errTelepon = tel.length < 10
          ? 'Masukkan nomor telepon minimal 10 angka.'
          : null;
    });
    return _errNama == null && _errSubak == null && _errTelepon == null;
  }

  Future<void> _simpan() async {
    if (!_validasi()) return;
    final state = context.read<AppState>();
    final lama = widget.id == null
        ? null
        : state.daftarPetani.where((p) => p.id == widget.id).firstOrNull;
    await state.simpanPetani(
      Petani(
        id: widget.id,
        nama: _nama.text.trim(),
        subak: _subak.text.trim(),
        telepon: _telepon.text.trim(),
        catatan: lama?.catatan ?? '',
      ),
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return AppFormScaffold(
      title: widget.id == null ? 'Tambah Petani' : 'Ubah Petani',
      subtitle: 'Data Petani',
      actionLabel: 'Simpan Petani',
      onBack: () => context.pop(),
      onAction: _simpan,
      children: [
        AppTextField(
          label: 'Nama Lengkap Petani',
          controller: _nama,
          hint: 'Contoh: I Wayan Sudarma',
          errorText: _errNama,
        ),
        AppTextField(
          label: 'Subak / Alamat',
          controller: _subak,
          hint: 'Contoh: Subak Suka Maju, Tabanan',
          errorText: _errSubak,
        ),
        AppTextField(
          label: 'No. Telepon',
          controller: _telepon,
          hint: 'Contoh: 081234567890',
          keyboardType: TextInputType.phone,
          errorText: _errTelepon,
        ),
      ],
    );
  }
}
