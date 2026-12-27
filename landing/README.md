# Tazk — landing page

Halaman unduhan Tazk v2.0 (Astro 7, static). Bilingual ID/EN, tema terang/gelap, memuat `version.json` untuk pemeriksaan pembaruan di app (T11).

## Perintah

```bash
npm install
npm run dev            # astro dev
npm run build          # hasil di dist/
npm run preview        # pratinjau dist/
npm run check:i18n     # pastikan kamus id/en identik strukturnya
```

## Struktur

- `src/styles/tokens.css` — token Tazk (dari `../../DESIGN.md`) + komponen + motion. Satu-satunya stylesheet.
- `src/i18n/index.ts` — kamus `id`/`en` (tipe `Copy`). Semua teks lewat sini.
- `src/layouts/Base.astro` — shell HTML, script tema (localStorage `tazk-theme`), deteksi bahasa browser, reveal.
- `src/components/` — `Header`, `Hero`, `ChipBar`, `SplitCta`, `GhostCta`, `PhoneMockup`, `FeatureCard`, `TintRow`, `Steps`, `Faq`, `Footer`, `Landing` (perakit).
- `src/pages/` — `index.astro` (ID di `/`), `en/index.astro` (EN di `/en/`), `privasi.astro`, `en/privacy.astro`.
- `public/` — `fonts/` (WOFF2 subset), `img/` (WebP maskot), `version.json`.

## Rute & bahasa

- `/` = Indonesia, `/en/` = English.
- Bahasa default mengikuti browser (script kecil di `Base.astro`); pilihan manual disimpan di `localStorage` `tazk-lang` saat toggle diklik.

## Aset

Maskot **tidak punya alpha** (PNG 24bpp, dan SVG hanya pembungkus raster). Di hero, maskot ditempatkan di kartu dengan *blurred backdrop* dari gambar yang sama supaya tidak ada seam, tanpa menambah hex baru.

## Deploy

Setiap push ke `main` memperbarui web lewat Vercel. Root Directory proyek `tazk-manager` harus `landing`. Deploy manual dijalankan dari akar repo dengan `vercel deploy --prod`.

APK disimpan di GitHub Releases. `vercel.json` mengalihkan `/downloads/tazk.apk` ke file rilis, sedangkan tombol dan checksum di halaman membaca `public/version.json`. Pertahankan `downloadUrl` di `version.json` karena app hanya menerima host `tazk-manager-mfdu.vercel.app`.

### Merilis versi baru

Rilis APK memerlukan izin Bos.

1. Bangun APK: `flutter build apk --release --flavor prod --target-platform android-arm,android-arm64`.
2. Unggah sebagai `tazk.apk` ke GitHub Release pada tag versi tersebut.
3. Ganti tag pada `redirects` di `vercel.json`.
4. Isi `version`, `notes`, dan `sha256` di `public/version.json`.
5. Jalankan `npm run check:i18n`, `npm run build`, dan `npm run check:gates`.
6. Uji alamat pratinjau, lalu gabungkan ke `main`.
7. Unduh APK dari web live dan cocokkan SHA-256-nya dengan `version.json`.

**Rilis terkini: v2.0.1 (versionCode 2002)**, tayang 2026-11-14 di `https://tazk-manager-mfdu.vercel.app`.
## Gate yang sudah diverifikasi

Lihat `../docs/artifacts/landing-gates.json`: kontras AA (light+dark), tanpa scroll horizontal 320–1440, reduced-motion 0 animasi, JS-off copy terbaca, berat 135,4 KB.