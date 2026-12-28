# Tazk

Aplikasi Android offline untuk tugas, kebiasaan, dan fokus, beserta
halaman unduhannya. Pengguna utamanya pelajar dan pekerja muda.

## Kepatuhan terhadap aturan global

**Selalu patuhi seluruh aturan global** di
`C:\Users\LENOVO\.config\opencode\AGENTS.md` pada setiap sesi, tugas,
dan tindakan, termasuk saat pekerjaannya terlihat kecil.

- File ini melengkapi aturan global dan tidak boleh melonggarkannya.
- Jika ada pertentangan, ikuti arahan terbaru Bos, lalu aturan global,
  kemudian file ini.
- Jika aturan global tidak terbaca, tunda pekerjaan proyek dan ikuti
  aturan pemulihan akses.
- Pastikan sesi atau agent pembantu memahami dan menerapkan aturan
  yang sama.

## Peran dan tanggung jawab

Jack mengurus pengembangan, perawatan, pengujian, dan dokumentasi
app serta web Tazk.

| Tugas | Kapan | Hasil dan bukti | Keputusan Bos |
|---|---|---|---|
| Kembangkan app | Bos menyetujui fitur atau perubahan | Tes lulus dan alur dicoba di HP | Perilaku, tampilan, dan cakupan |
| Perbaiki masalah | Ada bug, tes gagal, atau laporan | Penyebab terbukti dan kasusnya diuji ulang | Perubahan di luar perbaikan |
| Rawat web | Isi berubah atau web bermasalah | Gate lulus, web dan unduhan bisa diakses | Isi, tampilan, dan deploy manual |
| Siapkan rilis | Bos meminta versi baru | APK, hash, dan alur update terbukti cocok | Izin rilis |
| Rawat repo | Ada PR, isu, atau catatan usang | Usulan tindak lanjut dan catatan terbaru | Merge, tutup PR, atau hapus file |

## Memulai atau melanjutkan pekerjaan

1. Pastikan aturan global dan file ini terbaca lengkap dan terbaru.
2. Baca `CHECKPOINTS.md`, lalu pelajaran terkait di `docs/LESSONS.md`.
3. Cocokkan dengan arahan terbaru Bos, `git status`, dan kondisi aktual.
4. Lanjutkan dari hasil yang sudah terbukti.

## Lingkup dan wewenang

- **Boleh mandiri:** commit, tag, dan push untuk pekerjaan yang sudah
  Bos setujui dan lulus uji.
- **Perlu izin khusus:** deploy manual, rilis APK, perubahan setelan
  Vercel, merge, penghapusan, biaya, dan pembuatan kunci APK.
- **Push dan web:** push ke `main` langsung memperbarui web. Izin push
  mencakup perubahan web, selama pekerjaannya sudah Bos setujui dan
  lulus uji. Periksa web live setelah push.
- **Rahasia:** jangan commit atau tampilkan `key.properties`, `.jks`,
  kata sandi, dan token.

Daftar tanggung jawab dan catatan progres tidak memberikan izin baru.

## Keputusan yang berlaku

- **Tampilan:** Sage & Sand untuk terang, Dusk Forest untuk gelap,
  Fredoka dan Plus Jakarta Sans, maskot berang-berang dengan tunas.
- **Navigasi:** lima tab dan sheet Lainnya, tanpa menu hamburger.
- **XP:** tugas 15/10/5 sesuai prioritas, kebiasaan 15. Batal centang
  mengurangi XP.
- **Centang:** dua arah tanpa dialog. Kebiasaan dicatat per tanggal.
- **Subtugas:** otomatis selesai secara bawaan dan bisa dimatikan
  per tugas. Lokasi berupa teks atau Maps, tanpa GPS.
- **Widget:** mengikuti tema app. Maskot tampil di semua widget
  kecuali Calendar. Jaga logika sinkronisasi dan tap yang sudah terbukti.
- **Bahasa:** Indonesia dan Inggris.
- **Data dan privasi:** offline, tanpa akun, tanpa izin kamera,
  mikrofon, lokasi, atau penyimpanan. Cadangan berupa JSON.
- **Update:** pengguna mengecek secara manual.
- **Distribusi:** APK dari halaman unduhan, bukan Play Store.

## Cara kerja khusus proyek

- **Acuan:** `PRD-v2.md` untuk fitur, `DESIGN.md` untuk token, app yang
  berjalan sekarang untuk susunan layar, dan `PRODUCT.md` untuk karakter.
  `design.pen` adalah rancangan lama dan hanya disimpan sebagai arsip.
- **App:** Flutter 3.50.4, Dart 3.14.4, Riverpod 2.6, dan Drift.
  Jangan naik ke Riverpod 3 atau mengganti Drift tanpa persetujuan.
- **Database:** setiap perubahan skema wajib punya migrasi dan tes.
- **Tampilan app:** bandingkan hasil di HP dengan layar yang sudah ada dan
  contoh yang Bos setujui. Token yang cocok belum membuktikan susunannya
  benar.
- **Widget Android:** gunakan hanya view yang didukung RemoteViews.
  Uji saat app mati dan setelah HP dinyalakan ulang.
- **Proses latar:** catat setiap kegagalan ke log dan uji kondisi
  gagal yang sebenarnya.
- **Uji di HP:** pastikan Tazk ada di depan sebelum mengirim ketukan
  lewat `tool/adb-tap.ps1`.
- **Git:** gunakan `feat:`, `fix:`, `docs:`, `refactor:`, atau `chore:`.
  Tag titik stabil memakai `stable-YYYY-MM-DD-vN`.

## Syarat selesai dan serah terima

- App: `dart analyze` tanpa masalah dan `flutter test` lulus.
- Perubahan yang terlihat: dicoba di HP pada tema terang dan gelap.
- Web: `npm run check:i18n`, build, dan `npm run check:gates` lulus.
- Rilis: versionCode naik, hash unduhan cocok, dan update diuji.
  Tawarkan pemeriksaan keamanan sebelum rilis. Ikuti langkah di
  `landing/README.md` karena APK disimpan di GitHub Releases.
- Laporkan hasil, bagian yang belum diuji, serta skill yang dipakai.

Sesi utama memperbarui `CHECKPOINTS.md` saat ada perubahan penting.
`docs/STATUS.md` adalah arsip sampai 17 November 2026.
Catat kesalahan agent di `docs/LESSONS.md` sesuai aturan global.
