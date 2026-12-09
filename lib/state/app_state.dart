// lib/state/app_state.dart
// State management (Provider) + pemuatan data dari penyimpanan lokal.
import 'package:flutter/foundation.dart';

import '../logic/milling_rules.dart';
import '../models/petani.dart';
import '../models/transaksi_gabah.dart';
import '../services/db_service.dart';

enum StatusData { loading, siap, error }

class AppState extends ChangeNotifier {
  AppState(this._db);

  final DbService _db;

  StatusData status = StatusData.loading;
  String pesanError = '';

  List<Petani> daftarPetani = [];
  List<TransaksiGabah> daftarTransaksi = [];

  /// Nama operator penggilingan, diisi sekali lewat layar onboarding.
  String namaOperator = '';

  /// Nama penggilingan (opsional) dari onboarding.
  String namaPenggilingan = '';

  /// Lokasi / wilayah penggilingan (opsional, dari profil operator).
  String lokasi = '';

  /// Nomor telepon operator (opsional, dari profil operator).
  String teleponOperator = '';

  /// Apakah onboarding sudah pernah diisi.
  bool get sudahOnboarding => namaOperator.isNotEmpty;

  Future<void> muat() async {
    // Hanya muat pertama yang tampil sebagai "memuat"; muat ulang (mis. setelah
    // menyimpan) tidak boleh membuat daftar berkedip jadi loading.
    if (status != StatusData.siap) {
      status = StatusData.loading;
      notifyListeners();
    }
    try {
      daftarPetani = await _db.daftarPetani();
      daftarTransaksi = await _db.daftarTransaksi();
      namaOperator = await _db.pengaturan('nama_operator') ?? '';
      namaPenggilingan = await _db.pengaturan('nama_penggilingan') ?? '';
      lokasi = await _db.pengaturan('lokasi') ?? '';
      teleponOperator = await _db.pengaturan('telepon_operator') ?? '';
      status = StatusData.siap;
    } catch (e) {
      debugPrint('Gagal memuat data: $e');
      pesanError =
          'Penyimpanan lokal tidak dapat dibaca. Coba muat ulang halaman ini.';
      status = StatusData.error;
    }
    notifyListeners();
  }

  /// Simpan nama operator (dipanggil sekali dari onboarding).
  Future<void> simpanNamaOperator(
    String nama, {
    String penggilingan = '',
  }) async {
    await _db.simpanPengaturan('nama_operator', nama);
    if (penggilingan.isNotEmpty) {
      await _db.simpanPengaturan('nama_penggilingan', penggilingan);
      namaPenggilingan = penggilingan;
    }
    namaOperator = nama;
    notifyListeners();
  }

  /// Simpan data profil operator (dipakai dari layar Edit Profil).
  Future<void> simpanProfil({
    required String nama,
    String penggilingan = '',
    String lokasi = '',
    String telepon = '',
  }) async {
    await _db.simpanPengaturan('nama_operator', nama);
    if (penggilingan.isNotEmpty) {
      await _db.simpanPengaturan('nama_penggilingan', penggilingan);
      namaPenggilingan = penggilingan;
    }
    await _db.simpanPengaturan('lokasi', lokasi);
    await _db.simpanPengaturan('telepon_operator', telepon);
    namaOperator = nama;
    this.lokasi = lokasi;
    teleponOperator = telepon;
    notifyListeners();
  }

  /// Hapus nama operator -> onboarding tampil lagi.
  Future<void> gantiOperator() async {
    await _db.hapusPengaturan('nama_operator');
    namaOperator = '';
    notifyListeners();
  }

  Future<void> simpanPetani(Petani petani) async {
    await _db.simpanPetani(petani);
    await muat();
  }

  Future<void> hapusPetani(int id) async {
    await _db.hapusPetani(id);
    await muat();
  }

  Future<void> simpanTransaksi(TransaksiGabah transaksi) async {
    await _db.simpanTransaksi(transaksi);
    await muat();
  }

  Future<String> kodeBerikutnya() => _db.kodeBerikutnya();

  // --- Ringkasan beranda & laporan ---
  List<TransaksiGabah> get hariIni {
    final now = DateTime.now();
    return daftarTransaksi
        .where(
          (t) =>
              t.tanggal.year == now.year &&
              t.tanggal.month == now.month &&
              t.tanggal.day == now.day,
        )
        .toList();
  }

  double get totalBeras => hariIni
      .where((t) => t.status != StatusTransaksi.ditolak)
      .fold(0, (sum, t) => sum + t.hasilBeras);

  double get totalDedak => hariIni
      .where((t) => t.status != StatusTransaksi.ditolak)
      .fold(0, (sum, t) => sum + t.dedak);

  double get totalGabah => hariIni
      .where((t) => t.status != StatusTransaksi.ditolak)
      .fold(0, (sum, t) => sum + t.beratGabah);

  double get totalOngkosUang => hariIni
      .where(
        (t) =>
            t.status == StatusTransaksi.selesai &&
            t.metode == MetodeOngkos.uang,
      )
      .fold(0, (sum, t) => sum + t.ongkosUang);

  double get totalOngkosNatura => hariIni
      .where(
        (t) =>
            t.status == StatusTransaksi.selesai &&
            t.metode == MetodeOngkos.natura,
      )
      .fold(0, (sum, t) => sum + t.ongkosNatura);

  int get jumlahBatchSelesai =>
      hariIni.where((t) => t.status == StatusTransaksi.selesai).length;

  /// Jumlah gabah ditolak hari ini (kadar air di atas batas).
  int get jumlahGabahDitolak =>
      hariIni.where((t) => t.status == StatusTransaksi.ditolak).length;

  /// Berat gabah yang ditolak hari ini (kg).
  double get totalGabahDitolak => hariIni
      .where((t) => t.status == StatusTransaksi.ditolak)
      .fold(0, (sum, t) => sum + t.beratGabah);

  /// Total gabah per petani (kg) untuk chip di kartu petani.
  Map<int, double> get gabahPerPetani {
    final map = <int, double>{};
    for (final t in daftarTransaksi) {
      if (t.status == StatusTransaksi.ditolak) continue;
      map[t.petaniId] = (map[t.petaniId] ?? 0) + t.beratGabah;
    }
    return map;
  }

  /// Jumlah transaksi per petani.
  Map<int, int> get transaksiPerPetani {
    final map = <int, int>{};
    for (final t in daftarTransaksi) {
      map[t.petaniId] = (map[t.petaniId] ?? 0) + 1;
    }
    return map;
  }
}
