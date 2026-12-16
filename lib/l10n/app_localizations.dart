import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_ug.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('tr'),
    Locale('ug'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Serhil Calendar'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Smart calendar, goals & tasks'**
  String get appTagline;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get navGoals;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitled;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @allDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get allDay;

  /// No description provided for @noEvents.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled'**
  String get noEvents;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(Object minutes);

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String hoursShort(Object hours);

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} days left'**
  String daysLeft(Object count);

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(Object date);

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @dragHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press and drag to reschedule'**
  String get dragHint;

  /// No description provided for @movedTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to {time}'**
  String movedTo(Object time);

  /// No description provided for @quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAdd;

  /// No description provided for @quickAddHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Doctor tomorrow at 3 PM'**
  String get quickAddHint;

  /// No description provided for @voiceListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get voiceListening;

  /// No description provided for @voiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input is not available on this device'**
  String get voiceUnavailable;

  /// No description provided for @voiceTip.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic and speak'**
  String get voiceTip;

  /// No description provided for @parsedWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get parsedWhen;

  /// No description provided for @parsedNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date — will be added as a task'**
  String get parsedNoDate;

  /// No description provided for @createEvent.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get createEvent;

  /// No description provided for @createTask.
  ///
  /// In en, this message translates to:
  /// **'Add as task'**
  String get createTask;

  /// No description provided for @eventAdded.
  ///
  /// In en, this message translates to:
  /// **'Added “{title}”'**
  String eventAdded(Object title);

  /// No description provided for @viewDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get viewDay;

  /// No description provided for @viewWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get viewWeek;

  /// No description provided for @viewTimetable.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get viewTimetable;

  /// No description provided for @viewMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get viewMonth;

  /// No description provided for @viewAgenda.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get viewAgenda;

  /// No description provided for @viewYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get viewYear;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period {number}'**
  String period(Object number);

  /// No description provided for @addClass.
  ///
  /// In en, this message translates to:
  /// **'Add class'**
  String get addClass;

  /// No description provided for @weekNumber.
  ///
  /// In en, this message translates to:
  /// **'Week {number}'**
  String weekNumber(Object number);

  /// No description provided for @newEvent.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get newEvent;

  /// No description provided for @editEvent.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get editEvent;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @starts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get starts;

  /// No description provided for @ends.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get ends;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @eventType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get eventType;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @alarmSound.
  ///
  /// In en, this message translates to:
  /// **'Alarm sound'**
  String get alarmSound;

  /// No description provided for @persistentAlarm.
  ///
  /// In en, this message translates to:
  /// **'Persistent alarm'**
  String get persistentAlarm;

  /// No description provided for @persistentAlarmHint.
  ///
  /// In en, this message translates to:
  /// **'Keeps ringing until you dismiss or snooze it'**
  String get persistentAlarmHint;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useCurrentLocation;

  /// No description provided for @travelBy.
  ///
  /// In en, this message translates to:
  /// **'Travel by'**
  String get travelBy;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @personalCalendar.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get personalCalendar;

  /// No description provided for @catWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get catWork;

  /// No description provided for @catStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get catStudy;

  /// No description provided for @catFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get catFamily;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get catRest;

  /// No description provided for @catPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get catPersonal;

  /// No description provided for @kindGeneral.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get kindGeneral;

  /// No description provided for @kindMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get kindMeeting;

  /// No description provided for @kindMedication.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get kindMedication;

  /// No description provided for @kindBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get kindBirthday;

  /// No description provided for @kindBill.
  ///
  /// In en, this message translates to:
  /// **'Bill / payment'**
  String get kindBill;

  /// No description provided for @kindClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get kindClass;

  /// No description provided for @kindExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get kindExam;

  /// No description provided for @kindPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get kindPrayer;

  /// No description provided for @repeatNone.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get repeatNone;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get repeatDaily;

  /// No description provided for @repeatWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Every weekday (Mon–Fri)'**
  String get repeatWeekdays;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get repeatWeekly;

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get repeatMonthly;

  /// No description provided for @repeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get repeatYearly;

  /// No description provided for @minutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before'**
  String minutesBefore(Object minutes);

  /// No description provided for @atStart.
  ///
  /// In en, this message translates to:
  /// **'At start'**
  String get atStart;

  /// No description provided for @hourBefore.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get hourBefore;

  /// No description provided for @dayBefore.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get dayBefore;

  /// No description provided for @soundSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get soundSystem;

  /// No description provided for @soundChime.
  ///
  /// In en, this message translates to:
  /// **'Chime'**
  String get soundChime;

  /// No description provided for @soundBell.
  ///
  /// In en, this message translates to:
  /// **'Bell'**
  String get soundBell;

  /// No description provided for @soundAlarm.
  ///
  /// In en, this message translates to:
  /// **'Alarm'**
  String get soundAlarm;

  /// No description provided for @soundAdhan.
  ///
  /// In en, this message translates to:
  /// **'Adhan'**
  String get soundAdhan;

  /// No description provided for @travelDriving.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get travelDriving;

  /// No description provided for @travelTransit.
  ///
  /// In en, this message translates to:
  /// **'Transit'**
  String get travelTransit;

  /// No description provided for @travelWalking.
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get travelWalking;

  /// No description provided for @travelCycling.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get travelCycling;

  /// No description provided for @conflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule conflict'**
  String get conflictTitle;

  /// No description provided for @conflictBody.
  ///
  /// In en, this message translates to:
  /// **'This overlaps with: {titles}'**
  String conflictBody(Object titles);

  /// No description provided for @saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnyway;

  /// No description provided for @findFreeSlot.
  ///
  /// In en, this message translates to:
  /// **'Find a free slot'**
  String get findFreeSlot;

  /// No description provided for @noFreeSlot.
  ///
  /// In en, this message translates to:
  /// **'No free slot found this week'**
  String get noFreeSlot;

  /// No description provided for @editRecurringTitle.
  ///
  /// In en, this message translates to:
  /// **'Change recurring event'**
  String get editRecurringTitle;

  /// No description provided for @thisEventOnly.
  ///
  /// In en, this message translates to:
  /// **'This event only'**
  String get thisEventOnly;

  /// No description provided for @allEvents.
  ///
  /// In en, this message translates to:
  /// **'All events in the series'**
  String get allEvents;

  /// No description provided for @readOnlyCalendar.
  ///
  /// In en, this message translates to:
  /// **'You can only view this calendar'**
  String get readOnlyCalendar;

  /// No description provided for @newTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get newTask;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get editTask;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @noDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get noDueDate;

  /// No description provided for @estimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated time'**
  String get estimate;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get priorityCritical;

  /// No description provided for @important.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get important;

  /// No description provided for @urgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get urgent;

  /// No description provided for @assignee.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get assignee;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @noGoal.
  ///
  /// In en, this message translates to:
  /// **'No goal'**
  String get noGoal;

  /// No description provided for @noTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks — enjoy the calm'**
  String get noTasks;

  /// No description provided for @listTab.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get listTab;

  /// No description provided for @matrixTab.
  ///
  /// In en, this message translates to:
  /// **'Matrix'**
  String get matrixTab;

  /// No description provided for @completedTab.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get completedTab;

  /// No description provided for @swipeComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get swipeComplete;

  /// No description provided for @swipeTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get swipeTomorrow;

  /// No description provided for @taskCompleted.
  ///
  /// In en, this message translates to:
  /// **'Task completed'**
  String get taskCompleted;

  /// No description provided for @taskMovedTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Moved to tomorrow'**
  String get taskMovedTomorrow;

  /// No description provided for @autoSchedule.
  ///
  /// In en, this message translates to:
  /// **'Auto-schedule'**
  String get autoSchedule;

  /// No description provided for @autoScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested plan'**
  String get autoScheduleTitle;

  /// No description provided for @autoScheduleBody.
  ///
  /// In en, this message translates to:
  /// **'Pending tasks placed into your free time by priority and deadline.'**
  String get autoScheduleBody;

  /// No description provided for @autoScheduleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to schedule right now'**
  String get autoScheduleEmpty;

  /// No description provided for @unplacedTasks.
  ///
  /// In en, this message translates to:
  /// **'{count} task(s) did not fit before their deadline'**
  String unplacedTasks(Object count);

  /// No description provided for @planApplied.
  ///
  /// In en, this message translates to:
  /// **'Plan added to your timeline'**
  String get planApplied;

  /// No description provided for @unschedule.
  ///
  /// In en, this message translates to:
  /// **'Remove from timeline'**
  String get unschedule;

  /// No description provided for @qDoNow.
  ///
  /// In en, this message translates to:
  /// **'Do now'**
  String get qDoNow;

  /// No description provided for @qDoNowSub.
  ///
  /// In en, this message translates to:
  /// **'Urgent & important'**
  String get qDoNowSub;

  /// No description provided for @qSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get qSchedule;

  /// No description provided for @qScheduleSub.
  ///
  /// In en, this message translates to:
  /// **'Important, not urgent'**
  String get qScheduleSub;

  /// No description provided for @qDelegate.
  ///
  /// In en, this message translates to:
  /// **'Delegate'**
  String get qDelegate;

  /// No description provided for @qDelegateSub.
  ///
  /// In en, this message translates to:
  /// **'Urgent, not important'**
  String get qDelegateSub;

  /// No description provided for @qEliminate.
  ///
  /// In en, this message translates to:
  /// **'Eliminate'**
  String get qEliminate;

  /// No description provided for @qEliminateSub.
  ///
  /// In en, this message translates to:
  /// **'Neither'**
  String get qEliminateSub;

  /// No description provided for @focusTimer.
  ///
  /// In en, this message translates to:
  /// **'Focus timer'**
  String get focusTimer;

  /// No description provided for @focusSession.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focusSession;

  /// No description provided for @shortBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get shortBreak;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @sessionsToday.
  ///
  /// In en, this message translates to:
  /// **'{count} focus sessions today'**
  String sessionsToday(Object count);

  /// No description provided for @focusDone.
  ///
  /// In en, this message translates to:
  /// **'Focus session complete — take a break!'**
  String get focusDone;

  /// No description provided for @focusOn.
  ///
  /// In en, this message translates to:
  /// **'Working on: {title}'**
  String focusOn(Object title);

  /// No description provided for @newGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get newGoal;

  /// No description provided for @goalTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want to achieve?'**
  String get goalTitle;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @targetDate.
  ///
  /// In en, this message translates to:
  /// **'Target date'**
  String get targetDate;

  /// No description provided for @milestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get milestones;

  /// No description provided for @addMilestone.
  ///
  /// In en, this message translates to:
  /// **'Add milestone'**
  String get addMilestone;

  /// No description provided for @milestoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get milestoneTitle;

  /// No description provided for @progressPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String progressPercent(Object percent);

  /// No description provided for @noGoals.
  ///
  /// In en, this message translates to:
  /// **'Set your first goal and break it into steps'**
  String get noGoals;

  /// No description provided for @scheduleNextStep.
  ///
  /// In en, this message translates to:
  /// **'Schedule next step'**
  String get scheduleNextStep;

  /// No description provided for @nextStepScheduled.
  ///
  /// In en, this message translates to:
  /// **'Next step scheduled for {time}'**
  String nextStepScheduled(Object time);

  /// No description provided for @linkedTasks.
  ///
  /// In en, this message translates to:
  /// **'Linked tasks'**
  String get linkedTasks;

  /// No description provided for @yearGoalsHeading.
  ///
  /// In en, this message translates to:
  /// **'Goals I want to reach this year'**
  String get yearGoalsHeading;

  /// No description provided for @yearPlanner.
  ///
  /// In en, this message translates to:
  /// **'Year planner'**
  String get yearPlanner;

  /// No description provided for @projects.
  ///
  /// In en, this message translates to:
  /// **'Projects & goals'**
  String get projects;

  /// No description provided for @habits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habits;

  /// No description provided for @newHabit.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get newHabit;

  /// No description provided for @habitName.
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get habitName;

  /// No description provided for @dailyTarget.
  ///
  /// In en, this message translates to:
  /// **'Times per day'**
  String get dailyTarget;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count}-day streak'**
  String streakDays(Object count);

  /// No description provided for @habitsToday.
  ///
  /// In en, this message translates to:
  /// **'Today’s habits'**
  String get habitsToday;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Time analytics'**
  String get insightsTitle;

  /// No description provided for @plannedVsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Planned vs completed tasks · last 7 days'**
  String get plannedVsCompleted;

  /// No description provided for @planned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get planned;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @timeByCategory.
  ///
  /// In en, this message translates to:
  /// **'Time by category · this week'**
  String get timeByCategory;

  /// No description provided for @goalProgress.
  ///
  /// In en, this message translates to:
  /// **'Goal progress'**
  String get goalProgress;

  /// No description provided for @habitCompletion.
  ///
  /// In en, this message translates to:
  /// **'Habit completion · last 7 days'**
  String get habitCompletion;

  /// No description provided for @completionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion rate'**
  String get completionRate;

  /// No description provided for @scheduledHours.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get scheduledHours;

  /// No description provided for @focusSessionsStat.
  ///
  /// In en, this message translates to:
  /// **'Focus sessions'**
  String get focusSessionsStat;

  /// No description provided for @showTable.
  ///
  /// In en, this message translates to:
  /// **'Show as table'**
  String get showTable;

  /// No description provided for @showChart.
  ///
  /// In en, this message translates to:
  /// **'Show as chart'**
  String get showChart;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hours;

  /// No description provided for @leaveBy.
  ///
  /// In en, this message translates to:
  /// **'Leave by {time}'**
  String leaveBy(Object time);

  /// No description provided for @travelMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min travel'**
  String travelMinutes(Object minutes);

  /// No description provided for @weatherDelay.
  ///
  /// In en, this message translates to:
  /// **'+{minutes} min for weather'**
  String weatherDelay(Object minutes);

  /// No description provided for @timeToLeave.
  ///
  /// In en, this message translates to:
  /// **'Time to leave'**
  String get timeToLeave;

  /// No description provided for @timeToLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Leave now for {title} — about {minutes} min on the way.'**
  String timeToLeaveBody(Object title, Object minutes);

  /// No description provided for @wxClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get wxClear;

  /// No description provided for @wxCloudy.
  ///
  /// In en, this message translates to:
  /// **'Cloudy'**
  String get wxCloudy;

  /// No description provided for @wxFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get wxFog;

  /// No description provided for @wxDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get wxDrizzle;

  /// No description provided for @wxRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get wxRain;

  /// No description provided for @wxSnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get wxSnow;

  /// No description provided for @wxStorm.
  ///
  /// In en, this message translates to:
  /// **'Storm'**
  String get wxStorm;

  /// No description provided for @prayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get prayerTimes;

  /// No description provided for @fajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get fajr;

  /// No description provided for @sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// No description provided for @dhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get dhuhr;

  /// No description provided for @asr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get asr;

  /// No description provided for @maghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get maghrib;

  /// No description provided for @isha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get isha;

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next: {name} at {time}'**
  String nextPrayer(Object name, Object time);

  /// No description provided for @calculationMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get calculationMethod;

  /// No description provided for @asrHanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi Asr'**
  String get asrHanafi;

  /// No description provided for @adhanReminders.
  ///
  /// In en, this message translates to:
  /// **'Adhan reminders'**
  String get adhanReminders;

  /// No description provided for @qibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla {degrees}° from north'**
  String qibla(Object degrees);

  /// No description provided for @hijriCalendar.
  ///
  /// In en, this message translates to:
  /// **'Hijri calendar'**
  String get hijriCalendar;

  /// No description provided for @showHijri.
  ///
  /// In en, this message translates to:
  /// **'Show Hijri dates'**
  String get showHijri;

  /// No description provided for @holidays.
  ///
  /// In en, this message translates to:
  /// **'Holidays'**
  String get holidays;

  /// No description provided for @holNewYear.
  ///
  /// In en, this message translates to:
  /// **'New Year'**
  String get holNewYear;

  /// No description provided for @holWomensDay.
  ///
  /// In en, this message translates to:
  /// **'International Women’s Day'**
  String get holWomensDay;

  /// No description provided for @holNowruz.
  ///
  /// In en, this message translates to:
  /// **'Nowruz'**
  String get holNowruz;

  /// No description provided for @holLabourDay.
  ///
  /// In en, this message translates to:
  /// **'Labour Day'**
  String get holLabourDay;

  /// No description provided for @holTrSovereignty.
  ///
  /// In en, this message translates to:
  /// **'National Sovereignty and Children’s Day'**
  String get holTrSovereignty;

  /// No description provided for @holTrYouth.
  ///
  /// In en, this message translates to:
  /// **'Youth and Sports Day'**
  String get holTrYouth;

  /// No description provided for @holTrDemocracy.
  ///
  /// In en, this message translates to:
  /// **'Democracy and National Unity Day'**
  String get holTrDemocracy;

  /// No description provided for @holTrVictory.
  ///
  /// In en, this message translates to:
  /// **'Victory Day'**
  String get holTrVictory;

  /// No description provided for @holTrRepublic.
  ///
  /// In en, this message translates to:
  /// **'Republic Day'**
  String get holTrRepublic;

  /// No description provided for @holIslamicNewYear.
  ///
  /// In en, this message translates to:
  /// **'Islamic New Year'**
  String get holIslamicNewYear;

  /// No description provided for @holAshura.
  ///
  /// In en, this message translates to:
  /// **'Ashura'**
  String get holAshura;

  /// No description provided for @holMawlid.
  ///
  /// In en, this message translates to:
  /// **'Mawlid'**
  String get holMawlid;

  /// No description provided for @holRamadanStart.
  ///
  /// In en, this message translates to:
  /// **'Ramadan begins'**
  String get holRamadanStart;

  /// No description provided for @holLaylatAlQadr.
  ///
  /// In en, this message translates to:
  /// **'Laylat al-Qadr'**
  String get holLaylatAlQadr;

  /// No description provided for @holEidAlFitr.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr'**
  String get holEidAlFitr;

  /// No description provided for @holArafah.
  ///
  /// In en, this message translates to:
  /// **'Day of Arafah'**
  String get holArafah;

  /// No description provided for @holEidAlAdha.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha'**
  String get holEidAlAdha;

  /// No description provided for @sharedCalendars.
  ///
  /// In en, this message translates to:
  /// **'Shared calendars'**
  String get sharedCalendars;

  /// No description provided for @newSharedCalendar.
  ///
  /// In en, this message translates to:
  /// **'New shared calendar'**
  String get newSharedCalendar;

  /// No description provided for @calFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get calFamily;

  /// No description provided for @calClassroom.
  ///
  /// In en, this message translates to:
  /// **'Classroom'**
  String get calClassroom;

  /// No description provided for @calDepartment.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get calDepartment;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleEditor.
  ///
  /// In en, this message translates to:
  /// **'Can edit'**
  String get roleEditor;

  /// No description provided for @roleViewer.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get roleViewer;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get invite;

  /// No description provided for @inviteHint.
  ///
  /// In en, this message translates to:
  /// **'Name or email'**
  String get inviteHint;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @lastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String lastSynced(Object time);

  /// No description provided for @neverSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get neverSynced;

  /// No description provided for @syncUpdates.
  ///
  /// In en, this message translates to:
  /// **'{count} update(s) from shared calendars'**
  String syncUpdates(Object count);

  /// No description provided for @syncUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Everything is up to date'**
  String get syncUpToDate;

  /// No description provided for @cloudNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Demo sync (on-device). Connect Supabase or Firebase to share across devices.'**
  String get cloudNotConfigured;

  /// No description provided for @integrations.
  ///
  /// In en, this message translates to:
  /// **'Integrations'**
  String get integrations;

  /// No description provided for @deviceCalendar.
  ///
  /// In en, this message translates to:
  /// **'Device calendars'**
  String get deviceCalendar;

  /// No description provided for @deviceCalendarDesc.
  ///
  /// In en, this message translates to:
  /// **'Two-way sync with Google, iCloud and Outlook calendars on this phone'**
  String get deviceCalendarDesc;

  /// No description provided for @importEvents.
  ///
  /// In en, this message translates to:
  /// **'Import events'**
  String get importEvents;

  /// No description provided for @exportEvents.
  ///
  /// In en, this message translates to:
  /// **'Export events'**
  String get exportEvents;

  /// No description provided for @importBirthdays.
  ///
  /// In en, this message translates to:
  /// **'Import birthdays from contacts'**
  String get importBirthdays;

  /// No description provided for @birthdayOf.
  ///
  /// In en, this message translates to:
  /// **'{name}’s birthday'**
  String birthdayOf(Object name);

  /// No description provided for @shareIcs.
  ///
  /// In en, this message translates to:
  /// **'Share as .ics file'**
  String get shareIcs;

  /// No description provided for @emailAgenda.
  ///
  /// In en, this message translates to:
  /// **'Email today’s agenda'**
  String get emailAgenda;

  /// No description provided for @importedCount.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} item(s)'**
  String importedCount(Object count);

  /// No description provided for @exportedCount.
  ///
  /// In en, this message translates to:
  /// **'Exported {count} event(s)'**
  String exportedCount(Object count);

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission was not granted'**
  String get permissionDenied;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get systemLanguage;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'OLED dark'**
  String get themeDark;

  /// No description provided for @myRole.
  ///
  /// In en, this message translates to:
  /// **'My workspace'**
  String get myRole;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get roleEmployee;

  /// No description provided for @roleTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get roleTeacher;

  /// No description provided for @roleStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get roleStudent;

  /// No description provided for @roleManagerDesc.
  ///
  /// In en, this message translates to:
  /// **'Milestones, delegation, team calendars, conflicts'**
  String get roleManagerDesc;

  /// No description provided for @roleEmployeeDesc.
  ///
  /// In en, this message translates to:
  /// **'Priorities, focus timer, deadlines, commute'**
  String get roleEmployeeDesc;

  /// No description provided for @roleTeacherDesc.
  ///
  /// In en, this message translates to:
  /// **'Timetable, lesson prep, exams & grading, parents'**
  String get roleTeacherDesc;

  /// No description provided for @roleStudentDesc.
  ///
  /// In en, this message translates to:
  /// **'Courses, assignment countdowns, study streaks'**
  String get roleStudentDesc;

  /// No description provided for @homeLocation.
  ///
  /// In en, this message translates to:
  /// **'Home location'**
  String get homeLocation;

  /// No description provided for @workHours.
  ///
  /// In en, this message translates to:
  /// **'Planning hours'**
  String get workHours;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable reminders & alarms'**
  String get enableNotifications;

  /// No description provided for @testNotification.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder'**
  String get testNotification;

  /// No description provided for @snooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze 10 min'**
  String get snooze;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @resetDemo.
  ///
  /// In en, this message translates to:
  /// **'Reload sample data'**
  String get resetDemo;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Serhil Calendar'**
  String get welcome;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Plan your goals, organise your time and get things done — in Uyghur, English or Turkish.'**
  String get welcomeBody;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @chooseRole.
  ///
  /// In en, this message translates to:
  /// **'Who are you planning for?'**
  String get chooseRole;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @nextUp.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get nextUp;

  /// No description provided for @todayAgenda.
  ///
  /// In en, this message translates to:
  /// **'Today’s agenda'**
  String get todayAgenda;

  /// No description provided for @teamMilestones.
  ///
  /// In en, this message translates to:
  /// **'Project milestones'**
  String get teamMilestones;

  /// No description provided for @delegated.
  ///
  /// In en, this message translates to:
  /// **'Delegated tasks'**
  String get delegated;

  /// No description provided for @conflictsToday.
  ///
  /// In en, this message translates to:
  /// **'{count} schedule conflict(s) today'**
  String conflictsToday(Object count);

  /// No description provided for @resolve.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get resolve;

  /// No description provided for @conflictResolved.
  ///
  /// In en, this message translates to:
  /// **'Moved “{title}” to {time}'**
  String conflictResolved(Object title, Object time);

  /// No description provided for @teamLoad.
  ///
  /// In en, this message translates to:
  /// **'Team workload'**
  String get teamLoad;

  /// No description provided for @topPriorities.
  ///
  /// In en, this message translates to:
  /// **'Most important today'**
  String get topPriorities;

  /// No description provided for @startFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get startFocus;

  /// No description provided for @classesToday.
  ///
  /// In en, this message translates to:
  /// **'Classes today'**
  String get classesToday;

  /// No description provided for @noClassesToday.
  ///
  /// In en, this message translates to:
  /// **'No classes today'**
  String get noClassesToday;

  /// No description provided for @lessonPrep.
  ///
  /// In en, this message translates to:
  /// **'Lesson prep'**
  String get lessonPrep;

  /// No description provided for @examsGrading.
  ///
  /// In en, this message translates to:
  /// **'Exams & grading'**
  String get examsGrading;

  /// No description provided for @classAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Class & parent calendar'**
  String get classAnnouncements;

  /// No description provided for @countdowns.
  ///
  /// In en, this message translates to:
  /// **'Deadlines & exams'**
  String get countdowns;

  /// No description provided for @studyStreak.
  ///
  /// In en, this message translates to:
  /// **'Study streak'**
  String get studyStreak;

  /// No description provided for @inDays.
  ///
  /// In en, this message translates to:
  /// **'in {count} d'**
  String inDays(Object count);

  /// No description provided for @commute.
  ///
  /// In en, this message translates to:
  /// **'Commute'**
  String get commute;

  /// No description provided for @dailyPlanner.
  ///
  /// In en, this message translates to:
  /// **'Daily planner'**
  String get dailyPlanner;

  /// No description provided for @todaysProgress.
  ///
  /// In en, this message translates to:
  /// **'Today\'s progress'**
  String get todaysProgress;

  /// No description provided for @dayProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get dayProgress;

  /// No description provided for @progressDoneOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String progressDoneOf(Object done, Object total);

  /// No description provided for @dailyVerse.
  ///
  /// In en, this message translates to:
  /// **'Verse & dua of the day'**
  String get dailyVerse;

  /// No description provided for @anotherVerse.
  ///
  /// In en, this message translates to:
  /// **'Show another'**
  String get anotherVerse;

  /// No description provided for @dailyInsight.
  ///
  /// In en, this message translates to:
  /// **'Daily wisdom & knowledge'**
  String get dailyInsight;

  /// No description provided for @insightVerse.
  ///
  /// In en, this message translates to:
  /// **'Verse & dua'**
  String get insightVerse;

  /// No description provided for @insightMath.
  ///
  /// In en, this message translates to:
  /// **'Math'**
  String get insightMath;

  /// No description provided for @insightScience.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get insightScience;

  /// No description provided for @insightEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get insightEnglish;

  /// No description provided for @wordSynonyms.
  ///
  /// In en, this message translates to:
  /// **'Synonyms'**
  String get wordSynonyms;

  /// No description provided for @wordAntonyms.
  ///
  /// In en, this message translates to:
  /// **'Antonyms'**
  String get wordAntonyms;

  /// No description provided for @wordExample.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get wordExample;

  /// No description provided for @posNoun.
  ///
  /// In en, this message translates to:
  /// **'noun'**
  String get posNoun;

  /// No description provided for @posVerb.
  ///
  /// In en, this message translates to:
  /// **'verb'**
  String get posVerb;

  /// No description provided for @posAdj.
  ///
  /// In en, this message translates to:
  /// **'adjective'**
  String get posAdj;

  /// No description provided for @posAdv.
  ///
  /// In en, this message translates to:
  /// **'adverb'**
  String get posAdv;

  /// No description provided for @installApp.
  ///
  /// In en, this message translates to:
  /// **'Install the app'**
  String get installApp;

  /// No description provided for @installAppBody.
  ///
  /// In en, this message translates to:
  /// **'Add Serhil Calendar to your home screen or desktop. It opens in its own window, like a normal app.'**
  String get installAppBody;

  /// No description provided for @installNow.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get installNow;

  /// No description provided for @installDone.
  ///
  /// In en, this message translates to:
  /// **'The app is installed. You can open it from your home screen.'**
  String get installDone;

  /// No description provided for @installIosStep1.
  ///
  /// In en, this message translates to:
  /// **'In Safari, tap the Share button (the square with an arrow).'**
  String get installIosStep1;

  /// No description provided for @installIosStep2.
  ///
  /// In en, this message translates to:
  /// **'Choose “Add to Home Screen”.'**
  String get installIosStep2;

  /// No description provided for @installIosStep3.
  ///
  /// In en, this message translates to:
  /// **'Tap “Add”. The Serhil Calendar icon appears on your home screen.'**
  String get installIosStep3;

  /// No description provided for @installManual.
  ///
  /// In en, this message translates to:
  /// **'Open your browser menu (⋮ or ⋯) and choose “Install app” or “Add to Home screen”.'**
  String get installManual;

  /// No description provided for @downloadApk.
  ///
  /// In en, this message translates to:
  /// **'Download for Android (APK)'**
  String get downloadApk;

  /// No description provided for @downloadApkHint.
  ///
  /// In en, this message translates to:
  /// **'After downloading, open the file. If Android asks, allow installing apps from this source.'**
  String get downloadApkHint;

  /// No description provided for @priorityHint.
  ///
  /// In en, this message translates to:
  /// **'{n}. most important thing…'**
  String priorityHint(Object n);

  /// No description provided for @addLine.
  ///
  /// In en, this message translates to:
  /// **'Add line'**
  String get addLine;

  /// No description provided for @removeLine.
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get removeLine;

  /// No description provided for @gratitude.
  ///
  /// In en, this message translates to:
  /// **'Gratitude'**
  String get gratitude;

  /// No description provided for @gratitudeHint.
  ///
  /// In en, this message translates to:
  /// **'Something I am grateful for today…'**
  String get gratitudeHint;

  /// No description provided for @dontForget.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget'**
  String get dontForget;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Reminders and free notes…'**
  String get notesHint;

  /// No description provided for @learningSummary.
  ///
  /// In en, this message translates to:
  /// **'What I learned today'**
  String get learningSummary;

  /// No description provided for @learningHint.
  ///
  /// In en, this message translates to:
  /// **'Key points, new words, a short summary…'**
  String get learningHint;

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;

  /// No description provided for @glasses.
  ///
  /// In en, this message translates to:
  /// **'{count} / {target} glasses'**
  String glasses(Object count, Object target);

  /// No description provided for @waterHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the bottle to add a glass, long-press to remove one'**
  String get waterHint;

  /// No description provided for @waterGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Water goal reached!'**
  String get waterGoalReached;

  /// No description provided for @allPrioritiesDone.
  ///
  /// In en, this message translates to:
  /// **'All priorities done — well done!'**
  String get allPrioritiesDone;

  /// No description provided for @dailyMotto.
  ///
  /// In en, this message translates to:
  /// **'Small daily steps lead to big changes'**
  String get dailyMotto;

  /// No description provided for @showDailyVerse.
  ///
  /// In en, this message translates to:
  /// **'Daily knowledge card'**
  String get showDailyVerse;

  /// No description provided for @showDailyVerseBody.
  ///
  /// In en, this message translates to:
  /// **'Every day a verse or dua, a math formula, a science fact and an English word'**
  String get showDailyVerseBody;

  /// No description provided for @openPlanner.
  ///
  /// In en, this message translates to:
  /// **'Open planner'**
  String get openPlanner;

  /// No description provided for @focusMinutesPreset.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String focusMinutesPreset(Object minutes);

  /// No description provided for @focusCelebrate.
  ///
  /// In en, this message translates to:
  /// **'{minutes}-minute focus complete!'**
  String focusCelebrate(Object minutes);

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export backup (JSON)'**
  String get exportBackup;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get importBackup;

  /// No description provided for @backupImported.
  ///
  /// In en, this message translates to:
  /// **'{count} items restored'**
  String backupImported(Object count);

  /// No description provided for @backupInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Serhil Calendar backup'**
  String get backupInvalid;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account & sync'**
  String get account;

  /// No description provided for @accountIntro.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync your phone, tablet and the web, and to share calendars. Without an account everything stays on this device.'**
  String get accountIntro;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverAddress;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String signedInAs(Object email);

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and its synced data on the server. Data on this device is kept.'**
  String get deleteAccountBody;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @passwordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordRule;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChanged;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get accountDeleted;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong e-mail or password'**
  String get errInvalidCredentials;

  /// No description provided for @errEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'An account with this e-mail already exists'**
  String get errEmailTaken;

  /// No description provided for @errWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get errWeakPassword;

  /// No description provided for @errInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid e-mail'**
  String get errInvalidEmail;

  /// No description provided for @errRegistrationClosed.
  ///
  /// In en, this message translates to:
  /// **'New sign-ups are closed on this server'**
  String get errRegistrationClosed;

  /// No description provided for @errTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts — try again in a minute'**
  String get errTooMany;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check the address and your connection.'**
  String get errNetwork;

  /// No description provided for @existingDataTitle.
  ///
  /// In en, this message translates to:
  /// **'This account already has data'**
  String get existingDataTitle;

  /// No description provided for @existingDataBody.
  ///
  /// In en, this message translates to:
  /// **'What should happen to the data on this device?'**
  String get existingDataBody;

  /// No description provided for @useAccountData.
  ///
  /// In en, this message translates to:
  /// **'Use account data (replace this device)'**
  String get useAccountData;

  /// No description provided for @mergeData.
  ///
  /// In en, this message translates to:
  /// **'Merge both'**
  String get mergeData;

  /// No description provided for @syncOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline — changes will sync later'**
  String get syncOffline;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired — please sign in again'**
  String get sessionExpired;

  /// No description provided for @signInToShare.
  ///
  /// In en, this message translates to:
  /// **'Sign in to share calendars and sync your devices'**
  String get signInToShare;

  /// No description provided for @privacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your data is stored on your own server and is never sold or shared.'**
  String get privacyNote;

  /// No description provided for @inviteByEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Members see this calendar after signing in with this e-mail'**
  String get inviteByEmailHint;

  /// No description provided for @startWithSamples.
  ///
  /// In en, this message translates to:
  /// **'Start with sample data'**
  String get startWithSamples;

  /// No description provided for @startWithSamplesBody.
  ///
  /// In en, this message translates to:
  /// **'A ready-made week to explore. You can clear it later in Settings.'**
  String get startWithSamplesBody;

  /// No description provided for @clearAllData.
  ///
  /// In en, this message translates to:
  /// **'Delete all my data'**
  String get clearAllData;

  /// No description provided for @clearAllDataBody.
  ///
  /// In en, this message translates to:
  /// **'Deletes every event, task, goal, habit and journal entry on this device and, if you are signed in, on your other devices too.'**
  String get clearAllDataBody;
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
      <String>['en', 'tr', 'ug'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
    case 'ug':
      return AppLocalizationsUg();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
