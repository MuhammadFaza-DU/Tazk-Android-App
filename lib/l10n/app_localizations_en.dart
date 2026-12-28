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
  String get navPomodoro => 'Pomodoro';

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
    return '$title — coming soon';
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
  String get yesLabel => 'Yes';

  @override
  String get noLabel => 'No';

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
  String get homeNoTasksToday => 'No tasks today yet';

  @override
  String errorLoadingTasks(String error) {
    return 'Failed to load tasks: $error';
  }

  @override
  String get homeHabitsToday => 'Today\'s Habits';

  @override
  String get homeNoActiveHabits => 'No active habits yet';

  @override
  String errorLoadingHabits(String error) {
    return 'Failed to load habits: $error';
  }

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
  String get homeNoTime => 'No time';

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
  String xpProgress(int xp, int needed) {
    return '$xp/$needed XP';
  }

  @override
  String streakSummary(int days, String rank) {
    return '🔥 $days-day streak · $rank';
  }

  @override
  String get tasksScreenTitle => 'Tasks — Today';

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
  String get noTimeLabel => 'No time';

  @override
  String get tasksPendingHeader => 'Not done';

  @override
  String get tasksDoneHeader => 'Done';

  @override
  String subtaskProgress(int done, int total) {
    return '$done/$total subtask';
  }

  @override
  String get habitsScreenTitle => 'Habits';

  @override
  String habitProgressLabel(int current, int target) {
    return '$current/$target min';
  }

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
  String get customFrequencyConfigTitle => 'Custom frequency settings';

  @override
  String get customFrequencyTypeLabel => 'Custom frequency type';

  @override
  String get customTypeWeeklyDays => 'Specific days of week';

  @override
  String get customTypeIntervalDays => 'Every N days';

  @override
  String get customTypeMonthlyDay => 'Specific day of month';

  @override
  String get customDaysOfWeekLabel => 'Select days';

  @override
  String get customDaysRequiredError => 'Select at least one day';

  @override
  String get customIntervalLabel => 'Interval (days)';

  @override
  String get customIntervalHelper => 'e.g., 2 = every 2 days';

  @override
  String get customIntervalInvalidError => 'Enter a valid interval (1+)';

  @override
  String get customDayOfMonthLabel => 'Day of month';

  @override
  String get customDayOfMonthHelper =>
      '1-31 (will skip months without this day)';

  @override
  String get customDayOfMonthInvalidError => 'Enter a valid day (1-31)';

  @override
  String get weekdayMonShort => 'Mon';

  @override
  String get weekdayTueShort => 'Tue';

  @override
  String get weekdayWedShort => 'Wed';

  @override
  String get weekdayThuShort => 'Thu';

  @override
  String get weekdayFriShort => 'Fri';

  @override
  String get weekdaySatShort => 'Sat';

  @override
  String get weekdaySunShort => 'Sun';

  @override
  String get fieldScheduledTimeOptionalLabel => 'Time (optional)';

  @override
  String get hasProgressLabel => 'Gradual progress?';

  @override
  String get targetMinutesLabel => 'Target duration (minutes)';

  @override
  String get targetMinutesInvalidError => 'Enter a valid target duration';

  @override
  String frequencyDisplay(String frequency) {
    return 'Frequency: $frequency';
  }

  @override
  String streakContributionDisplay(String status) {
    return 'Streak contribution: $status';
  }

  @override
  String get streakContributionActive => 'active';

  @override
  String get streakContributionInactive => 'not yet today';

  @override
  String get historyTitle => 'History';

  @override
  String errorLoadingHistory(String error) {
    return 'Failed to load history: $error';
  }

  @override
  String get deleteHabitDialogTitle => 'Delete habit?';

  @override
  String deleteHabitDialogContent(String name) {
    return 'The history and streak of \"$name\" stay saved, but this habit will no longer be active.';
  }

  @override
  String get weekdayMon => 'Mon';

  @override
  String get weekdayTue => 'Tue';

  @override
  String get weekdayWed => 'Wed';

  @override
  String get weekdayThu => 'Thu';

  @override
  String get weekdayFri => 'Fri';

  @override
  String get weekdaySat => 'Sat';

  @override
  String get weekdaySun => 'Sun';

  @override
  String calendarScreenTitle(String month, int year) {
    return 'Calendar — $month $year';
  }

  @override
  String errorLoadingCalendar(String error) {
    return 'Failed to load: $error';
  }

  @override
  String taskMovedMessage(String title, String date) {
    return '\"$title\" moved to $date';
  }

  @override
  String get noTasksHabitsThisDate => 'No tasks/habits on this date';

  @override
  String get tasksLabel => 'Tasks';

  @override
  String get dailyHabitsLabel => 'Habits (daily)';

  @override
  String get dailyHabitInfo =>
      'Daily habits apply every day — see status on the Habits page.';

  @override
  String get monthJanuary => 'January';

  @override
  String get monthFebruary => 'February';

  @override
  String get monthMarch => 'March';

  @override
  String get monthApril => 'April';

  @override
  String get monthMay => 'May';

  @override
  String get monthJune => 'June';

  @override
  String get monthJuly => 'July';

  @override
  String get monthAugust => 'August';

  @override
  String get monthSeptember => 'September';

  @override
  String get monthOctober => 'October';

  @override
  String get monthNovember => 'November';

  @override
  String get monthDecember => 'December';

  @override
  String get pomodoroScreenTitle => 'Pomodoro';

  @override
  String get modeLabel => 'Mode';

  @override
  String get modeHabitLinked => 'Habit-linked';

  @override
  String get modeFreeStanding => 'Free Standing';

  @override
  String get selectHabitLabel => 'Select Habit';

  @override
  String get durationMinutesLabel => 'Duration (minutes)';

  @override
  String get durationHelperText => 'Fully customizable';

  @override
  String get pauseButton => 'Pause';

  @override
  String get resumeButton => 'Resume';

  @override
  String get cancelSessionButton => 'Cancel';

  @override
  String get sessionCompleteTitle => 'Session complete!';

  @override
  String sessionCompleteHabitMessage(String name) {
    return 'Progress for \"$name\" has been recorded.';
  }

  @override
  String get sessionCompleteFreeMessage => 'Free focus session complete.';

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
  String errorLoadingBadges(String error) {
    return 'Failed to load badges: $error';
  }

  @override
  String get avatarCollectionTitle => 'Cosmetics';

  @override
  String cosmeticsUnlockedCount(int count) {
    return '$count unlocked';
  }

  @override
  String errorLoadingAvatars(String error) {
    return 'Failed to load avatars: $error';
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
  String get settingsNotificationsSubtitle =>
      'Task, Habit, Streak Warning, Freeze';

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
  String get streakDaySingular => 'day';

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
  String get exactAlarmInactive => 'Off — reminders may be late';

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
  String get stateEmptyTasksTitle => 'No tasks today yet';

  @override
  String get stateEmptyTasksSubtitle =>
      'Take it easy, or add one small task to get started.';

  @override
  String get stateEmptyTasksAction => 'Add task';

  @override
  String get stateLoadingLabel => 'Loading data';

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
  String get statsFocusEmpty => 'No focus sessions yet';

  @override
  String get statsXpEmpty => 'No XP yet';

  @override
  String get statsHeatmapEmpty => 'No habit history yet';

  @override
  String get statsInsightTitle => 'Insight';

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
  String habitsSummaryHeadline(int done, int total) {
    return '$done of $total habits today';
  }

  @override
  String get habitsSummaryStart => 'Start one habit to keep your rhythm';

  @override
  String get habitsSummaryAllDone => 'All habits done today';

  @override
  String get habitsSummaryOnTrack => 'Keep the rhythm, you are on track';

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
  String get pomodoroDurationHint => 'Tap the time to change duration';

  @override
  String get customDurationTitle => 'Set duration';

  @override
  String get customDurationFieldLabel => 'Minutes';

  @override
  String get customDurationHint => '1 to 180 minutes';

  @override
  String get customDurationInvalid => 'Enter 1 to 180 minutes';

  @override
  String get presetEditTitle => 'Edit duration chip';

  @override
  String get presetEditHint => 'Long-press a chip to change its value';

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
      'Tasks and habits in this category stay — only the category is removed.';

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
  String get categoryNameRequiredError => 'Category name cannot be empty';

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
  String get searchScreenTitle => 'Search';

  @override
  String get searchFieldHint => 'Search tasks and habits';

  @override
  String get searchPromptBody =>
      'Matches titles, locations, and category names while you type.';

  @override
  String get searchFilterAll => 'All';

  @override
  String get searchFilterHabits => 'Habit';

  @override
  String get searchFilterCompleted => 'Done';

  @override
  String get searchNoResultsTitle => 'No results';

  @override
  String searchNoResultsBody(String query) {
    return 'Nothing matches \"$query\". Try another word or change the filter.';
  }

  @override
  String get searchClearTooltip => 'Clear search';

  @override
  String get searchTypeTask => 'Task';

  @override
  String get searchTypeHabit => 'Habit';

  @override
  String get searchCompletedLabel => 'completed';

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
      'Android may defer sync while the app sits idle';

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
  String get widgetTodayTitle => 'Tazk — Today';

  @override
  String get widgetTasksTitle => 'Tazk — Today\'s Tasks';

  @override
  String get widgetHabitsTitle => 'Tazk — Today\'s Habits';

  @override
  String get widgetOpenApp => 'Open app';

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
  String get moneySaveFailed => 'Not saved yet. Try again.';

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
  String get taskDeleted => 'Task deleted';

  @override
  String get backupReminderMessage =>
      'You haven\'t backed up your data for over 30 days. If your phone is lost or broken, the data goes with it.';

  @override
  String get backupReminderAction => 'Back up';

  @override
  String get backupReminderLater => 'Later';
}
