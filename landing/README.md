# Tazk — landing page

Halaman unduhan Tazk (Astro 7, static). Bilingual ID/EN, tema terang/gelap, memuat `version.json` untuk pemeriksaan pembaruan di app (T11).

## Perintah

```bash
npm install
npm run dev            # astro dev
npm run build          # hasil di dist/
npm run preview        # pratinjau dist/
npm run check:i18n     # pastikan kamus id/en identik strukturnya
```

## Struktur

- `src/styles/tokens.css`: token Tazk (dari `../DESIGN.md`), gaya semua bagian, dan gerak CSS. Satu-satunya stylesheet.
- `src/i18n/index.ts`: kamus `id`/`en` (tipe `Copy`). Semua teks halaman utama lewat sini.
- `src/layouts/Base.astro`: kerangka HTML, tema awal, dan deteksi bahasa browser.
- `src/components/`: `Landing` merakit `Header`, `Hero`, `Day` (HP yang layarnya berganti), `WidgetDemo`, `Privacy`, `Faq`, `End` (unduhan dan langkah pasang), dan `Footer`. `Scene` adalah lembah pagi, senja, dan malam. `Bed` adalah gundukan dan papan tanaman. `Live` menggambar ulang bagian layar app yang bergerak di atas gambar aslinya.
- `src/scripts/`: `site.js` untuk semua halaman (pergantian tema, tekanan tombol, bahasa, bilah atas), `landing.js` untuk gerak halaman utama, `live.js` untuk isi layar HP.
- `src/pages/`: `index.astro` (ID di `/`), `en/index.astro` (EN di `/en/`), `privasi.astro`, `en/privacy.astro`.
- `public/`: `fonts/` (WOFF2 subset), `img/`, dan `version.json`.

## Rute & bahasa

- `/` = Indonesia, `/en/` = English.
- Bahasa default mengikuti browser (script kecil di `Base.astro`); pilihan manual disimpan di `localStorage` `tazk-lang` saat toggle diklik.

## Aset

- `img/lembah/`: langit, bukit jauh, dan tepi sungai untuk tiga waktu, versi lebar dan tegak, serta matahari dan bulan.
- `img/maskot/`: pose maskot, benih, tanah, tunas, papan, dan tanaman. Semuanya transparan.
- `img/layar/{id,en}/`: layar app asli dengan data contoh, dirender dari kode Flutter. Versi 2.8.2 memakai akhiran `-282` untuk kelima layar dalam dua bahasa dan dua tema. Lebar Home 420 dp dan layar lain 390 dp. Setiap rilis, render 20 gambar dengan akhiran versi baru dan cocokkan angka serta posisi centang di `Live.astro`. `Day.astro` membaca nomor versi dari `public/version.json`.

Browser menyimpan isi `/img/` selama setahun. Jika gambar yang sudah tayang diganti, beri nama file baru.

## Deploy

Setiap push ke `main` memperbarui web lewat Vercel. Root Directory proyek `tazk-manager` harus `landing`. Deploy manual dijalankan dari akar repo dengan `vercel deploy --prod`.

APK disimpan di GitHub Releases. `vercel.json` mengalihkan `/downloads/tazk.apk` ke file rilis, sedangkan tombol dan checksum di halaman membaca `public/version.json`. Tombol Unduh di dalam app membuka `downloadUrl` di `version.json`. Alamatnya mengarah ke `/#pindah` karena di sana ada dua petunjuk: pengguna 2.5.1 ke atas cukup memasang APK baru, sedangkan pengguna 2.0.1 harus pindah lewat cadangan sebab kunci APK sejak 2.5.1 berbeda. App hanya menerima host `tazk-manager-mfdu.vercel.app`.

### Merilis versi baru

Rilis APK memerlukan izin Bos.

1. Bangun APK: `flutter build apk --release --flavor prod --target-platform android-arm,android-arm64`.
2. Periksa nama paket, kenaikan kode versi, sertifikat, izin, ABI, ukuran, dan SHA-256 APK.
3. Tentukan tag baru untuk `redirects` di `vercel.json`. Isi `version`, `releasedAt` (YYYY-MM-DD), `changes` (ID dan EN), `sizeBytes`, `notes`, dan `sha256` di `public/version.json`.
4. Jalankan `npm run check:i18n`, `npm run build`, lalu layani `dist` di port 4322 untuk `npm run check:gates`. Tunggu sampai tes selesai sebelum membangun ulang.
5. Setelah pemeriksaan lulus, buat tag pada commit yang diuji dan unggah APK sebagai `tazk.apk` ke GitHub Release untuk tag tersebut.
6. Uji pratinjau dan hash unduhannya, lalu perbarui `main`.
7. Unduh APK dari web live dan cocokkan SHA-256-nya dengan `version.json`.

**Rilis terkini: v2.8.2 (versionCode 2082)**, disiapkan 2026-12-31 di `https://tazk-manager-mfdu.vercel.app`.

## Gate

`npm run check:gates` memeriksa `dist/` yang sedang dilayani di port 4322: kontras token, luapan dan target sentuh di empat halaman pada lebar 320 sampai 1440, gambar rusak, berat halaman, gerak minimal, isi tanpa JavaScript, tema gelap, tombol unduh dan checksum, tautan `/#pindah`, serta tulisan di papan tanaman. Hasil terakhir ada di `../docs/artifacts/landing-gates.json`.
