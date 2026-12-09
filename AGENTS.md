# GilingKu — Workspace Rules

Aturan ini berlaku untuk seluruh pengembangan aplikasi **GilingKu** (Aplikasi Penggilingan Padi) untuk UAS Pemrograman Mobile (`IF23P1903`).

- **Mahasiswa:** I Komang Dika Pradnyanta (`2401020089`)
- **Kelas:** TI PAGI3 (Jumat, 08.00–12.05)
- **Dosen:** Ida Bagus Kresna Sudiatmika, S.Kom., M.T.

---

## 1. Teknologi & Arsitektur Wajib

1. **Flutter & Dart:** Gunakan Flutter versi stable terbaru dan Dart 3.
2. **Struktur Folder Minimal (`lib/`):**
   - `lib/models/` — Model data dengan `fromMap` & `toMap` (atau `fromJson` & `toJson`).
   - `lib/logic/` (atau `lib/services/`) — Aturan bisnis dalam fungsi/kelas Dart **murni** (tanpa import `flutter/material.dart` atau widget) dan layanan penyimpanan lokal.
   - `lib/screens/` — Minimal 4 layar utama yang saling terhubung (`Beranda`, `Petani`, `Gabah`, `Laporan`) plus layar form.
   - `lib/widgets/` — Komponen UI reusable.
   - `lib/theme/app_tokens.dart` — Satu-satunya sumber token desain.
3. **State Management & Penyimpanan Lokal:**
   - Gunakan `Provider`, `Riverpod`, atau `Bloc`.
   - Gunakan penyimpanan lokal (`sqflite`, `hive`, `drift`, atau `shared_preferences`) agar data tetap tersimpan setelah aplikasi ditutup dan dibuka kembali.
4. **Navigasi:**
   - Gunakan `Navigator` atau `go_router`.
   - `AppBottomNav` memiliki 4 item (`Beranda`, `Petani`, `Gabah`, `Laporan`). Layar form **tidak** menampilkan bottom navigation.
5. **Kondisi UI Wajib:**
   - Setiap layar yang memuat/menampilkan data **wajib** menangani 3 kondisi: `EmptyState` (kosong), `LoadingView` (memuat), dan `ErrorView` (error).
6. **Validasi Form:**
   - Setiap form wajib memiliki validasi dengan pesan error berbahasa Indonesia yang singkat, jelas, dan menjelaskan langkah perbaikan.

---

## 2. Aturan Bisnis Penggilingan Padi (Pure Dart)

Semua perhitungan dan validasi bisnis wajib ditulis di kelas/fungsi Dart murni di `lib/logic/` (tanpa ketergantungan UI) agar mudah diuji dan diubah saat demo/tanya jawab:

1. **Batas Kadar Air:**
   - Gabah dengan kadar air **> 14%** harus dijemur terlebih dahulu dan **ditolak** (tidak bisa digiling).
   - Contoh pesan: `"Kadar air 16% di atas batas 14%. Gabah harus dijemur dulu."`
2. **Hasil Beras:**
   - `hasilBeras = 0.62 * beratGabah` ($62\%$ dari berat gabah).
3. **Ongkos Giling:**
   - **Uang:** `Rp 500` per kg gabah (`500 * beratGabah`). Petani membawa pulang $100\%$ `hasilBeras`.
   - **Natura (beras):** $10\%$ dari `hasilBeras` (`0.10 * hasilBeras`) untuk penggilingan; petani membawa pulang $90\%$ dari `hasilBeras`.
4. **Dedak:**
   - `dedak = 0.08 * beratGabah` ($8\%$ dari berat gabah) dan menjadi milik penggilingan.
5. **Contoh Uji Wajib di `test/` (Minimal 5 Unit Test):**
   - Gabah `1.000 kg` -> beras `620 kg`, dedak `80 kg`.
   - Bayar uang (gabah `1.000 kg`) -> ongkos `Rp 500.000`, petani bawa pulang `620 kg` beras.
   - Bayar natura (gabah `1.000 kg`) -> `62 kg` beras untuk penggilingan, petani bawa pulang `558 kg` beras.
   - Kadar air `16%` -> ditolak (tidak bisa digiling).

---

## 3. Aturan Desain & Token (`lib/theme/app_tokens.dart`)

1. **Dilarang Hardcode Nilai Desain:**
   - **Dilarang** menulis `Color(0x...)`, angka padding/margin, ukuran font, atau border radius langsung di widget.
   - Selalu gunakan `AppColors`, `AppSpacing`, `AppRadius`, `AppSizes`, `AppText`, `AppShadows`, dan `AppTheme.light()` dari `lib/theme/app_tokens.dart`.
   - Jangan menambah font dari internet; gunakan font bawaan Material.
2. **Prinsip Tampilan:**
   - **Aturan 60-30-10:** 60% netral (`background` `#F2F7FC`, `surface` `#FFFFFF`), 30% primer (`primary` `#1E6FD9`), 10% aksen (`accent` `#F58220`).
   - **Satu Aksi Utama per Layar:** Maksimal satu `PrimaryButton` (oranye) per layar. Aksi lain memakai `SecondaryButton` (biru) atau gaya lebih tenang.
   - **Status = Warna + Teks:** Jangan pernah memakai warna saja. `StatusChip` selalu menampilkan teks (`"Diterima"`, `"Selesai"`, `"Ditolak"`).
   - **Area Sentuh Minimum:** Minimal `48 px` (`AppSizes.minTap`).
   - **Pola Form Konsisten:** Label kecil (`AppText.caption`), field, pesan error di bawah field, tombol utama di dasar layar.
3. **Komponen Wajib di `lib/widgets/`:**
   - `AppCard`, `StatusChip`, `SummaryCard`, `PrimaryButton`, `SecondaryButton`, `AppTextField`, `ErrorBanner`, `FilterChipRow`, `AppBottomNav`, `EmptyState`, `LoadingView`, `ErrorView`.

---

## 4. Aturan Asset & Placeholder Ilustrasi

Karena beberapa elemen UI (misalnya banner header, ilustrasi kartu/beranda, atau ilustrasi empty state) menggunakan ilustrasi yang belum tersedia:

1. **Gunakan Placeholder Terstruktur:** Jangan gunakan `Image.asset(...)` yang mengarah ke file gambar yang belum ada (agar build dan test tidak error).
2. Buat komponen khusus `IllustrationPlaceholder` di `lib/widgets/illustration_placeholder.dart` yang hanya memakai token desain (`AppColors.primarySoft`, `AppColors.primary`, `AppRadius.lg`, `AppSpacing`) dan ikon Material (`Icons.agriculture_rounded`, `Icons.rice_bowl_rounded`, dll.) beserta label deskriptif singkat.
3. Tandai setiap pemakaian placeholder dengan komentar `// TODO(asset): Ganti placeholder dengan ilustrasi final` agar mudah diganti nanti.
4. Jika suatu saat aset gambar ditambahkan ke `assets/images/`, daftarkan di `pubspec.yaml` dan ganti implementasi di dalam `IllustrationPlaceholder` atau widget pemanggilnya.

---

## 5. Aturan Verifikasi

- Jalankan `flutter analyze` setelah setiap perubahan signifikan dan pastikan **0 error**.
- Jalankan `flutter test` untuk memastikan seluruh unit test aturan bisnis lulus.
- Pastikan logika bisnis tetap terpisah dan mudah disesuaikan jika ada perubahan tarif/persentase saat demo UAS.
