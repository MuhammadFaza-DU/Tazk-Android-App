# CHECKPOINTS: Tazk

## Posisi terbaru

**Diperbarui:** 22 Desember 2026

**Fokus:** membereskan deploy web dan menyiapkan jalur kerja di laptop.

- **Sudah terbukti:** kode app dan web sama dengan commit `89800f8`.
  Web, `version.json`, dan APK v2.0.1 bisa diakses. CI commit tersebut
  lulus.
- **Belum pasti:** tes app belum dijalankan ulang di laptop ini.
  Notifikasi streak putus belum terpicu pada hari bolong nyata.
- **Keputusan terbaru:** Jack boleh commit, tag, dan push pekerjaan
  yang disetujui dan lulus uji. Web demo berarti halaman unduhan.
  Deploy web akan otomatis dari `main` dengan APK di GitHub Releases.
  Setelah aktif, push boleh langsung memperbarui web.
- **Batas izin:** arah perbaikan web sudah dipilih, tetapi rinciannya
  masih menunggu persetujuan Bos. Deploy manual, rilis APK, dan setelan
  Vercel juga memerlukan izin.
- **Hambatan:** Flutter dan Android SDK belum terpasang. Bos akan
  memasangnya. Kunci penanda tangan APK sudah hilang.
- **Langkah berikutnya:** minta persetujuan atas rincian perbaikan web.
  Setelah Flutter siap, jalankan `dart analyze` dan `flutter test`.
- **Ditunda:** kunci baru dan panduan pindah pengguna, dibahas sebelum
  rilis berikutnya. PR #1 mengubah `PRD.md` yang sudah tidak ada
  dan perlu diputuskan.

## Riwayat penting

### 22 Desember 2026 · Catatan proyek diperbarui dan sisa alat dihapus

- **Perubahan:** `AGENTS.md` disusun ulang, `CHECKPOINTS.md` dibuat,
  dan `docs/STATUS.md` menjadi arsip. `graphify-out/`,
  `graphify-wrapper.ps1`, dan `.impeccable/` dihapus atas izin Bos.
- **Hasil dan bukti:** pencarian rujukan menunjukkan app, web, dan CI
  tidak memakai ketiganya.
- **Dampak:** isinya masih tersedia di riwayat Git pada `89800f8`.

### 22 Desember 2026 · Penyebab deploy otomatis gagal ditemukan

- **Perubahan:** diagnosis lama tentang Install Command dikoreksi.
- **Hasil dan bukti:** Root Directory Vercel adalah `.`, sedangkan
  `package.json` web ada di `landing/`. Build bersih dari `landing/`
  berhasil, tetapi tidak memuat tautan APK.
- **Dampak:** jangan deploy web sebelum penyediaan APK dibereskan.

## Titik stabil

### 14 November 2026 · Tazk v2.0.1

- **Kondisi:** versionCode 2002, tayang di
  `https://tazk-manager-mfdu.vercel.app`.
- **Bukti:** `docs/STATUS.md` mencatat 629 tes lulus dan hash unduhan
  cocok.
- **Acuan:** tag `stable-2026-11-14-v1`, commit `6518003`.
- **Pemulihan:** kode tersedia di Git. APK dengan kunci yang sama
  tidak bisa dibuat lagi karena kuncinya hilang.
