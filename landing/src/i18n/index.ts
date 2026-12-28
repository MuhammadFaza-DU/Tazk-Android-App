export type Lang = "id" | "en";

export interface NavItem {
  label: string;
  href: string;
}
export interface TextItem {
  title: string;
  body: string;
}
export interface DayItem extends TextItem {
  /** Short name of the app screen, used by the step buttons. */
  step: string;
}
export interface FaqItem {
  q: string;
  a: string;
}

export interface Copy {
  metaTitle: string;
  metaDescription: string;
  skip: string;
  navLabel: string;
  nav: NavItem[];
  themeSwitch: string;
  otherLang: { code: string; label: string };
  download: string;
  downloadAndroid: string;
  hero: { title: string; lead: string; note: string; greet: string };
  day: {
    title: string;
    phone: string;
    pick: string;
    clockSeparator: string;
    items: DayItem[];
  };
  widget: {
    title: string;
    body: string;
    level: string;
    example: string;
    head: string;
    tasksLabel: string;
    habitsLabel: string;
    tasks: string[];
    habits: string[];
    xpUp: string;
    xpDown: string;
  };
  data: { lines: string[]; body: string };
  install: {
    title: string;
    /** `{version}` comes from public/version.json. */
    lead: string;
    cta: string;
    notReady: string;
    checksum: string;
    /** The app links here. update is for 2.5.1 and up, the rest is for people on 2.0.1. Menu names must match the app in the same language. */
    move: { summary: string; update: string; lead: string; steps: string[]; note: string };
    steps: TextItem[];
  };
  faq: { title: string; items: FaqItem[] };
  end: { title: string };
  footer: { note: string; privacy: NavItem };
}

const id: Copy = {
  metaTitle: "Tazk · Selesai lebih tenang",
  metaDescription:
    "Aplikasi tugas, habit, sesi fokus, dan catatan uang untuk Android. Tanpa akun, tanpa iklan, dan semuanya tersimpan di HP-mu.",
  skip: "Lewati ke konten",
  navLabel: "Bagian halaman",
  nav: [
    { label: "Fitur", href: "#fitur" },
    { label: "Widget", href: "#widget" },
    { label: "Tanya jawab", href: "#tanya" },
  ],
  themeSwitch: "Tema malam",
  otherLang: { code: "EN", label: "EN, switch to English" },
  download: "Unduh",
  downloadAndroid: "Unduh untuk Android",
  hero: {
    title: "Selesai lebih tenang.",
    lead: "Tugas, habit, sesi fokus, dan catatan uang dalam satu tempat. Semuanya tersimpan di HP-mu.",
    note: "Gratis, tanpa akun, dan tanpa iklan",
    greet: "Sapa maskot Tazk",
  },
  day: {
    title: "Satu hari bersama Tazk",
    phone: "Layar aplikasi Tazk dengan data contoh",
    pick: "Pilih layar aplikasi",
    clockSeparator: ".",
    items: [
      {
        step: "Home",
        title: "Pagi, lihat apa yang perlu selesai",
        body: "Tugas dan habit hari ini ada di satu layar. Centang yang sudah beres, atau batalkan kalau salah.",
      },
      {
        step: "Habits",
        title: "Siang, jaga habit tetap jalan",
        body: "Setiap habit punya streak sendiri. Targetnya juga bisa dihitung dalam menit.",
      },
      {
        step: "Fokus",
        title: "Sore, satu sesi fokus",
        body: "Pilih habit, nyalakan timer, lalu kerjakan. Menitnya tercatat setelah satu sesi penuh.",
      },
      {
        step: "Uang",
        title: "Petang, catat uang yang keluar",
        body: "Sisa uangmu langsung terhitung ulang, dan rekapnya menunjukkan uang itu habis ke mana.",
      },
      {
        step: "Statistik",
        title: "Malam, lihat sejauh mana kamu jalan",
        body: "Tugas selesai, waktu fokus, dan XP minggu ini. Semuanya dari catatanmu sendiri.",
      },
    ],
  },
  widget: {
    title: "Centang tanpa membuka app",
    body: "Widget Tazk tetap bekerja saat app tertutup. Coba centang salah satu, lalu batalkan. XP ikut naik dan turun.",
    level: "Level 4",
    example: "Contoh widget Tazk",
    head: "Tazk - Hari Ini",
    tasksLabel: "TASKS",
    habitsLabel: "HABITS",
    tasks: ["Kumpulkan laporan", "Beli sayur", "Balas dosen wali"],
    habits: ["Baca buku", "Minum air putih", "Jalan kaki"],
    xpUp: "Bertambah {value} XP. Sekarang {xp} dari 400 XP.",
    xpDown: "Berkurang {value} XP. Sekarang {xp} dari 400 XP.",
  },
  data: {
    lines: ["Tanpa akun.", "Tanpa iklan.", "Tanpa unggahan otomatis."],
    body: "Catatanmu tinggal di HP-mu. Kalau ganti HP, ekspor satu file cadangan, simpan di tempat pilihanmu, lalu pulihkan di HP baru.",
  },
  install: {
    title: "Pasang Tazk",
    lead: "Satu file APK untuk Android, versi {version}.",
    cta: "Unduh APK",
    notReady: "APK sedang disiapkan. Tombol unduh muncul di sini setelah filenya tersedia.",
    checksum: "Lihat checksum SHA-256",
    move: {
      summary: "Sudah pakai Tazk?",
      update: "Dari Tazk 2.5.1 atau lebih baru, unduh APK lalu langsung pasang. Jangan hapus Tazk, supaya datamu tetap ada.",
      lead: "Dari Tazk 2.0.1, versi baru tidak bisa langsung dipasang. Menghapus Tazk juga menghapus datanya, jadi buat cadangan dulu.",
      steps: [
        "Di Tazk lama, buka Lainnya > Pengaturan > Cadangkan & pulihkan, lalu pilih Ekspor data.",
        "Simpan filenya di luar Tazk, misalnya di Google Drive. Pastikan filenya sudah ada di sana.",
        "Hapus Tazk lama, lalu unduh dan pasang Tazk dari halaman ini.",
        "Di Tazk baru, buka menu yang sama, pilih Pulihkan data, lalu pilih file tadi.",
      ],
      note: "Setelah itu, pasang lagi widget di layar utama.",
    },
    steps: [
      {
        title: "Unduh APK dari halaman ini.",
        body: "Tazk dibagikan langsung, bukan lewat Play Store.",
      },
      {
        title: "Izinkan pemasangan.",
        body: "Android akan bertanya sekali untuk sumber ini.",
      },
      {
        title: "Buat tugas pertamamu.",
        body: "Tidak perlu mendaftar dan tidak perlu internet.",
      },
    ],
  },
  faq: {
    title: "Tanya jawab",
    items: [
      {
        q: "Apakah Tazk gratis?",
        a: "Ya. Tidak ada iklan dan tidak ada fitur yang dikunci di balik pembayaran.",
      },
      {
        q: "Apakah dataku dikirim keluar?",
        a: "Tidak. Tazk tidak punya akun dan tidak mengunggah apa pun secara otomatis. Datamu tersimpan di HP.",
      },
      {
        q: "Kapan Tazk memakai internet?",
        a: "Hanya saat kamu memeriksa versi baru. Untuk pemakaian harian, internet tidak diperlukan.",
      },
      {
        q: "Bagaimana kalau ganti HP?",
        a: "Ekspor file cadangan dari HP lama, pindahkan filenya, lalu pulihkan di HP baru.",
      },
      {
        q: "Apakah aman memasang APK sendiri?",
        a: "Unduh hanya dari halaman ini, lalu cocokkan checksum SHA-256 di bagian unduhan sebelum memasang.",
      },
    ],
  },
  end: { title: "Mulai dari satu tugas dulu." },
  footer: {
    note: "© 2026 Tazk. Dibuat dengan Flutter.",
    privacy: { label: "Privasi", href: "/privasi/" },
  },
};

const en: Copy = {
  metaTitle: "Tazk · Done, calmer",
  metaDescription:
    "Tasks, habits, focus sessions, and money tracking for Android. No account, no ads, and everything stays on your phone.",
  skip: "Skip to content",
  navLabel: "Page sections",
  nav: [
    { label: "Features", href: "#fitur" },
    { label: "Widget", href: "#widget" },
    { label: "Questions", href: "#tanya" },
  ],
  themeSwitch: "Night theme",
  otherLang: { code: "ID", label: "ID, ganti ke bahasa Indonesia" },
  download: "Download",
  downloadAndroid: "Download for Android",
  hero: {
    title: "Done, calmer.",
    lead: "Tasks, habits, focus sessions, and money tracking in one place. Everything stays on your phone.",
    note: "Free, no account, and no ads",
    greet: "Say hi to the Tazk mascot",
  },
  day: {
    title: "A day with Tazk",
    phone: "Tazk app screen with sample data",
    pick: "Choose an app screen",
    clockSeparator: ":",
    items: [
      {
        step: "Home",
        title: "Morning: see what needs doing",
        body: "Today's tasks and habits share one screen. Check off what's done, or undo a mistake.",
      },
      {
        step: "Habits",
        title: "Midday: keep your habits going",
        body: "Every habit has its own streak. You can also set a target in minutes.",
      },
      {
        step: "Focus",
        title: "Afternoon: one focus session",
        body: "Pick a habit, start the timer, and get to work. Your minutes are logged after a full session.",
      },
      {
        step: "Money",
        title: "Evening: write down what you spent",
        body: "What you have left updates right away. The recap shows where your money went.",
      },
      {
        step: "Stats",
        title: "Night: see how far you've come",
        body: "Tasks done, focus time, and XP for the week. All of it from your own records.",
      },
    ],
  },
  widget: {
    title: "Check things off without opening the app",
    body: "The Tazk widget keeps working while the app is closed. Check one off, then undo it. Your XP goes up and down with it.",
    level: "Level 4",
    example: "Sample Tazk widget",
    head: "Tazk - Today",
    tasksLabel: "TASKS",
    habitsLabel: "HABITS",
    tasks: ["Submit the report", "Buy vegetables", "Reply to my advisor"],
    habits: ["Read a book", "Drink water", "Go for a walk"],
    xpUp: "Up {value} XP. You now have {xp} of 400 XP.",
    xpDown: "Down {value} XP. You now have {xp} of 400 XP.",
  },
  data: {
    lines: ["No account.", "No ads.", "No automatic uploads."],
    body: "Your records stay on your phone. When you switch phones, export one backup file, keep it wherever you like, then restore it on the new one.",
  },
  install: {
    title: "Install Tazk",
    lead: "One APK file for Android, version {version}.",
    cta: "Download APK",
    notReady: "The APK is being prepared. The download button will appear here once the file is available.",
    checksum: "Show SHA-256 checksum",
    move: {
      summary: "Already using Tazk?",
      update: "From Tazk 2.5.1 or later, download the APK and install it right away. Keep Tazk installed so your data stays.",
      lead: "From Tazk 2.0.1, the new version cannot be installed directly. Uninstalling Tazk also deletes its data, so make a backup first.",
      steps: [
        "In your current Tazk, open More > Settings > Back up & restore, then choose Export data.",
        "Save the file outside Tazk, for example in Google Drive. Check that the file is really there.",
        "Uninstall the old Tazk, then download and install Tazk from this page.",
        "In the new Tazk, open the same menu, choose Restore data, then pick that file.",
      ],
      note: "Then add your widgets to the home screen again.",
    },
    steps: [
      {
        title: "Download the APK from this page.",
        body: "Tazk is shared directly, not through the Play Store.",
      },
      {
        title: "Allow the install.",
        body: "Android will ask once for this source.",
      },
      {
        title: "Create your first task.",
        body: "No sign-up and no internet needed.",
      },
    ],
  },
  faq: {
    title: "Questions",
    items: [
      {
        q: "Is Tazk free?",
        a: "Yes. There are no ads and no features locked behind a payment.",
      },
      {
        q: "Is my data sent anywhere?",
        a: "No. Tazk has no accounts and never uploads anything automatically. Your data stays on your phone.",
      },
      {
        q: "When does Tazk use the internet?",
        a: "Only when you check for a new version. Everyday use needs no internet.",
      },
      {
        q: "What if I switch phones?",
        a: "Export a backup file from the old phone, move it over, then restore it on the new one.",
      },
      {
        q: "Is it safe to install an APK myself?",
        a: "Download it only from this page, then compare the SHA-256 checksum in the download section before installing.",
      },
    ],
  },
  end: { title: "Start with just one task." },
  footer: {
    note: "© 2026 Tazk. Built with Flutter.",
    privacy: { label: "Privacy", href: "/en/privacy/" },
  },
};

export const dict: Record<Lang, Copy> = { id, en };
