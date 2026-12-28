// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tazk';

  @override
  String get navHome => 'Home';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navHabits => 'Habits';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navProfile => 'Profile';

  @override
  String get navSettings => 'Settings';

  @override
  String get navMore => 'More';

  @override
  String get navAbout => 'About';

  @override
  String comingSoonMessage(String title) {
    return '$title coming soon';
  }

  @override
  String get cancelButton => 'Cancel';

  @override
  String get saveButton => 'Save';

  @override
  String get habitTotalDoneLabel => 'Total done';

  @override
  String get habitConsistencyLabel => 'Consistency';

  @override
  String get habitReminderLabel => 'Reminder';

  @override
  String get habitTargetLabel => 'Target';

  @override
  String habitMinutesPerDay(int minutes) {
    return '$minutes min / day';
  }

  @override
  String get habitHistoryWindowTitle => '4-week history';

  @override
  String get habitLegendMissed => 'missed';

  @override
  String get habitLegendDone => 'done';

  @override
  String get habitDayDoneSemantics => 'done';

  @override
  String get habitDayNotDoneSemantics => 'not done';

  @override
  String get habitDayMissedSemantics => 'missed';

  @override
  String get habitDayPartialSemantics => 'partially done';

  @override
  String get habitDayNotDueSemantics => 'not scheduled';

  @override
  String get okButton => 'OK';

  @override
  String get deleteButton => 'Delete';

  @override
  String get deleteTaskTitle => 'Delete this task?';

  @override
  String get deleteTaskBody =>
      'This task will be permanently deleted. This can\'t be undone.';

  @override
  String get startButton => 'Start';

  @override
  String get onboardingWelcome => 'Hi, I\'m Tazk';

  @override
  String get onboardingAskName =>
      'I help you finish the small things every day. What\'s your name?';

  @override
  String get onboardingNameLabel => 'Your name';

  @override
  String get onboardingNameHelper => 'You can change it anytime in Profile';

  @override
  String get onboardingPickTheme => 'Pick a theme';

  @override
  String get onboardingPickThemeHint =>
      'Light or dark, your call. You can change it anytime in Settings.';

  @override
  String get onboardingPickLanguage => 'Pick a language';

  @override
  String get onboardingPickLanguageHint =>
      'Choose the language you\'re most comfortable with. You can change it anytime.';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingFinish => 'Done';

  @override
  String onboardingStepProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String get fieldNameLabel => 'Name';

  @override
  String get onboardingNameEmptyError => 'Name cannot be empty';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeTasksToday => 'Today\'s Tasks';

  @override
  String get homeHabitsToday => 'Today\'s Habits';

  @override
  String get homeNoActiveHabits => 'No active habits yet';

  @override
  String get homeStartPomodoroButton => 'Start focus session';

  @override
  String homeTasksRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left',
      one: '1 left',
    );
    return '$_temp0';
  }

  @override
  String homeHabitsProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String homeStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String homeHabitMinutes(int current, int target) {
    return '$current / $target min';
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
  String get taskDuplicateTooltip => 'Duplicate';

  @override
  String get priorityLowShort => 'Low';

  @override
  String get priorityMedShort => 'Med';

  @override
  String get priorityHighShort => 'High';

  @override
  String get editTaskTitle => 'Edit Task';

  @override
  String get addTaskTitle => 'Add Task';

  @override
  String get fieldTitleLabel => 'Title';

  @override
  String get taskTitleRequiredError => 'Title is required';

  @override
  String get fieldDateLabel => 'Date';

  @override
  String get fieldTimeOptionalLabel => 'Time (optional)';

  @override
  String get fieldPriorityLabel => 'Priority';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get fieldLocationOptionalLabel => 'Location (optional)';

  @override
  String get checklistOptionalLabel => 'Checklist/Subtasks (optional)';

  @override
  String get addItemHint => 'Add item';

  @override
  String get autoCompleteSubtasksLabel =>
      'Complete the task when every subtask is done';

  @override
  String get openInMapsTooltip => 'Open in Maps';

  @override
  String get openInMapsFailedMessage =>
      'No maps app on this phone can open that location.';

  @override
  String subtaskProgress(int done, int total) {
    return '$done/$total subtask';
  }

  @override
  String get habitsScreenTitle => 'Habits';

  @override
  String get editHabitTitle => 'Edit Habit';

  @override
  String get addHabitTitle => 'Add Habit';

  @override
  String get habitNameRequiredError => 'Name is required';

  @override
  String get fieldFrequencyLabel => 'Frequency';

  @override
  String get frequencyDaily => 'Daily';

  @override
  String get frequencyWeekly => 'Weekly';

  @override
  String get frequencyMonthly => 'Monthly';

  @override
  String get frequencyCustom => 'Custom';

  @override
  String get customDaysRequiredError => 'Select at least one day';

  @override
  String get customIntervalInvalidError => 'Enter a number from 2 to 365';

  @override
  String get customDayOfMonthHelper => 'Shorter months use their last day.';

  @override
  String get customDayOfMonthInvalidError => 'Enter a valid day (1-31)';

  @override
  String get fieldScheduledTimeOptionalLabel => 'Time (optional)';

  @override
  String get hasProgressLabel => 'Gradual progress?';

  @override
  String get targetMinutesLabel => 'Target duration (minutes)';

  @override
  String get targetMinutesInvalidError => 'Enter a valid target duration';

  @override
  String taskMovedMessage(String title, String date) {
    return '\"$title\" moved to $date';
  }

  @override
  String get noTasksHabitsThisDate => 'No tasks/habits on this date';

  @override
  String get pomodoroScreenTitle => 'Pomodoro';

  @override
  String get modeHabitLinked => 'Habit-linked';

  @override
  String get modeFreeStanding => 'Free Standing';

  @override
  String get selectHabitLabel => 'Select Habit';

  @override
  String get pauseButton => 'Pause';

  @override
  String get resumeButton => 'Resume';

  @override
  String get sessionCompleteTitle => 'Session complete!';

  @override
  String get profileScreenTitle => 'Profile';

  @override
  String get changeAvatarTooltip => 'Change Avatar';

  @override
  String get editNameTooltip => 'Edit Name';

  @override
  String get noNamePlaceholder => '(No name yet)';

  @override
  String get profileStreakDaysLabel => 'day streak';

  @override
  String get profileTasksDoneTodayLabel => 'tasks done';

  @override
  String get profileBadgesLabel => 'badges';

  @override
  String get badgeCollectionTitle => 'Badge Collection';

  @override
  String badgesUnlockedCount(int unlocked, int total) {
    return '$unlocked of $total';
  }

  @override
  String get avatarCollectionTitle => 'Cosmetics';

  @override
  String cosmeticsUnlockedCount(int count) {
    return '$count unlocked';
  }

  @override
  String get editNameDialogTitle => 'Edit Name';

  @override
  String get splashTagline => 'One small step every day';

  @override
  String get rankPerintis => 'Pioneer';

  @override
  String get rankPetarung => 'Fighter';

  @override
  String get rankPenakluk => 'Conqueror';

  @override
  String get rankSangAhli => 'Expert';

  @override
  String get rankSangMaster => 'Master';

  @override
  String get rankLegenda => 'Legend';

  @override
  String get celebrationRankTitle => 'New Rank!';

  @override
  String get celebrationContinueAction => 'Continue';

  @override
  String get settingsScreenTitle => 'Settings';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageIndonesian => 'Indonesian';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsAbout => 'About App';

  @override
  String get notificationsScreenTitle => 'Notifications';

  @override
  String get notifTaskLabel => 'Task';

  @override
  String get notifHabitLabel => 'Habit';

  @override
  String get notifStreakWarningLabel => 'Streak Warning';

  @override
  String get notifFreezeLabel => 'Freeze';

  @override
  String get notifFocusSessionLabel => 'Focus session';

  @override
  String get notifTaskSubtitle => 'When the task time arrives';

  @override
  String get notifHabitSubtitle => 'When the habit time arrives';

  @override
  String get notifStreakWarningSubtitle => 'If nothing is done yet';

  @override
  String get notifFreezeSubtitle => 'When a freeze is used automatically';

  @override
  String get notifFocusSessionSubtitle => 'When the Pomodoro timer ends';

  @override
  String get permissionBannerMessage =>
      'Notifications are off. Turn them on so task & habit reminders work.';

  @override
  String get permissionBannerAction => 'Turn On';

  @override
  String get notifStatusLabel => 'Notification status';

  @override
  String get notifStatusEnabled => 'On';

  @override
  String get notifStatusDisabled => 'Off';

  @override
  String get dbResetMessage =>
      'Local data got corrupted, so Tazk safely started fresh.';

  @override
  String get widgetStreakActiveLabel => 'Active streak';

  @override
  String get widgetStreakDaysSuffix => 'days';

  @override
  String get widgetTasksEmpty => 'No tasks yet';

  @override
  String get widgetHabitsEmpty => 'No habits yet';

  @override
  String get exactAlarmBannerMessage =>
      'Exact alarm permission is off. Reminders may be up to 15 minutes late.';

  @override
  String get exactAlarmBannerAction => 'Turn On';

  @override
  String get exactAlarmSettingsTitle => 'Exact alarm';

  @override
  String get exactAlarmActive => 'On';

  @override
  String get exactAlarmInactive => 'Off, reminders may be late';

  @override
  String get aboutScreenTitle => 'About Tazk';

  @override
  String aboutVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get aboutDescription =>
      'Tasks, habits, and focus in one place. All your data stays on your phone.';

  @override
  String notifTaskReminderTitle(String title) {
    return 'Time for: $title';
  }

  @override
  String get notifTaskReminderBody =>
      'This task is scheduled now. Let\'s get it done!';

  @override
  String notifHabitReminderTitle(String name) {
    return 'Time for: $name';
  }

  @override
  String get notifHabitReminderBody =>
      'This habit is scheduled now. Keep your streak alive!';

  @override
  String get notifStreakWarningTitle => 'Don\'t break your streak!';

  @override
  String get notifStreakWarningBody =>
      'No task/habit completed yet today. Finish one before midnight!';

  @override
  String get notifFreezeUsedTitle => 'Freeze used!';

  @override
  String get notifFreezeUsedBody =>
      'Your streak stayed safe because a freeze was automatically used for the missed day.';

  @override
  String get stateEmptyTasksTitle => 'No tasks yet';

  @override
  String get stateEmptyTasksSubtitle => 'Tasks you add show up here.';

  @override
  String get stateEmptyTasksAction => 'Add task';

  @override
  String get stateErrorTitle => 'Failed to load data';

  @override
  String get stateErrorMessage =>
      'Try again in a moment. Your local data is still safe.';

  @override
  String get stateRetryAction => 'Try again';

  @override
  String get navStats => 'Statistics';

  @override
  String get statsPeriodWeek => 'Week';

  @override
  String get statsPeriodMonth => 'Month';

  @override
  String get statsPeriodYear => 'Year';

  @override
  String get statsTasksDone => 'tasks done';

  @override
  String get statsFocusTime => 'focus time';

  @override
  String statsDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String statsDurationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String get statsValueDash => '–';

  @override
  String get statsXpWeek => 'Weekly XP';

  @override
  String get statsXpMonth => 'Monthly XP';

  @override
  String get statsXpYear => 'Yearly XP';

  @override
  String get statsHabitConsistency => 'Habit consistency';

  @override
  String statsDaysCount(int days) {
    return '$days days';
  }

  @override
  String get statsLegendRare => 'rare';

  @override
  String get statsLegendFrequent => 'regular';

  @override
  String get statsVsLastWeek => 'vs last week';

  @override
  String get statsVsLastMonth => 'vs last month';

  @override
  String get statsVsLastYear => 'vs last year';

  @override
  String get statsEmptyWeek => 'No data for this week yet';

  @override
  String get statsEmptyMonth => 'No data for this month yet';

  @override
  String get statsEmptyYear => 'No data for this year yet';

  @override
  String get statsEmptyHint =>
      'Finish a task or run a focus session, then come back here.';

  @override
  String get statsXpEmpty => 'No XP yet';

  @override
  String get statsHeatmapEmpty => 'No habit history yet';

  @override
  String statsInsightProductive(String day) {
    return 'You are most productive on $day.';
  }

  @override
  String statsInsightConsistentHabit(String habit) {
    return '$habit has been your most consistent habit lately.';
  }

  @override
  String get statsInsightEmpty =>
      'Insights appear once you have finished some tasks and habits.';

  @override
  String get statsNoComparison => 'no comparison yet';

  @override
  String get dayMonday => 'Monday';

  @override
  String get dayTuesday => 'Tuesday';

  @override
  String get dayWednesday => 'Wednesday';

  @override
  String get dayThursday => 'Thursday';

  @override
  String get dayFriday => 'Friday';

  @override
  String get daySaturday => 'Saturday';

  @override
  String get daySunday => 'Sunday';

  @override
  String get aboutPrivacyTitle => 'Privacy policy';

  @override
  String get aboutPrivacyBody =>
      'Tazk runs entirely on your phone. There is no account, no server of ours, and your data never leaves your phone. The app never asks for camera, microphone, location, or storage permission. Every task, habit, and focus session lives in the device\'s local database. You can back up anytime by exporting a JSON file to a place you choose yourself. Uninstalling the app removes all local data.';

  @override
  String get aboutLicensesTitle => 'Open source licenses';

  @override
  String get aboutFooter => 'Built with Flutter. Free, no ads, no account.';

  @override
  String get pomodoroStatusIdle => 'Ready to focus';

  @override
  String get pomodoroStatusRunning => 'Focus running';

  @override
  String get pomodoroStatusPaused => 'Paused';

  @override
  String get pomodoroDurationHint => 'Tap the time to change the length';

  @override
  String get customDurationTitle => 'Set duration';

  @override
  String get customDurationFieldLabel => 'Minutes';

  @override
  String get customDurationHint => '1 to 180 minutes';

  @override
  String get customDurationInvalid => 'Enter 1 to 180 minutes';

  @override
  String get presetEditTitle => 'Edit this length';

  @override
  String get presetEditHint => 'Press and hold a number to change it.';

  @override
  String get fieldCategoryOptionalLabel => 'Category (optional)';

  @override
  String get categoryNoneLabel => 'No category';

  @override
  String get settingsCategories => 'Categories';

  @override
  String get manageCategoriesLabel => 'Manage categories';

  @override
  String get categoriesScreenTitle => 'Manage categories';

  @override
  String get addCategoryTitle => 'New category';

  @override
  String get editCategoryTitle => 'Edit category';

  @override
  String get categoryNameLabel => 'Category name';

  @override
  String get categoryNameHint => 'e.g. Work, Shopping';

  @override
  String get categoryColorLabel => 'Color';

  @override
  String get saveCategoryLabel => 'Save category';

  @override
  String get deleteCategoryTitle => 'Delete category?';

  @override
  String get deleteCategoryBody =>
      'Tasks and habits in this category stay. Only the category is removed.';

  @override
  String get deleteCategoryConfirm => 'Delete';

  @override
  String get categoryEmptyTitle => 'No categories yet';

  @override
  String get categoryEmptyBody =>
      'Create a category to group your tasks and habits.';

  @override
  String get categoryEmptyAction => 'Create category';

  @override
  String get categoryNameDuplicateError => 'That category name is already used';

  @override
  String get categorySaveFailedMessage => 'Category was not saved. Try again.';

  @override
  String get categoryColorSage => 'Sage';

  @override
  String get categoryColorHoney => 'Honey';

  @override
  String get categoryColorRose => 'Rose';

  @override
  String get categoryColorSky => 'Sky';

  @override
  String get categoryColorPlum => 'Plum';

  @override
  String get categoryColorSand => 'Sand';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsBackupLabel => 'Back up & restore';

  @override
  String get settingsBackupSubtitle => 'Export or import a JSON file';

  @override
  String get backupScreenTitle => 'Back up & restore';

  @override
  String get backupLocalNote =>
      'Files stay on your device. No account, no server.';

  @override
  String get backupExportAction => 'Export data';

  @override
  String get backupImportAction => 'Restore data';

  @override
  String get backupDriveDeferred =>
      'No automatic cloud backup; the JSON file you export is your backup.';

  @override
  String get backupExportDone => 'Backup file shared.';

  @override
  String get backupImportDone => 'Data restored.';

  @override
  String get backupImportInvalid => 'Invalid or corrupted backup file.';

  @override
  String get backupConfirmTitle => 'Overwrite local data?';

  @override
  String get backupConfirmBody =>
      'Your current local data will be replaced by this backup. This can\'t be undone.';

  @override
  String get backupConfirmAction => 'Yes, overwrite';

  @override
  String get searchNoResultsTitle => 'No results';

  @override
  String get batteryTitle => 'Keep Tazk running';

  @override
  String get batteryBody =>
      'Android defers work for apps that sit idle, which can hold back widget taps. Allow a battery optimisation exemption so widgets and reminders stay on time.';

  @override
  String get batteryAllow => 'Allow';

  @override
  String get batteryLater => 'Not now';

  @override
  String get batterySettingsTitle => 'Don\'t optimise battery';

  @override
  String get batterySettingsOn => 'Widgets and reminders stay in sync';

  @override
  String get batterySettingsOff =>
      'Reminders can be late while the phone saves battery';

  @override
  String get updateCheckLabel => 'Update check';

  @override
  String get updateCheckSubtitle => 'Manually check for the latest version';

  @override
  String updateBannerTitle(String version) {
    return 'Version $version is available';
  }

  @override
  String get updateBannerAction => 'Download';

  @override
  String get updateBannerDismiss => 'Later';

  @override
  String get updateCheckUpToDate => 'You\'re on the latest version';

  @override
  String get updateCheckFailed => 'Couldn\'t check for updates';

  @override
  String profileJoinedMonths(int months) {
    return 'Joined $months months ago';
  }

  @override
  String get profileJoinedThisMonth => 'Joined this month';

  @override
  String get streakBrokenTitle => 'Your streak broke';

  @override
  String get streakBrokenBody =>
      'A day was missed, so your streak restarted. Finish one thing today to start again.';

  @override
  String get streakHistoryTitle => 'Last 7 days';

  @override
  String get streakHistoryActive => 'active';

  @override
  String get streakHistoryMissed => 'no activity';

  @override
  String freezeAvailableLabel(int count) {
    return '$count freezes available';
  }

  @override
  String freezeProgressLabel(int days) {
    return '$days days until the next freeze';
  }

  @override
  String levelUpTitle(int level) {
    return 'Reached level $level!';
  }

  @override
  String get widgetLoading => 'Loading…';

  @override
  String get widgetTodayTitle => 'Today';

  @override
  String get widgetTasksTitle => 'Today\'s tasks';

  @override
  String get widgetHabitsTitle => 'Today\'s habits';

  @override
  String get widgetMarkDone => 'Mark done';

  @override
  String get widgetMarkUndone => 'Mark not done';

  @override
  String get tileLockedLabel => 'Locked';

  @override
  String get tileUnlockedLabel => 'Unlocked';

  @override
  String get navMoney => 'Money';

  @override
  String get moneyBalanceNow => 'Money left';

  @override
  String moneyBalanceEndOf(String month) {
    return 'Left at the end of $month';
  }

  @override
  String get moneyIncome => 'Money in';

  @override
  String get moneyExpense => 'Money out';

  @override
  String get moneyKindIn => 'In';

  @override
  String get moneyKindOut => 'Out';

  @override
  String get moneyTabEntries => 'Entries';

  @override
  String get moneyTabRecap => 'Recap';

  @override
  String get moneyPreviousMonth => 'Previous month';

  @override
  String get moneyNextMonth => 'Next month';

  @override
  String get moneyAdd => 'Add';

  @override
  String moneyWidgetAdd(String category) {
    return 'Add $category';
  }

  @override
  String get moneyEntryTitle => 'Add money entry';

  @override
  String get moneyEntryEditTitle => 'Edit entry';

  @override
  String get moneyToday => 'Today';

  @override
  String get moneyYesterday => 'Yesterday';

  @override
  String get moneyDateTitle => 'Date';

  @override
  String get moneyDateOther => 'Pick another date';

  @override
  String moneyEmptyTitle(String month) {
    return 'No entries in $month';
  }

  @override
  String get moneyEmptyBody =>
      'Start with the last thing you bought. A category and an amount is enough.';

  @override
  String get moneyStartingAction => 'Set starting money';

  @override
  String get moneyStartingTitle => 'Starting money';

  @override
  String get moneyStartingBody =>
      'The money you had before you started tracking. It is used to work out what you have left.';

  @override
  String get moneyRecapOutTitle => 'Where your money goes';

  @override
  String get moneyRecapInTitle => 'Where your money comes from';

  @override
  String moneyRecapTotal(String month) {
    return '$month total';
  }

  @override
  String moneyRecapEmptyOut(String month) {
    return 'No money out in $month.';
  }

  @override
  String moneyRecapEmptyIn(String month) {
    return 'No money in during $month.';
  }

  @override
  String get moneySixMonths => 'Last six months';

  @override
  String moneySixMonthsUntil(String month) {
    return 'Six months to $month';
  }

  @override
  String moneyMonthSummary(String month, String income, String expense) {
    return '$month: in $income, out $expense';
  }

  @override
  String get moneyPickCategory => 'Pick a category';

  @override
  String get moneyFillAmount => 'Enter an amount';

  @override
  String get moneySave => 'Save';

  @override
  String get moneyDelete => 'Delete';

  @override
  String get moneyUndo => 'Undo';

  @override
  String get moneyNoteHint => 'Note (optional)';

  @override
  String get moneyDeleteDigit => 'Delete one digit';

  @override
  String moneySaved(String category, String amount) {
    return '$category $amount saved';
  }

  @override
  String get moneyUpdated => 'Changes saved';

  @override
  String get moneyDeleted => 'Entry deleted';

  @override
  String get saveFailed => 'Not saved yet. Try again.';

  @override
  String get moneyCategoryAddTile => 'Add';

  @override
  String get moneyCategoryOwnTitle => 'Your categories';

  @override
  String get moneyCategoryNew => 'New category';

  @override
  String get moneyCategoryEdit => 'Edit category';

  @override
  String get moneyCategoryIcon => 'Icon';

  @override
  String get moneyCategoryNameHint => 'For example Bike repair';

  @override
  String get moneyCategoryDeleteTitle => 'Delete this category?';

  @override
  String get moneyCategoryDeleteBody =>
      'Old entries keep its name and icon. The category only disappears from the choices.';

  @override
  String get moneyCatMakan => 'Food';

  @override
  String get moneyCatJajan => 'Snacks';

  @override
  String get moneyCatTransport => 'Transport';

  @override
  String get moneyCatKos => 'Rent';

  @override
  String get moneyCatBelanja => 'Shopping';

  @override
  String get moneyCatKuliah => 'Study';

  @override
  String get moneyCatHiburan => 'Fun';

  @override
  String get moneyCatSehat => 'Health';

  @override
  String get moneyCatTagihan => 'Bills';

  @override
  String get moneyCatLain => 'Other';

  @override
  String get moneyCatKiriman => 'Allowance';

  @override
  String get moneyCatGaji => 'Salary';

  @override
  String get moneyCatSampingan => 'Side job';

  @override
  String get moneyCatHadiah => 'Gift';

  @override
  String get moneyIconServis => 'Repair';

  @override
  String get moneyIconPulsa => 'Phone';

  @override
  String get moneyIconBaju => 'Clothes';

  @override
  String get moneyIconOlahraga => 'Sports';

  @override
  String get moneyIconHewan => 'Pet';

  @override
  String get moneyIconTabungan => 'Savings';

  @override
  String get moneyIconPerjalanan => 'Travel';

  @override
  String get moneyIconCantik => 'Care';

  @override
  String get moneyIconDonasi => 'Donation';

  @override
  String get backupConfirmDropsMoney =>
      'This file was made before Tazk had money entries, so every money entry on this phone will be lost.';

  @override
  String get taskSwipeDone => 'Done';

  @override
  String get taskSwipeReopen => 'Reopen';

  @override
  String get checklistItemDeleted => 'Item deleted';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get backupReminderMessage =>
      'You haven\'t backed up your data for over 30 days. If your phone is lost or broken, the data goes with it.';

  @override
  String get backupReminderAction => 'Back up';

  @override
  String get backupReminderLater => 'Later';

  @override
  String get dayTodayLower => 'today';

  @override
  String get dayTomorrowLower => 'tomorrow';

  @override
  String dayInDays(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'in $countString days';
  }

  @override
  String get habitsByDay => 'By day';

  @override
  String get habitsAll => 'All habits';

  @override
  String get habitsSearchHint => 'Search habits';

  @override
  String get partMorning => 'Morning';

  @override
  String get partAfternoon => 'Afternoon';

  @override
  String get partEvening => 'Evening';

  @override
  String get partAnytime => 'Any time';

  @override
  String get habitsNext => 'Coming up';

  @override
  String get habitsNoneTitle => 'Nothing scheduled';

  @override
  String habitsNoneOn(String day) {
    return 'No habits on $day.';
  }

  @override
  String habitsNotYet(String day) {
    return '$day is not here yet, so nothing can be ticked.';
  }

  @override
  String get habitsAllDone => 'All done. Take a break.';

  @override
  String get habitsSomeDone => 'Keep going, you have started.';

  @override
  String get habitsNoneDone => 'Start with the easiest one.';

  @override
  String get habitsPastDone => 'All done that day.';

  @override
  String get habitsPastLeft => 'You can still tick what you forgot to record.';

  @override
  String habitTimesInRow(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString in a row';
  }

  @override
  String get habitGroupDaily => 'Every day';

  @override
  String get habitGroupWeekdays => 'Certain days';

  @override
  String get habitGroupInterval => 'Every few days';

  @override
  String get habitGroupMonthly => 'Every month';

  @override
  String habitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits',
      one: '1 habit',
    );
    return '$_temp0';
  }

  @override
  String habitEveryDays(int count) {
    return 'Every $count days';
  }

  @override
  String habitMonthDate(int day) {
    return 'Day $day of every month';
  }

  @override
  String get habitMonthEnd => 'End of the month';

  @override
  String habitStartsOn(String day) {
    return 'Starts $day';
  }

  @override
  String habitsLeftOn(String day) {
    return '$day, habits left to do';
  }

  @override
  String get habitsMonthNote => 'Dots mark habits that are not daily.';

  @override
  String get weekPrevious => 'Previous week';

  @override
  String get weekNext => 'Next week';

  @override
  String get pickDate => 'Pick a date';

  @override
  String weekRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String searchFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString found';
  }

  @override
  String get searchClose => 'Close search';

  @override
  String searchNoMatch(String query) {
    return 'Nothing matches \"$query\".';
  }

  @override
  String get habitsEmptyBody => 'Start with just one.';

  @override
  String habitDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String habitDeleteOnly(String day) {
    return 'Only $day';
  }

  @override
  String get habitDeleteOnlyNote => 'The other days stay.';

  @override
  String habitDeleteFrom(String day) {
    return '$day and after';
  }

  @override
  String get habitDeleteFromNote => 'Records before this day are kept.';

  @override
  String get habitDeleteAllNote => 'The whole habit goes away.';

  @override
  String habitSkipped(String name, String day) {
    return '$name skipped on $day';
  }

  @override
  String habitEnded(String name, String day) {
    return '$name stops from $day';
  }

  @override
  String habitDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get habitUpcoming => 'Next days';

  @override
  String get habitNoUpcoming => 'No more days.';

  @override
  String get habitDaysLabel => 'Days';

  @override
  String get habitEveryLabel => 'Every how many days';

  @override
  String get habitMonthDateLabel => 'Which day of the month';

  @override
  String get habitStartLabel => 'Starts';

  @override
  String habitStartToday(String day) {
    return 'Today, $day';
  }

  @override
  String habitFirstInfo(String day) {
    return 'First shows up on $day. Earlier days stay empty.';
  }

  @override
  String habitChangeInfo(String day) {
    return 'The new days apply from $day. Earlier records stay.';
  }

  @override
  String get habitPickTime => 'Pick a time';

  @override
  String habitSavedFrom(String day) {
    return 'Saved. Starts $day';
  }

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discardBody => 'What you typed and did not save will be lost.';

  @override
  String get discardKeep => 'Keep editing';

  @override
  String get discardLeave => 'Discard';

  @override
  String habitStopsOn(String day) {
    return 'Stops from $day';
  }

  @override
  String get habitGoOn => 'Keep going';

  @override
  String habitProgressLabel(int current, int target) {
    return '$current/$target min';
  }

  @override
  String get tasksSearchHint => 'Search tasks';

  @override
  String get moneySearchHint => 'Search entries';

  @override
  String get tasksLate => 'Late';

  @override
  String get tasksToday => 'Today';

  @override
  String get tasksTomorrow => 'Tomorrow';

  @override
  String get tasksLater => 'Later';

  @override
  String get tasksGroupDone => 'done';

  @override
  String taskFinished(String title) {
    return '$title done';
  }

  @override
  String get homeNoTasksTitle => 'No tasks today';

  @override
  String get homeNoTasksBody => 'Take it easy, or add one small task to start.';

  @override
  String get moneyPickMonth => 'Pick a month';

  @override
  String get yearPrevious => 'Previous year';

  @override
  String get yearNext => 'Next year';

  @override
  String calendarItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get calendarEmptyBody => 'Add a task if there is something to do.';

  @override
  String get calendarMoveHint =>
      'Press and hold a task to move it to another date.';

  @override
  String calendarLeftOn(String day) {
    return '$day, something left to do';
  }

  @override
  String focusDoneFree(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0 of focus recorded.';
  }

  @override
  String focusDoneHabit(int minutes, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0 recorded for \"$name\". That day\'s goal is reached.';
  }

  @override
  String focusDonePartly(int minutes, String name, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    String _temp1 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left minutes',
      one: '1 minute',
    );
    return '$_temp0 recorded for \"$name\". $_temp1 to go.';
  }

  @override
  String get focusBackToSession => 'Back to your focus session';

  @override
  String get focusStopped => 'Session stopped. Its time is not recorded.';

  @override
  String get focusStop => 'Stop session';

  @override
  String get focusNoHabits => 'No habits with a minutes goal left for today.';

  @override
  String habitMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get updateOpenFailed =>
      'The download link could not be opened. Check that this phone has a browser.';

  @override
  String get avatarMascot => 'Tazk mascot';

  @override
  String get streakHistoryFrozen => 'covered by a freeze';

  @override
  String get widgetNothingPlanned => 'Nothing planned';

  @override
  String get widgetAllDone => 'All done';

  @override
  String widgetLeft(int count) {
    return '$count left';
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
      other: 'Joined $years years ago',
      one: 'Joined a year ago',
    );
    return '$_temp0';
  }
}
