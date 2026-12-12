# GilingKu

Aplikasi mobile Flutter untuk usaha penggilingan padi. Mencatat data petani, gabah masuk, hasil beras, ongkos giling, stok dedak, dan laporan harian. Semua data disimpan lokal di perangkat, jadi aplikasi berjalan tanpa internet.

## Identitas

| | |
| :--- | :--- |
| Nama | I Komang Dika Pradnyanta |
| NIM | 2401020089 |
| Kelas | IF PAGI3 |
| Mata kuliah | Pemrograman Mobile (IF23P1903) |
| Dosen | Ida Bagus Kresna Sudiatmika, S.Kom., M.T. |
| Judul aplikasi | GilingKu (Aplikasi Penggilingan Padi) |

## Fitur

1. **Data petani**: tambah, lihat, ubah, hapus.
2. **Terima gabah**: catat berat (kg) dan kadar air (%), dengan validasi.
3. **Proses giling**: hasil beras dan dedak dihitung otomatis.
4. **Ongkos giling**: bayar dengan uang atau beras (natura).
5. **Stok dedak dan laporan harian**.
6. **Splash dan onboarding**: splash dua tahap (biru berlogo putih → logo berwarna),
   onboarding dua langkah (sambutan → nama operator).
7. **Profil operator**: lihat identitas, aturan hitung baku, dan versi aplikasi;
   ubah nama operator, nama penggilingan, lokasi, dan telepon (tautan lewat avatar
   di header Beranda).
8. **State & dialog**: tiap layar punya kondisi kosong, memuat, dan gagal memuat
   dengan ilustrasi sendiri; konfirmasi dua aksi (hapus petani, selesai giling) dan
   flash pop-up (sukses, peringatan kadar air, gagal simpan) sesuai desain Stitch.
9. **Pop-up filter & urutkan**: tombol "tune" di Beranda membuka filter status +
   kadar air; tombol "sort" di Daftar Petani membuka pilihan urutan (nama A–Z,
   gabah terbanyak, transaksi terbanyak, terbaru).

## Aturan bisnis

- Kadar air di atas 14%: gabah **tetap dicatat** dengan status `Ditolak` (chip merah di
  daftar penerimaan, tidak bisa digiling, dan dihitung sebagai gabah ditolak di laporan
  harian). Operator tetap diberi tahu lewat banner merah dan tombol "Catat sebagai Ditolak".
  (tepat 14% masih diterima).
- Hasil beras: 62% dari berat gabah.
- Dedak: 8% dari berat gabah, milik penggilingan.
- Ongkos giling, bayar uang: Rp500 per kg gabah.
- Ongkos giling, bayar natura: 10% dari hasil beras.

Contoh untuk gabah 1.000 kg:

| | Bayar uang | Bayar natura |
| :--- | :---: | :---: |
| Hasil beras | 620 kg | 620 kg |
| Dedak | 80 kg | 80 kg |
| Ongkos giling | Rp500.000 | 62 kg beras |
| Beras dibawa pulang petani | 620 kg | 558 kg |

## Teknologi

- Flutter (stable) dan Dart 3
- `go_router` untuk navigasi
- `provider` untuk state management
- `sqflite` untuk penyimpanan lokal
- `flutter_svg` untuk logo GilingKu (`assets/images/gilingku_logo.svg`)

## Struktur proyek

```text
lib/
├── models/     # model data (fromMap / toMap)
├── logic/      # aturan bisnis, Dart murni tanpa UI
├── services/   # penyimpanan lokal (sqflite)
├── state/      # state management (provider)
├── screens/    # layar aplikasi
├── widgets/    # komponen UI yang dipakai ulang
└── theme/      # design token (app_tokens.dart)
```

## Desain

Tampilan mengikuti desain Google Stitch project **Mobile UI Design System**
(link: https://stitch.google.com/projects/3366256763726676680) yang memakai
palet 60-30-10: biru `#1E6FD9` (primer), oranye `#F58220` (aksen), dan
latar `#F2F7FC`. Semua nilai desain ada di `lib/theme/app_tokens.dart`.

Layar yang tersedia: Splash, Onboarding, Beranda, Petani, Tambah/Ubah Petani,
Daftar Gabah, Terima Gabah, Detail Proses Giling, Giling Selesai, Laporan Harian,
Profil Operator, dan Edit Profil.

Aset gambar diambil langsung dari desain Stitch:

| File | Dipakai di |
| :--- | :--- |
| `assets/images/logo/gilingku_logo.svg` | logo Stitch (biru/oranye) |
| `assets/images/illustrations/onboarding_hero.jpg` | hero layar onboarding |
| `assets/images/illustrations/empty_gabah_illustration.jpg` | empty state antrean giling |
| `assets/images/illustrations/empty_aktivitas_illustration.jpg` | empty state aktivitas |
| `assets/images/illustrations/empty_petani_illustration.jpg` | empty state daftar petani |
| `assets/images/illustrations/empty_search_illustration.jpg` | empty state pencarian |
| `assets/images/illustrations/empty_laporan_illustration.jpg` | empty state laporan harian |
| `assets/images/illustrations/error_gabah_illustration.jpg` | error view |
| `assets/images/dialogs/emblem_*.svg` | lambang dialog (bahaya/sukses/peringatan/gagal) |
| `assets/images/avatar_operator.jpg` | avatar operator di header & profil |

## Cara menjalankan

Prasyarat: Flutter SDK (stable terbaru) dan emulator Android atau perangkat fisik.

```bash
git clone https://github.com/dikapradnyanta/giling-ku.git
cd giling-ku
flutter pub get
flutter run
```

Analisis kode dan unit test:

```bash
flutter analyze
flutter test
```

Build APK release:

```bash
flutter build apk --release
```

## Unit test

Aturan bisnis diuji di folder `test/`:

1. Gabah 1.000 kg menghasilkan beras 620 kg dan dedak 80 kg.
2. Bayar uang: ongkos Rp500.000, petani membawa pulang 620 kg.
3. Bayar natura: 62 kg untuk penggilingan, petani membawa pulang 558 kg.
4. Kadar air 16% ditolak.
5. Kadar air 14% diterima, 14,1% ditolak.
6. Gabah di atas batas kadar air disimpan dengan status `Ditolak`.
7. Splash selesai setelah data siap dan transisi tahap 2 berakhir.
8. Dialog konfirmasi mengembalikan pilihan pengguna (batal/konfirmasi).
9. Flash pop-up menampilkan lambang dan menutup saat diminerti.
10. Pop-up filter mengembalikan status dan kadar air terpilih.
11. Pop-up urutkan mengembalikan opsi yang dipilih.

## Screenshot

Tambahkan minimal 4 screenshot ke folder `screenshots/` sebelum pengumpulan.

| Beranda | Data petani |
| :---: | :---: |
| <!-- TODO: ![Beranda](screenshots/01_beranda.png) --> | <!-- TODO: ![Data Petani](screenshots/02_petani.png) --> |

| Terima dan proses gabah | Laporan harian dan stok dedak |
| :---: | :---: |
| <!-- TODO: ![Gabah](screenshots/03_gabah.png) --> | <!-- TODO: ![Laporan](screenshots/04_laporan.png) --> |
