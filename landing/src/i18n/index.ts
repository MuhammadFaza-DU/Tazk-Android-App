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
  hero: {
    title: string;
    lead: string;
    note: string;
    greet: string;
    plant: { label: string; example: string; cta: string; empty: string; done: string };
  };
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
    /** `{count}` is how many rows are open. The words match the app. */
    left: string;
    empty: string;
    reset: string;
    tasks: { title: string; time: string }[];
    habits: { title: string; time: string }[];
    xpUp: string;
    xpDown: string;
  };
  data: { lines: { no: string; what: string }[]; body: string };
  faq: {
    title: string;
    items: FaqItem[];
    /** The app links here. update is for 2.5.1 and up, the rest is for people on 2.0.1. Menu names must match the app in the same language. */
    move: { q: string; update: string; lead: string; steps: string[]; note: string };
    /** The SHA-256 checksum follows the answer, then `source` ends with a link to GitHub. */
    check: FaqItem & { source: string };
  };
  end: {
    title: string;
    /** `{version}` comes from public/version.json. */
    lead: string;
    notReady: string;
    steps: TextItem[];
    /** On the sign when the visitor has not planted anything. */
    sign: string;
    water: string;
  };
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
    lead: "Atur tugas, habit, sesi fokus, dan catatan uang di Android. Gratis, tanpa akun dan tanpa iklan.",
    note: "Coba tanam satu tugas. Demo ini tidak menyimpan tugasmu atau menambahkannya ke aplikasi.",
    greet: "Sapa maskot Tazk",
    plant: {
      label: "Satu hal untuk diselesaikan",
      example: "misalnya, beli sayur",
      cta: "Tanam",
      empty: "Tulis satu hal dulu, misalnya beli sayur.",
      done: "“{task}” sudah ditanam! Gulir ke akhir halaman untuk melihatnya tumbuh.",
    },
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
        body: "Lihat habit per hari, lengkap dengan streak masing-masing. Targetnya juga bisa dihitung dalam menit.",
      },
      {
        step: "Fokus",
        title: "Sore, satu sesi fokus",
        body: "Pilih habit, nyalakan timer, lalu kerjakan. Menitnya tercatat setelah satu sesi penuh.",
      },
      {
        step: "Uang",
        title: "Petang, catat uang yang keluar",
        body: "Sisa uangmu langsung terhitung ulang. Dari rekapnya, kamu tahu uang itu habis ke mana.",
      },
      {
        step: "Statistik",
        title: "Malam, lihat sejauh mana kamu jalan",
        body: "Lihat tugas yang selesai, waktu fokus, dan XP minggu ini, semuanya dari catatanmu sendiri.",
      },
    ],
  },
  widget: {
    title: "Centang tanpa membuka app",
    body: "Widget Tazk tetap bekerja saat app tertutup. Coba centang salah satu. XP bertambah, lalu barisnya hilang supaya yang tersisa hanya yang belum selesai.",
    level: "Level 4",
    example: "Contoh widget Tazk",
    head: "Hari ini",
    left: "{count} lagi",
    empty: "Semua beres",
    reset: "Ulangi contoh",
    tasks: [
      { title: "Kumpulkan laporan", time: "10.00" },
      { title: "Beli sayur", time: "16.30" },
    ],
    habits: [
      { title: "Jalan kaki", time: "17.00" },
      { title: "Baca buku", time: "20.00" },
      { title: "Minum air putih", time: "" },
    ],
    xpUp: "Bertambah {value} XP. Sekarang {xp} dari 400 XP.",
    xpDown: "Berkurang {value} XP. Sekarang {xp} dari 400 XP.",
  },
  data: {
    lines: [
      { no: "Tanpa", what: "akun." },
      { no: "Tanpa", what: "iklan." },
      { no: "Tanpa", what: "unggahan otomatis." },
    ],
    body: "Catatanmu tinggal di HP-mu. Kalau ganti HP, ekspor satu file cadangan, simpan di tempat pilihanmu, lalu pulihkan di HP baru.",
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
        a: "Tazk menyimpan catatan di HP tanpa mengunggahnya otomatis. Kamu bisa membagikan cadangan atau membuka lokasi di Maps. Teks yang kamu tanam di demo ini tidak dikirim atau disimpan.",
      },
      {
        q: "Kapan Tazk memakai internet?",
        a: "Hanya saat kamu memeriksa versi baru. Untuk pemakaian harian, internet tidak diperlukan.",
      },
      {
        q: "Bagaimana kalau ganti HP?",
        a: "Ekspor file cadangan dari HP lama, pindahkan filenya, lalu pulihkan di HP baru.",
      },
    ],
    move: {
      q: "Sudah pakai Tazk, bagaimana cara memperbaruinya?",
      update: "Dari Tazk 2.5.1 atau lebih baru, unduh APK lalu langsung pasang. Jangan hapus Tazk, supaya datamu tetap ada.",
      lead: "Khusus Tazk 2.0.1: jangan hapus aplikasi lama sebelum memastikan file cadangan tersimpan di luar Tazk. Menghapus aplikasi juga menghapus datanya.",
      steps: [
        "Di Tazk lama, buka Lainnya > Pengaturan > Cadangkan & pulihkan, lalu pilih Ekspor data.",
        "Simpan filenya di luar Tazk, misalnya di Google Drive. Pastikan filenya sudah ada di sana.",
        "Hapus Tazk lama, lalu unduh dan pasang Tazk dari halaman ini.",
        "Di Tazk baru, buka menu yang sama, pilih Pulihkan data, lalu pilih file tadi.",
      ],
      note: "Setelah itu, pasang lagi widget di layar utama.",
    },
    check: {
      q: "Apakah aman memasang APK sendiri?",
      a: "Unduh hanya dari halaman ini. Supaya yakin filenya asli, cocokkan checksum SHA-256-nya dengan kode ini sebelum memasang.",
      source: "Kode sumber Tazk juga terbuka. Kamu bisa memeriksanya di",
    },
  },
  end: {
    title: "Mulai dari satu tugas dulu.",
    lead: "Satu file APK untuk Android, versi {version}.",
    notReady: "APK sedang disiapkan. Tombol unduh muncul di sini setelah filenya tersedia.",
    steps: [
      {
        title: "Unduh APK.",
        body: "Tazk dibagikan langsung, bukan lewat Play Store.",
      },
      {
        title: "Izinkan pemasangan.",
        body: "Jika diminta, izinkan pemasangan dari browser atau pengelola file yang kamu gunakan.",
      },
      {
        title: "Buat tugas pertamamu.",
        body: "Tidak perlu mendaftar dan tidak perlu internet.",
      },
    ],
    sign: "Tugas pertamamu",
    water: "Siram tanamannya",
  },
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
    lead: "Manage tasks, habits, focus sessions, and money on Android. Free, with no account or ads.",
    note: "Try planting a task. This demo won’t save it or add it to the app.",
    greet: "Say hi to the Tazk mascot",
    plant: {
      label: "One thing to get done",
      example: "Type anything",
      cta: "Plant it",
      empty: "Write one thing first, for example buy vegetables.",
      done: "You planted “{task}”! Scroll to the end to see it grow.",
    },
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
        body: "See your habits day by day, each with its own streak. You can also set a target in minutes.",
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
    body: "The Tazk widget works even when the app is closed. Check one off. Your XP goes up, then the row disappears so only what is left stays on the list.",
    level: "Level 4",
    example: "Sample Tazk widget",
    head: "Today",
    left: "{count} left",
    empty: "All done",
    reset: "Reset the sample",
    tasks: [
      { title: "Submit the report", time: "10:00 AM" },
      { title: "Buy vegetables", time: "4:30 PM" },
    ],
    habits: [
      { title: "Go for a walk", time: "5:00 PM" },
      { title: "Read a book", time: "8:00 PM" },
      { title: "Drink water", time: "" },
    ],
    xpUp: "Up {value} XP. You now have {xp} of 400 XP.",
    xpDown: "Down {value} XP. You now have {xp} of 400 XP.",
  },
  data: {
    lines: [
      { no: "No", what: "account." },
      { no: "No", what: "ads." },
      { no: "No", what: "automatic uploads." },
    ],
    body: "Your records stay on your phone. When you switch phones, export one backup file, keep it wherever you like, then restore it on the new one.",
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
        a: "Tazk stores your records on your phone without automatic uploads. You can choose to share a backup or open a place in Maps. This demo doesn’t send or save what you plant.",
      },
      {
        q: "When does Tazk use the internet?",
        a: "Only when you check for a new version. Everyday use needs no internet.",
      },
      {
        q: "What if I switch phones?",
        a: "Export a backup file from the old phone, move it over, then restore it on the new one.",
      },
    ],
    move: {
      q: "Already using Tazk? Here is how to update",
      update: "From Tazk 2.5.1 or later, download the APK and install it right away. Keep Tazk installed so your data stays.",
      lead: "Tazk 2.0.1 only: keep the old app until you’ve checked that your backup is saved outside Tazk. Uninstalling the app also deletes its data.",
      steps: [
        "In your current Tazk, open More > Settings > Back up & restore, then choose Export data.",
        "Save the file outside Tazk, for example in Google Drive. Check that the file is really there.",
        "Uninstall the old Tazk, then download and install Tazk from this page.",
        "In the new Tazk, open the same menu, choose Restore data, then pick that file.",
      ],
      note: "Then add your widgets to the home screen again.",
    },
    check: {
      q: "Is it safe to install an APK myself?",
      a: "Download it only from this page. To make sure the file is genuine, compare its SHA-256 checksum with this code before installing.",
      source: "Tazk is open source too. You can read the code on",
    },
  },
  end: {
    title: "Start with just one task.",
    lead: "One APK file for Android, version {version}.",
    notReady: "The APK is being prepared. The download button will appear here once the file is available.",
    steps: [
      {
        title: "Download the APK.",
        body: "Tazk is shared directly, not through the Play Store.",
      },
      {
        title: "Allow the install.",
        body: "If prompted, allow installation from the browser or file manager you’re using.",
      },
      {
        title: "Create your first task.",
        body: "No sign-up and no internet needed.",
      },
    ],
    sign: "Your first task",
    water: "Water the plant",
  },
  footer: {
    note: "© 2026 Tazk. Built with Flutter.",
    privacy: { label: "Privacy", href: "/en/privacy/" },
  },
};

export const dict: Record<Lang, Copy> = { id, en };
