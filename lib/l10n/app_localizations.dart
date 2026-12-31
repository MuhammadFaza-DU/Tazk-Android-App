import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In id, this message translates to:
  /// **'Tazk'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In id, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTasks.
  ///
  /// In id, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navHabits.
  ///
  /// In id, this message translates to:
  /// **'Habits'**
  String get navHabits;

  /// No description provided for @navCalendar.
  ///
  /// In id, this message translates to:
  /// **'Kalender'**
  String get navCalendar;

  /// No description provided for @navProfile.
  ///
  /// In id, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @navSettings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get navSettings;

  /// No description provided for @navMore.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get navMore;

  /// No description provided for @navAbout.
  ///
  /// In id, this message translates to:
  /// **'Tentang'**
  String get navAbout;

  /// No description provided for @comingSoonMessage.
  ///
  /// In id, this message translates to:
  /// **'{title} segera hadir'**
  String comingSoonMessage(String title);

  /// No description provided for @cancelButton.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancelButton;

  /// No description provided for @saveButton.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get saveButton;

  /// No description provided for @habitTotalDoneLabel.
  ///
  /// In id, this message translates to:
  /// **'Total Selesai'**
  String get habitTotalDoneLabel;

  /// No description provided for @habitConsistencyLabel.
  ///
  /// In id, this message translates to:
  /// **'Konsistensi'**
  String get habitConsistencyLabel;

  /// No description provided for @habitReminderLabel.
  ///
  /// In id, this message translates to:
  /// **'Pengingat'**
  String get habitReminderLabel;

  /// No description provided for @habitTargetLabel.
  ///
  /// In id, this message translates to:
  /// **'Target'**
  String get habitTargetLabel;

  /// No description provided for @habitMinutesPerDay.
  ///
  /// In id, this message translates to:
  /// **'{minutes} menit / hari'**
  String habitMinutesPerDay(int minutes);

  /// No description provided for @habitHistoryWindowTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat 4 Minggu'**
  String get habitHistoryWindowTitle;

  /// No description provided for @habitHistoryDates.
  ///
  /// In id, this message translates to:
  /// **'Lihat Tanggal'**
  String get habitHistoryDates;

  /// No description provided for @habitLegendMissed.
  ///
  /// In id, this message translates to:
  /// **'lewat'**
  String get habitLegendMissed;

  /// No description provided for @habitLegendDone.
  ///
  /// In id, this message translates to:
  /// **'selesai'**
  String get habitLegendDone;

  /// No description provided for @habitDayDoneSemantics.
  ///
  /// In id, this message translates to:
  /// **'selesai'**
  String get habitDayDoneSemantics;

  /// No description provided for @habitDayNotDoneSemantics.
  ///
  /// In id, this message translates to:
  /// **'belum selesai'**
  String get habitDayNotDoneSemantics;

  /// No description provided for @habitDayMissedSemantics.
  ///
  /// In id, this message translates to:
  /// **'terlewat'**
  String get habitDayMissedSemantics;

  /// No description provided for @habitDayPartialSemantics.
  ///
  /// In id, this message translates to:
  /// **'sebagian selesai'**
  String get habitDayPartialSemantics;

  /// No description provided for @habitDayNotDueSemantics.
  ///
  /// In id, this message translates to:
  /// **'tidak dijadwalkan'**
  String get habitDayNotDueSemantics;

  /// No description provided for @okButton.
  ///
  /// In id, this message translates to:
  /// **'OK'**
  String get okButton;

  /// No description provided for @deleteButton.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get deleteButton;

  /// No description provided for @deleteTaskTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus Tugas Ini?'**
  String get deleteTaskTitle;

  /// No description provided for @deleteTaskBody.
  ///
  /// In id, this message translates to:
  /// **'Tugas ini dan semua subtugasnya akan dihapus. Kamu bisa memilih Urungkan sesaat setelah menghapusnya.'**
  String get deleteTaskBody;

  /// No description provided for @startButton.
  ///
  /// In id, this message translates to:
  /// **'Mulai'**
  String get startButton;

  /// No description provided for @onboardingWelcome.
  ///
  /// In id, this message translates to:
  /// **'Halo! Aku Tazk'**
  String get onboardingWelcome;

  /// No description provided for @onboardingAskName.
  ///
  /// In id, this message translates to:
  /// **'Atur tugas, jaga kebiasaan, dan fokus setiap hari.'**
  String get onboardingAskName;

  /// No description provided for @onboardingNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama Kamu'**
  String get onboardingNameLabel;

  /// No description provided for @onboardingNameHelper.
  ///
  /// In id, this message translates to:
  /// **'Bisa diubah kapan saja di Profil'**
  String get onboardingNameHelper;

  /// No description provided for @onboardingPickTheme.
  ///
  /// In id, this message translates to:
  /// **'Pilih Tema'**
  String get onboardingPickTheme;

  /// No description provided for @onboardingPickThemeHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk contoh untuk mencoba tema.'**
  String get onboardingPickThemeHint;

  /// No description provided for @onboardingPickLanguage.
  ///
  /// In id, this message translates to:
  /// **'Pilih Bahasa'**
  String get onboardingPickLanguage;

  /// No description provided for @onboardingPickLanguageHint.
  ///
  /// In id, this message translates to:
  /// **'Bahasa dan tema bisa diubah di Pengaturan.'**
  String get onboardingPickLanguageHint;

  /// No description provided for @onboardingNext.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get onboardingNext;

  /// No description provided for @onboardingFinish.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get onboardingFinish;

  /// No description provided for @onboardingStepProgress.
  ///
  /// In id, this message translates to:
  /// **'{current} dari {total}'**
  String onboardingStepProgress(int current, int total);

  /// No description provided for @fieldNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get fieldNameLabel;

  /// No description provided for @onboardingNameEmptyError.
  ///
  /// In id, this message translates to:
  /// **'Nama tidak boleh kosong'**
  String get onboardingNameEmptyError;

  /// No description provided for @homeGreeting.
  ///
  /// In id, this message translates to:
  /// **'Halo, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeTasksToday.
  ///
  /// In id, this message translates to:
  /// **'Tugas Hari Ini'**
  String get homeTasksToday;

  /// No description provided for @homeHabitsToday.
  ///
  /// In id, this message translates to:
  /// **'Habits Hari Ini'**
  String get homeHabitsToday;

  /// No description provided for @homeNoActiveHabits.
  ///
  /// In id, this message translates to:
  /// **'Belum ada habit aktif'**
  String get homeNoActiveHabits;

  /// No description provided for @homeStartPomodoroButton.
  ///
  /// In id, this message translates to:
  /// **'Mulai Sesi Fokus'**
  String get homeStartPomodoroButton;

  /// No description provided for @homeAddTask.
  ///
  /// In id, this message translates to:
  /// **'Tambah Tugas'**
  String get homeAddTask;

  /// No description provided for @homeViewStats.
  ///
  /// In id, this message translates to:
  /// **'Lihat Statistik'**
  String get homeViewStats;

  /// No description provided for @homeAddHabit.
  ///
  /// In id, this message translates to:
  /// **'Tambah Habit'**
  String get homeAddHabit;

  /// No description provided for @homeBackupDetails.
  ///
  /// In id, this message translates to:
  /// **'Mengapa Perlu Cadangan?'**
  String get homeBackupDetails;

  /// No description provided for @homeBackupReason.
  ///
  /// In id, this message translates to:
  /// **'Jika HP hilang atau rusak, kamu bisa memulihkan data dari cadangan yang disimpan di tempat lain.'**
  String get homeBackupReason;

  /// No description provided for @homeTasksRemaining.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =0{Semua selesai} other{Tersisa {count} tugas}}'**
  String homeTasksRemaining(int count);

  /// No description provided for @homeHabitsProgress.
  ///
  /// In id, this message translates to:
  /// **'{done} dari {total}'**
  String homeHabitsProgress(int done, int total);

  /// No description provided for @homeStreakDays.
  ///
  /// In id, this message translates to:
  /// **'{count} hari'**
  String homeStreakDays(int count);

  /// No description provided for @homeHabitMinutes.
  ///
  /// In id, this message translates to:
  /// **'{current} / {target} mnt'**
  String homeHabitMinutes(int current, int target);

  /// No description provided for @homeXpMeta.
  ///
  /// In id, this message translates to:
  /// **'{xp} / {needed} XP · {rank}'**
  String homeXpMeta(int xp, int needed, String rank);

  /// No description provided for @levelLabel.
  ///
  /// In id, this message translates to:
  /// **'Level {level}'**
  String levelLabel(int level);

  /// No description provided for @tasksScreenTitle.
  ///
  /// In id, this message translates to:
  /// **'Tasks'**
  String get tasksScreenTitle;

  /// No description provided for @taskDuplicateTooltip.
  ///
  /// In id, this message translates to:
  /// **'Duplikat'**
  String get taskDuplicateTooltip;

  /// No description provided for @priorityLowShort.
  ///
  /// In id, this message translates to:
  /// **'Low'**
  String get priorityLowShort;

  /// No description provided for @priorityMedShort.
  ///
  /// In id, this message translates to:
  /// **'Med'**
  String get priorityMedShort;

  /// No description provided for @priorityHighShort.
  ///
  /// In id, this message translates to:
  /// **'High'**
  String get priorityHighShort;

  /// No description provided for @editTaskTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah Tugas'**
  String get editTaskTitle;

  /// No description provided for @addTaskTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah Tugas'**
  String get addTaskTitle;

  /// No description provided for @fieldTitleLabel.
  ///
  /// In id, this message translates to:
  /// **'Judul'**
  String get fieldTitleLabel;

  /// No description provided for @taskTitleRequiredError.
  ///
  /// In id, this message translates to:
  /// **'Judul wajib diisi'**
  String get taskTitleRequiredError;

  /// No description provided for @fieldDateLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal'**
  String get fieldDateLabel;

  /// No description provided for @fieldTimeOptionalLabel.
  ///
  /// In id, this message translates to:
  /// **'Jam (Opsional)'**
  String get fieldTimeOptionalLabel;

  /// No description provided for @fieldPriorityLabel.
  ///
  /// In id, this message translates to:
  /// **'Prioritas'**
  String get fieldPriorityLabel;

  /// No description provided for @priorityLow.
  ///
  /// In id, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In id, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In id, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @fieldLocationOptionalLabel.
  ///
  /// In id, this message translates to:
  /// **'Lokasi (Opsional)'**
  String get fieldLocationOptionalLabel;

  /// No description provided for @checklistOptionalLabel.
  ///
  /// In id, this message translates to:
  /// **'Subtugas (Opsional)'**
  String get checklistOptionalLabel;

  /// No description provided for @addItemHint.
  ///
  /// In id, this message translates to:
  /// **'Tambah Subtugas'**
  String get addItemHint;

  /// No description provided for @autoCompleteSubtasksLabel.
  ///
  /// In id, this message translates to:
  /// **'Tandai tugas selesai saat semua subtugas selesai'**
  String get autoCompleteSubtasksLabel;

  /// No description provided for @taskClearTime.
  ///
  /// In id, this message translates to:
  /// **'Hapus Jam'**
  String get taskClearTime;

  /// No description provided for @taskRemoveSubtask.
  ///
  /// In id, this message translates to:
  /// **'Hapus subtugas {title}'**
  String taskRemoveSubtask(String title);

  /// No description provided for @taskSubtasksLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat subtugas…'**
  String get taskSubtasksLoading;

  /// No description provided for @taskSubtasksError.
  ///
  /// In id, this message translates to:
  /// **'Subtugas belum bisa dimuat.'**
  String get taskSubtasksError;

  /// No description provided for @taskChecklistSaveError.
  ///
  /// In id, this message translates to:
  /// **'Perubahan tugas dan subtugas belum tersimpan. Coba lagi.'**
  String get taskChecklistSaveError;

  /// No description provided for @taskSwipeHint.
  ///
  /// In id, this message translates to:
  /// **'Geser ke kanan untuk mencentang atau membatalkan centang, ke kiri untuk menghapus.'**
  String get taskSwipeHint;

  /// No description provided for @openInMapsTooltip.
  ///
  /// In id, this message translates to:
  /// **'Buka di Maps'**
  String get openInMapsTooltip;

  /// No description provided for @openInMapsFailedMessage.
  ///
  /// In id, this message translates to:
  /// **'Belum ada aplikasi maps di HP ini yang bisa membuka lokasi itu.'**
  String get openInMapsFailedMessage;

  /// No description provided for @subtaskProgress.
  ///
  /// In id, this message translates to:
  /// **'{done}/{total} subtugas'**
  String subtaskProgress(int done, int total);

  /// No description provided for @habitsScreenTitle.
  ///
  /// In id, this message translates to:
  /// **'Habits'**
  String get habitsScreenTitle;

  /// No description provided for @editHabitTitle.
  ///
  /// In id, this message translates to:
  /// **'Edit Habit'**
  String get editHabitTitle;

  /// No description provided for @addHabitTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah Habit'**
  String get addHabitTitle;

  /// No description provided for @habitNameRequiredError.
  ///
  /// In id, this message translates to:
  /// **'Nama wajib diisi'**
  String get habitNameRequiredError;

  /// No description provided for @fieldFrequencyLabel.
  ///
  /// In id, this message translates to:
  /// **'Frekuensi'**
  String get fieldFrequencyLabel;

  /// No description provided for @frequencyDaily.
  ///
  /// In id, this message translates to:
  /// **'Harian'**
  String get frequencyDaily;

  /// No description provided for @frequencyWeekly.
  ///
  /// In id, this message translates to:
  /// **'Mingguan'**
  String get frequencyWeekly;

  /// No description provided for @frequencyMonthly.
  ///
  /// In id, this message translates to:
  /// **'Bulanan'**
  String get frequencyMonthly;

  /// No description provided for @frequencyCustom.
  ///
  /// In id, this message translates to:
  /// **'Custom'**
  String get frequencyCustom;

  /// No description provided for @customDaysRequiredError.
  ///
  /// In id, this message translates to:
  /// **'Pilih minimal satu hari'**
  String get customDaysRequiredError;

  /// No description provided for @customIntervalInvalidError.
  ///
  /// In id, this message translates to:
  /// **'Isi angka 2 sampai 365'**
  String get customIntervalInvalidError;

  /// No description provided for @customDayOfMonthHelper.
  ///
  /// In id, this message translates to:
  /// **'Bulan yang lebih pendek memakai tanggal terakhirnya.'**
  String get customDayOfMonthHelper;

  /// No description provided for @customDayOfMonthInvalidError.
  ///
  /// In id, this message translates to:
  /// **'Masukkan tanggal valid (1-31)'**
  String get customDayOfMonthInvalidError;

  /// No description provided for @fieldScheduledTimeOptionalLabel.
  ///
  /// In id, this message translates to:
  /// **'Waktu (Opsional)'**
  String get fieldScheduledTimeOptionalLabel;

  /// No description provided for @hasProgressLabel.
  ///
  /// In id, this message translates to:
  /// **'Gunakan Target Waktu'**
  String get hasProgressLabel;

  /// No description provided for @habitCheckHint.
  ///
  /// In id, this message translates to:
  /// **'Cukup centang saat selesai. Aktifkan target waktu untuk mencatat menit fokus.'**
  String get habitCheckHint;

  /// No description provided for @habitFocusHint.
  ///
  /// In id, this message translates to:
  /// **'Setiap sesi fokus yang selesai untuk habit ini menambah menit menuju target harian.'**
  String get habitFocusHint;

  /// No description provided for @habitFreeHint.
  ///
  /// In id, this message translates to:
  /// **'Cukup centang habit ini saat selesai. Fokus bebas hanya masuk ke riwayat fokus.'**
  String get habitFreeHint;

  /// No description provided for @habitUnavailableHint.
  ///
  /// In id, this message translates to:
  /// **'Hari ini tidak ada target yang tersisa untuk habit ini. Kamu bisa mulai fokus bebas.'**
  String get habitUnavailableHint;

  /// No description provided for @targetMinutesLabel.
  ///
  /// In id, this message translates to:
  /// **'Target (Menit)'**
  String get targetMinutesLabel;

  /// No description provided for @targetMinutesInvalidError.
  ///
  /// In id, this message translates to:
  /// **'Masukkan target antara 1 dan 1.440 menit.'**
  String get targetMinutesInvalidError;

  /// No description provided for @taskMovedMessage.
  ///
  /// In id, this message translates to:
  /// **'\"{title}\" dipindah ke {date}'**
  String taskMovedMessage(String title, String date);

  /// No description provided for @noTasksHabitsThisDate.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada tugas atau habit pada tanggal ini.'**
  String get noTasksHabitsThisDate;

  /// No description provided for @pomodoroScreenTitle.
  ///
  /// In id, this message translates to:
  /// **'Pomodoro'**
  String get pomodoroScreenTitle;

  /// No description provided for @modeHabitLinked.
  ///
  /// In id, this message translates to:
  /// **'Terkait Habit'**
  String get modeHabitLinked;

  /// No description provided for @modeFreeStanding.
  ///
  /// In id, this message translates to:
  /// **'Fokus Bebas'**
  String get modeFreeStanding;

  /// No description provided for @selectHabitLabel.
  ///
  /// In id, this message translates to:
  /// **'Pilih Habit'**
  String get selectHabitLabel;

  /// No description provided for @pauseButton.
  ///
  /// In id, this message translates to:
  /// **'Jeda'**
  String get pauseButton;

  /// No description provided for @resumeButton.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan'**
  String get resumeButton;

  /// No description provided for @sessionCompleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Sesi Selesai'**
  String get sessionCompleteTitle;

  /// No description provided for @focusRest.
  ///
  /// In id, this message translates to:
  /// **'Istirahat'**
  String get focusRest;

  /// No description provided for @focusNext.
  ///
  /// In id, this message translates to:
  /// **'Mulai Sesi Lagi'**
  String get focusNext;

  /// No description provided for @focusNextFree.
  ///
  /// In id, this message translates to:
  /// **'Mulai Fokus Bebas'**
  String get focusNextFree;

  /// No description provided for @focusStopHint.
  ///
  /// In id, this message translates to:
  /// **'Jika dihentikan, waktu sesi ini tidak akan tercatat di riwayat fokus.'**
  String get focusStopHint;

  /// No description provided for @focusStopHabitHint.
  ///
  /// In id, this message translates to:
  /// **'Jika dihentikan, waktu sesi ini tidak akan tercatat di riwayat fokus atau progres habit.'**
  String get focusStopHabitHint;

  /// No description provided for @focusLinkHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih habit dengan target waktu. Menit fokus akan ditambahkan saat sesi selesai.'**
  String get focusLinkHint;

  /// No description provided for @focusFreeHint.
  ///
  /// In id, this message translates to:
  /// **'Waktu fokus masuk ke riwayat tanpa menambah progres habit.'**
  String get focusFreeHint;

  /// No description provided for @focusEditPresets.
  ///
  /// In id, this message translates to:
  /// **'Ubah Pilihan Durasi'**
  String get focusEditPresets;

  /// No description provided for @profileScreenTitle.
  ///
  /// In id, this message translates to:
  /// **'Profil'**
  String get profileScreenTitle;

  /// No description provided for @changeAvatarTooltip.
  ///
  /// In id, this message translates to:
  /// **'Ganti Avatar'**
  String get changeAvatarTooltip;

  /// No description provided for @editNameTooltip.
  ///
  /// In id, this message translates to:
  /// **'Edit Nama'**
  String get editNameTooltip;

  /// No description provided for @noNamePlaceholder.
  ///
  /// In id, this message translates to:
  /// **'(Belum ada nama)'**
  String get noNamePlaceholder;

  /// No description provided for @profileStreakDaysLabel.
  ///
  /// In id, this message translates to:
  /// **'hari streak'**
  String get profileStreakDaysLabel;

  /// No description provided for @profileTasksDoneTodayLabel.
  ///
  /// In id, this message translates to:
  /// **'Tugas Selesai Hari Ini'**
  String get profileTasksDoneTodayLabel;

  /// No description provided for @profileBadgeSingle.
  ///
  /// In id, this message translates to:
  /// **'Badge'**
  String get profileBadgeSingle;

  /// No description provided for @profileBadgeProgress.
  ///
  /// In id, this message translates to:
  /// **'Streak saat ini: {current} dari {goal} hari.'**
  String profileBadgeProgress(int current, int goal);

  /// No description provided for @profileBadgeNext.
  ///
  /// In id, this message translates to:
  /// **'Selesaikan tugas atau habit setiap hari selama {days} hari lagi.'**
  String profileBadgeNext(int days);

  /// No description provided for @profileBadgeGoal.
  ///
  /// In id, this message translates to:
  /// **'Syarat: streak {days} hari.'**
  String profileBadgeGoal(int days);

  /// No description provided for @profileFreezeHelp.
  ///
  /// In id, this message translates to:
  /// **'Freeze melindungi streak saat kamu melewatkan satu hari. Tazk otomatis memakai satu freeze untuk setiap hari yang terlewat jika tersedia.'**
  String get profileFreezeHelp;

  /// No description provided for @profileBadgesLabel.
  ///
  /// In id, this message translates to:
  /// **'badge'**
  String get profileBadgesLabel;

  /// No description provided for @badgeCollectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Koleksi Badge'**
  String get badgeCollectionTitle;

  /// No description provided for @badgesUnlockedCount.
  ///
  /// In id, this message translates to:
  /// **'{unlocked} dari {total}'**
  String badgesUnlockedCount(int unlocked, int total);

  /// No description provided for @avatarCollectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Kosmetik'**
  String get avatarCollectionTitle;

  /// No description provided for @cosmeticsUnlockedCount.
  ///
  /// In id, this message translates to:
  /// **'{count} terbuka'**
  String cosmeticsUnlockedCount(int count);

  /// No description provided for @editNameDialogTitle.
  ///
  /// In id, this message translates to:
  /// **'Edit Nama'**
  String get editNameDialogTitle;

  /// No description provided for @splashTagline.
  ///
  /// In id, this message translates to:
  /// **'Satu langkah kecil setiap hari'**
  String get splashTagline;

  /// No description provided for @rankPerintis.
  ///
  /// In id, this message translates to:
  /// **'Perintis'**
  String get rankPerintis;

  /// No description provided for @rankPetarung.
  ///
  /// In id, this message translates to:
  /// **'Petarung'**
  String get rankPetarung;

  /// No description provided for @rankPenakluk.
  ///
  /// In id, this message translates to:
  /// **'Penakluk'**
  String get rankPenakluk;

  /// No description provided for @rankSangAhli.
  ///
  /// In id, this message translates to:
  /// **'Sang Ahli'**
  String get rankSangAhli;

  /// No description provided for @rankSangMaster.
  ///
  /// In id, this message translates to:
  /// **'Sang Master'**
  String get rankSangMaster;

  /// No description provided for @rankLegenda.
  ///
  /// In id, this message translates to:
  /// **'Legenda'**
  String get rankLegenda;

  /// No description provided for @celebrationRankTitle.
  ///
  /// In id, this message translates to:
  /// **'Rank Baru!'**
  String get celebrationRankTitle;

  /// No description provided for @celebrationContinueAction.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan'**
  String get celebrationContinueAction;

  /// No description provided for @settingsScreenTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settingsScreenTitle;

  /// No description provided for @settingsNotifications.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get settingsNotifications;

  /// No description provided for @settingsAppearance.
  ///
  /// In id, this message translates to:
  /// **'Tampilan'**
  String get settingsAppearance;

  /// No description provided for @themeLight.
  ///
  /// In id, this message translates to:
  /// **'Terang'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In id, this message translates to:
  /// **'Gelap'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get settingsLanguage;

  /// No description provided for @languageIndonesian.
  ///
  /// In id, this message translates to:
  /// **'Indonesia'**
  String get languageIndonesian;

  /// No description provided for @languageEnglish.
  ///
  /// In id, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsAbout.
  ///
  /// In id, this message translates to:
  /// **'Tentang Tazk'**
  String get settingsAbout;

  /// No description provided for @settingsWriteFailed.
  ///
  /// In id, this message translates to:
  /// **'Perubahan belum tersimpan. Coba lagi.'**
  String get settingsWriteFailed;

  /// No description provided for @settingsScheduleFailed.
  ///
  /// In id, this message translates to:
  /// **'Pilihan tersimpan. Jadwal pengingat belum diperbarui. Buka kembali Tazk untuk mencoba lagi.'**
  String get settingsScheduleFailed;

  /// No description provided for @settingsUnknown.
  ///
  /// In id, this message translates to:
  /// **'Status belum diketahui'**
  String get settingsUnknown;

  /// No description provided for @settingsReminders.
  ///
  /// In id, this message translates to:
  /// **'Jenis Pengingat'**
  String get settingsReminders;

  /// No description provided for @settingsReminderCount.
  ///
  /// In id, this message translates to:
  /// **'{count} dari 5 aktif di Tazk'**
  String settingsReminderCount(int count);

  /// No description provided for @settingsAndroidBlocked.
  ///
  /// In id, this message translates to:
  /// **'Pengingat aktif di Tazk, tetapi Android memblokir notifikasi.'**
  String get settingsAndroidBlocked;

  /// No description provided for @notificationsScreenTitle.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get notificationsScreenTitle;

  /// No description provided for @notifTaskLabel.
  ///
  /// In id, this message translates to:
  /// **'Tugas'**
  String get notifTaskLabel;

  /// No description provided for @notifHabitLabel.
  ///
  /// In id, this message translates to:
  /// **'Habit'**
  String get notifHabitLabel;

  /// No description provided for @habitTypeLabel.
  ///
  /// In id, this message translates to:
  /// **'Habit'**
  String get habitTypeLabel;

  /// No description provided for @notifStreakWarningLabel.
  ///
  /// In id, this message translates to:
  /// **'Pengingat Streak'**
  String get notifStreakWarningLabel;

  /// No description provided for @notifFreezeLabel.
  ///
  /// In id, this message translates to:
  /// **'Freeze'**
  String get notifFreezeLabel;

  /// No description provided for @notifFocusSessionLabel.
  ///
  /// In id, this message translates to:
  /// **'Sesi Fokus'**
  String get notifFocusSessionLabel;

  /// No description provided for @notifTaskSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Saat waktunya mengerjakan tugas'**
  String get notifTaskSubtitle;

  /// No description provided for @notifHabitSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Sesuai jadwal habit'**
  String get notifHabitSubtitle;

  /// No description provided for @notifStreakWarningSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pukul 21.00 jika belum ada tugas atau habit yang selesai'**
  String get notifStreakWarningSubtitle;

  /// No description provided for @notifFreezeSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Saat freeze otomatis dipakai'**
  String get notifFreezeSubtitle;

  /// No description provided for @notifFocusSessionSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Saat sesi fokus selesai'**
  String get notifFocusSessionSubtitle;

  /// No description provided for @permissionBannerMessage.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi dimatikan. Aktifkan agar pengingat tugas dan habit berfungsi.'**
  String get permissionBannerMessage;

  /// No description provided for @permissionBannerAction.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan'**
  String get permissionBannerAction;

  /// No description provided for @notifStatusLabel.
  ///
  /// In id, this message translates to:
  /// **'Izin Notifikasi Android'**
  String get notifStatusLabel;

  /// No description provided for @notifStatusEnabled.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get notifStatusEnabled;

  /// No description provided for @notifStatusDisabled.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get notifStatusDisabled;

  /// No description provided for @dbResetMessage.
  ///
  /// In id, this message translates to:
  /// **'Data lokal sempat rusak, jadi Tazk amankan dengan mulai dari awal.'**
  String get dbResetMessage;

  /// No description provided for @widgetStreakActiveLabel.
  ///
  /// In id, this message translates to:
  /// **'Streak Aktif'**
  String get widgetStreakActiveLabel;

  /// No description provided for @widgetMore.
  ///
  /// In id, this message translates to:
  /// **'{shown}/{total} · Buka Tazk'**
  String widgetMore(int shown, int total);

  /// No description provided for @widgetTasksEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tugas'**
  String get widgetTasksEmpty;

  /// No description provided for @widgetHabitsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada habit'**
  String get widgetHabitsEmpty;

  /// No description provided for @exactAlarmBannerMessage.
  ///
  /// In id, this message translates to:
  /// **'Izin alarm presisi dimatikan. Pengingat bisa telat hingga 15 menit.'**
  String get exactAlarmBannerMessage;

  /// No description provided for @exactAlarmBannerAction.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan'**
  String get exactAlarmBannerAction;

  /// No description provided for @exactAlarmSettingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Alarm Presisi'**
  String get exactAlarmSettingsTitle;

  /// No description provided for @exactAlarmActive.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get exactAlarmActive;

  /// No description provided for @exactAlarmInactive.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif. Pengingat bisa terlambat.'**
  String get exactAlarmInactive;

  /// No description provided for @aboutScreenTitle.
  ///
  /// In id, this message translates to:
  /// **'Tentang Tazk'**
  String get aboutScreenTitle;

  /// No description provided for @aboutVersionLabel.
  ///
  /// In id, this message translates to:
  /// **'Versi {version}'**
  String aboutVersionLabel(String version);

  /// No description provided for @aboutDescription.
  ///
  /// In id, this message translates to:
  /// **'Kelola tugas, bangun habit, jalankan sesi fokus, dan catat uangmu dalam satu aplikasi.'**
  String get aboutDescription;

  /// No description provided for @notifTaskReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Waktunya: {title}'**
  String notifTaskReminderTitle(String title);

  /// No description provided for @notifTaskReminderBody.
  ///
  /// In id, this message translates to:
  /// **'Tugas ini dijadwalkan sekarang. Yuk, selesaikan!'**
  String get notifTaskReminderBody;

  /// No description provided for @notifHabitReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Waktunya: {name}'**
  String notifHabitReminderTitle(String name);

  /// No description provided for @notifHabitReminderBody.
  ///
  /// In id, this message translates to:
  /// **'Sekarang waktunya untuk habit ini. Satu langkah kecil bisa menjaga streak-mu.'**
  String get notifHabitReminderBody;

  /// No description provided for @notifStreakWarningTitle.
  ///
  /// In id, this message translates to:
  /// **'Masih ada waktu untuk menjaga streak-mu'**
  String get notifStreakWarningTitle;

  /// No description provided for @notifStreakWarningBody.
  ///
  /// In id, this message translates to:
  /// **'Selesaikan satu tugas atau habit sebelum tengah malam untuk melanjutkan streak hari ini.'**
  String get notifStreakWarningBody;

  /// No description provided for @notifFreezeUsedTitle.
  ///
  /// In id, this message translates to:
  /// **'Freeze terpakai!'**
  String get notifFreezeUsedTitle;

  /// No description provided for @notifFreezeUsedBody.
  ///
  /// In id, this message translates to:
  /// **'Streak kamu tetap aman karena freeze otomatis dipakai untuk hari yang terlewat.'**
  String get notifFreezeUsedBody;

  /// No description provided for @stateEmptyTasksTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tugas'**
  String get stateEmptyTasksTitle;

  /// No description provided for @stateEmptyTasksSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan tugas pertamamu untuk mulai mengatur hari ini.'**
  String get stateEmptyTasksSubtitle;

  /// No description provided for @stateEmptyTasksAction.
  ///
  /// In id, this message translates to:
  /// **'Tambah Tugas'**
  String get stateEmptyTasksAction;

  /// No description provided for @stateErrorTitle.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat data'**
  String get stateErrorTitle;

  /// No description provided for @stateErrorMessage.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kendala. Coba lagi sebentar.'**
  String get stateErrorMessage;

  /// No description provided for @stateRetryAction.
  ///
  /// In id, this message translates to:
  /// **'Coba Lagi'**
  String get stateRetryAction;

  /// No description provided for @navStats.
  ///
  /// In id, this message translates to:
  /// **'Statistik'**
  String get navStats;

  /// No description provided for @statsPeriodWeek.
  ///
  /// In id, this message translates to:
  /// **'Minggu'**
  String get statsPeriodWeek;

  /// No description provided for @statsPeriodMonth.
  ///
  /// In id, this message translates to:
  /// **'30 Hari'**
  String get statsPeriodMonth;

  /// No description provided for @statsCompared.
  ///
  /// In id, this message translates to:
  /// **'Dibandingkan dengan {range}'**
  String statsCompared(Object range);

  /// No description provided for @statsPoints.
  ///
  /// In id, this message translates to:
  /// **'{points} poin'**
  String statsPoints(int points);

  /// No description provided for @statsHoursLong.
  ///
  /// In id, this message translates to:
  /// **'{hours} jam'**
  String statsHoursLong(int hours);

  /// No description provided for @statsMinutesLong.
  ///
  /// In id, this message translates to:
  /// **'{minutes} menit'**
  String statsMinutesLong(int minutes);

  /// No description provided for @statsHabitTitle.
  ///
  /// In id, this message translates to:
  /// **'Habit Paling Konsisten'**
  String get statsHabitTitle;

  /// No description provided for @statsDetails.
  ///
  /// In id, this message translates to:
  /// **'Rincian Harian'**
  String get statsDetails;

  /// No description provided for @statsNone.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada yang selesai'**
  String get statsNone;

  /// No description provided for @statsFew.
  ///
  /// In id, this message translates to:
  /// **'Kurang dari separuh selesai'**
  String get statsFew;

  /// No description provided for @statsMost.
  ///
  /// In id, this message translates to:
  /// **'Setidaknya separuh selesai'**
  String get statsMost;

  /// No description provided for @statsAll.
  ///
  /// In id, this message translates to:
  /// **'Semua selesai'**
  String get statsAll;

  /// No description provided for @statsFuture.
  ///
  /// In id, this message translates to:
  /// **'Belum tiba'**
  String get statsFuture;

  /// No description provided for @statsPeriodYear.
  ///
  /// In id, this message translates to:
  /// **'Tahun'**
  String get statsPeriodYear;

  /// No description provided for @statsTasksDone.
  ///
  /// In id, this message translates to:
  /// **'Tugas Selesai'**
  String get statsTasksDone;

  /// No description provided for @statsFocusTime.
  ///
  /// In id, this message translates to:
  /// **'Waktu Fokus'**
  String get statsFocusTime;

  /// No description provided for @statsDurationHoursMinutes.
  ///
  /// In id, this message translates to:
  /// **'{hours}j {minutes}m'**
  String statsDurationHoursMinutes(int hours, int minutes);

  /// No description provided for @statsDurationMinutes.
  ///
  /// In id, this message translates to:
  /// **'{minutes}m'**
  String statsDurationMinutes(int minutes);

  /// No description provided for @statsValueDash.
  ///
  /// In id, this message translates to:
  /// **'–'**
  String get statsValueDash;

  /// No description provided for @statsXpWeek.
  ///
  /// In id, this message translates to:
  /// **'XP Minggu Ini'**
  String get statsXpWeek;

  /// No description provided for @statsXpMonth.
  ///
  /// In id, this message translates to:
  /// **'XP 30 Hari Terakhir'**
  String get statsXpMonth;

  /// No description provided for @statsXpYear.
  ///
  /// In id, this message translates to:
  /// **'XP Tahun Ini'**
  String get statsXpYear;

  /// No description provided for @statsHabitConsistency.
  ///
  /// In id, this message translates to:
  /// **'Konsistensi Habit · 91 Hari'**
  String get statsHabitConsistency;

  /// No description provided for @statsDaysCount.
  ///
  /// In id, this message translates to:
  /// **'{days} hari'**
  String statsDaysCount(int days);

  /// No description provided for @statsLegendRare.
  ///
  /// In id, this message translates to:
  /// **'jarang'**
  String get statsLegendRare;

  /// No description provided for @statsLegendFrequent.
  ///
  /// In id, this message translates to:
  /// **'rutin'**
  String get statsLegendFrequent;

  /// No description provided for @statsVsLastWeek.
  ///
  /// In id, this message translates to:
  /// **'dari minggu lalu'**
  String get statsVsLastWeek;

  /// No description provided for @statsVsLastMonth.
  ///
  /// In id, this message translates to:
  /// **'dari 30 hari sebelumnya'**
  String get statsVsLastMonth;

  /// No description provided for @statsVsLastYear.
  ///
  /// In id, this message translates to:
  /// **'dari tahun lalu'**
  String get statsVsLastYear;

  /// No description provided for @statsEmptyWeek.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data minggu ini'**
  String get statsEmptyWeek;

  /// No description provided for @statsEmptyMonth.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data dalam 30 hari terakhir'**
  String get statsEmptyMonth;

  /// No description provided for @statsEmptyYear.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data tahun ini'**
  String get statsEmptyYear;

  /// No description provided for @statsEmptyHint.
  ///
  /// In id, this message translates to:
  /// **'Selesaikan tugas atau jalankan sesi fokus, lalu kembali ke sini.'**
  String get statsEmptyHint;

  /// No description provided for @statsXpEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada XP'**
  String get statsXpEmpty;

  /// No description provided for @statsHeatmapEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan habit'**
  String get statsHeatmapEmpty;

  /// No description provided for @statsInsightProductive.
  ///
  /// In id, this message translates to:
  /// **'Kamu paling produktif hari {day}.'**
  String statsInsightProductive(String day);

  /// No description provided for @statsInsightConsistentHabit.
  ///
  /// In id, this message translates to:
  /// **'{habit} paling konsisten belakangan ini.'**
  String statsInsightConsistentHabit(String habit);

  /// No description provided for @statsInsightEmpty.
  ///
  /// In id, this message translates to:
  /// **'Insight muncul setelah kamu menyelesaikan beberapa tugas dan habit.'**
  String get statsInsightEmpty;

  /// No description provided for @statsNoComparison.
  ///
  /// In id, this message translates to:
  /// **'belum ada pembanding'**
  String get statsNoComparison;

  /// No description provided for @dayMonday.
  ///
  /// In id, this message translates to:
  /// **'Senin'**
  String get dayMonday;

  /// No description provided for @dayTuesday.
  ///
  /// In id, this message translates to:
  /// **'Selasa'**
  String get dayTuesday;

  /// No description provided for @dayWednesday.
  ///
  /// In id, this message translates to:
  /// **'Rabu'**
  String get dayWednesday;

  /// No description provided for @dayThursday.
  ///
  /// In id, this message translates to:
  /// **'Kamis'**
  String get dayThursday;

  /// No description provided for @dayFriday.
  ///
  /// In id, this message translates to:
  /// **'Jumat'**
  String get dayFriday;

  /// No description provided for @daySaturday.
  ///
  /// In id, this message translates to:
  /// **'Sabtu'**
  String get daySaturday;

  /// No description provided for @daySunday.
  ///
  /// In id, this message translates to:
  /// **'Minggu'**
  String get daySunday;

  /// No description provided for @aboutPrivacyTitle.
  ///
  /// In id, this message translates to:
  /// **'Kebijakan Privasi'**
  String get aboutPrivacyTitle;

  /// No description provided for @aboutPrivacyBody.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada akun yang diperlukan. Tazk menyimpan tugas, habit, sesi fokus, dan catatan uang di HP-mu tanpa mengunggahnya secara otomatis. Saat kamu memeriksa pembaruan, Tazk menghubungi situs Tazk untuk membaca versi terbaru.\n\nTazk tidak mengakses GPS, kamera, atau mikrofon. Teks lokasi yang kamu tulis tersimpan bersama tugas dan ikut dalam cadangan. Saat kamu membuka lokasi di Maps, teks itu diteruskan ke layanan peta.\n\nKamu memilih tempat menyimpan atau membagikan cadangan JSON. Siapa pun yang bisa membuka file itu dapat membaca catatan pribadi dan keuanganmu. Saat memulihkan data, kamu memilih file melalui Android tanpa memberi Tazk akses ke seluruh penyimpanan. Menghapus aplikasi akan menghapus data lokalnya.\n\nIzin notifikasi memungkinkan Tazk menampilkan pengingat. Akses alarm presisi membantu pengingat berbunyi sesuai jadwal. Pengecualian optimasi baterai membantu Tazk bekerja di latar belakang. Kamu bisa menambahkan widget untuk menampilkan catatan di layar utama.'**
  String get aboutPrivacyBody;

  /// No description provided for @aboutLicensesTitle.
  ///
  /// In id, this message translates to:
  /// **'Lisensi Open Source'**
  String get aboutLicensesTitle;

  /// No description provided for @aboutFooter.
  ///
  /// In id, this message translates to:
  /// **'Dibuat dengan Flutter. Gratis, tanpa iklan, tanpa akun.'**
  String get aboutFooter;

  /// No description provided for @pomodoroStatusIdle.
  ///
  /// In id, this message translates to:
  /// **'Siap fokus'**
  String get pomodoroStatusIdle;

  /// No description provided for @pomodoroStatusRunning.
  ///
  /// In id, this message translates to:
  /// **'Fokus berjalan'**
  String get pomodoroStatusRunning;

  /// No description provided for @pomodoroStatusPaused.
  ///
  /// In id, this message translates to:
  /// **'Dijeda'**
  String get pomodoroStatusPaused;

  /// No description provided for @pomodoroDurationHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk waktu untuk mengubah durasi'**
  String get pomodoroDurationHint;

  /// No description provided for @customDurationTitle.
  ///
  /// In id, this message translates to:
  /// **'Atur Durasi'**
  String get customDurationTitle;

  /// No description provided for @customDurationFieldLabel.
  ///
  /// In id, this message translates to:
  /// **'Menit'**
  String get customDurationFieldLabel;

  /// No description provided for @customDurationHint.
  ///
  /// In id, this message translates to:
  /// **'1 sampai 180 menit'**
  String get customDurationHint;

  /// No description provided for @customDurationInvalid.
  ///
  /// In id, this message translates to:
  /// **'Masukkan 1 sampai 180 menit'**
  String get customDurationInvalid;

  /// No description provided for @presetEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah Durasi Pilihan'**
  String get presetEditTitle;

  /// No description provided for @presetEditHint.
  ///
  /// In id, this message translates to:
  /// **'Tekan lama angka untuk mengubahnya.'**
  String get presetEditHint;

  /// No description provided for @fieldCategoryOptionalLabel.
  ///
  /// In id, this message translates to:
  /// **'Kategori (Opsional)'**
  String get fieldCategoryOptionalLabel;

  /// No description provided for @categoryNoneLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanpa Kategori'**
  String get categoryNoneLabel;

  /// No description provided for @settingsCategories.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get settingsCategories;

  /// No description provided for @manageCategoriesLabel.
  ///
  /// In id, this message translates to:
  /// **'Kategori Tugas dan Habit'**
  String get manageCategoriesLabel;

  /// No description provided for @categoriesScreenTitle.
  ///
  /// In id, this message translates to:
  /// **'Kategori Tugas dan Habit'**
  String get categoriesScreenTitle;

  /// No description provided for @addCategoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Kategori Baru'**
  String get addCategoryTitle;

  /// No description provided for @editCategoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah Kategori'**
  String get editCategoryTitle;

  /// No description provided for @categoryNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama Kategori'**
  String get categoryNameLabel;

  /// No description provided for @categoryNameHint.
  ///
  /// In id, this message translates to:
  /// **'mis. Kerja, Belanja'**
  String get categoryNameHint;

  /// No description provided for @categoryColorLabel.
  ///
  /// In id, this message translates to:
  /// **'Warna'**
  String get categoryColorLabel;

  /// No description provided for @saveCategoryLabel.
  ///
  /// In id, this message translates to:
  /// **'Simpan Kategori'**
  String get saveCategoryLabel;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus Kategori?'**
  String get deleteCategoryTitle;

  /// No description provided for @deleteCategoryBody.
  ///
  /// In id, this message translates to:
  /// **'Tugas dan habit di kategori ini tetap ada. Hanya kategorinya yang dilepas.'**
  String get deleteCategoryBody;

  /// No description provided for @deleteCategoryConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get deleteCategoryConfirm;

  /// No description provided for @categoryEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kategori'**
  String get categoryEmptyTitle;

  /// No description provided for @categoryEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Buat kategori untuk mengelompokkan tugas dan habit.'**
  String get categoryEmptyBody;

  /// No description provided for @categoryEmptyAction.
  ///
  /// In id, this message translates to:
  /// **'Buat Kategori'**
  String get categoryEmptyAction;

  /// No description provided for @categoryNameDuplicateError.
  ///
  /// In id, this message translates to:
  /// **'Nama kategori itu sudah dipakai'**
  String get categoryNameDuplicateError;

  /// No description provided for @categorySaveFailedMessage.
  ///
  /// In id, this message translates to:
  /// **'Kategori belum tersimpan. Coba lagi.'**
  String get categorySaveFailedMessage;

  /// No description provided for @categoryDeleteFailedMessage.
  ///
  /// In id, this message translates to:
  /// **'Kategori belum terhapus. Coba lagi.'**
  String get categoryDeleteFailedMessage;

  /// No description provided for @categoryColorSage.
  ///
  /// In id, this message translates to:
  /// **'Sage'**
  String get categoryColorSage;

  /// No description provided for @categoryColorHoney.
  ///
  /// In id, this message translates to:
  /// **'Madu'**
  String get categoryColorHoney;

  /// No description provided for @categoryColorRose.
  ///
  /// In id, this message translates to:
  /// **'Ros'**
  String get categoryColorRose;

  /// No description provided for @categoryColorSky.
  ///
  /// In id, this message translates to:
  /// **'Langit'**
  String get categoryColorSky;

  /// No description provided for @categoryColorPlum.
  ///
  /// In id, this message translates to:
  /// **'Plum'**
  String get categoryColorPlum;

  /// No description provided for @categoryColorSand.
  ///
  /// In id, this message translates to:
  /// **'Pasir'**
  String get categoryColorSand;

  /// No description provided for @settingsData.
  ///
  /// In id, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @settingsBackupLabel.
  ///
  /// In id, this message translates to:
  /// **'Cadangkan & Pulihkan'**
  String get settingsBackupLabel;

  /// No description provided for @settingsBackupSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Ekspor atau pulihkan data dengan file JSON'**
  String get settingsBackupSubtitle;

  /// No description provided for @backupScreenTitle.
  ///
  /// In id, this message translates to:
  /// **'Cadangkan & Pulihkan'**
  String get backupScreenTitle;

  /// No description provided for @backupLocalNote.
  ///
  /// In id, this message translates to:
  /// **'Siapa pun yang bisa membuka file JSON ini dapat membaca data pribadi dan catatan uang, termasuk nama, tugas, lokasi, habit, dan riwayat aktivitas. Simpan di tempat aman.'**
  String get backupLocalNote;

  /// No description provided for @backupExportAction.
  ///
  /// In id, this message translates to:
  /// **'Ekspor Data'**
  String get backupExportAction;

  /// No description provided for @backupImportAction.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan Data'**
  String get backupImportAction;

  /// No description provided for @backupDriveDeferred.
  ///
  /// In id, this message translates to:
  /// **'Tazk tidak menyimpan cadangan di server. Kamu memilih sendiri tempat menyimpan atau membagikan file.'**
  String get backupDriveDeferred;

  /// No description provided for @backupExportDone.
  ///
  /// In id, this message translates to:
  /// **'File dibagikan. Pastikan aplikasi penerima sudah menyimpannya sebelum kamu menghapus Tazk.'**
  String get backupExportDone;

  /// No description provided for @backupReadFailed.
  ///
  /// In id, this message translates to:
  /// **'File tidak bisa dibaca. Periksa akses ke file dan coba lagi.'**
  String get backupReadFailed;

  /// No description provided for @backupExportFailed.
  ///
  /// In id, this message translates to:
  /// **'Cadangan gagal dibuat. Periksa ruang penyimpanan dan coba lagi.'**
  String get backupExportFailed;

  /// No description provided for @backupShareFailed.
  ///
  /// In id, this message translates to:
  /// **'File gagal dibagikan. Coba lagi.'**
  String get backupShareFailed;

  /// No description provided for @backupReminderFailed.
  ///
  /// In id, this message translates to:
  /// **'File dibagikan, tetapi pengingat cadangan gagal diperbarui. Pastikan file tersimpan.'**
  String get backupReminderFailed;

  /// No description provided for @backupPreparing.
  ///
  /// In id, this message translates to:
  /// **'Menyiapkan cadangan…'**
  String get backupPreparing;

  /// No description provided for @backupChecking.
  ///
  /// In id, this message translates to:
  /// **'Memeriksa cadangan…'**
  String get backupChecking;

  /// No description provided for @backupRestoring.
  ///
  /// In id, this message translates to:
  /// **'Memulihkan data…'**
  String get backupRestoring;

  /// No description provided for @backupRefreshing.
  ///
  /// In id, this message translates to:
  /// **'Memperbarui pengingat dan widget…'**
  String get backupRefreshing;

  /// No description provided for @backupCreated.
  ///
  /// In id, this message translates to:
  /// **'Dibuat: {date}'**
  String backupCreated(String date);

  /// No description provided for @backupNoDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal pembuatan tidak tersedia.'**
  String get backupNoDate;

  /// No description provided for @backupExportTooLarge.
  ///
  /// In id, this message translates to:
  /// **'Cadangan melebihi 10 MiB. File tidak dibagikan. Jangan hapus Tazk sebelum datamu aman.'**
  String get backupExportTooLarge;

  /// No description provided for @backupImportDone.
  ///
  /// In id, this message translates to:
  /// **'Data berhasil dipulihkan.'**
  String get backupImportDone;

  /// No description provided for @backupImportInvalid.
  ///
  /// In id, this message translates to:
  /// **'Isi cadangan rusak atau tidak lengkap. Pilih file lain.'**
  String get backupImportInvalid;

  /// No description provided for @backupConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Timpa Data Lokal?'**
  String get backupConfirmTitle;

  /// No description provided for @backupFocusActive.
  ///
  /// In id, this message translates to:
  /// **'Selesaikan atau hentikan sesi fokus sebelum memulihkan data.'**
  String get backupFocusActive;

  /// No description provided for @backupShareUnknown.
  ///
  /// In id, this message translates to:
  /// **'Tazk belum bisa memastikan file dibagikan. Periksa apakah cadangan tersimpan di aplikasi tujuan.'**
  String get backupShareUnknown;

  /// No description provided for @backupConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Semua data di Tazk, termasuk profil, pengaturan, dan catatan uang, akan diganti dengan isi cadangan. Tindakan ini tidak bisa dibatalkan.'**
  String get backupConfirmBody;

  /// No description provided for @backupConfirmAction.
  ///
  /// In id, this message translates to:
  /// **'Ya, Timpa'**
  String get backupConfirmAction;

  /// No description provided for @backupSummary.
  ///
  /// In id, this message translates to:
  /// **'Tugas: {tasks}\nHabit: {habits}\nCatatan uang: {money}'**
  String backupSummary(Object tasks, Object habits, Object money);

  /// No description provided for @backupVersion.
  ///
  /// In id, this message translates to:
  /// **'Versi: {version}'**
  String backupVersion(int version);

  /// No description provided for @backupWrongVersion.
  ///
  /// In id, this message translates to:
  /// **'Tazk belum mendukung versi cadangan ini. Periksa pembaruan aplikasi.'**
  String get backupWrongVersion;

  /// No description provided for @backupWrongFormat.
  ///
  /// In id, this message translates to:
  /// **'Pilih file cadangan Tazk dalam format JSON.'**
  String get backupWrongFormat;

  /// No description provided for @backupStorageFailed.
  ///
  /// In id, this message translates to:
  /// **'Pemulihan gagal. Data sebelumnya tetap utuh. Periksa ruang penyimpanan dan coba lagi.'**
  String get backupStorageFailed;

  /// No description provided for @backupRefreshFailed.
  ///
  /// In id, this message translates to:
  /// **'Data sudah dipulihkan, tetapi sebagian pengingat atau widget belum diperbarui.'**
  String get backupRefreshFailed;

  /// No description provided for @backupRefreshRecovered.
  ///
  /// In id, this message translates to:
  /// **'Pengingat dan widget sudah diperbarui.'**
  String get backupRefreshRecovered;

  /// No description provided for @backupRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba Lagi'**
  String get backupRetry;

  /// No description provided for @backupTooLarge.
  ///
  /// In id, this message translates to:
  /// **'Ukuran cadangan maksimal 10 MiB. File ini melebihi batas.'**
  String get backupTooLarge;

  /// No description provided for @searchNoResultsTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada hasil'**
  String get searchNoResultsTitle;

  /// No description provided for @batteryTitle.
  ///
  /// In id, this message translates to:
  /// **'Izinkan Tazk Tetap Berjalan'**
  String get batteryTitle;

  /// No description provided for @batteryBody.
  ///
  /// In id, this message translates to:
  /// **'Android bisa menunda pengingat jika Tazk lama tidak dibuka. Izinkan Tazk berjalan di latar belakang agar pengingat lebih tepat waktu.'**
  String get batteryBody;

  /// No description provided for @batteryAllow.
  ///
  /// In id, this message translates to:
  /// **'Izinkan'**
  String get batteryAllow;

  /// No description provided for @batteryLater.
  ///
  /// In id, this message translates to:
  /// **'Nanti Saja'**
  String get batteryLater;

  /// No description provided for @batterySettingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas Latar Belakang'**
  String get batterySettingsTitle;

  /// No description provided for @batterySettingsOn.
  ///
  /// In id, this message translates to:
  /// **'Tazk dikecualikan dari optimasi baterai.'**
  String get batterySettingsOn;

  /// No description provided for @batterySettingsOff.
  ///
  /// In id, this message translates to:
  /// **'Optimasi baterai bisa menunda pengingat dan pembaruan widget.'**
  String get batterySettingsOff;

  /// No description provided for @updateCheckLabel.
  ///
  /// In id, this message translates to:
  /// **'Periksa Pembaruan'**
  String get updateCheckLabel;

  /// No description provided for @updateCheckSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Cari versi terbaru Tazk.'**
  String get updateCheckSubtitle;

  /// No description provided for @updateChecking.
  ///
  /// In id, this message translates to:
  /// **'Memeriksa pembaruan…'**
  String get updateChecking;

  /// No description provided for @updateCheckedAt.
  ///
  /// In id, this message translates to:
  /// **'Diperiksa {date} pukul {time}'**
  String updateCheckedAt(String date, String time);

  /// No description provided for @updateBannerTitle.
  ///
  /// In id, this message translates to:
  /// **'Versi {version} tersedia'**
  String updateBannerTitle(String version);

  /// No description provided for @updateBannerAction.
  ///
  /// In id, this message translates to:
  /// **'Unduh'**
  String get updateBannerAction;

  /// No description provided for @updateBannerDismiss.
  ///
  /// In id, this message translates to:
  /// **'Nanti'**
  String get updateBannerDismiss;

  /// No description provided for @updateCheckUpToDate.
  ///
  /// In id, this message translates to:
  /// **'Tazk sudah menggunakan versi terbaru.'**
  String get updateCheckUpToDate;

  /// No description provided for @updateCheckFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memeriksa pembaruan'**
  String get updateCheckFailed;

  /// No description provided for @profileJoinedMonths.
  ///
  /// In id, this message translates to:
  /// **'{months, plural, =1{Bergabung 1 bulan lalu} other{Bergabung {months} bulan lalu}}'**
  String profileJoinedMonths(int months);

  /// No description provided for @profileJoinedThisMonth.
  ///
  /// In id, this message translates to:
  /// **'Bergabung bulan ini'**
  String get profileJoinedThisMonth;

  /// No description provided for @streakBrokenTitle.
  ///
  /// In id, this message translates to:
  /// **'Streak kamu putus'**
  String get streakBrokenTitle;

  /// No description provided for @streakBrokenBody.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada aktivitas pada hari yang terlewat, jadi streak dimulai ulang. Selesaikan satu hal hari ini untuk memulai lagi.'**
  String get streakBrokenBody;

  /// No description provided for @streakHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'7 Hari Terakhir'**
  String get streakHistoryTitle;

  /// No description provided for @streakHistoryActive.
  ///
  /// In id, this message translates to:
  /// **'ada aktivitas'**
  String get streakHistoryActive;

  /// No description provided for @streakHistoryMissed.
  ///
  /// In id, this message translates to:
  /// **'tidak ada aktivitas'**
  String get streakHistoryMissed;

  /// No description provided for @freezeAvailableLabel.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =1{1 freeze tersedia} other{{count} freeze tersedia}}'**
  String freezeAvailableLabel(int count);

  /// No description provided for @freezeProgressLabel.
  ///
  /// In id, this message translates to:
  /// **'{days, plural, =1{1 hari lagi menuju freeze berikutnya} other{{days} hari lagi menuju freeze berikutnya}}'**
  String freezeProgressLabel(int days);

  /// No description provided for @levelUpTitle.
  ///
  /// In id, this message translates to:
  /// **'Naik ke level {level}!'**
  String levelUpTitle(int level);

  /// No description provided for @widgetLoading.
  ///
  /// In id, this message translates to:
  /// **'Memuat…'**
  String get widgetLoading;

  /// No description provided for @widgetTodayTitle.
  ///
  /// In id, this message translates to:
  /// **'Hari Ini'**
  String get widgetTodayTitle;

  /// No description provided for @widgetTasksTitle.
  ///
  /// In id, this message translates to:
  /// **'Tugas Hari Ini'**
  String get widgetTasksTitle;

  /// No description provided for @widgetHabitsTitle.
  ///
  /// In id, this message translates to:
  /// **'Habits Hari Ini'**
  String get widgetHabitsTitle;

  /// No description provided for @widgetMarkDone.
  ///
  /// In id, this message translates to:
  /// **'Tandai selesai'**
  String get widgetMarkDone;

  /// No description provided for @widgetMarkUndone.
  ///
  /// In id, this message translates to:
  /// **'Tandai belum selesai'**
  String get widgetMarkUndone;

  /// No description provided for @tileLockedLabel.
  ///
  /// In id, this message translates to:
  /// **'Terkunci'**
  String get tileLockedLabel;

  /// No description provided for @tileUnlockedLabel.
  ///
  /// In id, this message translates to:
  /// **'Terbuka'**
  String get tileUnlockedLabel;

  /// No description provided for @navMoney.
  ///
  /// In id, this message translates to:
  /// **'Uang'**
  String get navMoney;

  /// No description provided for @moneyBalanceNow.
  ///
  /// In id, this message translates to:
  /// **'Sisa Uang'**
  String get moneyBalanceNow;

  /// No description provided for @moneyBalancePeriod.
  ///
  /// In id, this message translates to:
  /// **'Saldo mencakup bulan sebelumnya. Uang masuk dan keluar hanya untuk bulan yang dipilih.'**
  String get moneyBalancePeriod;

  /// No description provided for @moneyNegativeBalance.
  ///
  /// In id, this message translates to:
  /// **'Total pengeluaran lebih besar dari pemasukan. Cek apakah semua pemasukan sudah dicatat.'**
  String get moneyNegativeBalance;

  /// No description provided for @moneyBalanceEndOf.
  ///
  /// In id, this message translates to:
  /// **'Sisa Uang Akhir {month}'**
  String moneyBalanceEndOf(String month);

  /// No description provided for @moneyIncome.
  ///
  /// In id, this message translates to:
  /// **'Uang Masuk'**
  String get moneyIncome;

  /// No description provided for @moneyExpense.
  ///
  /// In id, this message translates to:
  /// **'Uang Keluar'**
  String get moneyExpense;

  /// No description provided for @moneyKindIn.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get moneyKindIn;

  /// No description provided for @moneyKindOut.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get moneyKindOut;

  /// No description provided for @moneyTabEntries.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get moneyTabEntries;

  /// No description provided for @moneyTabRecap.
  ///
  /// In id, this message translates to:
  /// **'Rekap'**
  String get moneyTabRecap;

  /// No description provided for @moneyPreviousMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan sebelumnya'**
  String get moneyPreviousMonth;

  /// No description provided for @moneyNextMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan berikutnya'**
  String get moneyNextMonth;

  /// No description provided for @moneyAdd.
  ///
  /// In id, this message translates to:
  /// **'Catat'**
  String get moneyAdd;

  /// No description provided for @moneyWidgetAdd.
  ///
  /// In id, this message translates to:
  /// **'Catat {category}'**
  String moneyWidgetAdd(String category);

  /// No description provided for @moneyEntryTitle.
  ///
  /// In id, this message translates to:
  /// **'Catat Uang'**
  String get moneyEntryTitle;

  /// No description provided for @moneyEntryEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah Catatan'**
  String get moneyEntryEditTitle;

  /// No description provided for @moneyToday.
  ///
  /// In id, this message translates to:
  /// **'Hari Ini'**
  String get moneyToday;

  /// No description provided for @moneyYesterday.
  ///
  /// In id, this message translates to:
  /// **'Kemarin'**
  String get moneyYesterday;

  /// No description provided for @moneyDateTitle.
  ///
  /// In id, this message translates to:
  /// **'Tanggal'**
  String get moneyDateTitle;

  /// No description provided for @moneyDateOther.
  ///
  /// In id, this message translates to:
  /// **'Pilih Tanggal Lain'**
  String get moneyDateOther;

  /// No description provided for @moneyEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan di {month}'**
  String moneyEmptyTitle(String month);

  /// No description provided for @moneyEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Catat uang yang kamu punya sekarang atau yang terakhir kamu beli. Cukup kategori dan nominal.'**
  String get moneyEmptyBody;

  /// No description provided for @moneyRecapOutTitle.
  ///
  /// In id, this message translates to:
  /// **'Uang Habis ke Mana'**
  String get moneyRecapOutTitle;

  /// No description provided for @moneyRecapInTitle.
  ///
  /// In id, this message translates to:
  /// **'Uang Datang dari Mana'**
  String get moneyRecapInTitle;

  /// No description provided for @moneyRecapTotal.
  ///
  /// In id, this message translates to:
  /// **'Total {month}'**
  String moneyRecapTotal(String month);

  /// No description provided for @moneyRecapEmptyOut.
  ///
  /// In id, this message translates to:
  /// **'Belum ada uang keluar di {month}.'**
  String moneyRecapEmptyOut(String month);

  /// No description provided for @moneyRecapEmptyIn.
  ///
  /// In id, this message translates to:
  /// **'Belum ada uang masuk di {month}.'**
  String moneyRecapEmptyIn(String month);

  /// No description provided for @moneySixMonths.
  ///
  /// In id, this message translates to:
  /// **'Enam Bulan Terakhir'**
  String get moneySixMonths;

  /// No description provided for @moneySixMonthsUntil.
  ///
  /// In id, this message translates to:
  /// **'Enam Bulan sampai {month}'**
  String moneySixMonthsUntil(String month);

  /// No description provided for @moneyMonthSummary.
  ///
  /// In id, this message translates to:
  /// **'{month}: masuk {income}, keluar {expense}'**
  String moneyMonthSummary(String month, String income, String expense);

  /// No description provided for @moneyPickCategory.
  ///
  /// In id, this message translates to:
  /// **'Pilih Kategori'**
  String get moneyPickCategory;

  /// No description provided for @moneyFillAmount.
  ///
  /// In id, this message translates to:
  /// **'Isi Nominal'**
  String get moneyFillAmount;

  /// No description provided for @moneyAmountMaximum.
  ///
  /// In id, this message translates to:
  /// **'Maksimal: {amount}'**
  String moneyAmountMaximum(String amount);

  /// No description provided for @moneyPercentNote.
  ///
  /// In id, this message translates to:
  /// **'Persentase dibulatkan, jadi jumlahnya bisa berbeda dari 100%.'**
  String get moneyPercentNote;

  /// No description provided for @moneySave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get moneySave;

  /// No description provided for @moneyDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get moneyDelete;

  /// No description provided for @moneyUndo.
  ///
  /// In id, this message translates to:
  /// **'Urungkan'**
  String get moneyUndo;

  /// No description provided for @moneyNoteHint.
  ///
  /// In id, this message translates to:
  /// **'Catatan (opsional)'**
  String get moneyNoteHint;

  /// No description provided for @moneyDeleteDigit.
  ///
  /// In id, this message translates to:
  /// **'Hapus satu angka'**
  String get moneyDeleteDigit;

  /// No description provided for @moneySaved.
  ///
  /// In id, this message translates to:
  /// **'{category} {amount} tercatat'**
  String moneySaved(String category, String amount);

  /// No description provided for @moneyUpdated.
  ///
  /// In id, this message translates to:
  /// **'Perubahan tersimpan'**
  String get moneyUpdated;

  /// No description provided for @moneyDeleted.
  ///
  /// In id, this message translates to:
  /// **'Catatan dihapus'**
  String get moneyDeleted;

  /// No description provided for @saveFailed.
  ///
  /// In id, this message translates to:
  /// **'Belum tersimpan. Coba lagi.'**
  String get saveFailed;

  /// No description provided for @moneyCategoryAddTile.
  ///
  /// In id, this message translates to:
  /// **'Tambah'**
  String get moneyCategoryAddTile;

  /// No description provided for @moneyCategoryOwnTitle.
  ///
  /// In id, this message translates to:
  /// **'Kategori Uang Buatanmu'**
  String get moneyCategoryOwnTitle;

  /// No description provided for @moneyCategoryNew.
  ///
  /// In id, this message translates to:
  /// **'Kategori Uang Baru'**
  String get moneyCategoryNew;

  /// No description provided for @moneyCategoryEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah Kategori Uang'**
  String get moneyCategoryEdit;

  /// No description provided for @moneyCategoryIcon.
  ///
  /// In id, this message translates to:
  /// **'Ikon'**
  String get moneyCategoryIcon;

  /// No description provided for @moneyCategoryNameHint.
  ///
  /// In id, this message translates to:
  /// **'Misalnya Servis motor'**
  String get moneyCategoryNameHint;

  /// No description provided for @moneyCategoryDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus Kategori Ini?'**
  String get moneyCategoryDeleteTitle;

  /// No description provided for @moneyCategoryDeleteBody.
  ///
  /// In id, this message translates to:
  /// **'Catatan lama tetap menyimpan nama dan ikonnya. Kategori ini hanya hilang dari pilihan.'**
  String get moneyCategoryDeleteBody;

  /// No description provided for @moneyCatMakan.
  ///
  /// In id, this message translates to:
  /// **'Makan'**
  String get moneyCatMakan;

  /// No description provided for @moneyCatJajan.
  ///
  /// In id, this message translates to:
  /// **'Jajan'**
  String get moneyCatJajan;

  /// No description provided for @moneyCatTransport.
  ///
  /// In id, this message translates to:
  /// **'Transport'**
  String get moneyCatTransport;

  /// No description provided for @moneyCatKos.
  ///
  /// In id, this message translates to:
  /// **'Kos'**
  String get moneyCatKos;

  /// No description provided for @moneyCatBelanja.
  ///
  /// In id, this message translates to:
  /// **'Belanja'**
  String get moneyCatBelanja;

  /// No description provided for @moneyCatKuliah.
  ///
  /// In id, this message translates to:
  /// **'Kuliah'**
  String get moneyCatKuliah;

  /// No description provided for @moneyCatHiburan.
  ///
  /// In id, this message translates to:
  /// **'Hiburan'**
  String get moneyCatHiburan;

  /// No description provided for @moneyCatSehat.
  ///
  /// In id, this message translates to:
  /// **'Kesehatan'**
  String get moneyCatSehat;

  /// No description provided for @moneyCatTagihan.
  ///
  /// In id, this message translates to:
  /// **'Tagihan'**
  String get moneyCatTagihan;

  /// No description provided for @moneyCatLain.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get moneyCatLain;

  /// No description provided for @moneyCatKiriman.
  ///
  /// In id, this message translates to:
  /// **'Kiriman'**
  String get moneyCatKiriman;

  /// No description provided for @moneyCatGaji.
  ///
  /// In id, this message translates to:
  /// **'Gaji'**
  String get moneyCatGaji;

  /// No description provided for @moneyCatSampingan.
  ///
  /// In id, this message translates to:
  /// **'Sampingan'**
  String get moneyCatSampingan;

  /// No description provided for @moneyCatHadiah.
  ///
  /// In id, this message translates to:
  /// **'Hadiah'**
  String get moneyCatHadiah;

  /// No description provided for @moneyIconServis.
  ///
  /// In id, this message translates to:
  /// **'Servis'**
  String get moneyIconServis;

  /// No description provided for @moneyIconPulsa.
  ///
  /// In id, this message translates to:
  /// **'Ponsel'**
  String get moneyIconPulsa;

  /// No description provided for @moneyIconBaju.
  ///
  /// In id, this message translates to:
  /// **'Baju'**
  String get moneyIconBaju;

  /// No description provided for @moneyIconOlahraga.
  ///
  /// In id, this message translates to:
  /// **'Olahraga'**
  String get moneyIconOlahraga;

  /// No description provided for @moneyIconHewan.
  ///
  /// In id, this message translates to:
  /// **'Hewan'**
  String get moneyIconHewan;

  /// No description provided for @moneyIconTabungan.
  ///
  /// In id, this message translates to:
  /// **'Tabungan'**
  String get moneyIconTabungan;

  /// No description provided for @moneyIconPerjalanan.
  ///
  /// In id, this message translates to:
  /// **'Perjalanan'**
  String get moneyIconPerjalanan;

  /// No description provided for @moneyIconCantik.
  ///
  /// In id, this message translates to:
  /// **'Perawatan'**
  String get moneyIconCantik;

  /// No description provided for @moneyIconDonasi.
  ///
  /// In id, this message translates to:
  /// **'Donasi'**
  String get moneyIconDonasi;

  /// No description provided for @backupConfirmDropsMoney.
  ///
  /// In id, this message translates to:
  /// **'File ini dibuat sebelum Tazk punya catatan uang, jadi semua catatan uang di HP ini akan hilang.'**
  String get backupConfirmDropsMoney;

  /// No description provided for @taskSwipeDone.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get taskSwipeDone;

  /// No description provided for @taskSwipeReopen.
  ///
  /// In id, this message translates to:
  /// **'Buka Lagi'**
  String get taskSwipeReopen;

  /// No description provided for @checklistItemDeleted.
  ///
  /// In id, this message translates to:
  /// **'Subtugas dihapus'**
  String get checklistItemDeleted;

  /// No description provided for @taskDeleted.
  ///
  /// In id, this message translates to:
  /// **'Tugas dihapus'**
  String get taskDeleted;

  /// No description provided for @backupReminderMessage.
  ///
  /// In id, this message translates to:
  /// **'Data belum dicadangkan selama 30 hari.'**
  String get backupReminderMessage;

  /// No description provided for @backupReminderAction.
  ///
  /// In id, this message translates to:
  /// **'Cadangkan'**
  String get backupReminderAction;

  /// No description provided for @backupReminderLater.
  ///
  /// In id, this message translates to:
  /// **'Nanti'**
  String get backupReminderLater;

  /// No description provided for @dayTodayLower.
  ///
  /// In id, this message translates to:
  /// **'hari ini'**
  String get dayTodayLower;

  /// No description provided for @dayTomorrowLower.
  ///
  /// In id, this message translates to:
  /// **'besok'**
  String get dayTomorrowLower;

  /// No description provided for @dayInDays.
  ///
  /// In id, this message translates to:
  /// **'{count} hari lagi'**
  String dayInDays(int count);

  /// No description provided for @habitsByDay.
  ///
  /// In id, this message translates to:
  /// **'Per Hari'**
  String get habitsByDay;

  /// No description provided for @habitsAll.
  ///
  /// In id, this message translates to:
  /// **'Semua Habit'**
  String get habitsAll;

  /// No description provided for @habitsSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari habit'**
  String get habitsSearchHint;

  /// No description provided for @partMorning.
  ///
  /// In id, this message translates to:
  /// **'Pagi'**
  String get partMorning;

  /// No description provided for @partAfternoon.
  ///
  /// In id, this message translates to:
  /// **'Siang dan Sore'**
  String get partAfternoon;

  /// No description provided for @partEvening.
  ///
  /// In id, this message translates to:
  /// **'Malam'**
  String get partEvening;

  /// No description provided for @partAnytime.
  ///
  /// In id, this message translates to:
  /// **'Kapan Saja'**
  String get partAnytime;

  /// No description provided for @habitsNext.
  ///
  /// In id, this message translates to:
  /// **'Berikutnya'**
  String get habitsNext;

  /// No description provided for @habitsNoneTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada jadwal'**
  String get habitsNoneTitle;

  /// No description provided for @habitsNoneOn.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada habit di {day}.'**
  String habitsNoneOn(String day);

  /// No description provided for @habitsNotYet.
  ///
  /// In id, this message translates to:
  /// **'{day} belum tiba, jadi belum bisa dicentang.'**
  String habitsNotYet(String day);

  /// No description provided for @habitsAllDone.
  ///
  /// In id, this message translates to:
  /// **'Semua beres. Istirahat dulu.'**
  String get habitsAllDone;

  /// No description provided for @habitsSomeDone.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan, sudah mulai jalan.'**
  String get habitsSomeDone;

  /// No description provided for @habitsNoneDone.
  ///
  /// In id, this message translates to:
  /// **'Mulai dari yang paling ringan.'**
  String get habitsNoneDone;

  /// No description provided for @habitsPastDone.
  ///
  /// In id, this message translates to:
  /// **'Semua beres hari itu.'**
  String get habitsPastDone;

  /// No description provided for @habitsPastLeft.
  ///
  /// In id, this message translates to:
  /// **'Masih bisa dicentang kalau ada yang lupa dicatat.'**
  String get habitsPastLeft;

  /// No description provided for @habitTimesInRow.
  ///
  /// In id, this message translates to:
  /// **'{count} kali beruntun'**
  String habitTimesInRow(int count);

  /// No description provided for @habitGroupDaily.
  ///
  /// In id, this message translates to:
  /// **'Tiap Hari'**
  String get habitGroupDaily;

  /// No description provided for @habitGroupWeekdays.
  ///
  /// In id, this message translates to:
  /// **'Hari Tertentu'**
  String get habitGroupWeekdays;

  /// No description provided for @habitGroupInterval.
  ///
  /// In id, this message translates to:
  /// **'Tiap Beberapa Hari'**
  String get habitGroupInterval;

  /// No description provided for @habitGroupMonthly.
  ///
  /// In id, this message translates to:
  /// **'Tiap Bulan'**
  String get habitGroupMonthly;

  /// No description provided for @habitsCount.
  ///
  /// In id, this message translates to:
  /// **'{count} habit'**
  String habitsCount(int count);

  /// No description provided for @habitEveryDays.
  ///
  /// In id, this message translates to:
  /// **'Tiap {count} hari'**
  String habitEveryDays(int count);

  /// No description provided for @habitMonthDate.
  ///
  /// In id, this message translates to:
  /// **'Tiap tanggal {day}'**
  String habitMonthDate(int day);

  /// No description provided for @habitMonthEnd.
  ///
  /// In id, this message translates to:
  /// **'Akhir bulan'**
  String get habitMonthEnd;

  /// No description provided for @habitStartsOn.
  ///
  /// In id, this message translates to:
  /// **'Mulai {day}'**
  String habitStartsOn(String day);

  /// No description provided for @habitsLeftOn.
  ///
  /// In id, this message translates to:
  /// **'{day}, masih ada habit'**
  String habitsLeftOn(String day);

  /// No description provided for @habitsMonthNote.
  ///
  /// In id, this message translates to:
  /// **'Titik menandai habit yang tidak tiap hari.'**
  String get habitsMonthNote;

  /// No description provided for @weekPrevious.
  ///
  /// In id, this message translates to:
  /// **'Pekan sebelumnya'**
  String get weekPrevious;

  /// No description provided for @weekNext.
  ///
  /// In id, this message translates to:
  /// **'Pekan berikutnya'**
  String get weekNext;

  /// No description provided for @pickDate.
  ///
  /// In id, this message translates to:
  /// **'Pilih tanggal'**
  String get pickDate;

  /// No description provided for @weekRange.
  ///
  /// In id, this message translates to:
  /// **'{from} sampai {to}'**
  String weekRange(String from, String to);

  /// No description provided for @searchFound.
  ///
  /// In id, this message translates to:
  /// **'{count} ditemukan'**
  String searchFound(int count);

  /// No description provided for @searchClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup pencarian'**
  String get searchClose;

  /// No description provided for @searchNoMatch.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada yang cocok dengan \"{query}\".'**
  String searchNoMatch(String query);

  /// No description provided for @habitsEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Mulai satu saja dulu.'**
  String get habitsEmptyBody;

  /// No description provided for @habitDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus {name}?'**
  String habitDeleteTitle(String name);

  /// No description provided for @habitDeleteOnly.
  ///
  /// In id, this message translates to:
  /// **'Hanya {day}'**
  String habitDeleteOnly(String day);

  /// No description provided for @habitDeleteOnlyNote.
  ///
  /// In id, this message translates to:
  /// **'Jadwal lainnya tetap ada.'**
  String get habitDeleteOnlyNote;

  /// No description provided for @habitDeleteFrom.
  ///
  /// In id, this message translates to:
  /// **'{day} dan seterusnya'**
  String habitDeleteFrom(String day);

  /// No description provided for @habitDeleteFromNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan sebelum tanggal ini tetap tersimpan.'**
  String get habitDeleteFromNote;

  /// No description provided for @habitDeleteAllNote.
  ///
  /// In id, this message translates to:
  /// **'Habit ini hilang seluruhnya.'**
  String get habitDeleteAllNote;

  /// No description provided for @habitSkipped.
  ///
  /// In id, this message translates to:
  /// **'{name} dilewati pada {day}'**
  String habitSkipped(String name, String day);

  /// No description provided for @habitEnded.
  ///
  /// In id, this message translates to:
  /// **'{name} berhenti mulai {day}'**
  String habitEnded(String name, String day);

  /// No description provided for @habitDeleted.
  ///
  /// In id, this message translates to:
  /// **'{name} dihapus'**
  String habitDeleted(String name);

  /// No description provided for @habitUpcoming.
  ///
  /// In id, this message translates to:
  /// **'Jadwal Berikutnya'**
  String get habitUpcoming;

  /// No description provided for @habitNoUpcoming.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada jadwal lagi.'**
  String get habitNoUpcoming;

  /// No description provided for @habitDaysLabel.
  ///
  /// In id, this message translates to:
  /// **'Hari'**
  String get habitDaysLabel;

  /// No description provided for @habitEveryLabel.
  ///
  /// In id, this message translates to:
  /// **'Tiap Berapa Hari'**
  String get habitEveryLabel;

  /// No description provided for @habitMonthDateLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal Berapa'**
  String get habitMonthDateLabel;

  /// No description provided for @habitStartLabel.
  ///
  /// In id, this message translates to:
  /// **'Mulai'**
  String get habitStartLabel;

  /// No description provided for @habitStartToday.
  ///
  /// In id, this message translates to:
  /// **'Hari ini, {day}'**
  String habitStartToday(String day);

  /// No description provided for @habitFirstInfo.
  ///
  /// In id, this message translates to:
  /// **'Pertama kali muncul {day}. Hari sebelumnya tidak ikut terisi.'**
  String habitFirstInfo(String day);

  /// No description provided for @habitChangeInfo.
  ///
  /// In id, this message translates to:
  /// **'Jadwal baru berlaku mulai {day}. Catatan sebelumnya tetap.'**
  String habitChangeInfo(String day);

  /// No description provided for @habitPickTime.
  ///
  /// In id, this message translates to:
  /// **'Pilih Jam'**
  String get habitPickTime;

  /// No description provided for @habitSavedFrom.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan. Mulai {day}'**
  String habitSavedFrom(String day);

  /// No description provided for @discardTitle.
  ///
  /// In id, this message translates to:
  /// **'Buang Perubahan?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In id, this message translates to:
  /// **'Isian yang belum disimpan akan hilang.'**
  String get discardBody;

  /// No description provided for @discardKeep.
  ///
  /// In id, this message translates to:
  /// **'Lanjut Mengisi'**
  String get discardKeep;

  /// No description provided for @discardLeave.
  ///
  /// In id, this message translates to:
  /// **'Buang'**
  String get discardLeave;

  /// No description provided for @habitStopsOn.
  ///
  /// In id, this message translates to:
  /// **'Berhenti mulai {day}'**
  String habitStopsOn(String day);

  /// No description provided for @habitGoOn.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan'**
  String get habitGoOn;

  /// No description provided for @habitProgressLabel.
  ///
  /// In id, this message translates to:
  /// **'{current}/{target} menit'**
  String habitProgressLabel(int current, int target);

  /// No description provided for @tasksSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari tugas'**
  String get tasksSearchHint;

  /// No description provided for @moneySearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari catatan'**
  String get moneySearchHint;

  /// No description provided for @tasksLate.
  ///
  /// In id, this message translates to:
  /// **'Terlambat'**
  String get tasksLate;

  /// No description provided for @tasksToday.
  ///
  /// In id, this message translates to:
  /// **'Hari Ini'**
  String get tasksToday;

  /// No description provided for @tasksTomorrow.
  ///
  /// In id, this message translates to:
  /// **'Besok'**
  String get tasksTomorrow;

  /// No description provided for @tasksLater.
  ///
  /// In id, this message translates to:
  /// **'Nanti'**
  String get tasksLater;

  /// No description provided for @tasksGroupDone.
  ///
  /// In id, this message translates to:
  /// **'beres'**
  String get tasksGroupDone;

  /// No description provided for @taskFinished.
  ///
  /// In id, this message translates to:
  /// **'{title} selesai'**
  String taskFinished(String title);

  /// No description provided for @homeNoTasksTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tugas hari ini'**
  String get homeNoTasksTitle;

  /// No description provided for @homeNoTasksBody.
  ///
  /// In id, this message translates to:
  /// **'Santai dulu, atau tambah satu tugas kecil untuk mulai.'**
  String get homeNoTasksBody;

  /// No description provided for @moneyPickMonth.
  ///
  /// In id, this message translates to:
  /// **'Pilih bulan'**
  String get moneyPickMonth;

  /// No description provided for @yearPrevious.
  ///
  /// In id, this message translates to:
  /// **'Tahun sebelumnya'**
  String get yearPrevious;

  /// No description provided for @yearNext.
  ///
  /// In id, this message translates to:
  /// **'Tahun berikutnya'**
  String get yearNext;

  /// No description provided for @calendarItems.
  ///
  /// In id, this message translates to:
  /// **'{count} item'**
  String calendarItems(int count);

  /// No description provided for @calendarEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Tambah tugas kalau ada yang mau dikerjakan.'**
  String get calendarEmptyBody;

  /// No description provided for @calendarMoveHint.
  ///
  /// In id, this message translates to:
  /// **'Seret tugas ke tanggal lain atau ketuk ikon kalender di samping tugas.'**
  String get calendarMoveHint;

  /// No description provided for @calendarMoveAction.
  ///
  /// In id, this message translates to:
  /// **'Pindahkan Tugas'**
  String get calendarMoveAction;

  /// No description provided for @calendarOutside.
  ///
  /// In id, this message translates to:
  /// **'di luar bulan ini'**
  String get calendarOutside;

  /// No description provided for @calendarOpen.
  ///
  /// In id, this message translates to:
  /// **'masih ada aktivitas yang belum selesai'**
  String get calendarOpen;

  /// No description provided for @calendarList.
  ///
  /// In id, this message translates to:
  /// **'Daftar Tanggal'**
  String get calendarList;

  /// No description provided for @calendarLeftOn.
  ///
  /// In id, this message translates to:
  /// **'{day}, masih ada yang belum selesai'**
  String calendarLeftOn(String day);

  /// No description provided for @focusDoneFree.
  ///
  /// In id, this message translates to:
  /// **'{minutes} menit fokus tercatat.'**
  String focusDoneFree(int minutes);

  /// No description provided for @focusDoneHabit.
  ///
  /// In id, this message translates to:
  /// **'{minutes} menit tercatat untuk \"{name}\". Target hari itu tercapai.'**
  String focusDoneHabit(int minutes, String name);

  /// No description provided for @focusDonePartly.
  ///
  /// In id, this message translates to:
  /// **'{minutes} menit tercatat untuk \"{name}\". Tinggal {left} menit lagi.'**
  String focusDonePartly(int minutes, String name, int left);

  /// No description provided for @focusBackToSession.
  ///
  /// In id, this message translates to:
  /// **'Kembali ke Sesi Fokus'**
  String get focusBackToSession;

  /// No description provided for @focusStopped.
  ///
  /// In id, this message translates to:
  /// **'Sesi dihentikan. Waktunya tidak dicatat.'**
  String get focusStopped;

  /// No description provided for @focusStop.
  ///
  /// In id, this message translates to:
  /// **'Hentikan Sesi'**
  String get focusStop;

  /// No description provided for @focusNoHabits.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada habit bertarget menit yang tersisa hari ini.'**
  String get focusNoHabits;

  /// No description provided for @habitMinutes.
  ///
  /// In id, this message translates to:
  /// **'{minutes} menit'**
  String habitMinutes(int minutes);

  /// No description provided for @updateOpenFailed.
  ///
  /// In id, this message translates to:
  /// **'Tautan unduhan tidak bisa dibuka. Pastikan ada browser di HP ini.'**
  String get updateOpenFailed;

  /// No description provided for @avatarMascot.
  ///
  /// In id, this message translates to:
  /// **'Maskot Tazk'**
  String get avatarMascot;

  /// No description provided for @streakHistoryFrozen.
  ///
  /// In id, this message translates to:
  /// **'dilindungi freeze'**
  String get streakHistoryFrozen;

  /// No description provided for @statsHeatmapSemantics.
  ///
  /// In id, this message translates to:
  /// **'Rentang tetap, termasuk minggu ini: {range}. Filter di atas tidak mengubahnya.'**
  String statsHeatmapSemantics(Object range);

  /// No description provided for @widgetNothingPlanned.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada rencana'**
  String get widgetNothingPlanned;

  /// No description provided for @widgetAllDone.
  ///
  /// In id, this message translates to:
  /// **'Semua beres'**
  String get widgetAllDone;

  /// No description provided for @widgetLeft.
  ///
  /// In id, this message translates to:
  /// **'{count} lagi'**
  String widgetLeft(int count);

  /// No description provided for @homeXpProgress.
  ///
  /// In id, this message translates to:
  /// **'{xp} / {needed} XP'**
  String homeXpProgress(int xp, int needed);

  /// No description provided for @profileJoinedYears.
  ///
  /// In id, this message translates to:
  /// **'{years, plural, other{Bergabung {years} tahun lalu}}'**
  String profileJoinedYears(int years);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
