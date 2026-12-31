// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Tazk';

  @override
  String get navHome => 'Home';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navHabits => 'Habits';

  @override
  String get navCalendar => 'Kalender';

  @override
  String get navProfile => 'Profil';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get navMore => 'Lainnya';

  @override
  String get navAbout => 'Tentang';

  @override
  String comingSoonMessage(String title) {
    return '$title segera hadir';
  }

  @override
  String get cancelButton => 'Batal';

  @override
  String get saveButton => 'Simpan';

  @override
  String get habitTotalDoneLabel => 'Total Selesai';

  @override
  String get habitConsistencyLabel => 'Konsistensi';

  @override
  String get habitReminderLabel => 'Pengingat';

  @override
  String get habitTargetLabel => 'Target';

  @override
  String habitMinutesPerDay(int minutes) {
    return '$minutes menit / hari';
  }

  @override
  String get habitHistoryWindowTitle => 'Riwayat 4 Minggu';

  @override
  String get habitHistoryDates => 'Lihat Tanggal';

  @override
  String get habitLegendMissed => 'lewat';

  @override
  String get habitLegendDone => 'selesai';

  @override
  String get habitDayDoneSemantics => 'selesai';

  @override
  String get habitDayNotDoneSemantics => 'belum selesai';

  @override
  String get habitDayMissedSemantics => 'terlewat';

  @override
  String get habitDayPartialSemantics => 'sebagian selesai';

  @override
  String get habitDayNotDueSemantics => 'tidak dijadwalkan';

  @override
  String get okButton => 'OK';

  @override
  String get deleteButton => 'Hapus';

  @override
  String get deleteTaskTitle => 'Hapus Tugas Ini?';

  @override
  String get deleteTaskBody =>
      'Tugas ini dan semua subtugasnya akan dihapus. Kamu bisa memilih Urungkan sesaat setelah menghapusnya.';

  @override
  String get startButton => 'Mulai';

  @override
  String get onboardingWelcome => 'Halo! Aku Tazk';

  @override
  String get onboardingAskName =>
      'Atur tugas, jaga kebiasaan, dan fokus setiap hari.';

  @override
  String get onboardingNameLabel => 'Nama Kamu';

  @override
  String get onboardingNameHelper => 'Bisa diubah kapan saja di Profil';

  @override
  String get onboardingPickTheme => 'Pilih Tema';

  @override
  String get onboardingPickThemeHint => 'Ketuk contoh untuk mencoba tema.';

  @override
  String get onboardingPickLanguage => 'Pilih Bahasa';

  @override
  String get onboardingPickLanguageHint =>
      'Bahasa dan tema bisa diubah di Pengaturan.';

  @override
  String get onboardingNext => 'Lanjut';

  @override
  String get onboardingFinish => 'Selesai';

  @override
  String onboardingStepProgress(int current, int total) {
    return '$current dari $total';
  }

  @override
  String get fieldNameLabel => 'Nama';

  @override
  String get onboardingNameEmptyError => 'Nama tidak boleh kosong';

  @override
  String homeGreeting(String name) {
    return 'Halo, $name';
  }

  @override
  String get homeTasksToday => 'Tugas Hari Ini';

  @override
  String get homeHabitsToday => 'Habits Hari Ini';

  @override
  String get homeNoActiveHabits => 'Belum ada habit aktif';

  @override
  String get homeStartPomodoroButton => 'Mulai Sesi Fokus';

  @override
  String get homeAddTask => 'Tambah Tugas';

  @override
  String get homeViewStats => 'Lihat Statistik';

  @override
  String get homeAddHabit => 'Tambah Habit';

  @override
  String get homeBackupDetails => 'Mengapa Perlu Cadangan?';

  @override
  String get homeBackupReason =>
      'Jika HP hilang atau rusak, kamu bisa memulihkan data dari cadangan yang disimpan di tempat lain.';

  @override
  String homeTasksRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tersisa $count tugas',
      zero: 'Semua selesai',
    );
    return '$_temp0';
  }

  @override
  String homeHabitsProgress(int done, int total) {
    return '$done dari $total';
  }

  @override
  String homeStreakDays(int count) {
    return '$count hari';
  }

  @override
  String homeHabitMinutes(int current, int target) {
    return '$current / $target mnt';
  }

  @override
  String homeXpMeta(int xp, int needed, String rank) {
    return '$xp / $needed XP · $rank';
  }

  @override
  String levelLabel(int level) {
    return 'Level $level';
  }

  @override
  String get tasksScreenTitle => 'Tasks';

  @override
  String get taskDuplicateTooltip => 'Duplikat';

  @override
  String get priorityLowShort => 'Low';

  @override
  String get priorityMedShort => 'Med';

  @override
  String get priorityHighShort => 'High';

  @override
  String get editTaskTitle => 'Ubah Tugas';

  @override
  String get addTaskTitle => 'Tambah Tugas';

  @override
  String get fieldTitleLabel => 'Judul';

  @override
  String get taskTitleRequiredError => 'Judul wajib diisi';

  @override
  String get fieldDateLabel => 'Tanggal';

  @override
  String get fieldTimeOptionalLabel => 'Jam (Opsional)';

  @override
  String get fieldPriorityLabel => 'Prioritas';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get fieldLocationOptionalLabel => 'Lokasi (Opsional)';

  @override
  String get checklistOptionalLabel => 'Subtugas (Opsional)';

  @override
  String get addItemHint => 'Tambah Subtugas';

  @override
  String get autoCompleteSubtasksLabel =>
      'Tandai tugas selesai saat semua subtugas selesai';

  @override
  String get taskClearTime => 'Hapus Jam';

  @override
  String taskRemoveSubtask(String title) {
    return 'Hapus subtugas $title';
  }

  @override
  String get taskSubtasksLoading => 'Memuat subtugas…';

  @override
  String get taskSubtasksError => 'Subtugas belum bisa dimuat.';

  @override
  String get taskChecklistSaveError =>
      'Perubahan tugas dan subtugas belum tersimpan. Coba lagi.';

  @override
  String get taskSwipeHint =>
      'Geser ke kanan untuk mencentang atau membatalkan centang, ke kiri untuk menghapus.';

  @override
  String get openInMapsTooltip => 'Buka di Maps';

  @override
  String get openInMapsFailedMessage =>
      'Belum ada aplikasi maps di HP ini yang bisa membuka lokasi itu.';

  @override
  String subtaskProgress(int done, int total) {
    return '$done/$total subtugas';
  }

  @override
  String get habitsScreenTitle => 'Habits';

  @override
  String get editHabitTitle => 'Edit Habit';

  @override
  String get addHabitTitle => 'Tambah Habit';

  @override
  String get habitNameRequiredError => 'Nama wajib diisi';

  @override
  String get fieldFrequencyLabel => 'Frekuensi';

  @override
  String get frequencyDaily => 'Harian';

  @override
  String get frequencyWeekly => 'Mingguan';

  @override
  String get frequencyMonthly => 'Bulanan';

  @override
  String get frequencyCustom => 'Custom';

  @override
  String get customDaysRequiredError => 'Pilih minimal satu hari';

  @override
  String get customIntervalInvalidError => 'Isi angka 2 sampai 365';

  @override
  String get customDayOfMonthHelper =>
      'Bulan yang lebih pendek memakai tanggal terakhirnya.';

  @override
  String get customDayOfMonthInvalidError => 'Masukkan tanggal valid (1-31)';

  @override
  String get fieldScheduledTimeOptionalLabel => 'Waktu (Opsional)';

  @override
  String get hasProgressLabel => 'Gunakan Target Waktu';

  @override
  String get habitCheckHint =>
      'Cukup centang saat selesai. Aktifkan target waktu untuk mencatat menit fokus.';

  @override
  String get habitFocusHint =>
      'Setiap sesi fokus yang selesai untuk habit ini menambah menit menuju target harian.';

  @override
  String get habitFreeHint =>
      'Cukup centang habit ini saat selesai. Fokus bebas hanya masuk ke riwayat fokus.';

  @override
  String get habitUnavailableHint =>
      'Hari ini tidak ada target yang tersisa untuk habit ini. Kamu bisa mulai fokus bebas.';

  @override
  String get targetMinutesLabel => 'Target (Menit)';

  @override
  String get targetMinutesInvalidError =>
      'Masukkan target antara 1 dan 1.440 menit.';

  @override
  String taskMovedMessage(String title, String date) {
    return '\"$title\" dipindah ke $date';
  }

  @override
  String get noTasksHabitsThisDate =>
      'Tidak ada tugas atau habit pada tanggal ini.';

  @override
  String get pomodoroScreenTitle => 'Pomodoro';

  @override
  String get modeHabitLinked => 'Terkait Habit';

  @override
  String get modeFreeStanding => 'Fokus Bebas';

  @override
  String get selectHabitLabel => 'Pilih Habit';

  @override
  String get pauseButton => 'Jeda';

  @override
  String get resumeButton => 'Lanjutkan';

  @override
  String get sessionCompleteTitle => 'Sesi Selesai';

  @override
  String get focusRest => 'Istirahat';

  @override
  String get focusNext => 'Mulai Sesi Lagi';

  @override
  String get focusNextFree => 'Mulai Fokus Bebas';

  @override
  String get focusStopHint =>
      'Jika dihentikan, waktu sesi ini tidak akan tercatat di riwayat fokus.';

  @override
  String get focusStopHabitHint =>
      'Jika dihentikan, waktu sesi ini tidak akan tercatat di riwayat fokus atau progres habit.';

  @override
  String get focusLinkHint =>
      'Pilih habit dengan target waktu. Menit fokus akan ditambahkan saat sesi selesai.';

  @override
  String get focusFreeHint =>
      'Waktu fokus masuk ke riwayat tanpa menambah progres habit.';

  @override
  String get focusEditPresets => 'Ubah Pilihan Durasi';

  @override
  String get profileScreenTitle => 'Profil';

  @override
  String get changeAvatarTooltip => 'Ganti Avatar';

  @override
  String get editNameTooltip => 'Edit Nama';

  @override
  String get noNamePlaceholder => '(Belum ada nama)';

  @override
  String get profileStreakDaysLabel => 'hari streak';

  @override
  String get profileTasksDoneTodayLabel => 'Tugas Selesai Hari Ini';

  @override
  String get profileBadgeSingle => 'Badge';

  @override
  String profileBadgeProgress(int current, int goal) {
    return 'Streak saat ini: $current dari $goal hari.';
  }

  @override
  String profileBadgeNext(int days) {
    return 'Selesaikan tugas atau habit setiap hari selama $days hari lagi.';
  }

  @override
  String profileBadgeGoal(int days) {
    return 'Syarat: streak $days hari.';
  }

  @override
  String get profileFreezeHelp =>
      'Freeze melindungi streak saat kamu melewatkan satu hari. Tazk otomatis memakai satu freeze untuk setiap hari yang terlewat jika tersedia.';

  @override
  String get profileBadgesLabel => 'badge';

  @override
  String get badgeCollectionTitle => 'Koleksi Badge';

  @override
  String badgesUnlockedCount(int unlocked, int total) {
    return '$unlocked dari $total';
  }

  @override
  String get avatarCollectionTitle => 'Kosmetik';

  @override
  String cosmeticsUnlockedCount(int count) {
    return '$count terbuka';
  }

  @override
  String get editNameDialogTitle => 'Edit Nama';

  @override
  String get splashTagline => 'Satu langkah kecil setiap hari';

  @override
  String get rankPerintis => 'Perintis';

  @override
  String get rankPetarung => 'Petarung';

  @override
  String get rankPenakluk => 'Penakluk';

  @override
  String get rankSangAhli => 'Sang Ahli';

  @override
  String get rankSangMaster => 'Sang Master';

  @override
  String get rankLegenda => 'Legenda';

  @override
  String get celebrationRankTitle => 'Rank Baru!';

  @override
  String get celebrationContinueAction => 'Lanjutkan';

  @override
  String get settingsScreenTitle => 'Pengaturan';

  @override
  String get settingsNotifications => 'Notifikasi';

  @override
  String get settingsAppearance => 'Tampilan';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get languageIndonesian => 'Indonesia';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsAbout => 'Tentang Tazk';

  @override
  String get settingsWriteFailed => 'Perubahan belum tersimpan. Coba lagi.';

  @override
  String get settingsScheduleFailed =>
      'Pilihan tersimpan. Jadwal pengingat belum diperbarui. Buka kembali Tazk untuk mencoba lagi.';

  @override
  String get settingsUnknown => 'Status belum diketahui';

  @override
  String get settingsReminders => 'Jenis Pengingat';

  @override
  String settingsReminderCount(int count) {
    return '$count dari 5 aktif di Tazk';
  }

  @override
  String get settingsAndroidBlocked =>
      'Pengingat aktif di Tazk, tetapi Android memblokir notifikasi.';

  @override
  String get notificationsScreenTitle => 'Notifikasi';

  @override
  String get notifTaskLabel => 'Tugas';

  @override
  String get notifHabitLabel => 'Habit';

  @override
  String get habitTypeLabel => 'Habit';

  @override
  String get notifStreakWarningLabel => 'Pengingat Streak';

  @override
  String get notifFreezeLabel => 'Freeze';

  @override
  String get notifFocusSessionLabel => 'Sesi Fokus';

  @override
  String get notifTaskSubtitle => 'Saat waktunya mengerjakan tugas';

  @override
  String get notifHabitSubtitle => 'Sesuai jadwal habit';

  @override
  String get notifStreakWarningSubtitle =>
      'Pukul 21.00 jika belum ada tugas atau habit yang selesai';

  @override
  String get notifFreezeSubtitle => 'Saat freeze otomatis dipakai';

  @override
  String get notifFocusSessionSubtitle => 'Saat sesi fokus selesai';

  @override
  String get permissionBannerMessage =>
      'Notifikasi dimatikan. Aktifkan agar pengingat tugas dan habit berfungsi.';

  @override
  String get permissionBannerAction => 'Aktifkan';

  @override
  String get notifStatusLabel => 'Izin Notifikasi Android';

  @override
  String get notifStatusEnabled => 'Aktif';

  @override
  String get notifStatusDisabled => 'Nonaktif';

  @override
  String get dbResetMessage =>
      'Data lokal sempat rusak, jadi Tazk amankan dengan mulai dari awal.';

  @override
  String get widgetStreakActiveLabel => 'Streak Aktif';

  @override
  String widgetMore(int shown, int total) {
    return '$shown/$total · Buka Tazk';
  }

  @override
  String get widgetTasksEmpty => 'Belum ada tugas';

  @override
  String get widgetHabitsEmpty => 'Belum ada habit';

  @override
  String get exactAlarmBannerMessage =>
      'Izin alarm presisi dimatikan. Pengingat bisa telat hingga 15 menit.';

  @override
  String get exactAlarmBannerAction => 'Aktifkan';

  @override
  String get exactAlarmSettingsTitle => 'Alarm Presisi';

  @override
  String get exactAlarmActive => 'Aktif';

  @override
  String get exactAlarmInactive => 'Nonaktif. Pengingat bisa terlambat.';

  @override
  String get aboutScreenTitle => 'Tentang Tazk';

  @override
  String aboutVersionLabel(String version) {
    return 'Versi $version';
  }

  @override
  String get aboutDescription =>
      'Kelola tugas, bangun habit, jalankan sesi fokus, dan catat uangmu dalam satu aplikasi.';

  @override
  String notifTaskReminderTitle(String title) {
    return 'Waktunya: $title';
  }

  @override
  String get notifTaskReminderBody =>
      'Tugas ini dijadwalkan sekarang. Yuk, selesaikan!';

  @override
  String notifHabitReminderTitle(String name) {
    return 'Waktunya: $name';
  }

  @override
  String get notifHabitReminderBody =>
      'Sekarang waktunya untuk habit ini. Satu langkah kecil bisa menjaga streak-mu.';

  @override
  String get notifStreakWarningTitle =>
      'Masih ada waktu untuk menjaga streak-mu';

  @override
  String get notifStreakWarningBody =>
      'Selesaikan satu tugas atau habit sebelum tengah malam untuk melanjutkan streak hari ini.';

  @override
  String get notifFreezeUsedTitle => 'Freeze terpakai!';

  @override
  String get notifFreezeUsedBody =>
      'Streak kamu tetap aman karena freeze otomatis dipakai untuk hari yang terlewat.';

  @override
  String get stateEmptyTasksTitle => 'Belum ada tugas';

  @override
  String get stateEmptyTasksSubtitle =>
      'Tambahkan tugas pertamamu untuk mulai mengatur hari ini.';

  @override
  String get stateEmptyTasksAction => 'Tambah Tugas';

  @override
  String get stateErrorTitle => 'Gagal memuat data';

  @override
  String get stateErrorMessage => 'Terjadi kendala. Coba lagi sebentar.';

  @override
  String get stateRetryAction => 'Coba Lagi';

  @override
  String get navStats => 'Statistik';

  @override
  String get statsPeriodWeek => 'Minggu';

  @override
  String get statsPeriodMonth => '30 Hari';

  @override
  String statsCompared(Object range) {
    return 'Dibandingkan dengan $range';
  }

  @override
  String statsPoints(int points) {
    return '$points poin';
  }

  @override
  String statsHoursLong(int hours) {
    return '$hours jam';
  }

  @override
  String statsMinutesLong(int minutes) {
    return '$minutes menit';
  }

  @override
  String get statsHabitTitle => 'Habit Paling Konsisten';

  @override
  String get statsDetails => 'Rincian Harian';

  @override
  String get statsNone => 'Tidak ada yang selesai';

  @override
  String get statsFew => 'Kurang dari separuh selesai';

  @override
  String get statsMost => 'Setidaknya separuh selesai';

  @override
  String get statsAll => 'Semua selesai';

  @override
  String get statsFuture => 'Belum tiba';

  @override
  String get statsPeriodYear => 'Tahun';

  @override
  String get statsTasksDone => 'Tugas Selesai';

  @override
  String get statsFocusTime => 'Waktu Fokus';

  @override
  String statsDurationHoursMinutes(int hours, int minutes) {
    return '${hours}j ${minutes}m';
  }

  @override
  String statsDurationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String get statsValueDash => '–';

  @override
  String get statsXpWeek => 'XP Minggu Ini';

  @override
  String get statsXpMonth => 'XP 30 Hari Terakhir';

  @override
  String get statsXpYear => 'XP Tahun Ini';

  @override
  String get statsHabitConsistency => 'Konsistensi Habit · 91 Hari';

  @override
  String statsDaysCount(int days) {
    return '$days hari';
  }

  @override
  String get statsLegendRare => 'jarang';

  @override
  String get statsLegendFrequent => 'rutin';

  @override
  String get statsVsLastWeek => 'dari minggu lalu';

  @override
  String get statsVsLastMonth => 'dari 30 hari sebelumnya';

  @override
  String get statsVsLastYear => 'dari tahun lalu';

  @override
  String get statsEmptyWeek => 'Belum ada data minggu ini';

  @override
  String get statsEmptyMonth => 'Belum ada data dalam 30 hari terakhir';

  @override
  String get statsEmptyYear => 'Belum ada data tahun ini';

  @override
  String get statsEmptyHint =>
      'Selesaikan tugas atau jalankan sesi fokus, lalu kembali ke sini.';

  @override
  String get statsXpEmpty => 'Belum ada XP';

  @override
  String get statsHeatmapEmpty => 'Belum ada catatan habit';

  @override
  String statsInsightProductive(String day) {
    return 'Kamu paling produktif hari $day.';
  }

  @override
  String statsInsightConsistentHabit(String habit) {
    return '$habit paling konsisten belakangan ini.';
  }

  @override
  String get statsInsightEmpty =>
      'Insight muncul setelah kamu menyelesaikan beberapa tugas dan habit.';

  @override
  String get statsNoComparison => 'belum ada pembanding';

  @override
  String get dayMonday => 'Senin';

  @override
  String get dayTuesday => 'Selasa';

  @override
  String get dayWednesday => 'Rabu';

  @override
  String get dayThursday => 'Kamis';

  @override
  String get dayFriday => 'Jumat';

  @override
  String get daySaturday => 'Sabtu';

  @override
  String get daySunday => 'Minggu';

  @override
  String get aboutPrivacyTitle => 'Kebijakan Privasi';

  @override
  String get aboutPrivacyBody =>
      'Tidak ada akun yang diperlukan. Tazk menyimpan tugas, habit, sesi fokus, dan catatan uang di HP-mu tanpa mengunggahnya secara otomatis. Saat kamu memeriksa pembaruan, Tazk menghubungi situs Tazk untuk membaca versi terbaru.\n\nTazk tidak mengakses GPS, kamera, atau mikrofon. Teks lokasi yang kamu tulis tersimpan bersama tugas dan ikut dalam cadangan. Saat kamu membuka lokasi di Maps, teks itu diteruskan ke layanan peta.\n\nKamu memilih tempat menyimpan atau membagikan cadangan JSON. Siapa pun yang bisa membuka file itu dapat membaca catatan pribadi dan keuanganmu. Saat memulihkan data, kamu memilih file melalui Android tanpa memberi Tazk akses ke seluruh penyimpanan. Menghapus aplikasi akan menghapus data lokalnya.\n\nIzin notifikasi memungkinkan Tazk menampilkan pengingat. Akses alarm presisi membantu pengingat berbunyi sesuai jadwal. Pengecualian optimasi baterai membantu Tazk bekerja di latar belakang. Kamu bisa menambahkan widget untuk menampilkan catatan di layar utama.';

  @override
  String get aboutLicensesTitle => 'Lisensi Open Source';

  @override
  String get aboutFooter =>
      'Dibuat dengan Flutter. Gratis, tanpa iklan, tanpa akun.';

  @override
  String get pomodoroStatusIdle => 'Siap fokus';

  @override
  String get pomodoroStatusRunning => 'Fokus berjalan';

  @override
  String get pomodoroStatusPaused => 'Dijeda';

  @override
  String get pomodoroDurationHint => 'Ketuk waktu untuk mengubah durasi';

  @override
  String get customDurationTitle => 'Atur Durasi';

  @override
  String get customDurationFieldLabel => 'Menit';

  @override
  String get customDurationHint => '1 sampai 180 menit';

  @override
  String get customDurationInvalid => 'Masukkan 1 sampai 180 menit';

  @override
  String get presetEditTitle => 'Ubah Durasi Pilihan';

  @override
  String get presetEditHint => 'Tekan lama angka untuk mengubahnya.';

  @override
  String get fieldCategoryOptionalLabel => 'Kategori (Opsional)';

  @override
  String get categoryNoneLabel => 'Tanpa Kategori';

  @override
  String get settingsCategories => 'Kategori';

  @override
  String get manageCategoriesLabel => 'Kategori Tugas dan Habit';

  @override
  String get categoriesScreenTitle => 'Kategori Tugas dan Habit';

  @override
  String get addCategoryTitle => 'Kategori Baru';

  @override
  String get editCategoryTitle => 'Ubah Kategori';

  @override
  String get categoryNameLabel => 'Nama Kategori';

  @override
  String get categoryNameHint => 'mis. Kerja, Belanja';

  @override
  String get categoryColorLabel => 'Warna';

  @override
  String get saveCategoryLabel => 'Simpan Kategori';

  @override
  String get deleteCategoryTitle => 'Hapus Kategori?';

  @override
  String get deleteCategoryBody =>
      'Tugas dan habit di kategori ini tetap ada. Hanya kategorinya yang dilepas.';

  @override
  String get deleteCategoryConfirm => 'Hapus';

  @override
  String get categoryEmptyTitle => 'Belum ada kategori';

  @override
  String get categoryEmptyBody =>
      'Buat kategori untuk mengelompokkan tugas dan habit.';

  @override
  String get categoryEmptyAction => 'Buat Kategori';

  @override
  String get categoryNameDuplicateError => 'Nama kategori itu sudah dipakai';

  @override
  String get categorySaveFailedMessage =>
      'Kategori belum tersimpan. Coba lagi.';

  @override
  String get categoryDeleteFailedMessage =>
      'Kategori belum terhapus. Coba lagi.';

  @override
  String get categoryColorSage => 'Sage';

  @override
  String get categoryColorHoney => 'Madu';

  @override
  String get categoryColorRose => 'Ros';

  @override
  String get categoryColorSky => 'Langit';

  @override
  String get categoryColorPlum => 'Plum';

  @override
  String get categoryColorSand => 'Pasir';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsBackupLabel => 'Cadangkan & Pulihkan';

  @override
  String get settingsBackupSubtitle =>
      'Ekspor atau pulihkan data dengan file JSON';

  @override
  String get backupScreenTitle => 'Cadangkan & Pulihkan';

  @override
  String get backupLocalNote =>
      'Siapa pun yang bisa membuka file JSON ini dapat membaca data pribadi dan catatan uang, termasuk nama, tugas, lokasi, habit, dan riwayat aktivitas. Simpan di tempat aman.';

  @override
  String get backupExportAction => 'Ekspor Data';

  @override
  String get backupImportAction => 'Pulihkan Data';

  @override
  String get backupDriveDeferred =>
      'Tazk tidak menyimpan cadangan di server. Kamu memilih sendiri tempat menyimpan atau membagikan file.';

  @override
  String get backupExportDone =>
      'File dibagikan. Pastikan aplikasi penerima sudah menyimpannya sebelum kamu menghapus Tazk.';

  @override
  String get backupReadFailed =>
      'File tidak bisa dibaca. Periksa akses ke file dan coba lagi.';

  @override
  String get backupExportFailed =>
      'Cadangan gagal dibuat. Periksa ruang penyimpanan dan coba lagi.';

  @override
  String get backupShareFailed => 'File gagal dibagikan. Coba lagi.';

  @override
  String get backupReminderFailed =>
      'File dibagikan, tetapi pengingat cadangan gagal diperbarui. Pastikan file tersimpan.';

  @override
  String get backupPreparing => 'Menyiapkan cadangan…';

  @override
  String get backupChecking => 'Memeriksa cadangan…';

  @override
  String get backupRestoring => 'Memulihkan data…';

  @override
  String get backupRefreshing => 'Memperbarui pengingat dan widget…';

  @override
  String backupCreated(String date) {
    return 'Dibuat: $date';
  }

  @override
  String get backupNoDate => 'Tanggal pembuatan tidak tersedia.';

  @override
  String get backupExportTooLarge =>
      'Cadangan melebihi 10 MiB. File tidak dibagikan. Jangan hapus Tazk sebelum datamu aman.';

  @override
  String get backupImportDone => 'Data berhasil dipulihkan.';

  @override
  String get backupImportInvalid =>
      'Isi cadangan rusak atau tidak lengkap. Pilih file lain.';

  @override
  String get backupConfirmTitle => 'Timpa Data Lokal?';

  @override
  String get backupFocusActive =>
      'Selesaikan atau hentikan sesi fokus sebelum memulihkan data.';

  @override
  String get backupShareUnknown =>
      'Tazk belum bisa memastikan file dibagikan. Periksa apakah cadangan tersimpan di aplikasi tujuan.';

  @override
  String get backupConfirmBody =>
      'Semua data di Tazk, termasuk profil, pengaturan, dan catatan uang, akan diganti dengan isi cadangan. Tindakan ini tidak bisa dibatalkan.';

  @override
  String get backupConfirmAction => 'Ya, Timpa';

  @override
  String backupSummary(Object tasks, Object habits, Object money) {
    return 'Tugas: $tasks\nHabit: $habits\nCatatan uang: $money';
  }

  @override
  String backupVersion(int version) {
    return 'Versi: $version';
  }

  @override
  String get backupWrongVersion =>
      'Tazk belum mendukung versi cadangan ini. Periksa pembaruan aplikasi.';

  @override
  String get backupWrongFormat => 'Pilih file cadangan Tazk dalam format JSON.';

  @override
  String get backupStorageFailed =>
      'Pemulihan gagal. Data sebelumnya tetap utuh. Periksa ruang penyimpanan dan coba lagi.';

  @override
  String get backupRefreshFailed =>
      'Data sudah dipulihkan, tetapi sebagian pengingat atau widget belum diperbarui.';

  @override
  String get backupRefreshRecovered => 'Pengingat dan widget sudah diperbarui.';

  @override
  String get backupRetry => 'Coba Lagi';

  @override
  String get backupTooLarge =>
      'Ukuran cadangan maksimal 10 MiB. File ini melebihi batas.';

  @override
  String get searchNoResultsTitle => 'Tidak ada hasil';

  @override
  String get batteryTitle => 'Izinkan Tazk Tetap Berjalan';

  @override
  String get batteryBody =>
      'Android bisa menunda pengingat jika Tazk lama tidak dibuka. Izinkan Tazk berjalan di latar belakang agar pengingat lebih tepat waktu.';

  @override
  String get batteryAllow => 'Izinkan';

  @override
  String get batteryLater => 'Nanti Saja';

  @override
  String get batterySettingsTitle => 'Aktivitas Latar Belakang';

  @override
  String get batterySettingsOn => 'Tazk dikecualikan dari optimasi baterai.';

  @override
  String get batterySettingsOff =>
      'Optimasi baterai bisa menunda pengingat dan pembaruan widget.';

  @override
  String get updateCheckLabel => 'Periksa Pembaruan';

  @override
  String get updateCheckSubtitle => 'Cari versi terbaru Tazk.';

  @override
  String get updateChecking => 'Memeriksa pembaruan…';

  @override
  String updateCheckedAt(String date, String time) {
    return 'Diperiksa $date pukul $time';
  }

  @override
  String updateBannerTitle(String version) {
    return 'Versi $version tersedia';
  }

  @override
  String get updateBannerAction => 'Unduh';

  @override
  String get updateBannerDismiss => 'Nanti';

  @override
  String get updateCheckUpToDate => 'Tazk sudah menggunakan versi terbaru.';

  @override
  String get updateCheckFailed => 'Gagal memeriksa pembaruan';

  @override
  String profileJoinedMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Bergabung $months bulan lalu',
      one: 'Bergabung 1 bulan lalu',
    );
    return '$_temp0';
  }

  @override
  String get profileJoinedThisMonth => 'Bergabung bulan ini';

  @override
  String get streakBrokenTitle => 'Streak kamu putus';

  @override
  String get streakBrokenBody =>
      'Tidak ada aktivitas pada hari yang terlewat, jadi streak dimulai ulang. Selesaikan satu hal hari ini untuk memulai lagi.';

  @override
  String get streakHistoryTitle => '7 Hari Terakhir';

  @override
  String get streakHistoryActive => 'ada aktivitas';

  @override
  String get streakHistoryMissed => 'tidak ada aktivitas';

  @override
  String freezeAvailableLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count freeze tersedia',
      one: '1 freeze tersedia',
    );
    return '$_temp0';
  }

  @override
  String freezeProgressLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari lagi menuju freeze berikutnya',
      one: '1 hari lagi menuju freeze berikutnya',
    );
    return '$_temp0';
  }

  @override
  String levelUpTitle(int level) {
    return 'Naik ke level $level!';
  }

  @override
  String get widgetLoading => 'Memuat…';

  @override
  String get widgetTodayTitle => 'Hari Ini';

  @override
  String get widgetTasksTitle => 'Tugas Hari Ini';

  @override
  String get widgetHabitsTitle => 'Habits Hari Ini';

  @override
  String get widgetMarkDone => 'Tandai selesai';

  @override
  String get widgetMarkUndone => 'Tandai belum selesai';

  @override
  String get tileLockedLabel => 'Terkunci';

  @override
  String get tileUnlockedLabel => 'Terbuka';

  @override
  String get navMoney => 'Uang';

  @override
  String get moneyBalanceNow => 'Sisa Uang';

  @override
  String get moneyBalancePeriod =>
      'Saldo mencakup bulan sebelumnya. Uang masuk dan keluar hanya untuk bulan yang dipilih.';

  @override
  String get moneyNegativeBalance =>
      'Total pengeluaran lebih besar dari pemasukan. Cek apakah semua pemasukan sudah dicatat.';

  @override
  String moneyBalanceEndOf(String month) {
    return 'Sisa Uang Akhir $month';
  }

  @override
  String get moneyIncome => 'Uang Masuk';

  @override
  String get moneyExpense => 'Uang Keluar';

  @override
  String get moneyKindIn => 'Masuk';

  @override
  String get moneyKindOut => 'Keluar';

  @override
  String get moneyTabEntries => 'Catatan';

  @override
  String get moneyTabRecap => 'Rekap';

  @override
  String get moneyPreviousMonth => 'Bulan sebelumnya';

  @override
  String get moneyNextMonth => 'Bulan berikutnya';

  @override
  String get moneyAdd => 'Catat';

  @override
  String moneyWidgetAdd(String category) {
    return 'Catat $category';
  }

  @override
  String get moneyEntryTitle => 'Catat Uang';

  @override
  String get moneyEntryEditTitle => 'Ubah Catatan';

  @override
  String get moneyToday => 'Hari Ini';

  @override
  String get moneyYesterday => 'Kemarin';

  @override
  String get moneyDateTitle => 'Tanggal';

  @override
  String get moneyDateOther => 'Pilih Tanggal Lain';

  @override
  String moneyEmptyTitle(String month) {
    return 'Belum ada catatan di $month';
  }

  @override
  String get moneyEmptyBody =>
      'Catat uang yang kamu punya sekarang atau yang terakhir kamu beli. Cukup kategori dan nominal.';

  @override
  String get moneyRecapOutTitle => 'Uang Habis ke Mana';

  @override
  String get moneyRecapInTitle => 'Uang Datang dari Mana';

  @override
  String moneyRecapTotal(String month) {
    return 'Total $month';
  }

  @override
  String moneyRecapEmptyOut(String month) {
    return 'Belum ada uang keluar di $month.';
  }

  @override
  String moneyRecapEmptyIn(String month) {
    return 'Belum ada uang masuk di $month.';
  }

  @override
  String get moneySixMonths => 'Enam Bulan Terakhir';

  @override
  String moneySixMonthsUntil(String month) {
    return 'Enam Bulan sampai $month';
  }

  @override
  String moneyMonthSummary(String month, String income, String expense) {
    return '$month: masuk $income, keluar $expense';
  }

  @override
  String get moneyPickCategory => 'Pilih Kategori';

  @override
  String get moneyFillAmount => 'Isi Nominal';

  @override
  String moneyAmountMaximum(String amount) {
    return 'Maksimal: $amount';
  }

  @override
  String get moneyPercentNote =>
      'Persentase dibulatkan, jadi jumlahnya bisa berbeda dari 100%.';

  @override
  String get moneySave => 'Simpan';

  @override
  String get moneyDelete => 'Hapus';

  @override
  String get moneyUndo => 'Urungkan';

  @override
  String get moneyNoteHint => 'Catatan (opsional)';

  @override
  String get moneyDeleteDigit => 'Hapus satu angka';

  @override
  String moneySaved(String category, String amount) {
    return '$category $amount tercatat';
  }

  @override
  String get moneyUpdated => 'Perubahan tersimpan';

  @override
  String get moneyDeleted => 'Catatan dihapus';

  @override
  String get saveFailed => 'Belum tersimpan. Coba lagi.';

  @override
  String get moneyCategoryAddTile => 'Tambah';

  @override
  String get moneyCategoryOwnTitle => 'Kategori Uang Buatanmu';

  @override
  String get moneyCategoryNew => 'Kategori Uang Baru';

  @override
  String get moneyCategoryEdit => 'Ubah Kategori Uang';

  @override
  String get moneyCategoryIcon => 'Ikon';

  @override
  String get moneyCategoryNameHint => 'Misalnya Servis motor';

  @override
  String get moneyCategoryDeleteTitle => 'Hapus Kategori Ini?';

  @override
  String get moneyCategoryDeleteBody =>
      'Catatan lama tetap menyimpan nama dan ikonnya. Kategori ini hanya hilang dari pilihan.';

  @override
  String get moneyCatMakan => 'Makan';

  @override
  String get moneyCatJajan => 'Jajan';

  @override
  String get moneyCatTransport => 'Transport';

  @override
  String get moneyCatKos => 'Kos';

  @override
  String get moneyCatBelanja => 'Belanja';

  @override
  String get moneyCatKuliah => 'Kuliah';

  @override
  String get moneyCatHiburan => 'Hiburan';

  @override
  String get moneyCatSehat => 'Kesehatan';

  @override
  String get moneyCatTagihan => 'Tagihan';

  @override
  String get moneyCatLain => 'Lainnya';

  @override
  String get moneyCatKiriman => 'Kiriman';

  @override
  String get moneyCatGaji => 'Gaji';

  @override
  String get moneyCatSampingan => 'Sampingan';

  @override
  String get moneyCatHadiah => 'Hadiah';

  @override
  String get moneyIconServis => 'Servis';

  @override
  String get moneyIconPulsa => 'Ponsel';

  @override
  String get moneyIconBaju => 'Baju';

  @override
  String get moneyIconOlahraga => 'Olahraga';

  @override
  String get moneyIconHewan => 'Hewan';

  @override
  String get moneyIconTabungan => 'Tabungan';

  @override
  String get moneyIconPerjalanan => 'Perjalanan';

  @override
  String get moneyIconCantik => 'Perawatan';

  @override
  String get moneyIconDonasi => 'Donasi';

  @override
  String get backupConfirmDropsMoney =>
      'File ini dibuat sebelum Tazk punya catatan uang, jadi semua catatan uang di HP ini akan hilang.';

  @override
  String get taskSwipeDone => 'Selesai';

  @override
  String get taskSwipeReopen => 'Buka Lagi';

  @override
  String get checklistItemDeleted => 'Subtugas dihapus';

  @override
  String get taskDeleted => 'Tugas dihapus';

  @override
  String get backupReminderMessage => 'Data belum dicadangkan selama 30 hari.';

  @override
  String get backupReminderAction => 'Cadangkan';

  @override
  String get backupReminderLater => 'Nanti';

  @override
  String get dayTodayLower => 'hari ini';

  @override
  String get dayTomorrowLower => 'besok';

  @override
  String dayInDays(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString hari lagi';
  }

  @override
  String get habitsByDay => 'Per Hari';

  @override
  String get habitsAll => 'Semua Habit';

  @override
  String get habitsSearchHint => 'Cari habit';

  @override
  String get partMorning => 'Pagi';

  @override
  String get partAfternoon => 'Siang dan Sore';

  @override
  String get partEvening => 'Malam';

  @override
  String get partAnytime => 'Kapan Saja';

  @override
  String get habitsNext => 'Berikutnya';

  @override
  String get habitsNoneTitle => 'Tidak ada jadwal';

  @override
  String habitsNoneOn(String day) {
    return 'Tidak ada habit di $day.';
  }

  @override
  String habitsNotYet(String day) {
    return '$day belum tiba, jadi belum bisa dicentang.';
  }

  @override
  String get habitsAllDone => 'Semua beres. Istirahat dulu.';

  @override
  String get habitsSomeDone => 'Lanjutkan, sudah mulai jalan.';

  @override
  String get habitsNoneDone => 'Mulai dari yang paling ringan.';

  @override
  String get habitsPastDone => 'Semua beres hari itu.';

  @override
  String get habitsPastLeft =>
      'Masih bisa dicentang kalau ada yang lupa dicatat.';

  @override
  String habitTimesInRow(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString kali beruntun';
  }

  @override
  String get habitGroupDaily => 'Tiap Hari';

  @override
  String get habitGroupWeekdays => 'Hari Tertentu';

  @override
  String get habitGroupInterval => 'Tiap Beberapa Hari';

  @override
  String get habitGroupMonthly => 'Tiap Bulan';

  @override
  String habitsCount(int count) {
    return '$count habit';
  }

  @override
  String habitEveryDays(int count) {
    return 'Tiap $count hari';
  }

  @override
  String habitMonthDate(int day) {
    return 'Tiap tanggal $day';
  }

  @override
  String get habitMonthEnd => 'Akhir bulan';

  @override
  String habitStartsOn(String day) {
    return 'Mulai $day';
  }

  @override
  String habitsLeftOn(String day) {
    return '$day, masih ada habit';
  }

  @override
  String get habitsMonthNote => 'Titik menandai habit yang tidak tiap hari.';

  @override
  String get weekPrevious => 'Pekan sebelumnya';

  @override
  String get weekNext => 'Pekan berikutnya';

  @override
  String get pickDate => 'Pilih tanggal';

  @override
  String weekRange(String from, String to) {
    return '$from sampai $to';
  }

  @override
  String searchFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString ditemukan';
  }

  @override
  String get searchClose => 'Tutup pencarian';

  @override
  String searchNoMatch(String query) {
    return 'Tidak ada yang cocok dengan \"$query\".';
  }

  @override
  String get habitsEmptyBody => 'Mulai satu saja dulu.';

  @override
  String habitDeleteTitle(String name) {
    return 'Hapus $name?';
  }

  @override
  String habitDeleteOnly(String day) {
    return 'Hanya $day';
  }

  @override
  String get habitDeleteOnlyNote => 'Jadwal lainnya tetap ada.';

  @override
  String habitDeleteFrom(String day) {
    return '$day dan seterusnya';
  }

  @override
  String get habitDeleteFromNote =>
      'Catatan sebelum tanggal ini tetap tersimpan.';

  @override
  String get habitDeleteAllNote => 'Habit ini hilang seluruhnya.';

  @override
  String habitSkipped(String name, String day) {
    return '$name dilewati pada $day';
  }

  @override
  String habitEnded(String name, String day) {
    return '$name berhenti mulai $day';
  }

  @override
  String habitDeleted(String name) {
    return '$name dihapus';
  }

  @override
  String get habitUpcoming => 'Jadwal Berikutnya';

  @override
  String get habitNoUpcoming => 'Tidak ada jadwal lagi.';

  @override
  String get habitDaysLabel => 'Hari';

  @override
  String get habitEveryLabel => 'Tiap Berapa Hari';

  @override
  String get habitMonthDateLabel => 'Tanggal Berapa';

  @override
  String get habitStartLabel => 'Mulai';

  @override
  String habitStartToday(String day) {
    return 'Hari ini, $day';
  }

  @override
  String habitFirstInfo(String day) {
    return 'Pertama kali muncul $day. Hari sebelumnya tidak ikut terisi.';
  }

  @override
  String habitChangeInfo(String day) {
    return 'Jadwal baru berlaku mulai $day. Catatan sebelumnya tetap.';
  }

  @override
  String get habitPickTime => 'Pilih Jam';

  @override
  String habitSavedFrom(String day) {
    return 'Tersimpan. Mulai $day';
  }

  @override
  String get discardTitle => 'Buang Perubahan?';

  @override
  String get discardBody => 'Isian yang belum disimpan akan hilang.';

  @override
  String get discardKeep => 'Lanjut Mengisi';

  @override
  String get discardLeave => 'Buang';

  @override
  String habitStopsOn(String day) {
    return 'Berhenti mulai $day';
  }

  @override
  String get habitGoOn => 'Lanjutkan';

  @override
  String habitProgressLabel(int current, int target) {
    return '$current/$target menit';
  }

  @override
  String get tasksSearchHint => 'Cari tugas';

  @override
  String get moneySearchHint => 'Cari catatan';

  @override
  String get tasksLate => 'Terlambat';

  @override
  String get tasksToday => 'Hari Ini';

  @override
  String get tasksTomorrow => 'Besok';

  @override
  String get tasksLater => 'Nanti';

  @override
  String get tasksGroupDone => 'beres';

  @override
  String taskFinished(String title) {
    return '$title selesai';
  }

  @override
  String get homeNoTasksTitle => 'Belum ada tugas hari ini';

  @override
  String get homeNoTasksBody =>
      'Santai dulu, atau tambah satu tugas kecil untuk mulai.';

  @override
  String get moneyPickMonth => 'Pilih bulan';

  @override
  String get yearPrevious => 'Tahun sebelumnya';

  @override
  String get yearNext => 'Tahun berikutnya';

  @override
  String calendarItems(int count) {
    return '$count item';
  }

  @override
  String get calendarEmptyBody => 'Tambah tugas kalau ada yang mau dikerjakan.';

  @override
  String get calendarMoveHint =>
      'Seret tugas ke tanggal lain atau ketuk ikon kalender di samping tugas.';

  @override
  String get calendarMoveAction => 'Pindahkan Tugas';

  @override
  String get calendarOutside => 'di luar bulan ini';

  @override
  String get calendarOpen => 'masih ada aktivitas yang belum selesai';

  @override
  String get calendarList => 'Daftar Tanggal';

  @override
  String calendarLeftOn(String day) {
    return '$day, masih ada yang belum selesai';
  }

  @override
  String focusDoneFree(int minutes) {
    return '$minutes menit fokus tercatat.';
  }

  @override
  String focusDoneHabit(int minutes, String name) {
    return '$minutes menit tercatat untuk \"$name\". Target hari itu tercapai.';
  }

  @override
  String focusDonePartly(int minutes, String name, int left) {
    return '$minutes menit tercatat untuk \"$name\". Tinggal $left menit lagi.';
  }

  @override
  String get focusBackToSession => 'Kembali ke Sesi Fokus';

  @override
  String get focusStopped => 'Sesi dihentikan. Waktunya tidak dicatat.';

  @override
  String get focusStop => 'Hentikan Sesi';

  @override
  String get focusNoHabits =>
      'Tidak ada habit bertarget menit yang tersisa hari ini.';

  @override
  String habitMinutes(int minutes) {
    return '$minutes menit';
  }

  @override
  String get updateOpenFailed =>
      'Tautan unduhan tidak bisa dibuka. Pastikan ada browser di HP ini.';

  @override
  String get avatarMascot => 'Maskot Tazk';

  @override
  String get streakHistoryFrozen => 'dilindungi freeze';

  @override
  String statsHeatmapSemantics(Object range) {
    return 'Rentang tetap, termasuk minggu ini: $range. Filter di atas tidak mengubahnya.';
  }

  @override
  String get widgetNothingPlanned => 'Tidak ada rencana';

  @override
  String get widgetAllDone => 'Semua beres';

  @override
  String widgetLeft(int count) {
    return '$count lagi';
  }

  @override
  String homeXpProgress(int xp, int needed) {
    return '$xp / $needed XP';
  }

  @override
  String profileJoinedYears(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Bergabung $years tahun lalu',
    );
    return '$_temp0';
  }
}
