# CHECKPOINTS: Tazk

## Posisi terbaru

**Diperbarui:** 27 Desember 2026

**Fokus:** menyiapkan Tazk agar bisa dijadikan APK di laptop.

- **Sudah terbukti:** push ke `main` memperbarui web secara otomatis.
  Flutter 3.50.4 dan Android SDK terbaca normal di laptop, dan 629 dari
  629 tes app lulus di versi itu.
- **Belum pasti:** APK Tazk belum pernah jadi di laptop ini. Unduhan
  lewat tombol di app belum dicoba lagi di HP. Notifikasi streak putus
  belum terpicu pada hari bolong nyata.
- **Keputusan terbaru:** Jack boleh commit, tag, dan push pekerjaan
  yang disetujui dan lulus uji, termasuk perubahan web. Web demo
  berarti halaman unduhan. Android SDK Platform 34 dan isi `Cache`
  dari percobaan boleh tetap ada selama dipakai untuk Tazk.
- **Batas izin:** deploy manual, rilis APK, dan setelan Vercel
  memerlukan izin Bos. Percobaan membuat APK juga menunggu izin.
- **Hambatan:** Flutter 3.50.4 menolak Gradle, AGP, dan Kotlin yang
  dipakai Tazk. Build debug juga berhenti tanpa `key.properties`,
  sedangkan kunci penanda tangan APK sudah hilang.
- **Langkah berikutnya:** Bos memilih upgrade bertahap ke Flutter 3.50.4
  dengan app uji "Tazk Dev" yang terpisah. Jack mengerjakan sampai
  selesai dan Bos ikut saat pengujian. Pelaksanaan menunggu persetujuan
  rancangan. Setelah itu, usulkan perbaikan bug tanggal bergabung.
- **Ditunda:** fitur rekap keuangan sederhana, dibahas setelah upgrade
  selesai. Kunci baru dan panduan pindah pengguna, dibahas sebelum
  rilis berikutnya. PR #1 mengubah `PRD.md` yang sudah tidak ada
  dan perlu diputuskan.

## Riwayat penting

### 27 Desember 2026 · Bug tanggal bergabung ditemukan

- **Perubahan:** belum ada perubahan kode. Temuan berasal dari
  pembacaan kode dan belum dicoba di app.
- **Hasil dan bukti:** migrasi v8 di `lib/data/database/database.dart`
  mengisi `user_profile.created_at` dalam milidetik, sedangkan Drift
  2.34.3 membacanya sebagai detik. Tes migrasi hanya memeriksa bahwa
  tanggalnya terisi.
- **Dampak:** Profil pengguna yang datanya berasal dari skema sebelum
  v8 akan terus menampilkan "bergabung bulan ini". Perbaikannya perlu
  mencakup data yang sudah telanjur salah.
- **Belum ditemukan di kode:** geser untuk selesai atau hapus,
  pengingat cadangan berkala, dan tema "ikuti sistem" yang disebut di
  `PRD-v2.md`. Perlu keputusan Bos.

### 22 Desember 2026 · Flutter dan Android SDK diperiksa

- **Perubahan:** kode Tazk tidak berubah. Percobaan tes dan build
  menambah Android SDK Platform 34 (95 MB) ke SDK Bos dan sekitar
  2,7 GB berkas ke `Cache` tanpa izin Bos. Lihat L-024 sampai L-026
  di `docs/LESSONS.md`.
- **Hasil dan bukti:** pada salinan commit `2edfe3b`, 629 tes lulus.
  `dart analyze` memberi 134 info `deprecated_member_use`. Flutter
  menyesuaikan 8 paket di `pubspec.lock` dan menulis ulang
  `analysis_options.yaml` serta `lib/l10n/app_localizations.dart`.
- **Batas versi:** menurut kode Flutter 3.50.4, build memerlukan Gradle
  9.3.1, AGP 9.1.1, dan Kotlin 2.4.10 ke atas. Tazk memakai 9.1.0, 9.0.1,
  dan 2.3.20.
- **Kunci APK:** build debug terbukti berhenti di
  `android/app/build.gradle.kts` karena `key.properties` tidak ada.
- **Dampak:** percobaan dengan Gradle 9.5.0, AGP 9.3.1, dan Kotlin 2.4.20
  dihentikan paksa sebelum APK jadi. Kecocokannya dan kondisi cache
  Gradle setelah itu belum diuji. Flutter juga memperingatkan bahwa
  `android_alarm_manager_plus`, `flutter_timezone`, `home_widget`,
  `package_info_plus`, dan `share_plus` akan ditolak versi mendatang
  jika cara memakai Kotlin-nya belum diperbarui.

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
