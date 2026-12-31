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
  String get habitTotalDoneLabel => 'Total Done';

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
  String get habitHistoryWindowTitle => '4-Week History';

  @override
  String get habitHistoryDates => 'View Dates';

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
  String get deleteTaskTitle => 'Delete This Task?';

  @override
  String get deleteTaskBody =>
      'This will delete the task and all its subtasks. You can choose Undo briefly after deletion.';

  @override
  String get startButton => 'Start';

  @override
  String get onboardingWelcome => 'Hi, I\'m Tazk';

  @override
  String get onboardingAskName => 'Plan tasks, build habits, and stay focused.';

  @override
  String get onboardingNameLabel => 'Your Name';

  @override
  String get onboardingNameHelper => 'You can change it anytime in Profile';

  @override
  String get onboardingPickTheme => 'Pick a Theme';

  @override
  String get onboardingPickThemeHint => 'Tap a preview to try a theme.';

  @override
  String get onboardingPickLanguage => 'Pick a Language';

  @override
  String get onboardingPickLanguageHint =>
      'You can change the language and theme in Settings.';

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
  String get homeStartPomodoroButton => 'Start Focus Session';

  @override
  String get homeAddTask => 'Add Task';

  @override
  String get homeViewStats => 'View Stats';

  @override
  String get homeAddHabit => 'Add Habit';

  @override
  String get homeBackupDetails => 'Why Back Up?';

  @override
  String get homeBackupReason =>
      'If your phone is lost or damaged, you can restore your data from a backup saved elsewhere.';

  @override
  String homeTasksRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks left',
      one: '1 task left',
      zero: 'All done',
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
  String get fieldTimeOptionalLabel => 'Time (Optional)';

  @override
  String get fieldPriorityLabel => 'Priority';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get fieldLocationOptionalLabel => 'Location (Optional)';

  @override
  String get checklistOptionalLabel => 'Subtasks (Optional)';

  @override
  String get addItemHint => 'Add Subtask';

  @override
  String get autoCompleteSubtasksLabel =>
      'Complete the task when every subtask is done';

  @override
  String get taskClearTime => 'Clear Time';

  @override
  String taskRemoveSubtask(String title) {
    return 'Remove subtask $title';
  }

  @override
  String get taskSubtasksLoading => 'Loading subtasks…';

  @override
  String get taskSubtasksError => 'Couldn’t load subtasks.';

  @override
  String get taskChecklistSaveError =>
      'Couldn’t save the task and its subtasks. Try again.';

  @override
  String get taskSwipeHint =>
      'Swipe right to check or uncheck a task, or left to delete it.';

  @override
  String get openInMapsTooltip => 'Open in Maps';

  @override
  String get openInMapsFailedMessage =>
      'No maps app on this phone can open that location.';

  @override
  String subtaskProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'subtasks',
      one: 'subtask',
    );
    return '$done/$total $_temp0';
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
  String get fieldScheduledTimeOptionalLabel => 'Time (Optional)';

  @override
  String get hasProgressLabel => 'Set a Time Goal';

  @override
  String get habitCheckHint =>
      'Check off this habit when done. Set a time goal to track focus minutes.';

  @override
  String get habitFocusHint =>
      'Each focus session you finish for this habit adds minutes toward your daily goal.';

  @override
  String get habitFreeHint =>
      'Check off this habit when done. Free focus only counts toward your focus history.';

  @override
  String get habitUnavailableHint =>
      'This habit has no time left to track today. You can start a free focus session.';

  @override
  String get targetMinutesLabel => 'Goal (Minutes)';

  @override
  String get targetMinutesInvalidError =>
      'Enter a goal between 1 and 1,440 minutes.';

  @override
  String taskMovedMessage(String title, String date) {
    return '\"$title\" moved to $date';
  }

  @override
  String get noTasksHabitsThisDate => 'No tasks or habits on this date.';

  @override
  String get pomodoroScreenTitle => 'Pomodoro';

  @override
  String get modeHabitLinked => 'With Habit';

  @override
  String get modeFreeStanding => 'Free Focus';

  @override
  String get selectHabitLabel => 'Select Habit';

  @override
  String get pauseButton => 'Pause';

  @override
  String get resumeButton => 'Resume';

  @override
  String get sessionCompleteTitle => 'Session Complete';

  @override
  String get focusRest => 'Take a Break';

  @override
  String get focusNext => 'Start Another Session';

  @override
  String get focusNextFree => 'Start Free Focus';

  @override
  String get focusStopHint =>
      'If you stop now, this session won’t count toward your focus history.';

  @override
  String get focusStopHabitHint =>
      'If you stop now, this session won’t count toward your focus history or habit progress.';

  @override
  String get focusLinkHint =>
      'Choose a habit with a time goal. Your focus minutes count when the session ends.';

  @override
  String get focusFreeHint =>
      'This session counts toward your focus history without changing habit progress.';

  @override
  String get focusEditPresets => 'Edit Presets';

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
  String get profileTasksDoneTodayLabel => 'Tasks Completed Today';

  @override
  String get profileBadgeSingle => 'Badge';

  @override
  String profileBadgeProgress(int current, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$goal days',
      one: '1 day',
    );
    return 'Current streak: $current of $_temp0.';
  }

  @override
  String profileBadgeNext(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Complete a task or habit each day for $days more days.',
      one: 'Complete a task or habit on 1 more day.',
    );
    return '$_temp0';
  }

  @override
  String profileBadgeGoal(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Required streak: $_temp0.';
  }

  @override
  String get profileFreezeHelp =>
      'A freeze protects your streak when you miss a day. Tazk automatically uses one freeze per missed day while you have any left.';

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
  String get settingsAbout => 'About Tazk';

  @override
  String get settingsWriteFailed => 'Changes weren’t saved. Try again.';

  @override
  String get settingsScheduleFailed =>
      'Preference saved. The reminder schedule couldn’t be updated. Reopen Tazk to try again.';

  @override
  String get settingsUnknown => 'Status unknown';

  @override
  String get settingsReminders => 'Reminder Types';

  @override
  String settingsReminderCount(int count) {
    return '$count of 5 enabled in Tazk';
  }

  @override
  String get settingsAndroidBlocked =>
      'Reminders are on in Tazk, but Android is blocking notifications.';

  @override
  String get notificationsScreenTitle => 'Notifications';

  @override
  String get notifTaskLabel => 'Tasks';

  @override
  String get notifHabitLabel => 'Habits';

  @override
  String get habitTypeLabel => 'Habit';

  @override
  String get notifStreakWarningLabel => 'Streak Reminder';

  @override
  String get notifFreezeLabel => 'Freeze';

  @override
  String get notifFocusSessionLabel => 'Focus Session';

  @override
  String get notifTaskSubtitle => 'When a task is due';

  @override
  String get notifHabitSubtitle => 'At the scheduled time';

  @override
  String get notifStreakWarningSubtitle =>
      'At 9 PM if you haven’t finished a task or habit today';

  @override
  String get notifFreezeSubtitle => 'When a freeze is used automatically';

  @override
  String get notifFocusSessionSubtitle => 'When a focus session ends';

  @override
  String get permissionBannerMessage =>
      'Notifications are off. Turn them on so task & habit reminders work.';

  @override
  String get permissionBannerAction => 'Turn On';

  @override
  String get notifStatusLabel => 'Android Notification Permission';

  @override
  String get notifStatusEnabled => 'On';

  @override
  String get notifStatusDisabled => 'Off';

  @override
  String get dbResetMessage =>
      'Local data got corrupted, so Tazk safely started fresh.';

  @override
  String get widgetStreakActiveLabel => 'Active Streak';

  @override
  String widgetMore(int shown, int total) {
    return '$shown/$total · Open Tazk';
  }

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
  String get exactAlarmSettingsTitle => 'Exact Alarms';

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
      'Manage tasks, build habits, run focus sessions, and track your money in one app.';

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
      'It’s time for this habit. One small step can keep your streak going.';

  @override
  String get notifStreakWarningTitle =>
      'There’s still time to keep your streak going';

  @override
  String get notifStreakWarningBody =>
      'Finish one task or habit before midnight to keep your streak going today.';

  @override
  String get notifFreezeUsedTitle => 'Freeze used!';

  @override
  String get notifFreezeUsedBody =>
      'Your streak stayed safe because a freeze was automatically used for the missed day.';

  @override
  String get stateEmptyTasksTitle => 'No tasks yet';

  @override
  String get stateEmptyTasksSubtitle =>
      'Add your first task to start planning your day.';

  @override
  String get stateEmptyTasksAction => 'Add Task';

  @override
  String get stateErrorTitle => 'Failed to load data';

  @override
  String get stateErrorMessage =>
      'Something went wrong. Try again in a moment.';

  @override
  String get stateRetryAction => 'Try Again';

  @override
  String get navStats => 'Statistics';

  @override
  String get statsPeriodWeek => 'Week';

  @override
  String get statsPeriodMonth => '30 Days';

  @override
  String statsCompared(Object range) {
    return 'Compared with $range';
  }

  @override
  String statsPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '$points point',
    );
    return '$_temp0';
  }

  @override
  String statsHoursLong(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String statsMinutesLong(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get statsHabitTitle => 'Most Consistent Habit';

  @override
  String get statsDetails => 'Daily Details';

  @override
  String get statsNone => 'None completed';

  @override
  String get statsFew => 'Less than half completed';

  @override
  String get statsMost => 'At least half completed';

  @override
  String get statsAll => 'All completed';

  @override
  String get statsFuture => 'Upcoming';

  @override
  String get statsPeriodYear => 'Year';

  @override
  String get statsTasksDone => 'Tasks Completed';

  @override
  String get statsFocusTime => 'Focus Time';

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
  String get statsXpMonth => 'XP in the Last 30 Days';

  @override
  String get statsXpYear => 'Yearly XP';

  @override
  String get statsHabitConsistency => 'Habit Consistency · 91 Days';

  @override
  String statsDaysCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get statsLegendRare => 'rare';

  @override
  String get statsLegendFrequent => 'regular';

  @override
  String get statsVsLastWeek => 'vs last week';

  @override
  String get statsVsLastMonth => 'vs the previous 30 days';

  @override
  String get statsVsLastYear => 'vs last year';

  @override
  String get statsEmptyWeek => 'No data for this week yet';

  @override
  String get statsEmptyMonth => 'No data in the last 30 days';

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
  String get aboutPrivacyTitle => 'Privacy Policy';

  @override
  String get aboutPrivacyBody =>
      'No account is required. Tazk stores tasks, habits, focus sessions, and money records on your phone without automatically uploading them. When you check for updates, Tazk contacts the Tazk website for the latest version.\n\nTazk doesn’t access GPS, your camera, or your microphone. Location text you enter is saved with the task and included in backups. When you open a location in Maps, the map service receives that text.\n\nYou choose where to save or share your JSON backup. Anyone with access to the file can read your personal and financial records. To restore a backup, you select a file using the Android file picker without giving Tazk access to all your files. Uninstalling Tazk removes its local data.\n\nNotification permission lets Tazk show reminders. Exact alarm access helps reminders arrive on time. A battery optimization exemption helps Tazk work in the background. You can add widgets to display records on your home screen.';

  @override
  String get aboutLicensesTitle => 'Open Source Licenses';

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
  String get customDurationTitle => 'Set Duration';

  @override
  String get customDurationFieldLabel => 'Minutes';

  @override
  String get customDurationHint => '1 to 180 minutes';

  @override
  String get customDurationInvalid => 'Enter 1 to 180 minutes';

  @override
  String get presetEditTitle => 'Edit Preset';

  @override
  String get presetEditHint => 'Press and hold a number to change it.';

  @override
  String get fieldCategoryOptionalLabel => 'Category (Optional)';

  @override
  String get categoryNoneLabel => 'No Category';

  @override
  String get settingsCategories => 'Categories';

  @override
  String get manageCategoriesLabel => 'Task and Habit Categories';

  @override
  String get categoriesScreenTitle => 'Task and Habit Categories';

  @override
  String get addCategoryTitle => 'New Category';

  @override
  String get editCategoryTitle => 'Edit Category';

  @override
  String get categoryNameLabel => 'Category Name';

  @override
  String get categoryNameHint => 'e.g. Work, Shopping';

  @override
  String get categoryColorLabel => 'Color';

  @override
  String get saveCategoryLabel => 'Save Category';

  @override
  String get deleteCategoryTitle => 'Delete Category?';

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
  String get categoryEmptyAction => 'Create Category';

  @override
  String get categoryNameDuplicateError => 'That category name is already used';

  @override
  String get categorySaveFailedMessage => 'Category was not saved. Try again.';

  @override
  String get categoryDeleteFailedMessage =>
      'The category couldn’t be deleted. Try again.';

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
  String get settingsBackupLabel => 'Back Up & Restore';

  @override
  String get settingsBackupSubtitle =>
      'Export or restore data with a JSON file';

  @override
  String get backupScreenTitle => 'Back Up & Restore';

  @override
  String get backupLocalNote =>
      'Anyone with access to this JSON file can read your name, tasks, locations, habits, financial records, and activity history. Keep it somewhere safe.';

  @override
  String get backupExportAction => 'Export Data';

  @override
  String get backupImportAction => 'Restore Data';

  @override
  String get backupDriveDeferred =>
      'Tazk doesn’t keep backups on a server. You choose where to save or share the file.';

  @override
  String get backupExportDone =>
      'File shared. Check that the receiving app saved it before you uninstall Tazk.';

  @override
  String get backupReadFailed =>
      'Couldn’t read the file. Check your access and try again.';

  @override
  String get backupExportFailed =>
      'Couldn’t create the backup. Check available storage and try again.';

  @override
  String get backupShareFailed => 'Couldn’t share the file. Try again.';

  @override
  String get backupReminderFailed =>
      'File shared, but the backup reminder couldn’t be updated. Check that the file was saved.';

  @override
  String get backupPreparing => 'Preparing backup…';

  @override
  String get backupChecking => 'Checking backup…';

  @override
  String get backupRestoring => 'Restoring data…';

  @override
  String get backupRefreshing => 'Refreshing reminders and widgets…';

  @override
  String backupCreated(String date) {
    return 'Created: $date';
  }

  @override
  String get backupNoDate => 'Creation date unavailable.';

  @override
  String get backupExportTooLarge =>
      'Backup exceeds 10 MiB. No file was shared. Keep Tazk installed until your data is safe.';

  @override
  String get backupImportDone => 'Data restored.';

  @override
  String get backupImportInvalid =>
      'This backup is damaged or incomplete. Choose another file.';

  @override
  String get backupConfirmTitle => 'Overwrite Local Data?';

  @override
  String get backupFocusActive =>
      'Finish or stop your focus session before restoring data.';

  @override
  String get backupShareUnknown =>
      'Tazk couldn’t confirm that the file was shared. Check whether the receiving app saved your backup.';

  @override
  String get backupConfirmBody =>
      'This backup will replace all Tazk data, including your profile, settings, and financial records. This can’t be undone.';

  @override
  String get backupConfirmAction => 'Yes, Overwrite';

  @override
  String backupSummary(Object tasks, Object habits, Object money) {
    return 'Tasks: $tasks\nHabits: $habits\nMoney entries: $money';
  }

  @override
  String backupVersion(int version) {
    return 'Version: $version';
  }

  @override
  String get backupWrongVersion =>
      'This backup version isn’t supported. Check for an app update.';

  @override
  String get backupWrongFormat => 'Choose a Tazk backup in JSON format.';

  @override
  String get backupStorageFailed =>
      'Restore failed. Your previous data is intact. Check available storage and try again.';

  @override
  String get backupRefreshFailed =>
      'Data was restored, but some reminders or widgets have not refreshed.';

  @override
  String get backupRefreshRecovered => 'Reminders and widgets refreshed.';

  @override
  String get backupRetry => 'Try Again';

  @override
  String get backupTooLarge => 'This backup exceeds the 10 MiB limit.';

  @override
  String get searchNoResultsTitle => 'No results';

  @override
  String get batteryTitle => 'Keep Tazk Running';

  @override
  String get batteryBody =>
      'Android may delay reminders if you haven’t opened Tazk in a while. Allow Tazk to run in the background to help reminders arrive on time.';

  @override
  String get batteryAllow => 'Allow';

  @override
  String get batteryLater => 'Not Now';

  @override
  String get batterySettingsTitle => 'Background Activity';

  @override
  String get batterySettingsOn => 'Tazk is exempt from battery optimization.';

  @override
  String get batterySettingsOff =>
      'Battery optimization may delay reminders and widget updates.';

  @override
  String get updateCheckLabel => 'Check for Updates';

  @override
  String get updateCheckSubtitle => 'Look for the latest version of Tazk.';

  @override
  String get updateChecking => 'Checking for updates…';

  @override
  String updateCheckedAt(String date, String time) {
    return 'Checked $date at $time';
  }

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
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Joined $months months ago',
      one: 'Joined 1 month ago',
    );
    return '$_temp0';
  }

  @override
  String get profileJoinedThisMonth => 'Joined this month';

  @override
  String get streakBrokenTitle => 'Your streak broke';

  @override
  String get streakBrokenBody =>
      'A day was missed, so your streak restarted. Finish one thing today to start again.';

  @override
  String get streakHistoryTitle => 'Last 7 Days';

  @override
  String get streakHistoryActive => 'active';

  @override
  String get streakHistoryMissed => 'no activity';

  @override
  String freezeAvailableLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count freezes available',
      one: '1 freeze available',
    );
    return '$_temp0';
  }

  @override
  String freezeProgressLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days until the next freeze',
      one: '1 day until the next freeze',
    );
    return '$_temp0';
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
  String get widgetTasksTitle => 'Today\'s Tasks';

  @override
  String get widgetHabitsTitle => 'Today\'s Habits';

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
  String get moneyBalanceNow => 'Money Left';

  @override
  String get moneyBalancePeriod =>
      'The balance includes previous months. Money in and out cover only the selected month.';

  @override
  String get moneyNegativeBalance =>
      'Total expenses exceed recorded income. Check that you’ve added all your income.';

  @override
  String moneyBalanceEndOf(String month) {
    return 'Left at the End of $month';
  }

  @override
  String get moneyIncome => 'Money In';

  @override
  String get moneyExpense => 'Money Out';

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
  String get moneyEntryTitle => 'Add Money Entry';

  @override
  String get moneyEntryEditTitle => 'Edit Entry';

  @override
  String get moneyToday => 'Today';

  @override
  String get moneyYesterday => 'Yesterday';

  @override
  String get moneyDateTitle => 'Date';

  @override
  String get moneyDateOther => 'Pick Another Date';

  @override
  String moneyEmptyTitle(String month) {
    return 'No entries in $month';
  }

  @override
  String get moneyEmptyBody =>
      'Record your current balance or your last purchase. All you need is a category and an amount.';

  @override
  String get moneyRecapOutTitle => 'Where Your Money Goes';

  @override
  String get moneyRecapInTitle => 'Where Your Money Comes From';

  @override
  String moneyRecapTotal(String month) {
    return '$month Total';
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
  String get moneySixMonths => 'Last Six Months';

  @override
  String moneySixMonthsUntil(String month) {
    return 'Six Months to $month';
  }

  @override
  String moneyMonthSummary(String month, String income, String expense) {
    return '$month: in $income, out $expense';
  }

  @override
  String get moneyPickCategory => 'Pick a Category';

  @override
  String get moneyFillAmount => 'Enter an Amount';

  @override
  String moneyAmountMaximum(String amount) {
    return 'Maximum: $amount';
  }

  @override
  String get moneyPercentNote =>
      'Percentages are rounded and may not add up to 100%.';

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
  String get moneyCategoryOwnTitle => 'Your Money Categories';

  @override
  String get moneyCategoryNew => 'New Money Category';

  @override
  String get moneyCategoryEdit => 'Edit Money Category';

  @override
  String get moneyCategoryIcon => 'Icon';

  @override
  String get moneyCategoryNameHint => 'For example Bike repair';

  @override
  String get moneyCategoryDeleteTitle => 'Delete This Category?';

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
  String get checklistItemDeleted => 'Subtask removed';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get backupReminderMessage => 'No backup in the last 30 days.';

  @override
  String get backupReminderAction => 'Back Up';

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
  String get habitsByDay => 'By Day';

  @override
  String get habitsAll => 'All Habits';

  @override
  String get habitsSearchHint => 'Search habits';

  @override
  String get partMorning => 'Morning';

  @override
  String get partAfternoon => 'Afternoon';

  @override
  String get partEvening => 'Evening';

  @override
  String get partAnytime => 'Any Time';

  @override
  String get habitsNext => 'Coming Up';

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
  String get habitGroupDaily => 'Every Day';

  @override
  String get habitGroupWeekdays => 'Certain Days';

  @override
  String get habitGroupInterval => 'Every Few Days';

  @override
  String get habitGroupMonthly => 'Every Month';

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
  String get habitUpcoming => 'Upcoming Dates';

  @override
  String get habitNoUpcoming => 'No more days.';

  @override
  String get habitDaysLabel => 'Days';

  @override
  String get habitEveryLabel => 'Every How Many Days';

  @override
  String get habitMonthDateLabel => 'Which Day of the Month';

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
  String get habitPickTime => 'Pick a Time';

  @override
  String habitSavedFrom(String day) {
    return 'Saved. Starts $day';
  }

  @override
  String get discardTitle => 'Discard Changes?';

  @override
  String get discardBody => 'What you typed and did not save will be lost.';

  @override
  String get discardKeep => 'Keep Editing';

  @override
  String get discardLeave => 'Discard';

  @override
  String habitStopsOn(String day) {
    return 'Stops from $day';
  }

  @override
  String get habitGoOn => 'Keep Going';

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
      'Drag a task to another date or tap the calendar icon next to it.';

  @override
  String get calendarMoveAction => 'Move Task';

  @override
  String get calendarOutside => 'outside this month';

  @override
  String get calendarOpen => 'something left to do';

  @override
  String get calendarList => 'Date List';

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
  String get focusBackToSession => 'Back to Your Focus Session';

  @override
  String get focusStopped => 'Session stopped. Its time is not recorded.';

  @override
  String get focusStop => 'Stop Session';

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
  String statsHeatmapSemantics(Object range) {
    return 'Fixed range including this week: $range. The filter above does not affect it.';
  }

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
