# CHECKPOINTS: Tazk

## Posisi terbaru

**Diperbarui:** 22 Desember 2026

**Fokus:** menyiapkan jalur kerja app di laptop.

- **Sudah terbukti:** push ke `main` memperbarui web secara otomatis.
  Web live, tombol unduh, dan hash APK v2.0.1 sudah diperiksa. CI
  pada commit `a42f112` lulus.
- **Belum pasti:** tes app belum dijalankan di laptop ini. Unduhan
  lewat tombol di app belum dicoba lagi di HP. Notifikasi streak putus
  belum terpicu pada hari bolong nyata.
- **Keputusan terbaru:** Jack boleh commit, tag, dan push pekerjaan
  yang disetujui dan lulus uji, termasuk perubahan web. Web demo
  berarti halaman unduhan.
- **Batas izin:** deploy manual, rilis APK, dan setelan Vercel
  memerlukan izin Bos.
- **Hambatan:** Flutter dan Android SDK belum terpasang. Bos akan
  memasangnya. Kunci penanda tangan APK sudah hilang.
- **Langkah berikutnya:** setelah Flutter siap, jalankan `dart analyze`
  dan `flutter test`, lalu periksa isu yang masih terbuka.
- **Ditunda:** kunci baru dan panduan pindah pengguna, dibahas sebelum
  rilis berikutnya. PR #1 mengubah `PRD.md` yang sudah tidak ada
  dan perlu diputuskan.

## Riwayat penting

### 22 Desember 2026 · Pembaruan otomatis web berfungsi

- **Perubahan:** Root Directory Vercel menjadi `landing`. APK v2.0.1
  disimpan di GitHub Releases, dan alamat unduhan lama dialihkan ke sana.
  Tombol serta checksum membaca `version.json`.
- **Hasil dan bukti:** commit `956e0a3` tayang dari push GitHub.
  Pemeriksaan tombol gagal pada kode lama dan lulus pada kode baru.
  Unduhan pratinjau dalam dua bahasa dan unduhan web live cocok dengan
  SHA-256 di `version.json`.
- **Dampak:** langkah rilis berubah. Ikuti `landing/README.md`.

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
