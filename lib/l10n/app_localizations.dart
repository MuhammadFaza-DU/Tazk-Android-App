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
  /// **'Total selesai'**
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
  /// **'Histori 4 minggu'**
  String get habitHistoryWindowTitle;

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
  /// **'sebagian'**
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
  /// **'Hapus task ini?'**
  String get deleteTaskTitle;

  /// No description provided for @deleteTaskBody.
  ///
  /// In id, this message translates to:
  /// **'Task ini akan dihapus permanen. Tindakan ini tidak bisa dibatalkan.'**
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
  /// **'Aku akan bantu kamu menyelesaikan hal kecil setiap hari. Siapa namamu?'**
  String get onboardingAskName;

  /// No description provided for @onboardingNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama kamu'**
  String get onboardingNameLabel;

  /// No description provided for @onboardingNameHelper.
  ///
  /// In id, this message translates to:
  /// **'Bisa diubah kapan saja di Profil'**
  String get onboardingNameHelper;

  /// No description provided for @onboardingPickTheme.
  ///
  /// In id, this message translates to:
  /// **'Pilih tema'**
  String get onboardingPickTheme;

  /// No description provided for @onboardingPickThemeHint.
  ///
  /// In id, this message translates to:
  /// **'Terang atau gelap, sesukamu. Bisa diganti kapan saja di Pengaturan.'**
  String get onboardingPickThemeHint;

  /// No description provided for @onboardingPickLanguage.
  ///
  /// In id, this message translates to:
  /// **'Pilih bahasa'**
  String get onboardingPickLanguage;

  /// No description provided for @onboardingPickLanguageHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih bahasa yang paling nyaman buatmu. Bisa diganti kapan saja.'**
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
  /// **'Mulai sesi fokus'**
  String get homeStartPomodoroButton;

  /// No description provided for @homeTasksRemaining.
  ///
  /// In id, this message translates to:
  /// **'{count} sisa'**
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
  /// **'Edit Task'**
  String get editTaskTitle;

  /// No description provided for @addTaskTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah Task'**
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
  /// **'Jam (opsional)'**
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
  /// **'Lokasi (opsional)'**
  String get fieldLocationOptionalLabel;

  /// No description provided for @checklistOptionalLabel.
  ///
  /// In id, this message translates to:
  /// **'Checklist/Subtask (opsional)'**
  String get checklistOptionalLabel;

  /// No description provided for @addItemHint.
  ///
  /// In id, this message translates to:
  /// **'Tambah item'**
  String get addItemHint;

  /// No description provided for @autoCompleteSubtasksLabel.
  ///
  /// In id, this message translates to:
  /// **'Tandai tugas selesai saat semua subtask beres'**
  String get autoCompleteSubtasksLabel;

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
  /// **'{done}/{total} subtask'**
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
  /// **'Waktu (opsional)'**
  String get fieldScheduledTimeOptionalLabel;

  /// No description provided for @hasProgressLabel.
  ///
  /// In id, this message translates to:
  /// **'Progress bertahap?'**
  String get hasProgressLabel;

  /// No description provided for @targetMinutesLabel.
  ///
  /// In id, this message translates to:
  /// **'Target waktu (menit)'**
  String get targetMinutesLabel;

  /// No description provided for @targetMinutesInvalidError.
  ///
  /// In id, this message translates to:
  /// **'Masukkan target menit yang valid'**
  String get targetMinutesInvalidError;

  /// No description provided for @taskMovedMessage.
  ///
  /// In id, this message translates to:
  /// **'\"{title}\" dipindah ke {date}'**
  String taskMovedMessage(String title, String date);

  /// No description provided for @noTasksHabitsThisDate.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada task/habit di tanggal ini'**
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
  /// **'Bebas Mandiri'**
  String get modeFreeStanding;

  /// No description provided for @selectHabitLabel.
  ///
  /// In id, this message translates to:
  /// **'Pilih Habit'**
  String get selectHabitLabel;

  /// No description provided for @pauseButton.
  ///
  /// In id, this message translates to:
  /// **'Pause'**
  String get pauseButton;

  /// No description provided for @resumeButton.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan'**
  String get resumeButton;

  /// No description provided for @sessionCompleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Sesi selesai!'**
  String get sessionCompleteTitle;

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
  /// **'tugas selesai'**
  String get profileTasksDoneTodayLabel;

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
  /// **'Tentang App'**
  String get settingsAbout;

  /// No description provided for @notificationsScreenTitle.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get notificationsScreenTitle;

  /// No description provided for @notifTaskLabel.
  ///
  /// In id, this message translates to:
  /// **'Task'**
  String get notifTaskLabel;

  /// No description provided for @notifHabitLabel.
  ///
  /// In id, this message translates to:
  /// **'Habit'**
  String get notifHabitLabel;

  /// No description provided for @notifStreakWarningLabel.
  ///
  /// In id, this message translates to:
  /// **'Streak Warning'**
  String get notifStreakWarningLabel;

  /// No description provided for @notifFreezeLabel.
  ///
  /// In id, this message translates to:
  /// **'Freeze'**
  String get notifFreezeLabel;

  /// No description provided for @notifFocusSessionLabel.
  ///
  /// In id, this message translates to:
  /// **'Sesi fokus'**
  String get notifFocusSessionLabel;

  /// No description provided for @notifTaskSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Saat jam task tiba'**
  String get notifTaskSubtitle;

  /// No description provided for @notifHabitSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Saat waktu habit tiba'**
  String get notifHabitSubtitle;

  /// No description provided for @notifStreakWarningSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kalau belum ada yang selesai'**
  String get notifStreakWarningSubtitle;

  /// No description provided for @notifFreezeSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Saat freeze otomatis dipakai'**
  String get notifFreezeSubtitle;

  /// No description provided for @notifFocusSessionSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Saat timer Pomodoro habis'**
  String get notifFocusSessionSubtitle;

  /// No description provided for @permissionBannerMessage.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi dimatikan. Aktifkan supaya pengingat task & habit berfungsi.'**
  String get permissionBannerMessage;

  /// No description provided for @permissionBannerAction.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan'**
  String get permissionBannerAction;

  /// No description provided for @notifStatusLabel.
  ///
  /// In id, this message translates to:
  /// **'Status notifikasi'**
  String get notifStatusLabel;

  /// No description provided for @notifStatusEnabled.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get notifStatusEnabled;

  /// No description provided for @notifStatusDisabled.
  ///
  /// In id, this message translates to:
  /// **'Mati'**
  String get notifStatusDisabled;

  /// No description provided for @dbResetMessage.
  ///
  /// In id, this message translates to:
  /// **'Data lokal sempat rusak, jadi Tazk amankan dengan mulai dari awal.'**
  String get dbResetMessage;

  /// No description provided for @widgetStreakActiveLabel.
  ///
  /// In id, this message translates to:
  /// **'Streak aktif'**
  String get widgetStreakActiveLabel;

  /// No description provided for @widgetStreakDaysSuffix.
  ///
  /// In id, this message translates to:
  /// **'hari'**
  String get widgetStreakDaysSuffix;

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
  /// **'Alarm presisi'**
  String get exactAlarmSettingsTitle;

  /// No description provided for @exactAlarmActive.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get exactAlarmActive;

  /// No description provided for @exactAlarmInactive.
  ///
  /// In id, this message translates to:
  /// **'Mati, pengingat bisa telat'**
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
  /// **'Task, habit, dan fokus dalam satu tempat. Semua data tersimpan di HP-mu.'**
  String get aboutDescription;

  /// No description provided for @notifTaskReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Waktunya: {title}'**
  String notifTaskReminderTitle(String title);

  /// No description provided for @notifTaskReminderBody.
  ///
  /// In id, this message translates to:
  /// **'Task ini dijadwalkan sekarang. Yuk selesaikan!'**
  String get notifTaskReminderBody;

  /// No description provided for @notifHabitReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Waktunya: {name}'**
  String notifHabitReminderTitle(String name);

  /// No description provided for @notifHabitReminderBody.
  ///
  /// In id, this message translates to:
  /// **'Habit ini dijadwalkan sekarang. Jaga streak kamu!'**
  String get notifHabitReminderBody;

  /// No description provided for @notifStreakWarningTitle.
  ///
  /// In id, this message translates to:
  /// **'Jangan putus streak kamu!'**
  String get notifStreakWarningTitle;

  /// No description provided for @notifStreakWarningBody.
  ///
  /// In id, this message translates to:
  /// **'Belum ada task/habit yang selesai hari ini. Selesaikan sebelum tengah malam ya!'**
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
  /// **'Tugas yang kamu buat muncul di sini.'**
  String get stateEmptyTasksSubtitle;

  /// No description provided for @stateEmptyTasksAction.
  ///
  /// In id, this message translates to:
  /// **'Tambah tugas'**
  String get stateEmptyTasksAction;

  /// No description provided for @stateErrorTitle.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat data'**
  String get stateErrorTitle;

  /// No description provided for @stateErrorMessage.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi sebentar. Data lokalmu tetap aman.'**
  String get stateErrorMessage;

  /// No description provided for @stateRetryAction.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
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
  /// **'Bulan'**
  String get statsPeriodMonth;

  /// No description provided for @statsPeriodYear.
  ///
  /// In id, this message translates to:
  /// **'Tahun'**
  String get statsPeriodYear;

  /// No description provided for @statsTasksDone.
  ///
  /// In id, this message translates to:
  /// **'task selesai'**
  String get statsTasksDone;

  /// No description provided for @statsFocusTime.
  ///
  /// In id, this message translates to:
  /// **'waktu fokus'**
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
  /// **'XP mingguan'**
  String get statsXpWeek;

  /// No description provided for @statsXpMonth.
  ///
  /// In id, this message translates to:
  /// **'XP bulanan'**
  String get statsXpMonth;

  /// No description provided for @statsXpYear.
  ///
  /// In id, this message translates to:
  /// **'XP tahunan'**
  String get statsXpYear;

  /// No description provided for @statsHabitConsistency.
  ///
  /// In id, this message translates to:
  /// **'Konsistensi habit'**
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
  /// **'vs minggu lalu'**
  String get statsVsLastWeek;

  /// No description provided for @statsVsLastMonth.
  ///
  /// In id, this message translates to:
  /// **'vs bulan lalu'**
  String get statsVsLastMonth;

  /// No description provided for @statsVsLastYear.
  ///
  /// In id, this message translates to:
  /// **'vs tahun lalu'**
  String get statsVsLastYear;

  /// No description provided for @statsEmptyWeek.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data minggu ini'**
  String get statsEmptyWeek;

  /// No description provided for @statsEmptyMonth.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data bulan ini'**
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
  /// **'Kebijakan privasi'**
  String get aboutPrivacyTitle;

  /// No description provided for @aboutPrivacyBody.
  ///
  /// In id, this message translates to:
  /// **'Tazk bekerja sepenuhnya di HP-mu. Tidak ada akun, tidak ada server kami, dan data tidak pernah meninggalkan HP-mu. Aplikasi tidak meminta izin kamera, mikrofon, lokasi, atau penyimpanan. Semua catatan tugas, habit, dan sesi fokus tersimpan di database lokal perangkatmu. Kamu bisa membuat cadangan kapan saja dengan mengekspor file JSON ke tempat yang kamu pilih sendiri. Menghapus aplikasi menghapus seluruh data lokal.'**
  String get aboutPrivacyBody;

  /// No description provided for @aboutLicensesTitle.
  ///
  /// In id, this message translates to:
  /// **'Lisensi open source'**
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
  /// **'Atur durasi'**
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
  /// **'Ubah pilihan durasi'**
  String get presetEditTitle;

  /// No description provided for @presetEditHint.
  ///
  /// In id, this message translates to:
  /// **'Tekan lama angka untuk mengubahnya.'**
  String get presetEditHint;

  /// No description provided for @fieldCategoryOptionalLabel.
  ///
  /// In id, this message translates to:
  /// **'Kategori (opsional)'**
  String get fieldCategoryOptionalLabel;

  /// No description provided for @categoryNoneLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanpa kategori'**
  String get categoryNoneLabel;

  /// No description provided for @settingsCategories.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get settingsCategories;

  /// No description provided for @manageCategoriesLabel.
  ///
  /// In id, this message translates to:
  /// **'Kelola kategori'**
  String get manageCategoriesLabel;

  /// No description provided for @categoriesScreenTitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola kategori'**
  String get categoriesScreenTitle;

  /// No description provided for @addCategoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Kategori baru'**
  String get addCategoryTitle;

  /// No description provided for @editCategoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah kategori'**
  String get editCategoryTitle;

  /// No description provided for @categoryNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama kategori'**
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
  /// **'Simpan kategori'**
  String get saveCategoryLabel;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus kategori?'**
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
  /// **'Buat kategori'**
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
  /// **'Cadangkan & pulihkan'**
  String get settingsBackupLabel;

  /// No description provided for @settingsBackupSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Ekspor atau impor file JSON'**
  String get settingsBackupSubtitle;

  /// No description provided for @backupScreenTitle.
  ///
  /// In id, this message translates to:
  /// **'Cadangkan & pulihkan'**
  String get backupScreenTitle;

  /// No description provided for @backupLocalNote.
  ///
  /// In id, this message translates to:
  /// **'File tetap di perangkatmu. Tanpa akun, tanpa server.'**
  String get backupLocalNote;

  /// No description provided for @backupExportAction.
  ///
  /// In id, this message translates to:
  /// **'Ekspor data'**
  String get backupExportAction;

  /// No description provided for @backupImportAction.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan data'**
  String get backupImportAction;

  /// No description provided for @backupDriveDeferred.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada backup otomatis ke cloud; file JSON yang kamu ekspor adalah cadanganmu.'**
  String get backupDriveDeferred;

  /// No description provided for @backupExportDone.
  ///
  /// In id, this message translates to:
  /// **'File backup dibagikan.'**
  String get backupExportDone;

  /// No description provided for @backupImportDone.
  ///
  /// In id, this message translates to:
  /// **'Data berhasil dipulihkan.'**
  String get backupImportDone;

  /// No description provided for @backupImportInvalid.
  ///
  /// In id, this message translates to:
  /// **'File backup tidak valid atau rusak.'**
  String get backupImportInvalid;

  /// No description provided for @backupConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Timpa data lokal?'**
  String get backupConfirmTitle;

  /// No description provided for @backupConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Data lokal saat ini akan diganti dengan isi backup. Tindakan ini tidak bisa dibatalkan.'**
  String get backupConfirmBody;

  /// No description provided for @backupConfirmAction.
  ///
  /// In id, this message translates to:
  /// **'Ya, timpa'**
  String get backupConfirmAction;

  /// No description provided for @searchNoResultsTitle.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada hasil'**
  String get searchNoResultsTitle;

  /// No description provided for @batteryTitle.
  ///
  /// In id, this message translates to:
  /// **'Izinkan Tazk tetap berjalan'**
  String get batteryTitle;

  /// No description provided for @batteryBody.
  ///
  /// In id, this message translates to:
  /// **'Android menunda pekerjaan app yang lama tidak dibuka, sehingga centang di widget bisa tertahan. Beri pengecualian optimasi baterai agar widget dan pengingat tetap tepat waktu.'**
  String get batteryBody;

  /// No description provided for @batteryAllow.
  ///
  /// In id, this message translates to:
  /// **'Izinkan'**
  String get batteryAllow;

  /// No description provided for @batteryLater.
  ///
  /// In id, this message translates to:
  /// **'Nanti saja'**
  String get batteryLater;

  /// No description provided for @batterySettingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Jangan optimalkan baterai'**
  String get batterySettingsTitle;

  /// No description provided for @batterySettingsOn.
  ///
  /// In id, this message translates to:
  /// **'Widget dan pengingat tetap sinkron'**
  String get batterySettingsOn;

  /// No description provided for @batterySettingsOff.
  ///
  /// In id, this message translates to:
  /// **'Pengingat bisa terlambat saat HP menghemat baterai'**
  String get batterySettingsOff;

  /// No description provided for @updateCheckLabel.
  ///
  /// In id, this message translates to:
  /// **'Pemeriksaan pembaruan'**
  String get updateCheckLabel;

  /// No description provided for @updateCheckSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Periksa versi terbaru secara manual'**
  String get updateCheckSubtitle;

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
  /// **'Kamu pakai versi terbaru'**
  String get updateCheckUpToDate;

  /// No description provided for @updateCheckFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memeriksa pembaruan'**
  String get updateCheckFailed;

  /// No description provided for @profileJoinedMonths.
  ///
  /// In id, this message translates to:
  /// **'Bergabung {months} bulan lalu'**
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
  /// **'7 hari terakhir'**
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
  /// **'{count} freeze tersedia'**
  String freezeAvailableLabel(int count);

  /// No description provided for @freezeProgressLabel.
  ///
  /// In id, this message translates to:
  /// **'{days} hari menuju freeze berikutnya'**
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
  /// **'Hari ini'**
  String get widgetTodayTitle;

  /// No description provided for @widgetTasksTitle.
  ///
  /// In id, this message translates to:
  /// **'Tasks hari ini'**
  String get widgetTasksTitle;

  /// No description provided for @widgetHabitsTitle.
  ///
  /// In id, this message translates to:
  /// **'Habits hari ini'**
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
  /// **'Sisa uang'**
  String get moneyBalanceNow;

  /// No description provided for @moneyBalanceEndOf.
  ///
  /// In id, this message translates to:
  /// **'Sisa uang akhir {month}'**
  String moneyBalanceEndOf(String month);

  /// No description provided for @moneyIncome.
  ///
  /// In id, this message translates to:
  /// **'Uang masuk'**
  String get moneyIncome;

  /// No description provided for @moneyExpense.
  ///
  /// In id, this message translates to:
  /// **'Uang keluar'**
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
  /// **'Catat uang'**
  String get moneyEntryTitle;

  /// No description provided for @moneyEntryEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah catatan'**
  String get moneyEntryEditTitle;

  /// No description provided for @moneyToday.
  ///
  /// In id, this message translates to:
  /// **'Hari ini'**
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
  /// **'Pilih tanggal lain'**
  String get moneyDateOther;

  /// No description provided for @moneyEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan di {month}'**
  String moneyEmptyTitle(String month);

  /// No description provided for @moneyEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Mulai dari yang terakhir kamu beli. Cukup kategori dan nominal.'**
  String get moneyEmptyBody;

  /// No description provided for @moneyStartingAction.
  ///
  /// In id, this message translates to:
  /// **'Isi uang awal'**
  String get moneyStartingAction;

  /// No description provided for @moneyStartingTitle.
  ///
  /// In id, this message translates to:
  /// **'Uang awal'**
  String get moneyStartingTitle;

  /// No description provided for @moneyStartingBody.
  ///
  /// In id, this message translates to:
  /// **'Uang yang kamu punya sebelum mulai mencatat. Dipakai untuk menghitung sisa uang.'**
  String get moneyStartingBody;

  /// No description provided for @moneyRecapOutTitle.
  ///
  /// In id, this message translates to:
  /// **'Uang habis ke mana'**
  String get moneyRecapOutTitle;

  /// No description provided for @moneyRecapInTitle.
  ///
  /// In id, this message translates to:
  /// **'Uang datang dari mana'**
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
  /// **'Enam bulan terakhir'**
  String get moneySixMonths;

  /// No description provided for @moneySixMonthsUntil.
  ///
  /// In id, this message translates to:
  /// **'Enam bulan sampai {month}'**
  String moneySixMonthsUntil(String month);

  /// No description provided for @moneyMonthSummary.
  ///
  /// In id, this message translates to:
  /// **'{month}: masuk {income}, keluar {expense}'**
  String moneyMonthSummary(String month, String income, String expense);

  /// No description provided for @moneyPickCategory.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori'**
  String get moneyPickCategory;

  /// No description provided for @moneyFillAmount.
  ///
  /// In id, this message translates to:
  /// **'Isi nominal'**
  String get moneyFillAmount;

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
  /// **'Kategori buatanmu'**
  String get moneyCategoryOwnTitle;

  /// No description provided for @moneyCategoryNew.
  ///
  /// In id, this message translates to:
  /// **'Kategori baru'**
  String get moneyCategoryNew;

  /// No description provided for @moneyCategoryEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah kategori'**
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
  /// **'Hapus kategori ini?'**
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
  /// **'Buka lagi'**
  String get taskSwipeReopen;

  /// No description provided for @checklistItemDeleted.
  ///
  /// In id, this message translates to:
  /// **'Item dihapus'**
  String get checklistItemDeleted;

  /// No description provided for @taskDeleted.
  ///
  /// In id, this message translates to:
  /// **'Tugas dihapus'**
  String get taskDeleted;

  /// No description provided for @backupReminderMessage.
  ///
  /// In id, this message translates to:
  /// **'Sudah 30 hari lebih datamu belum dicadangkan. Kalau HP hilang atau rusak, datanya ikut hilang.'**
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
  /// **'Per hari'**
  String get habitsByDay;

  /// No description provided for @habitsAll.
  ///
  /// In id, this message translates to:
  /// **'Semua habit'**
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
  /// **'Siang dan sore'**
  String get partAfternoon;

  /// No description provided for @partEvening.
  ///
  /// In id, this message translates to:
  /// **'Malam'**
  String get partEvening;

  /// No description provided for @partAnytime.
  ///
  /// In id, this message translates to:
  /// **'Kapan saja'**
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
  /// **'Tiap hari'**
  String get habitGroupDaily;

  /// No description provided for @habitGroupWeekdays.
  ///
  /// In id, this message translates to:
  /// **'Hari tertentu'**
  String get habitGroupWeekdays;

  /// No description provided for @habitGroupInterval.
  ///
  /// In id, this message translates to:
  /// **'Tiap beberapa hari'**
  String get habitGroupInterval;

  /// No description provided for @habitGroupMonthly.
  ///
  /// In id, this message translates to:
  /// **'Tiap bulan'**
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
  /// **'Jadwal berikutnya'**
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
  /// **'Tiap berapa hari'**
  String get habitEveryLabel;

  /// No description provided for @habitMonthDateLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal berapa'**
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
  /// **'Pilih jam'**
  String get habitPickTime;

  /// No description provided for @habitSavedFrom.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan. Mulai {day}'**
  String habitSavedFrom(String day);

  /// No description provided for @discardTitle.
  ///
  /// In id, this message translates to:
  /// **'Buang perubahan?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In id, this message translates to:
  /// **'Isian yang belum disimpan akan hilang.'**
  String get discardBody;

  /// No description provided for @discardKeep.
  ///
  /// In id, this message translates to:
  /// **'Lanjut mengisi'**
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
  /// **'Hari ini'**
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
  /// **'Tekan lama tugas untuk memindahkannya ke tanggal lain.'**
  String get calendarMoveHint;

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
  /// **'Kembali ke sesi fokus'**
  String get focusBackToSession;

  /// No description provided for @focusStopped.
  ///
  /// In id, this message translates to:
  /// **'Sesi dihentikan. Waktunya tidak dicatat.'**
  String get focusStopped;

  /// No description provided for @focusStop.
  ///
  /// In id, this message translates to:
  /// **'Hentikan sesi'**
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
