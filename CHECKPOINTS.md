# CHECKPOINTS: Tazk

## Posisi terbaru

**Diperbarui:** 27 Desember 2026

**Fokus:** izin dan uji akhir untuk merilis Tazk 2.5.1 bersama web baru.

- **Sudah terbukti:** Tazk 2.5.1 (2051) di branch `feat/money` lulus uji di
  Galaxy A52. Isinya fitur uang, nominal berhuruf Fredoka, serta nama,
  gambar pratinjau, dan bahasa widget. Analyze bersih dan 722 tes lulus.
  Rinciannya ada di riwayat. Push ke `main` memperbarui web otomatis.
- **Belum pasti:** isi file ekspor yang diterima app lain belum
  diperiksa. Bahasa di widget Kalender, Tasks, Habits, dan Streak baru
  terbukti lewat tes otomatis dan gambar render. Unduhan lewat tombol di
  app belum dicoba lagi di HP. Notifikasi streak putus belum terpicu pada
  hari bolong nyata. Geser urutan subtugas, buka Maps, dan pencarian
  belum punya catatan uji HP.
- **Keputusan terbaru:** Bos mendahulukan fitur pencatatan uang sebelum
  upgrade web. Jack boleh commit, tag, dan push pekerjaan yang
  disetujui dan lulus uji.
- **Fitur uang yang sudah disepakati:** menunjukkan uang habis ke mana,
  sisa uang, sumber uang masuk, dan grafiknya. Satu catatan tanpa
  pemisahan dompet. Sisa uang terbawa ke bulan berikutnya. Mencatat
  tidak memberi XP. Uang mendapat tab sendiri dan Kalender pindah ke
  Lainnya. Tambahannya widget catat cepat. Acuan rasa: aplikasi Meow
  (kartu berwarna, ikon kategori, mencatat di satu layar, rekap donat
  dan batang, maskot), dengan warna dan font Tazk serta ikon buatan
  sendiri. Pengguna bisa menambah kategori sendiri. Bos menyetujui
  rancangannya. Rinciannya di `PRD-v2.md` bagian 3.15.
- **Arah web yang sudah disepakati:** acuannya vstra.id, salinan bedahnya
  di folder lokal `refrences/result-vestra/`. Yang diambil: pembuka di
  tengah gambar, layar app yang berganti saat halaman digulir, dan gerak
  yang halus. Tampilannya tidak boleh terasa seperti template. Latarnya
  lembah clay 3D, pagi untuk tema terang dan malam untuk tema gelap,
  dengan maskot terpisah. Bos membuat gambarnya dari
  `docs/superpowers/mockups/web/prompt-gambar.md`.
- **Batas izin:** deploy manual, rilis APK, dan setelan Vercel
  memerlukan izin Bos.
- **Kunci APK baru:** dibuat 27 Desember 2026 atas izin Bos, di
  `D:\Apps\Programming\Config\Android\Tazk\` (di luar repo). Isinya
  `tazk-release.jks` dan salinan `key.properties`. Bos sudah menyalin
  folder itu ke tempat aman. Kunci lama tetap hilang, jadi
  pengguna 2.0.1 harus memasang ulang dan memulihkan cadangan.
- **Susunan web yang disetujui:** pembuka lembah, satu HP yang layarnya
  berganti saat digulir, widget yang bisa dicoba, data tetap di HP, lalu
  unduh, cara pasang, dan FAQ. Pergantian tema mengubah lembah dari pagi
  ke malam. Fitur uang baru tampil di web saat APK 2.5.1 dirilis.
- **Rancangan web siap dinilai:** buka
  `docs/superpowers/mockups/web/index.html`. Bos menilai susunan dan
  gerakannya sudah cocok. Gambar lembah dan empat pose maskot dari Bos
  sudah terpasang: aslinya di `gambar/`, versi web di `aset/`. Sudah
  dicoba dari lebar 320 sampai 1920, teks 200%, dua tema, keyboard, dan
  gerak minimal. Belum dicoba di HP sungguhan dan Safari.
- **Web baru sudah diterapkan di `landing/`**, dua bahasa, dan belum
  tayang. Layar Uang menjadi perhentian keempat di bagian "Satu hari".
  Nomor versi di halaman mengikuti `version.json`. Web tayang bersamaan
  dengan rilis 2.5.1, jadi jangan push ke `main` sebelum itu.
- **Panduan pindah untuk pengguna 2.0.1** ada di bawah tombol unduh
  (`/#pindah`). `downloadUrl` di `version.json` sudah diarahkan ke sana,
  karena tombol Unduh di app 2.0.1 semula langsung mengunduh APK. Bos
  sudah menyetujui gerak web. Safari belum dicoba.
- **Langkah berikutnya untuk app:** coba panduan pindah dari 2.0.1 ke
  2.5.1 di HP, lalu minta izin rilis dan izin menggabungkan `feat/money` ke `main`.
- **HP Bos:** Tazk dan Tazk Dev sudah dihapus beserta datanya atas
  permintaan Bos.
- **Temuan yang perlu keputusan Bos:** semuanya sudah ada sebelum
  upgrade. Tulisan pada lencana streak
  di tema gelap sulit dibaca. App menampilkan "File backup dibagikan"
  walau pengguna membatalkannya. Empat fitur di PRD belum ada di app, termasuk maskot
  di lima widget lama. Daftarnya di `PRD-v2.md` bagian 3.14.
- **Ditunda:** PR #1 mengubah `PRD.md` yang sudah tidak ada dan perlu diputuskan.
  Branch `chore/flutter-3-50` sudah masuk `main` dan belum dihapus.

## Riwayat penting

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
