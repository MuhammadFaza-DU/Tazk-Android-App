# CHECKPOINTS: Tazk

## Posisi terbaru

**Diperbarui:** 28 Desember 2026

**Fokus:** Tazk 2.7.1 (2071), perbaikan atas lima keluhan Bos saat memakai
2.7.0 di HP. App sudah rilis, dan gambar layar di web sudah disamakan.

- **Menunggu Bos:** mencoba 2.7.1 lewat tombol update di Pengaturan.
- **Langkah berikutnya:** tindak lanjuti penilaian Bos atas 2.7.1. Tidak ada
  pekerjaan lain yang terbuka.
- **Sudah terbukti di HP lewat Tazk Dev:** onboarding menutup keyboard,
  semua tombol +, tab, lembar, dan ganti hari berjalan sekitar 60 bingkai
  per detik, tema gelap, keenam widget, centang dari widget, dan pengingat
  habit yang diam jika sudah dicentang. Tazk Dev sudah dihapus dari HP.
- **Belum diuji di HP:** pembaruan dari 2.7.0 beserta migrasi v11 ke v12,
  gerak yang disela, widget setelah HP dinyalakan ulang, sesi fokus dan pengingat saat app
  benar-benar mati, pergantian tema yang baru, dan keyboard yang tidak
  muncul lagi setelah lembar ditutup. Semuanya hanya terbukti lewat tes.
- **Web, belum diuji:** HP sungguhan dan Safari.
- **Belum pasti sejak rilis sebelumnya:** menyimpan cadangan ke Google
  Drive lalu mengambilnya lagi, notifikasi streak putus pada hari bolong
  nyata, geser urutan subtugas, dan buka Maps.
- **Batas izin:** deploy manual, rilis APK, dan setelan Vercel
  memerlukan izin Bos. Pada 28 Desember 2026 Bos mengizinkan rilis 2.6.0
  dan versi perbaikan atas masalah yang Bos laporkan dari uji cobanya.
- **Kunci APK:** ada di `D:\Apps\Programming\Config\Android\Tazk\` (di
  luar repo) dan Bos sudah menyalinnya ke tempat aman. Kunci sebelum
  2.5.1 hilang, jadi pengguna 2.0.1 harus memasang ulang. `downloadUrl`
  di `version.json` mengarah ke `/#pindah`, yang memuat petunjuk untuk
  pengguna 2.5.1 ke atas dan 2.0.1.
- **Cadangan Google:** sejak 2.5.1 data Tazk tidak lagi disalin ke akun
  Google, sesuai keputusan Bos. Pindah langsung antar-HP di Android 12
  ke atas tetap diperbolehkan.
- **HP Bos:** memakai Tazk 2.7.0 pada 28 Desember, berbahasa Inggris dan
  bertema gelap.
- **Keputusan Bos, 28 Desember 2026:**
  - Semua uang diatur lewat tombol Catat. Uang awal dan ikon pensil
    dihapus.
  - Total di donat ditulis sampai dua desimal, tidak dibulatkan.
  - Halaman izin "Alarm & pengingat" yang terbuka setiap app dinyalakan
    dibiarkan, seperti app lain.
  - `design.pen` adalah acuan lama. Patokan tampilan memakai app yang
    berjalan sekarang dan `DESIGN.md`.
  - Tema yang mengikuti setelan HP tidak dibangun.
  - Gerak: tombol + dan perpindahan harus cepat tetapi tetap halus. Lamanya
    ada di `DESIGN.md`.
  - Rancangan revisi mengikuti prototipe di
    `docs/superpowers/mockups/revisi/` (hanya di laptop).
  - Pengujian di HP dilakukan Bos lewat pembaruan app. Jangan memakai
    emulator.
- **Folder Download HP:** ada `tazk.apk` (11 November), `tazk (1).apk`
  (14 November), dan `tazk (2).apk` (28 Desember). Ketiganya unduhan Bos,
  jadi biarkan sampai Bos memutuskan.

## Riwayat penting

### 28 Desember 2026 - Tazk 2.7.1

- **Perubahan:** perpindahan Masuk dan Keluar di Rekap tidak meloncat dan
  isinya rata tengah, panah di samping nama bulan dan minggu dihapus
  (namanya tetap bisa ditekan), total donat dua desimal dengan lingkaran
  lebih besar, dan uang awal menjadi catatan uang masuk (skema v12).
- **Ditemukan saat menyisir:** keterangan grafik enam bulan bergeser saat
  bulan diganti, kartu Statistik berganti tinggi seketika, papan angka
  meloncat di layar mendatar, dan maskot Tasks yang kosong menempel ke atas.
- **Hasil dan bukti:** `dart analyze` tanpa masalah dan 872 tes lulus. Tes
  untuk tiap perbaikan perilaku gagal sebelum kodenya diubah. APK memakai
  kunci dan izin yang sama dengan 2.7.0.
- **Rilis:** tag `stable-2026-12-28-v4`.
- **Web:** gambar Uang dan Habits diganti. Halaman privasi memakai nama menu
  yang sama dengan app dan menyebut izin alarm. Habit yang selesai di contoh
  siang sekarang "Jalan kaki", supaya "Baca buku" masih terbuka di layar fokus.
- **Dibiarkan:** nominal miliaran di layar sempit masih berpindah baris saat
  bulan diganti.

### 28 Desember 2026 - Tazk 2.7.0

- **Perubahan:** daftar habit per hari dan per jadwal dengan tanggal mulai,
  hapus habit untuk satu hari atau seterusnya, tugas dibagi menurut waktu,
  pencarian di tiga tab, bulan di Uang bisa diganti, widget satu daftar
  dengan penanda memuat, sesi fokus yang bertahan saat app tertutup, dan
  gerak baru (skema v11). Rinciannya di `PRD-v2.md` bagian 3.16.
- **Ditemukan saat audit:** isian checklist hilang, Simpan dua kali membuat
  data ganda, XP dobel, pengingat habit saling menghapus, keyboard muncul
  sendiri setelah lembar ditutup, dan habit yang sudah dihapus ikut
  tercentang oleh sesi fokus. Semuanya punya tes.
- **Hasil dan bukti:** `dart analyze` tanpa masalah dan 863 tes lulus.
  Database buatan kode 2.6.0 dibuka oleh 2.7.0 dan isi semua tabel lamanya
  tetap sama. APK ditandatangani kunci yang sama dengan 2.6.0, tanpa
  tambahan izin atau komponen terbuka.
- **Rilis:** tag `stable-2026-12-28-v2`. APK dari web live sama persis
  dengan `version.json`, dan CI lulus.
- **Web:** 20 gambar layar baru, angka yang bergerak di atasnya, dan demo
  widget satu daftar yang barisnya hilang setelah dicentang. Dicoba dengan
  klik beruntun, batal di tengah gerak, keyboard, gerak minimal, lebar 320
  sampai 1920, dan teks 200%. Gate lulus.
- **Batas bukti:** lihat "Belum diuji di HP" di atas.

### 28 Desember 2026 - Perombakan web tayang

- **Perubahan:** layar pembuka "Tanam satu hal" yang bersambung ke penutup,
  tombol unduh tinggal dua, langkah pasang digabung ke penutup, isi layar
  HP bergerak, dan tema berganti lewat senja (commit `2fa7626`).
- **Keputusan:** Bos mencoba pratinjau lokal lalu menyetujui penayangan.
  Rancangannya ada di `docs/superpowers/mockups/web-2/keputusan.md` (hanya
  di laptop).
- **Hasil dan bukti:** gate dan CI lulus. Di web live, 61 berkas publik
  sama dengan di laptop, hash unduhan cocok, dan alur pakai berjalan tanpa
  galat di ukuran laptop dan HP. Pergantian tema 60 fps di laptop. Dengan
  prosesor diperlambat 4 kali, waktu tengah per frame 17 ms, turun dari
  67-83 ms, tetapi masih ada frame yang mencapai 150 ms.
- **Perbaikan setelah tayang:** matahari dan bulan menimpa judul Indonesia
  sampai 52 px di laptop. Letaknya sekarang mengikuti lebar judul
  (`--title` di `tokens.css`) dan lepas di 20 ukuran layar. Jika judul
  Indonesia berubah, ukur ulang angka 4.32 di sana.
- **Batas bukti:** ukuran HP diuji di Chromium laptop.

### 28 Desember 2026 - Tazk 2.6.0 dirilis

- **Perubahan:** geser tugas dengan Urungkan, pengingat cadangan di Home
  (skema v10), dan maskot di widget Tasks, Habits, Hari Ini, dan Streak.
  Panduan di web sekarang membedakan pengguna 2.5.1 dan 2.0.1.
- **Diperbaiki sebelum rilis:** tombol Urungkan menunggu semua widget
  selesai diperbarui, jadi bisa terlambat atau tidak muncul.
- **Hasil dan bukti:** hash unduhan dari web live sama dengan APK yang
  dibangun. Tanda tangan sama dengan 2.5.1 dan izin app tidak bertambah.
- **Batas bukti:** belum dicoba di HP. Pratinjau widget dibuat dari foto
  widget 2.5.1 yang ditambahi maskot sesuai ukuran di layout.

### 28 Desember 2026 - Lencana streak dan pesan cadangan diperbaiki

- **Perubahan:** teks di atas warna kuning memakai token baru `onHoney`.
  Pesan "File backup dibagikan" hanya muncul jika pengguna memilih
  aplikasi tujuan. PR #1 ditutup. Branch `feat/money` dan
  `chore/flutter-3-50` dihapus setelah terbukti seluruh isinya ada di
  `main`.
- **Hasil dan bukti:** kontras lencana di tema gelap naik dari 1,37:1
  menjadi 11,15:1. Kedua tes gagal pada kode lama dan lulus pada kode
  baru. Analyze bersih dan 728 tes lulus. Lencana diperiksa lewat gambar
  render di dua tema, termasuk 1.234 hari dengan teks 200%.
- **Batas bukti:** belum dicoba di HP. Android hanya memberi tahu bahwa
  aplikasi tujuan dipilih, bukan bahwa filenya benar-benar tersimpan.

### 27 Desember 2026 - Tazk 2.5.1 dan web baru dirilis

- **Perubahan:** `feat/money` digabung ke `main`, APK diunggah ke GitHub
  Releases, dan web baru tayang bersama panduan pindah.
- **Cek keamanan:** izin app, komponen terbuka, file cadangan, alamat
  unduhan, serta rahasia di Git dan APK diperiksa. Satu masalah
  ditemukan dan diperbaiki: Android menyalin data Tazk ke cadangan Google.
- **Hasil dan bukti:** cadangan dari kode 2.0.1 dipulihkan di 2.5.1.
  XP, streak, lencana, tugas, subtugas, dan kebiasaan kembali. Halaman
  live sama persis dengan build yang diuji. Tombol pemeriksaan pembaruan
  menyebut 2.5.1 sebagai versi terbaru.
- **Batas bukti:** di HP, ekspor 2.0.1 diuji sampai menu berbagi terbuka.
  File yang dipulihkan dibuat dari kode 2.0.1 di laptop, karena menu itu
  tidak menawarkan simpan ke folder HP.

### 27 Desember 2026 - Gerak web dihaluskan, kunci APK dibuat

- **Perubahan:** gulir hanya memilih layar, lalu pergantiannya selesai
  sendiri, seperti di acuan Vestra. Tiap bagian muncul perlahan sekali.
  Maskot ikut menggelap bertahap saat tema berganti. Sisa web lama
  dihapus. Huruf hari di grafik XP mengikuti bahasa app, dan gambar
  Statistik web versi Inggris diambil ulang.
- **Hasil dan bukti:** layar tidak lagi berhenti di antara dua gambar.
  Di laptop 60 fps. Di Galaxy A52, frame di atas 25 ms dalam sembilan
  usapan turun dari 51 menjadi 27 pada guliran kedua dan setara pada
  guliran pertama. Semua gate dan 722 tes lulus.
- **Kunci APK:** APK prod 2.5.1 (2051) berhasil dibangun dan tanda
  tangannya cocok dengan kunci baru. APK itu belum dipasang di HP.
- **Batas bukti:** pergantian tema di HP masih melewatkan sekitar 9
  frame, sama seperti sebelumnya. Safari belum dicoba.

### 27 Desember 2026 - Rancangan web diterapkan ke `landing/`

- **Perubahan:** halaman utama dan privasi memakai rancangan yang
  disetujui, dengan teks Inggris, tombol bahasa, dan layar Uang. Halaman
  privasi menyebut catatan uang. Tema awal mengikuti setelan perangkat.
- **Hasil dan bukti:** semua gate lulus di empat halaman, berat 632 KB.
  Dicoba di 12 ukuran layar dan teks 200% dalam dua bahasa, dengan
  keyboard, gerak minimal, dan tanpa JavaScript. Gerak gulir bertahan di
  60 fps di laptop.
- **Diperbaiki saat pengujian:** HP dan keterangannya bertumpuk di layar
  pendek, dan bilah atas menutupi teks pada ukuran 200%.
- **Batas bukti:** belum dicoba di HP sungguhan dan Safari.

### 27 Desember 2026 - Tazk 2.5.1 lulus uji di HP

- **Perubahan:** versi menjadi 2.5.1 (2051). Nominal uang dan label
  kartunya memakai Fredoka. Keenam widget punya nama dan gambar pratinjau
  yang mengikuti bahasa dan tema HP. Teks tetap di widget mengikuti
  bahasa app.
- **Hasil dan bukti:** dipasang di atas Tazk Dev build lama (2.0.1, kode
  uang sudah ada) dan semua data tetap ada. Catat, ubah, hapus, urungkan,
  kategori sendiri, dan ganti bulan menghasilkan sisa uang yang benar.
  Widget uang dan centang tugas berjalan saat app mati dan setelah HP
  dinyalakan ulang. Cadangan yang dibuat dengan kode 2.0.1 asli berhasil
  dipulihkan, dengan peringatan bahwa catatan uang akan hilang.
- **Batas bukti:** migrasi database dari skema v8 belum dicoba di HP,
  hanya lewat tes otomatis.
- **Gambar pratinjau:** diambil dari widget asli dengan contoh isi. Jika
  tampilan widget berubah, gambar di `drawable-*nodpi` perlu dibuat ulang.
- **Pemulihan:** tag `stable-2026-12-27-v2` untuk kondisi sebelum fitur
  uang.

### 27 Desember 2026 — Fitur uang selesai dibangun

- **Perubahan:** skema database v9 dengan tiga tabel baru, tab Uang
  menggantikan Kalender, dan Kalender menjadi urutan pertama di Lainnya.
  Bug tanggal bergabung diperbaiki dalam migrasi yang sama, termasuk data
  yang telanjur salah dan cadangan lama.
- **Hasil dan bukti:** 701 tes lulus, termasuk migrasi dari v8, simpan
  ganda, gagal simpan, urungkan, dan ketukan widget saat app mati. 42
  gambar layar diperiksa di dua tema, dua bahasa, lebar 320, dan teks
  200%.
- **Ditemukan saat pengujian:** ketukan ganda pada Simpan sempat membuka
  form baru karena menembus layar yang sedang menutup. Sudah diperbaiki
  dan dijaga oleh tes.
- **Pemulihan:** `stable-2026-12-27-v2`. App dengan skema v8 tidak
  dirancang membuka database v9.

### 27 Desember 2026 · Dokumen dicocokkan dengan kondisi app

- **Perubahan:** README memuat Flutter 3.50, 635 tes, dan cara pasang
  Tazk Dev yang benar. Tautan ke folder rancangan yang tidak ada di
  GitHub dihapus. `PRD-v2.md` menunjuk ke catatan ini dan mendaftar
  fitur yang belum dibangun.
- **Hasil dan bukti:** klaim fitur diperiksa lewat pencarian di kode.
  Perubahan pada kode hanya satu komentar di widget Android.

### 27 Desember 2026 · Tazk Dev lulus uji di HP

- **Perubahan:** tidak ada perubahan kode. Tazk biasa di HP Bos tidak
  tersentuh.
- **Hasil dan bukti:** centang dua arah, XP, Pomodoro, tema, bahasa, cek
  pembaruan, dan pemulihan cadangan berjalan. Pengingat muncul tepat
  waktu saat app terbuka dan mati. Kelima widget mengikuti tema. Centang
  di widget bekerja saat app mati, setelah APK dipasang ulang, dan
  setelah HP nyala ulang. Alarm terpasang lagi tanpa app dibuka.
- **Belum terjelaskan:** tiga ketukan pertama di widget Hari Ini tidak
  dikirim oleh launcher. Lebih dari 20 ketukan sesudahnya berhasil.
  Jika terulang, periksa log `Received BROADCAST` lebih dulu.

### 27 Desember 2026 · Tazk pindah ke Flutter 3.50.4

- **Perubahan:** di branch `chore/flutter-3-50`, Gradle naik ke 9.5.0,
  AGP 9.3.3, Kotlin 2.4.20, dan tujuh paket plugin ikut naik. Komponen
  Material memakai paket `material_ui`. Tazk Dev
  (`com.tazk.tazk.dev`) menjadi hasil build bawaan dan bisa dipasang
  berdampingan dengan Tazk biasa.
- **Hasil dan bukti:** APK release Tazk Dev jadi di setiap tahap sejak
  alat build dinaikkan. CI di GitHub juga lulus. Build `prod` ditolak
  dengan pesan jelas saat `key.properties` tidak ada. `Cache` bertambah
  1,2 GB dan ukuran Android SDK tetap.
- **AGP 9.3.3, bukan 9.3.1:** lint di 9.3.1 berhenti di JDK 17. Google
  memperbaikinya di 9.3.2.
- **Peringatan yang tersisa:** Flutter masih menyebut `home_widget`
  memakai cara Kotlin lama. Plugin sudah punya jalur baru, tetapi Flutter
  membaca teksnya tanpa melihat syaratnya (isu 503 di repo
  `home_widget`). Build tetap berhasil. Periksa versi barunya sebelum
  menaikkan Flutter lagi.
- **Pemulihan:** tag `stable-2026-12-27-v1`, atau batalkan commit per
  tahap.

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

### 28 Desember 2026 - Tazk 2.6.0

- **Kondisi:** versionCode 2060, tayang di
  `https://tazk-manager-mfdu.vercel.app`.
- **Bukti:** 764 tes dan gate web lulus. Hash unduhan cocok. Belum diuji
  di HP.
- **Acuan:** tag `stable-2026-12-28-v1`.
- **Pemulihan:** `stable-2026-12-27-v6` untuk kondisi 2.5.1. App 2.5.1
  tidak dirancang membuka database 2.6.0.

### 27 Desember 2026 - Tazk 2.5.1

- **Kondisi:** versionCode 2051, tayang di
  `https://tazk-manager-mfdu.vercel.app`.
- **Bukti:** 725 tes, gate web, dan CI lulus. Hash unduhan cocok.
- **Acuan:** tag `stable-2026-12-27-v6`, commit `7be8cf8`.
- **Pemulihan:** web bisa kembali ke commit `d1c2d52`. App 2.0.1 tidak
  dirancang membuka database 2.5.1.

### 27 Desember 2026 · Flutter 3.50.4

- **Kondisi:** app dibangun dengan Flutter 3.50.4 dan plugin baru.
  Versi app tetap 2.0.1 dan APK untuk pengguna belum berubah.
- **Bukti:** 635 tes dan CI lulus. Tazk Dev lulus uji di Galaxy A52.
- **Acuan:** tag `stable-2026-12-27-v2`.
- **Pemulihan:** kembali ke `stable-2026-12-27-v1` untuk kondisi
  sebelum upgrade.

### 14 November 2026 · Tazk v2.0.1

- **Kondisi:** versionCode 2002, tayang di
  `https://tazk-manager-mfdu.vercel.app`.
- **Bukti:** `docs/STATUS.md` mencatat 629 tes lulus dan hash unduhan
  cocok.
- **Acuan:** tag `stable-2026-11-14-v1`, commit `6518003`.
- **Pemulihan:** kode tersedia di Git. APK dengan kunci yang sama
  tidak bisa dibuat lagi karena kuncinya hilang.
