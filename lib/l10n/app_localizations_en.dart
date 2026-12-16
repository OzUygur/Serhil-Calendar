// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Serhil Calendar';

  @override
  String get appTagline => 'Smart calendar, goals & tasks';

  @override
  String get navToday => 'Today';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navGoals => 'Goals';

  @override
  String get navInsights => 'Insights';

  @override
  String get menu => 'Menu';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get done => 'Done';

  @override
  String get close => 'Close';

  @override
  String get undo => 'Undo';

  @override
  String get apply => 'Apply';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get untitled => 'Untitled';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get allDay => 'All day';

  @override
  String get noEvents => 'Nothing scheduled';

  @override
  String minutesShort(Object minutes) {
    return '$minutes min';
  }

  @override
  String hoursShort(Object hours) {
    return '$hours h';
  }

  @override
  String daysLeft(Object count) {
    return '$count days left';
  }

  @override
  String dueOn(Object date) {
    return 'Due $date';
  }

  @override
  String get overdue => 'Overdue';

  @override
  String get dragHint => 'Long-press and drag to reschedule';

  @override
  String movedTo(Object time) {
    return 'Moved to $time';
  }

  @override
  String get quickAdd => 'Quick add';

  @override
  String get quickAddHint => 'e.g. Doctor tomorrow at 3 PM';

  @override
  String get voiceListening => 'Listening…';

  @override
  String get voiceUnavailable => 'Voice input is not available on this device';

  @override
  String get voiceTip => 'Tap the mic and speak';

  @override
  String get parsedWhen => 'When';

  @override
  String get parsedNoDate => 'No date — will be added as a task';

  @override
  String get createEvent => 'Add to calendar';

  @override
  String get createTask => 'Add as task';

  @override
  String eventAdded(Object title) {
    return 'Added “$title”';
  }

  @override
  String get viewDay => 'Day';

  @override
  String get viewWeek => 'Week';

  @override
  String get viewTimetable => 'Timetable';

  @override
  String get viewMonth => 'Month';

  @override
  String get viewAgenda => 'Agenda';

  @override
  String get viewYear => 'Year';

  @override
  String period(Object number) {
    return 'Period $number';
  }

  @override
  String get addClass => 'Add class';

  @override
  String weekNumber(Object number) {
    return 'Week $number';
  }

  @override
  String get newEvent => 'New event';

  @override
  String get editEvent => 'Edit event';

  @override
  String get title => 'Title';

  @override
  String get notes => 'Notes';

  @override
  String get starts => 'Starts';

  @override
  String get ends => 'Ends';

  @override
  String get category => 'Category';

  @override
  String get eventType => 'Type';

  @override
  String get repeat => 'Repeat';

  @override
  String get reminders => 'Reminders';

  @override
  String get alarmSound => 'Alarm sound';

  @override
  String get persistentAlarm => 'Persistent alarm';

  @override
  String get persistentAlarmHint =>
      'Keeps ringing until you dismiss or snooze it';

  @override
  String get location => 'Location';

  @override
  String get useCurrentLocation => 'Use my current location';

  @override
  String get travelBy => 'Travel by';

  @override
  String get calendar => 'Calendar';

  @override
  String get personalCalendar => 'Personal';

  @override
  String get catWork => 'Work';

  @override
  String get catStudy => 'Study';

  @override
  String get catFamily => 'Family';

  @override
  String get catHealth => 'Health';

  @override
  String get catRest => 'Rest';

  @override
  String get catPersonal => 'Personal';

  @override
  String get kindGeneral => 'Event';

  @override
  String get kindMeeting => 'Meeting';

  @override
  String get kindMedication => 'Medication';

  @override
  String get kindBirthday => 'Birthday';

  @override
  String get kindBill => 'Bill / payment';

  @override
  String get kindClass => 'Class';

  @override
  String get kindExam => 'Exam';

  @override
  String get kindPrayer => 'Prayer';

  @override
  String get repeatNone => 'Does not repeat';

  @override
  String get repeatDaily => 'Every day';

  @override
  String get repeatWeekdays => 'Every weekday (Mon–Fri)';

  @override
  String get repeatWeekly => 'Every week';

  @override
  String get repeatMonthly => 'Every month';

  @override
  String get repeatYearly => 'Every year';

  @override
  String minutesBefore(Object minutes) {
    return '$minutes min before';
  }

  @override
  String get atStart => 'At start';

  @override
  String get hourBefore => '1 hour before';

  @override
  String get dayBefore => '1 day before';

  @override
  String get soundSystem => 'System default';

  @override
  String get soundChime => 'Chime';

  @override
  String get soundBell => 'Bell';

  @override
  String get soundAlarm => 'Alarm';

  @override
  String get soundAdhan => 'Adhan';

  @override
  String get travelDriving => 'Car';

  @override
  String get travelTransit => 'Transit';

  @override
  String get travelWalking => 'Walking';

  @override
  String get travelCycling => 'Bike';

  @override
  String get conflictTitle => 'Schedule conflict';

  @override
  String conflictBody(Object titles) {
    return 'This overlaps with: $titles';
  }

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String get findFreeSlot => 'Find a free slot';

  @override
  String get noFreeSlot => 'No free slot found this week';

  @override
  String get editRecurringTitle => 'Change recurring event';

  @override
  String get thisEventOnly => 'This event only';

  @override
  String get allEvents => 'All events in the series';

  @override
  String get readOnlyCalendar => 'You can only view this calendar';

  @override
  String get newTask => 'New task';

  @override
  String get editTask => 'Edit task';

  @override
  String get dueDate => 'Due date';

  @override
  String get noDueDate => 'No due date';

  @override
  String get estimate => 'Estimated time';

  @override
  String get priority => 'Priority';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityCritical => 'Critical';

  @override
  String get important => 'Important';

  @override
  String get urgent => 'Urgent';

  @override
  String get assignee => 'Assigned to';

  @override
  String get goal => 'Goal';

  @override
  String get noGoal => 'No goal';

  @override
  String get noTasks => 'No tasks — enjoy the calm';

  @override
  String get listTab => 'List';

  @override
  String get matrixTab => 'Matrix';

  @override
  String get completedTab => 'Done';

  @override
  String get swipeComplete => 'Complete';

  @override
  String get swipeTomorrow => 'Tomorrow';

  @override
  String get taskCompleted => 'Task completed';

  @override
  String get taskMovedTomorrow => 'Moved to tomorrow';

  @override
  String get autoSchedule => 'Auto-schedule';

  @override
  String get autoScheduleTitle => 'Suggested plan';

  @override
  String get autoScheduleBody =>
      'Pending tasks placed into your free time by priority and deadline.';

  @override
  String get autoScheduleEmpty => 'Nothing to schedule right now';

  @override
  String unplacedTasks(Object count) {
    return '$count task(s) did not fit before their deadline';
  }

  @override
  String get planApplied => 'Plan added to your timeline';

  @override
  String get unschedule => 'Remove from timeline';

  @override
  String get qDoNow => 'Do now';

  @override
  String get qDoNowSub => 'Urgent & important';

  @override
  String get qSchedule => 'Schedule';

  @override
  String get qScheduleSub => 'Important, not urgent';

  @override
  String get qDelegate => 'Delegate';

  @override
  String get qDelegateSub => 'Urgent, not important';

  @override
  String get qEliminate => 'Eliminate';

  @override
  String get qEliminateSub => 'Neither';

  @override
  String get focusTimer => 'Focus timer';

  @override
  String get focusSession => 'Focus';

  @override
  String get shortBreak => 'Break';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get reset => 'Reset';

  @override
  String sessionsToday(Object count) {
    return '$count focus sessions today';
  }

  @override
  String get focusDone => 'Focus session complete — take a break!';

  @override
  String focusOn(Object title) {
    return 'Working on: $title';
  }

  @override
  String get newGoal => 'New goal';

  @override
  String get goalTitle => 'What do you want to achieve?';

  @override
  String get description => 'Description';

  @override
  String get targetDate => 'Target date';

  @override
  String get milestones => 'Milestones';

  @override
  String get addMilestone => 'Add milestone';

  @override
  String get milestoneTitle => 'Milestone';

  @override
  String progressPercent(Object percent) {
    return '$percent% complete';
  }

  @override
  String get noGoals => 'Set your first goal and break it into steps';

  @override
  String get scheduleNextStep => 'Schedule next step';

  @override
  String nextStepScheduled(Object time) {
    return 'Next step scheduled for $time';
  }

  @override
  String get linkedTasks => 'Linked tasks';

  @override
  String get yearGoalsHeading => 'Goals I want to reach this year';

  @override
  String get yearPlanner => 'Year planner';

  @override
  String get projects => 'Projects & goals';

  @override
  String get habits => 'Habits';

  @override
  String get newHabit => 'New habit';

  @override
  String get habitName => 'Habit name';

  @override
  String get dailyTarget => 'Times per day';

  @override
  String streakDays(Object count) {
    return '$count-day streak';
  }

  @override
  String get habitsToday => 'Today’s habits';

  @override
  String get insightsTitle => 'Time analytics';

  @override
  String get plannedVsCompleted => 'Planned vs completed tasks · last 7 days';

  @override
  String get planned => 'Planned';

  @override
  String get completed => 'Completed';

  @override
  String get timeByCategory => 'Time by category · this week';

  @override
  String get goalProgress => 'Goal progress';

  @override
  String get habitCompletion => 'Habit completion · last 7 days';

  @override
  String get completionRate => 'Completion rate';

  @override
  String get scheduledHours => 'Scheduled';

  @override
  String get focusSessionsStat => 'Focus sessions';

  @override
  String get showTable => 'Show as table';

  @override
  String get showChart => 'Show as chart';

  @override
  String get day => 'Day';

  @override
  String get hours => 'Hours';

  @override
  String leaveBy(Object time) {
    return 'Leave by $time';
  }

  @override
  String travelMinutes(Object minutes) {
    return '$minutes min travel';
  }

  @override
  String weatherDelay(Object minutes) {
    return '+$minutes min for weather';
  }

  @override
  String get timeToLeave => 'Time to leave';

  @override
  String timeToLeaveBody(Object title, Object minutes) {
    return 'Leave now for $title — about $minutes min on the way.';
  }

  @override
  String get wxClear => 'Clear';

  @override
  String get wxCloudy => 'Cloudy';

  @override
  String get wxFog => 'Fog';

  @override
  String get wxDrizzle => 'Drizzle';

  @override
  String get wxRain => 'Rain';

  @override
  String get wxSnow => 'Snow';

  @override
  String get wxStorm => 'Storm';

  @override
  String get prayerTimes => 'Prayer times';

  @override
  String get fajr => 'Fajr';

  @override
  String get sunrise => 'Sunrise';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get asr => 'Asr';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String nextPrayer(Object name, Object time) {
    return 'Next: $name at $time';
  }

  @override
  String get calculationMethod => 'Calculation method';

  @override
  String get asrHanafi => 'Hanafi Asr';

  @override
  String get adhanReminders => 'Adhan reminders';

  @override
  String qibla(Object degrees) {
    return 'Qibla $degrees° from north';
  }

  @override
  String get hijriCalendar => 'Hijri calendar';

  @override
  String get showHijri => 'Show Hijri dates';

  @override
  String get holidays => 'Holidays';

  @override
  String get holNewYear => 'New Year';

  @override
  String get holWomensDay => 'International Women’s Day';

  @override
  String get holNowruz => 'Nowruz';

  @override
  String get holLabourDay => 'Labour Day';

  @override
  String get holTrSovereignty => 'National Sovereignty and Children’s Day';

  @override
  String get holTrYouth => 'Youth and Sports Day';

  @override
  String get holTrDemocracy => 'Democracy and National Unity Day';

  @override
  String get holTrVictory => 'Victory Day';

  @override
  String get holTrRepublic => 'Republic Day';

  @override
  String get holIslamicNewYear => 'Islamic New Year';

  @override
  String get holAshura => 'Ashura';

  @override
  String get holMawlid => 'Mawlid';

  @override
  String get holRamadanStart => 'Ramadan begins';

  @override
  String get holLaylatAlQadr => 'Laylat al-Qadr';

  @override
  String get holEidAlFitr => 'Eid al-Fitr';

  @override
  String get holArafah => 'Day of Arafah';

  @override
  String get holEidAlAdha => 'Eid al-Adha';

  @override
  String get sharedCalendars => 'Shared calendars';

  @override
  String get newSharedCalendar => 'New shared calendar';

  @override
  String get calFamily => 'Family';

  @override
  String get calClassroom => 'Classroom';

  @override
  String get calDepartment => 'Department';

  @override
  String get members => 'Members';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleEditor => 'Can edit';

  @override
  String get roleViewer => 'View only';

  @override
  String get invite => 'Invite';

  @override
  String get inviteHint => 'Name or email';

  @override
  String get syncNow => 'Sync now';

  @override
  String lastSynced(Object time) {
    return 'Last synced $time';
  }

  @override
  String get neverSynced => 'Not synced yet';

  @override
  String syncUpdates(Object count) {
    return '$count update(s) from shared calendars';
  }

  @override
  String get syncUpToDate => 'Everything is up to date';

  @override
  String get cloudNotConfigured =>
      'Demo sync (on-device). Connect Supabase or Firebase to share across devices.';

  @override
  String get integrations => 'Integrations';

  @override
  String get deviceCalendar => 'Device calendars';

  @override
  String get deviceCalendarDesc =>
      'Two-way sync with Google, iCloud and Outlook calendars on this phone';

  @override
  String get importEvents => 'Import events';

  @override
  String get exportEvents => 'Export events';

  @override
  String get importBirthdays => 'Import birthdays from contacts';

  @override
  String birthdayOf(Object name) {
    return '$name’s birthday';
  }

  @override
  String get shareIcs => 'Share as .ics file';

  @override
  String get emailAgenda => 'Email today’s agenda';

  @override
  String importedCount(Object count) {
    return 'Imported $count item(s)';
  }

  @override
  String exportedCount(Object count) {
    return 'Exported $count event(s)';
  }

  @override
  String get permissionDenied => 'Permission was not granted';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'Device language';

  @override
  String get theme => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'OLED dark';

  @override
  String get myRole => 'My workspace';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleEmployee => 'Employee';

  @override
  String get roleTeacher => 'Teacher';

  @override
  String get roleStudent => 'Student';

  @override
  String get roleManagerDesc =>
      'Milestones, delegation, team calendars, conflicts';

  @override
  String get roleEmployeeDesc => 'Priorities, focus timer, deadlines, commute';

  @override
  String get roleTeacherDesc =>
      'Timetable, lesson prep, exams & grading, parents';

  @override
  String get roleStudentDesc => 'Courses, assignment countdowns, study streaks';

  @override
  String get homeLocation => 'Home location';

  @override
  String get workHours => 'Planning hours';

  @override
  String get notifications => 'Notifications';

  @override
  String get enableNotifications => 'Enable reminders & alarms';

  @override
  String get testNotification => 'Send a test reminder';

  @override
  String get snooze => 'Snooze 10 min';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get resetDemo => 'Reload sample data';

  @override
  String get about => 'About';

  @override
  String get welcome => 'Welcome to Serhil Calendar';

  @override
  String get welcomeBody =>
      'Plan your goals, organise your time and get things done — in Uyghur, English or Turkish.';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get chooseRole => 'Who are you planning for?';

  @override
  String get getStarted => 'Get started';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get nextUp => 'Next up';

  @override
  String get todayAgenda => 'Today’s agenda';

  @override
  String get teamMilestones => 'Project milestones';

  @override
  String get delegated => 'Delegated tasks';

  @override
  String conflictsToday(Object count) {
    return '$count schedule conflict(s) today';
  }

  @override
  String get resolve => 'Resolve';

  @override
  String conflictResolved(Object title, Object time) {
    return 'Moved “$title” to $time';
  }

  @override
  String get teamLoad => 'Team workload';

  @override
  String get topPriorities => 'Most important today';

  @override
  String get startFocus => 'Start focus';

  @override
  String get classesToday => 'Classes today';

  @override
  String get noClassesToday => 'No classes today';

  @override
  String get lessonPrep => 'Lesson prep';

  @override
  String get examsGrading => 'Exams & grading';

  @override
  String get classAnnouncements => 'Class & parent calendar';

  @override
  String get countdowns => 'Deadlines & exams';

  @override
  String get studyStreak => 'Study streak';

  @override
  String inDays(Object count) {
    return 'in $count d';
  }

  @override
  String get commute => 'Commute';

  @override
  String get dailyPlanner => 'Daily planner';

  @override
  String get todaysProgress => 'Today\'s progress';

  @override
  String get dayProgress => 'Progress';

  @override
  String progressDoneOf(Object done, Object total) {
    return '$done of $total done';
  }

  @override
  String get dailyVerse => 'Verse & dua of the day';

  @override
  String get anotherVerse => 'Show another';

  @override
  String get dailyInsight => 'Daily wisdom & knowledge';

  @override
  String get insightVerse => 'Verse & dua';

  @override
  String get insightMath => 'Math';

  @override
  String get insightScience => 'Science';

  @override
  String get insightEnglish => 'English';

  @override
  String get wordSynonyms => 'Synonyms';

  @override
  String get wordAntonyms => 'Antonyms';

  @override
  String get wordExample => 'Example';

  @override
  String get posNoun => 'noun';

  @override
  String get posVerb => 'verb';

  @override
  String get posAdj => 'adjective';

  @override
  String get posAdv => 'adverb';

  @override
  String get installApp => 'Install the app';

  @override
  String get installAppBody =>
      'Add Serhil Calendar to your home screen or desktop. It opens in its own window, like a normal app.';

  @override
  String get installNow => 'Install';

  @override
  String get installDone =>
      'The app is installed. You can open it from your home screen.';

  @override
  String get installIosStep1 =>
      'In Safari, tap the Share button (the square with an arrow).';

  @override
  String get installIosStep2 => 'Choose “Add to Home Screen”.';

  @override
  String get installIosStep3 =>
      'Tap “Add”. The Serhil Calendar icon appears on your home screen.';

  @override
  String get installManual =>
      'Open your browser menu (⋮ or ⋯) and choose “Install app” or “Add to Home screen”.';

  @override
  String get downloadApk => 'Download for Android (APK)';

  @override
  String get downloadApkHint =>
      'After downloading, open the file. If Android asks, allow installing apps from this source.';

  @override
  String priorityHint(Object n) {
    return '$n. most important thing…';
  }

  @override
  String get addLine => 'Add line';

  @override
  String get removeLine => 'Remove line';

  @override
  String get gratitude => 'Gratitude';

  @override
  String get gratitudeHint => 'Something I am grateful for today…';

  @override
  String get dontForget => 'Don\'t forget';

  @override
  String get notesHint => 'Reminders and free notes…';

  @override
  String get learningSummary => 'What I learned today';

  @override
  String get learningHint => 'Key points, new words, a short summary…';

  @override
  String get water => 'Water';

  @override
  String glasses(Object count, Object target) {
    return '$count / $target glasses';
  }

  @override
  String get waterHint =>
      'Tap the bottle to add a glass, long-press to remove one';

  @override
  String get waterGoalReached => 'Water goal reached!';

  @override
  String get allPrioritiesDone => 'All priorities done — well done!';

  @override
  String get dailyMotto => 'Small daily steps lead to big changes';

  @override
  String get showDailyVerse => 'Daily knowledge card';

  @override
  String get showDailyVerseBody =>
      'Every day a verse or dua, a math formula, a science fact and an English word';

  @override
  String get openPlanner => 'Open planner';

  @override
  String focusMinutesPreset(Object minutes) {
    return '$minutes min';
  }

  @override
  String focusCelebrate(Object minutes) {
    return '$minutes-minute focus complete!';
  }

  @override
  String get backup => 'Backup';

  @override
  String get exportBackup => 'Export backup (JSON)';

  @override
  String get importBackup => 'Import backup';

  @override
  String backupImported(Object count) {
    return '$count items restored';
  }

  @override
  String get backupInvalid => 'This file is not a Serhil Calendar backup';

  @override
  String get account => 'Account & sync';

  @override
  String get accountIntro =>
      'Sign in to sync your phone, tablet and the web, and to share calendars. Without an account everything stays on this device.';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Password';

  @override
  String get yourName => 'Your name';

  @override
  String get serverAddress => 'Server address';

  @override
  String get signOut => 'Sign out';

  @override
  String signedInAs(Object email) {
    return 'Signed in as $email';
  }

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountBody =>
      'This permanently deletes your account and its synced data on the server. Data on this device is kept.';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get passwordRule => 'At least 8 characters';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get errInvalidCredentials => 'Wrong e-mail or password';

  @override
  String get errEmailTaken => 'An account with this e-mail already exists';

  @override
  String get errWeakPassword => 'Password must be at least 8 characters';

  @override
  String get errInvalidEmail => 'Please enter a valid e-mail';

  @override
  String get errRegistrationClosed => 'New sign-ups are closed on this server';

  @override
  String get errTooMany => 'Too many attempts — try again in a minute';

  @override
  String get errNetwork =>
      'Cannot reach the server. Check the address and your connection.';

  @override
  String get existingDataTitle => 'This account already has data';

  @override
  String get existingDataBody =>
      'What should happen to the data on this device?';

  @override
  String get useAccountData => 'Use account data (replace this device)';

  @override
  String get mergeData => 'Merge both';

  @override
  String get syncOffline => 'Offline — changes will sync later';

  @override
  String get sessionExpired => 'Session expired — please sign in again';

  @override
  String get signInToShare =>
      'Sign in to share calendars and sync your devices';

  @override
  String get privacyNote =>
      'Your data is stored on your own server and is never sold or shared.';

  @override
  String get inviteByEmailHint =>
      'Members see this calendar after signing in with this e-mail';

  @override
  String get startWithSamples => 'Start with sample data';

  @override
  String get startWithSamplesBody =>
      'A ready-made week to explore. You can clear it later in Settings.';

  @override
  String get clearAllData => 'Delete all my data';

  @override
  String get clearAllDataBody =>
      'Deletes every event, task, goal, habit and journal entry on this device and, if you are signed in, on your other devices too.';
}
