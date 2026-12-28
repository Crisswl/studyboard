// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'StudyBoard';

  @override
  String get navHome => 'Home';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navExplore => 'Explore';

  @override
  String get navSettings => 'Settings';

  @override
  String get subjectsSection => 'Courses';

  @override
  String get noSubjectsYet => 'No courses yet';

  @override
  String get add => 'Add';

  @override
  String get backTooltip => 'Back';

  @override
  String get quickAddTitle => 'What do you want to add?';

  @override
  String get quickAddPeriod => 'Academic term';

  @override
  String get quickAddPeriodSubtitle => 'School year, semester, or trimester';

  @override
  String get quickAddSubject => 'Course';

  @override
  String get quickAddSubjectSubtitle => 'With color, teacher, and term';

  @override
  String get quickAddTask => 'Task';

  @override
  String get quickAddTaskSubtitle => 'With due date and priority';

  @override
  String get quickAddExam => 'Exam';

  @override
  String get quickAddExamSubtitle => 'With date, time, and course';

  @override
  String get quickAddReminder => 'Reminder';

  @override
  String get quickAddReminderSubtitle => 'Standalone or linked to a deadline';

  @override
  String get quickAddClass => 'Class';

  @override
  String get quickAddClassSubtitle => 'A recurring block on your schedule';

  @override
  String get quickAddFooter => 'Choose an action to add it to your planner.';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search terms, courses, deadlines, notes, or groups';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchPeriodsSection => 'Academic terms';

  @override
  String get searchNoResultsTitle => 'No results';

  @override
  String get searchNoResultsBody => 'Try another name or fewer words.';

  @override
  String searchTooltipShortcut(String shortcut) {
    return 'Search ($shortcut)';
  }

  @override
  String get searchEmptyTitle => 'Start typing';

  @override
  String get searchEmptyBody =>
      'Search across your terms, courses, deadlines, notes, and groups.';

  @override
  String get searchSubjectsSection => 'Courses';

  @override
  String get searchAssessmentsSection => 'Deadlines and reminders';

  @override
  String get searchNotesSection => 'Notes';

  @override
  String get searchGroupsSection => 'Study groups';

  @override
  String get collapseSidebarTooltip => 'Collapse sidebar';

  @override
  String get expandSidebarTooltip => 'Expand sidebar';

  @override
  String get selectPeriodTooltip => 'Switch term';

  @override
  String get noPeriodShort => 'No term';

  @override
  String get periodMenuActiveLabel => 'Active term';

  @override
  String get periodMenuManage => 'Manage terms';

  @override
  String get periodMenuNew => 'New term';

  @override
  String get periodPickerTitle => 'Your terms';

  @override
  String get periodPickerEmpty =>
      'You don\'t have any terms yet. Create the first one to get started.';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get homeNoPeriodTitle => 'Start with your academic term';

  @override
  String get homeNoPeriodBody =>
      'Create your first term to organize courses, schedules, and deadlines.';

  @override
  String get homeCreatePeriod => 'Create term';

  @override
  String get homeViewSchedule => 'View schedule';

  @override
  String get homeThisWeek => 'This week';

  @override
  String get homeUpcomingTitle => 'Upcoming deadlines';

  @override
  String get homeUpcomingEmpty =>
      'Once you add tasks or exams, they will show up here.';

  @override
  String get statClassesToday => 'Classes today';

  @override
  String get statUpcomingDeadlines => 'Upcoming deadlines';

  @override
  String get statPendingTasks => 'Pending tasks';

  @override
  String get statRemindersToday => 'Reminders today';

  @override
  String get rhythmTitle => 'Academic rhythm';

  @override
  String get rhythmSubtitle => 'Work completed each week';

  @override
  String get rhythmEmptyTitle => 'No momentum yet';

  @override
  String get rhythmEmptyBody =>
      'Complete tasks, exams, or reminders and your weekly rhythm will appear here.';

  @override
  String get railToday => 'Today';

  @override
  String get railNothingTitle => 'Nothing scheduled';

  @override
  String get railNothingBody => 'There are no events on this day.';

  @override
  String get railPreviousMonth => 'Previous month';

  @override
  String get railNextMonth => 'Next month';

  @override
  String get exploreIntro => 'Every StudyBoard module, in one place.';

  @override
  String get exploreQuickAccess => 'Quick access';

  @override
  String get exploreScheduleGroup => 'Schedule';

  @override
  String get exploreAcademic => 'Academic';

  @override
  String get exploreTools => 'Tools';

  @override
  String get moduleExams => 'Exams';

  @override
  String get moduleExamTimeline => 'Exam timeline';

  @override
  String get moduleStudyGroups => 'Study groups';

  @override
  String get moduleNotes => 'Notes';

  @override
  String get moduleTasks => 'Tasks';

  @override
  String get moduleReminders => 'Reminders';

  @override
  String get moduleClassSchedules => 'Class schedules';

  @override
  String get moduleAcademicYear => 'Academic year';

  @override
  String get moduleBreaks => 'Breaks';

  @override
  String get moduleGrades => 'Grades';

  @override
  String get moduleComparePeriods => 'Compare terms and average';

  @override
  String get moduleSubjects => 'Courses';

  @override
  String get moduleTeachers => 'Teachers';

  @override
  String get moduleFocusTimer => 'Focus timer';

  @override
  String get moduleAgendas => 'Agendas';

  @override
  String get moduleAttendance => 'Attendance';

  @override
  String get moduleGradeCalculator => 'Grade calculator';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle =>
      'StudyBoard works without an account and keeps everything on this device.';

  @override
  String get settingsAccountlessTitle => 'No account, no cloud';

  @override
  String get settingsAccountlessBody =>
      'No email or password needed. Your data stays here.';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get dataSection => 'Data';

  @override
  String get dataPeriodsTitle => 'Academic terms';

  @override
  String get dataPeriodsSubtitle => 'Create, edit, and activate your terms.';

  @override
  String get aboutSection => 'About';

  @override
  String get aboutDescription =>
      'Open source academic planner for high school and university. Local-first, no accounts, licensed under GPL-3.0-or-later.';

  @override
  String get versionLabel => 'Version';

  @override
  String get licenseLabel => 'License';

  @override
  String get licenseValue => 'GPL-3.0-or-later';

  @override
  String get periodsTitle => 'Academic terms';

  @override
  String get periodsSubtitle =>
      'A term brings together your courses, schedule, and deadlines.';

  @override
  String get periodNewButton => 'New term';

  @override
  String get periodFormCreateTitle => 'New term';

  @override
  String get periodFormEditTitle => 'Edit term';

  @override
  String get periodFormCreateSubtitle =>
      'Give it a name and dates. You can change them later.';

  @override
  String get periodFormEditSubtitle =>
      'Update the name, type, or dates of this term.';

  @override
  String get periodName => 'Name';

  @override
  String get periodNameHint => 'e.g. 2026-2027 or 2026-2';

  @override
  String get periodKind => 'Type';

  @override
  String get periodKindSchoolYear => 'School year';

  @override
  String get periodKindSemester => 'Semester';

  @override
  String get periodKindTrimester => 'Trimester';

  @override
  String get periodKindQuarter => 'Quarter';

  @override
  String get periodKindOther => 'Other';

  @override
  String get periodStartDate => 'Start';

  @override
  String get periodEndDate => 'End';

  @override
  String get periodSelectStart => 'Choose start date';

  @override
  String get periodSelectEnd => 'Choose end date';

  @override
  String periodDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get periodActiveBadge => 'Active';

  @override
  String get periodActivate => 'Activate';

  @override
  String get periodActivateSwitch => 'Set as active term';

  @override
  String get periodFirstActiveNote =>
      'This will be your active term. You can switch terms whenever you want.';

  @override
  String get periodActiveNote => 'This is your active term.';

  @override
  String get periodOptionsTooltip => 'Term options';

  @override
  String get periodEmptyTitle => 'Start with your academic term';

  @override
  String get periodEmptyBody =>
      'You can create a school year, a semester, or a trimester. Everything else falls into place around it.';

  @override
  String get periodEmptyAction => 'Create first term';

  @override
  String get periodNameRequired => 'Enter a name for the term.';

  @override
  String get periodNameTooLong =>
      'The name cannot be longer than 80 characters.';

  @override
  String get periodNameDuplicate => 'A term with that name already exists.';

  @override
  String get periodInvalidRange =>
      'End date must be on or after the start date.';

  @override
  String get periodHasSubjects =>
      'A term with courses cannot be deleted. Remove or move its courses first.';

  @override
  String periodDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get periodDeleteBody =>
      'The term will be removed from your planner. This action cannot be undone.';

  @override
  String get periodDeleteActiveBody =>
      'This is your active term. If you delete it, another one of your terms will become active.';

  @override
  String periodDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get periodSaved => 'Term saved.';

  @override
  String get periodDeleted => 'Term deleted.';

  @override
  String get periodActivated => 'Term activated.';

  @override
  String get periodActionError =>
      'We couldn\'t complete that action. Please try again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get close => 'Close';

  @override
  String get genericError =>
      'We couldn\'t save that change. What you had before is untouched.';

  @override
  String get subjectsTitle => 'Your subjects';

  @override
  String get subjectsSubtitle =>
      'Organize your subjects with color, teacher, and term.';

  @override
  String get subjectNewButton => 'New subject';

  @override
  String get subjectEmptyTitle => 'No subjects yet';

  @override
  String get subjectEmptyBody =>
      'Add your first subject to start organizing schedules, tasks, and grades.';

  @override
  String get subjectEmptyAction => 'Create first subject';

  @override
  String get subjectFormCreateTitle => 'New subject';

  @override
  String get subjectFormCreateSubtitle =>
      'It will be saved in your active term.';

  @override
  String get subjectFormEditTitle => 'Edit subject';

  @override
  String get subjectFormEditSubtitle => 'Change the name, teacher, or color.';

  @override
  String get subjectName => 'Name';

  @override
  String get subjectNameHint => 'e.g. Calculus I';

  @override
  String get subjectNameRequired => 'Enter a name for the subject.';

  @override
  String get subjectNameTooLong => 'The name cannot exceed 120 characters.';

  @override
  String get subjectNameDuplicate =>
      'You already have a subject with that name in this term.';

  @override
  String get subjectTeacher => 'Teacher (optional)';

  @override
  String get subjectTeacherHint => 'e.g. Dr. Laura Gomez';

  @override
  String get subjectColor => 'Color';

  @override
  String get subjectSaved => 'Subject saved.';

  @override
  String get subjectDeleted => 'Subject deleted.';

  @override
  String get subjectInUse =>
      'Cannot delete: it has classes, tasks, or records linked to it.';

  @override
  String subjectDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get subjectDeleteBody =>
      'The subject will be removed from your planner. Linked classes and items must be deleted or moved first.';

  @override
  String get subjectNoPeriod =>
      'Create or activate a term before adding subjects.';

  @override
  String get subjectNoTeacher => 'No teacher assigned';

  @override
  String get subjectOptionsTooltip => 'Subject options';

  @override
  String subjectCardClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 class',
      zero: 'No classes',
    );
    return '$_temp0';
  }

  @override
  String subjectCardPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending',
      one: '1 pending',
      zero: 'No pending items',
    );
    return '$_temp0';
  }

  @override
  String sidebarMoreSubjects(int count) {
    return '+$count more';
  }

  @override
  String get scheduleSubtitle =>
      'Organize your classes in day, week, and month views.';

  @override
  String get scheduleNewButton => 'New class';

  @override
  String get classNoSubjects => 'Create a subject first to add classes.';

  @override
  String get classEmptyTitle => 'Your schedule is empty';

  @override
  String get classEmptyBody =>
      'Add your classes with day, time, and room to see them here.';

  @override
  String get classEmptyAction => 'Add first class';

  @override
  String get scheduleViewDay => 'Day';

  @override
  String get scheduleViewWeek => 'Week';

  @override
  String get scheduleViewMonth => 'Month';

  @override
  String get scheduleEditHint => 'Tap a block to edit or delete it.';

  @override
  String scheduleHourLabel(int hour) {
    return '$hour:00';
  }

  @override
  String get scheduleNoClassesDay => 'You have no classes on this day.';

  @override
  String scheduleTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get classFormCreateTitle => 'New class';

  @override
  String get classFormCreateSubtitle =>
      'It will repeat every week in your schedule.';

  @override
  String get classFormEditTitle => 'Edit class';

  @override
  String get classFormEditSubtitle => 'Adjust the subject, day, or time.';

  @override
  String get classSubject => 'Subject';

  @override
  String get classSubjectMissing => 'Type or pick a subject for the class.';

  @override
  String get classWeekday => 'Day';

  @override
  String get classStartTime => 'Start';

  @override
  String get classEndTime => 'End';

  @override
  String get classRoom => 'Room (optional)';

  @override
  String get classRoomHint => 'e.g. Room 204';

  @override
  String get classInvalidTime =>
      'The end time must be later than the start time.';

  @override
  String get classOverlap => 'It overlaps another class on that day.';

  @override
  String get classSaved => 'Class saved.';

  @override
  String get classDeleted => 'Class deleted.';

  @override
  String get classDeleteTitle => 'Delete this class?';

  @override
  String get classDeleteBody =>
      'The class will be removed from your weekly schedule.';

  @override
  String get agendaSubtitle => 'Tasks, exams, and reminders organized by day.';

  @override
  String get agendaEmptyTitle => 'Your agenda is clear';

  @override
  String get agendaEmptyBody =>
      'Add a task or exam to start planning your deadlines.';

  @override
  String get agendaEmptyAction => 'Add first item';

  @override
  String get agendaFiltersAll => 'All';

  @override
  String get agendaFilterTasks => 'Tasks';

  @override
  String get agendaFilterExams => 'Exams';

  @override
  String get agendaFilterDone => 'Completed';

  @override
  String get agendaToday => 'Today';

  @override
  String get agendaTomorrow => 'Tomorrow';

  @override
  String get agendaOverdueTitle => 'Overdue';

  @override
  String get agendaOverdueEmpty => 'Nothing overdue. You\'re all caught up.';

  @override
  String get agendaRemindersTitle => 'Upcoming reminders';

  @override
  String get agendaNoReminders => 'You have no scheduled reminders.';

  @override
  String get agendaReminderHint =>
      'Reminders are stored with you and shown here by date.';

  @override
  String get agendaNoMatches => 'No items match this filter.';

  @override
  String get agendaNoSubject => 'No subject';

  @override
  String get markDone => 'Mark as done';

  @override
  String get markPending => 'Mark as pending';

  @override
  String get kindTask => 'Task';

  @override
  String get kindExam => 'Exam';

  @override
  String get kindOther => 'Other';

  @override
  String get priorityNone => 'No priority';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get assessmentFormCreateTaskTitle => 'New task';

  @override
  String get assessmentFormCreateExamTitle => 'New exam';

  @override
  String get assessmentFormEditTitle => 'Edit item';

  @override
  String get assessmentFormCreateSubtitle =>
      'Add the details and it won\'t slip your mind.';

  @override
  String get assessmentFormEditSubtitle =>
      'Update the date, priority, or grade.';

  @override
  String get assessmentKind => 'Kind';

  @override
  String get assessmentTitle => 'Title';

  @override
  String get assessmentTitleHint => 'e.g. Final history essay';

  @override
  String get assessmentTitleRequired => 'Enter a title.';

  @override
  String get assessmentTitleTooLong =>
      'The title cannot exceed 160 characters.';

  @override
  String get assessmentSubject => 'Subject';

  @override
  String get assessmentSubjectMissing => 'Choose a subject.';

  @override
  String get assessmentDueDate => 'Due date';

  @override
  String get assessmentDueTime => 'Time';

  @override
  String get assessmentAllDay => 'All day';

  @override
  String get assessmentPriority => 'Priority';

  @override
  String get assessmentReminder => 'Reminder';

  @override
  String get reminderNone => 'No reminder';

  @override
  String get reminderOneHour => '1 hour before';

  @override
  String get reminderOneDay => '1 day before';

  @override
  String get assessmentGrade => 'Grade (optional)';

  @override
  String get assessmentGradeHint =>
      'You can add it now or later from the same form.';

  @override
  String get assessmentScore => 'Score';

  @override
  String get assessmentMaxScore => 'Max';

  @override
  String get assessmentWeight => 'Weight';

  @override
  String get assessmentInvalidGrade =>
      'Check the grade: it must be a valid number and max and weight must be greater than zero.';

  @override
  String get assessmentNotes => 'Notes (optional)';

  @override
  String get assessmentNotesHint => 'Instructions, topics, or study links';

  @override
  String get assessmentSaved => 'Item saved.';

  @override
  String get assessmentDeleted => 'Item deleted.';

  @override
  String get assessmentDone => 'Item completed.';

  @override
  String get assessmentPending => 'Item marked as pending.';

  @override
  String get assessmentOptionsTooltip => 'Item options';

  @override
  String assessmentDeleteTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get assessmentDeleteBody =>
      'The item and its reminders will be removed from your agenda.';

  @override
  String get gradesTitle => 'Grades';

  @override
  String get gradesSubtitle =>
      'Weighted averages per subject and a quick calculator.';

  @override
  String get gradesOverall => 'Overall average';

  @override
  String gradesGradedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count graded items',
      one: '1 graded item',
      zero: 'No grades yet',
    );
    return '$_temp0';
  }

  @override
  String get gradesPerSubject => 'Average by subject';

  @override
  String get gradesNoGradesTitle => 'No grades yet';

  @override
  String get gradesNoGradesBody =>
      'Add a score to a task or exam and your weighted average will appear here.';

  @override
  String get gradesCalculatorTitle => 'Grade calculator';

  @override
  String get gradesCalculatorSubtitle =>
      'Try scenarios with a score, max, and weight for each component.';

  @override
  String get gradesScore => 'Score';

  @override
  String get gradesMax => 'Max';

  @override
  String get gradesWeightLabel => 'Weight';

  @override
  String get gradesAddComponent => 'Add component';

  @override
  String get gradesRemoveComponent => 'Remove component';

  @override
  String get gradesResult => 'Result';

  @override
  String get gradesNoResult =>
      'Fill in at least one score to see the weighted result.';

  @override
  String get attendanceTitle => 'Attendance';

  @override
  String get attendanceSubtitle =>
      'Track attendance per subject and review your percentages.';

  @override
  String get attendanceNoSubjectsTitle => 'No subjects to track';

  @override
  String get attendanceNoSubjectsBody =>
      'Create a subject and come back here to mark attendance.';

  @override
  String get attendanceOverall => 'Overall attendance';

  @override
  String attendanceRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
      zero: 'No records',
    );
    return '$_temp0';
  }

  @override
  String attendanceRate(String rate) {
    return 'Attendance: $rate%';
  }

  @override
  String get attendanceNoRecords => 'No records yet';

  @override
  String get attendanceToday => 'Today';

  @override
  String get attendanceDate => 'Attendance date';

  @override
  String get attendancePrevDay => 'Previous day';

  @override
  String get attendanceNextDay => 'Next day';

  @override
  String get attendancePresent => 'Present';

  @override
  String get attendanceLate => 'Late';

  @override
  String get attendanceAbsent => 'Absent';

  @override
  String get attendanceExcused => 'Excused';

  @override
  String get attendanceHistory => 'Recent history';

  @override
  String get attendanceNoHistory =>
      'Once you mark attendance, history will appear here.';

  @override
  String get attendanceSaved => 'Attendance saved.';

  @override
  String get attendanceCleared => 'Attendance record cleared.';

  @override
  String get attendanceClear => 'Clear record';

  @override
  String get focusTitle => 'Focus timer';

  @override
  String get focusSubtitle => 'Focus on a task and track your study time.';

  @override
  String get focusModeFocus => 'Focus';

  @override
  String get focusModeShort => 'Short break';

  @override
  String get focusModeLong => 'Long break';

  @override
  String get focusStart => 'Start';

  @override
  String get focusPause => 'Pause';

  @override
  String get focusResume => 'Resume';

  @override
  String get focusReset => 'Reset';

  @override
  String get focusSaveProgress => 'Save progress';

  @override
  String get focusSubject => 'Subject (optional)';

  @override
  String get focusNoSubject => 'No subject';

  @override
  String get focusSessionSaved => 'Focus session saved.';

  @override
  String get focusProgressSaved => 'Progress saved.';

  @override
  String get focusMinutesToday => 'Minutes today';

  @override
  String get focusSessionsCount => 'Sessions';

  @override
  String get focusHistory => 'Recent sessions';

  @override
  String get focusHistoryEmpty => 'No saved sessions yet.';

  @override
  String focusMinutesShort(int count) {
    return '$count min';
  }

  @override
  String get focusCompletedTitle => 'Nice work!';

  @override
  String get focusCompletedBody => 'We saved your focus session.';

  @override
  String get focusBreakHint => 'Breaks are not saved as focus sessions.';

  @override
  String get focusHint =>
      'Pick a time block and start. You can pause or save your progress.';

  @override
  String get dataExportTitle => 'Export calendar (.ics)';

  @override
  String get dataExportSubtitle =>
      'Download your classes, tasks, and exams for your calendar.';

  @override
  String exportSaved(String path) {
    return 'Calendar exported to $path';
  }

  @override
  String get exportEmpty => 'Your term has no classes or items to export.';

  @override
  String get exportError => 'Could not export the calendar. Please try again.';

  @override
  String homeClassesTodayTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes today',
      one: '1 class today',
      zero: 'No classes today',
    );
    return '$_temp0';
  }

  @override
  String get homeClassesTodayBody => 'Your schedule for today is clear.';

  @override
  String homeNextClass(String subject, String time) {
    return 'Next class: $subject at $time';
  }

  @override
  String homeWeekDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items completed this week',
      one: '1 item completed this week',
      zero: 'No work logged',
    );
    return '$_temp0';
  }

  @override
  String homeUpcomingSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items pending',
      one: '1 item pending',
      zero: 'Nothing pending',
    );
    return '$_temp0';
  }

  @override
  String homeNextDue(String title, String date) {
    return 'Next: $title · $date';
  }

  @override
  String rhythmFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count focus sessions',
      one: '1 focus session',
      zero: 'No focus sessions',
    );
    return '$_temp0';
  }

  @override
  String rhythmWeekDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items completed this week',
      one: '1 item completed this week',
      zero: 'No items completed',
    );
    return '$_temp0';
  }

  @override
  String get homeClassesDoneBody => 'Your classes for today are done.';

  @override
  String get breaksTitle => 'Breaks';

  @override
  String get breaksSubtitle => 'Holidays and pauses for the active term.';

  @override
  String get breaksNewButton => 'New break';

  @override
  String get breaksFormCreateTitle => 'New break';

  @override
  String get breaksFormEditTitle => 'Edit break';

  @override
  String get breaksFormSubtitle =>
      'Classes inside these dates are hidden and excluded from calendar exports.';

  @override
  String get breaksNameLabel => 'Name';

  @override
  String get breaksNameHint => 'e.g., Spring break';

  @override
  String get breaksStartLabel => 'Starts';

  @override
  String get breaksEndLabel => 'Ends';

  @override
  String get breaksNoteLabel => 'Note (optional)';

  @override
  String get breaksNameRequired => 'Enter a name for the break.';

  @override
  String get breaksNameTooLong => 'The name is too long.';

  @override
  String get breaksInvalidRange =>
      'The end date must be on or after the start date.';

  @override
  String get breaksSaved => 'Break saved.';

  @override
  String get breaksDeleted => 'Break deleted.';

  @override
  String breaksDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get breaksDeleteBody => 'Classes will show again on those dates.';

  @override
  String get breaksEmptyTitle => 'No breaks yet';

  @override
  String get breaksEmptyBody =>
      'Add holidays or pauses to hide your classes on those dates.';

  @override
  String breaksDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String breaksActiveToday(String name) {
    return 'You\'re on a break today: $name';
  }

  @override
  String get notesTitle => 'Notes';

  @override
  String get notesSubtitle =>
      'Keep ideas, summaries, and files for your subjects.';

  @override
  String get notesNewButton => 'New note';

  @override
  String get notesFormCreateTitle => 'New note';

  @override
  String get notesFormEditTitle => 'Edit note';

  @override
  String get notesFormSubtitle => 'Stored only on this device.';

  @override
  String get notesTitleLabel => 'Title';

  @override
  String get notesTitleRequired => 'Enter a title for the note.';

  @override
  String get notesTitleTooLong => 'The title is too long.';

  @override
  String get notesBodyLabel => 'Content';

  @override
  String get notesBodyHint => 'Write your ideas, summaries, or references…';

  @override
  String get notesSubjectLabel => 'Subject (optional)';

  @override
  String get notesNoSubject => 'No subject';

  @override
  String get notesSaved => 'Note saved.';

  @override
  String get notesDeleted => 'Note deleted.';

  @override
  String notesDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get notesDeleteBody => 'Its attachments will also be removed.';

  @override
  String get notesEmptyTitle => 'No notes yet';

  @override
  String get notesEmptyBody => 'Create your first note to keep it handy.';

  @override
  String get notesFilterAll => 'All';

  @override
  String notesAttachmentsTitle(int count) {
    return 'Attachments ($count)';
  }

  @override
  String get notesAddAttachment => 'Attach file';

  @override
  String get notesAttachmentAdded => 'File attached.';

  @override
  String get notesAttachmentDeleted => 'Attachment removed.';

  @override
  String get notesAttachmentTooLarge => 'The file exceeds the 10 MB limit.';

  @override
  String get notesAttachmentEmpty => 'The file is empty.';

  @override
  String get notesAttachmentSave => 'Download';

  @override
  String notesAttachmentSaved(String location) {
    return 'File saved to $location.';
  }

  @override
  String notesAttachmentDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String notesUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String get notesAttachmentPickerError => 'Could not open the file picker.';

  @override
  String get notesAttachmentFailed => 'Could not attach the file.';

  @override
  String get notesBodyEmpty => 'No content';

  @override
  String get groupsTitle => 'Study groups';

  @override
  String get groupsSubtitle =>
      'Organize teams, meetings, and people for your subjects.';

  @override
  String get groupsNewButton => 'New group';

  @override
  String get groupsFormCreateTitle => 'New group';

  @override
  String get groupsFormEditTitle => 'Edit group';

  @override
  String get groupsFormSubtitle => 'Stored only on this device.';

  @override
  String get groupsNameLabel => 'Name';

  @override
  String get groupsNameHint => 'e.g., Calculus II · team 3';

  @override
  String get groupsNameRequired => 'Enter a name for the group.';

  @override
  String get groupsNameTooLong => 'The name is too long.';

  @override
  String get groupsDuplicateName => 'A group with that name already exists.';

  @override
  String get groupsSubjectMissing =>
      'The selected subject is no longer available.';

  @override
  String get groupsSubjectLabel => 'Subject (optional)';

  @override
  String get groupsNoSubject => 'No subject';

  @override
  String get groupsMeetingLabel => 'Meeting (optional)';

  @override
  String get groupsMeetingHint => 'e.g., Thursday 6:00 PM · Library';

  @override
  String get groupsDescriptionLabel => 'Description (optional)';

  @override
  String get groupsDescriptionHint => 'Goal, topics, or group agreements…';

  @override
  String get groupsColorLabel => 'Color';

  @override
  String get groupsSaved => 'Group saved.';

  @override
  String get groupsDeleted => 'Group deleted.';

  @override
  String groupsDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get groupsDeleteBody => 'Its members will also be removed.';

  @override
  String get groupsEmptyTitle => 'No groups yet';

  @override
  String get groupsEmptyBody =>
      'Create a group to organize meetings and people.';

  @override
  String groupsMembersTitle(int count) {
    return 'Members ($count)';
  }

  @override
  String get groupsNoMembers => 'No members yet.';

  @override
  String get groupsAddMember => 'Add member';

  @override
  String get groupsMemberFormTitle => 'New member';

  @override
  String get groupsMemberNameLabel => 'Name';

  @override
  String get groupsMemberNameHint => 'e.g., Ana';

  @override
  String get groupsMemberContactLabel => 'Contact (optional)';

  @override
  String get groupsMemberContactHint => 'Email, username, or phone';

  @override
  String get groupsMemberNameRequired => 'Enter the member\'s name.';

  @override
  String get groupsMemberNameTooLong => 'The name is too long.';

  @override
  String get groupsMemberContactTooLong => 'The contact is too long.';

  @override
  String get groupsMemberSaved => 'Member added.';

  @override
  String get groupsMemberRemoved => 'Member removed.';

  @override
  String groupsRemoveMemberTitle(String name) {
    return 'Remove “$name”?';
  }

  @override
  String get groupsRemoveMemberBody => 'Only removed from this group.';

  @override
  String get syncTitle => 'Self-hosted sync';

  @override
  String get syncSubtitle =>
      'Back up and sync your data with your own server, only when you choose.';

  @override
  String get syncPrivacyTitle => 'Optional and explicit';

  @override
  String get syncPrivacyBody =>
      'StudyBoard never connects to anything on its own. When you sync, a copy of your data is sent to the server you configure. The URL and token are stored unencrypted on this device and are only sent over HTTPS (or to localhost).';

  @override
  String get syncConnectionSection => 'Sync server';

  @override
  String get syncUrlLabel => 'Server URL';

  @override
  String get syncUrlHint => 'https://my-server.example/studyboard';

  @override
  String get syncTokenLabel => 'Token (optional)';

  @override
  String get syncTokenHint => 'Sent as Bearer when provided';

  @override
  String get syncShowToken => 'Show';

  @override
  String get syncHideToken => 'Hide';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncProbe => 'Test connection';

  @override
  String get syncClear => 'Clear configuration';

  @override
  String get syncWorking => 'Connecting to the server…';

  @override
  String syncLastSync(String date) {
    return 'Last sync: $date';
  }

  @override
  String get syncProbeFound => 'Connection OK. The server already has a copy.';

  @override
  String get syncProbeEmpty => 'Connection OK. The server has no data yet.';

  @override
  String syncResultSummary(int downloaded, int uploaded) {
    return 'Sync complete: $downloaded received and $uploaded sent.';
  }

  @override
  String get syncDone => 'Data synced.';

  @override
  String get syncCleared => 'Sync configuration cleared.';

  @override
  String get syncClearTitle => 'Clear sync configuration?';

  @override
  String get syncClearBody =>
      'The URL, token, and last-sync date will be removed from this device. Your local data is not touched.';

  @override
  String get syncErrorNotConfigured => 'Enter a valid http(s) URL.';

  @override
  String get syncErrorInsecure =>
      'Use an https:// URL. Plain http:// is only allowed on localhost.';

  @override
  String get syncErrorUnauthorized => 'The server rejected the token.';

  @override
  String get syncErrorNetwork => 'Could not connect to the server.';

  @override
  String get syncErrorServer => 'The server responded with an error.';

  @override
  String get syncErrorInvalidResponse => 'The server response is not valid.';

  @override
  String get syncErrorFormat => 'The remote copy has an incompatible format.';

  @override
  String get syncErrorLocal => 'Could not apply the synced data.';

  @override
  String get syncHelpTitle => 'How does it work?';

  @override
  String get syncHelpBody =>
      'It uses the project\'s GET/PUT protocol with the reference server tools/studyboard_sync_server.py or any compatible service. Rows merge by id and updated_at, and deletions propagate.';

  @override
  String get moduleAiScan => 'Scan schedule with AI';

  @override
  String get moduleSync => 'Self-hosted sync';

  @override
  String get dataSyncTitle => 'Self-hosted sync';

  @override
  String get dataSyncSubtitle =>
      'Connect your own server and sync when you choose.';

  @override
  String get dataAiScanTitle => 'Scan schedule with AI';

  @override
  String get dataAiScanSubtitle =>
      'Use your own key to import classes from an image.';

  @override
  String get dataGroupsTitle => 'Study groups';

  @override
  String get dataGroupsSubtitle => 'Organize teams, meetings, and members.';

  @override
  String get scanTitle => 'Scan schedule with AI';

  @override
  String get scanSubtitle =>
      'Turn a photo or screenshot of your timetable into classes, using your own key.';

  @override
  String get scanPrivacyTitle => 'Your key, your provider';

  @override
  String get scanPrivacyBody =>
      'The image and key are only sent to the endpoint you configure. The key is stored unencrypted on this device and is only sent over HTTPS (or to localhost).';

  @override
  String get scanConfigSection => 'AI provider';

  @override
  String get scanEndpointLabel => 'OpenAI-compatible endpoint';

  @override
  String get scanEndpointHint => 'https://api.openai.com/v1';

  @override
  String get scanModelLabel => 'Model';

  @override
  String get scanModelHint => 'gpt-4o-mini';

  @override
  String get scanApiKeyLabel => 'API key';

  @override
  String get scanApiKeyHint => 'sk-…';

  @override
  String get scanSaveConfig => 'Save configuration';

  @override
  String get scanConfigSaved => 'AI configuration saved.';

  @override
  String get scanImageSection => 'Timetable image';

  @override
  String get scanNoImageHint =>
      'Choose a PNG, JPG, or WebP image of your timetable. It is only analyzed when you press “Analyze”.';

  @override
  String get scanPickImage => 'Choose image';

  @override
  String get scanChangeImage => 'Change image';

  @override
  String get scanAnalyze => 'Analyze';

  @override
  String get scanWorking => 'Analyzing the image…';

  @override
  String scanPreviewSection(int count) {
    return 'Detected classes ($count)';
  }

  @override
  String scanPreviewSubtitle(String period) {
    return 'They will be imported into “$period”.';
  }

  @override
  String get scanNoPeriodHint => 'Create an active period to import classes.';

  @override
  String scanImportButton(int count) {
    return 'Import $count classes';
  }

  @override
  String get scanNoClasses => 'No classes were detected in the image.';

  @override
  String scanImportSummary(int imported, int skipped, int subjects) {
    return 'Imported $imported classes and skipped $skipped. New subjects: $subjects.';
  }

  @override
  String get scanHelpTitle => 'How it works';

  @override
  String get scanHelpBody =>
      'The image is sent to your chosen model with an OpenAI-compatible chat request. Detected classes are shown before importing; missing subjects are created automatically and overlapping blocks are skipped.';

  @override
  String get scanErrorMissingKey => 'Enter your API key to continue.';

  @override
  String get scanErrorInvalidEndpoint =>
      'The endpoint is not a valid http(s) URL.';

  @override
  String get scanErrorInsecureEndpoint =>
      'Use an https:// endpoint. Plain http:// is only allowed on localhost.';

  @override
  String get scanErrorImageTooLarge => 'The image exceeds the 12 MB limit.';

  @override
  String get scanErrorEmptyImage => 'The image is empty.';

  @override
  String get scanErrorNoImage => 'Choose an image first.';

  @override
  String get scanErrorPicker => 'Could not open the file picker.';

  @override
  String get scanErrorNetwork => 'Could not connect to the AI provider.';

  @override
  String get scanErrorUnauthorized => 'The provider rejected the API key.';

  @override
  String get scanErrorRateLimited =>
      'The provider rate-limited the request. Try again later.';

  @override
  String get scanErrorServer => 'The provider responded with an error.';

  @override
  String get scanErrorInvalidResponse =>
      'The model response could not be parsed.';

  @override
  String get scanErrorNoPeriod => 'Create an active period before importing.';

  @override
  String get scanErrorImport => 'Could not import the classes.';

  @override
  String get gradesCompareButton => 'Compare terms';

  @override
  String get compareTitle => 'Compare terms';

  @override
  String get compareSubtitle =>
      'Compare your overall and per-subject averages across terms.';

  @override
  String get compareRefresh => 'Refresh';

  @override
  String get compareLoadErrorTitle => 'Could not load the comparison';

  @override
  String get compareLoadErrorBody =>
      'Try refreshing the page to recalculate the averages.';

  @override
  String get compareRetry => 'Retry';

  @override
  String get compareNoGradesTitle => 'No grades to compare yet';

  @override
  String get compareNoGradesBody =>
      'Record grades in your subjects and you will see the comparison across terms here.';

  @override
  String get compareGoToGrades => 'Go to Grades';

  @override
  String get compareOnePeriodHint =>
      'Only one term has grades. Add grades in another term to compare.';

  @override
  String get compareOverallTitle => 'Overall average by term';

  @override
  String get compareSubjectsTitle => 'Comparison by subject';

  @override
  String get compareSubjectsSubtitle =>
      'Weighted averages using the same formula as Grades.';

  @override
  String get compareNoSubjects =>
      'There are no graded subjects in these terms.';

  @override
  String get compareSubjectColumn => 'Subject';

  @override
  String get compareBestBadge => 'Best average';

  @override
  String get compareActiveBadge => 'Active';

  @override
  String get classSubjectHint => 'Type or pick a subject';

  @override
  String get classSubjectExisting => 'Existing subjects';

  @override
  String classSubjectCreateHint(String name) {
    return 'Subject “$name” will be created.';
  }

  @override
  String get classWeekdays => 'Days';

  @override
  String get classWeekdaysHint => 'Pick one or more days.';

  @override
  String get classWeekdayMissing => 'Pick at least one day for the class.';

  @override
  String classOverlapOnDays(String days) {
    return 'It overlaps another class on: $days.';
  }

  @override
  String get dataPdfImportTitle => 'Import schedule from PDF';

  @override
  String get dataPdfImportSubtitle =>
      'Load your classes from your institution\'s timetable PDF.';

  @override
  String get pdfImportTitle => 'Import schedule from PDF';

  @override
  String get pdfImportSubtitle =>
      'Choose your timetable PDF (BUAP or any institution) and load its classes into Schedule.';

  @override
  String get pdfImportPrivacyTitle => 'Local processing';

  @override
  String get pdfImportPrivacyBody =>
      'The PDF is read on your device to extract classes. It is not uploaded to any server and does not need a connection.';

  @override
  String get pdfImportFileSection => 'PDF file';

  @override
  String get pdfImportNoFileHint =>
      'Choose a PDF with selectable text: your faculty\'s official timetable, an exported capture or the file your institution shared with you.';

  @override
  String get pdfImportPick => 'Choose PDF';

  @override
  String get pdfImportChange => 'Change PDF';

  @override
  String get pdfImportWorking => 'Analyzing timetable…';

  @override
  String pdfImportPreviewSection(int count) {
    return 'Detected classes ($count)';
  }

  @override
  String get pdfImportSectionLabel => 'Timetable section';

  @override
  String get pdfImportAllSections => 'All';

  @override
  String pdfImportImportButton(int count) {
    return 'Import $count classes';
  }

  @override
  String get pdfImportNoClasses =>
      'No classes were found in this PDF. If it is a scanned image, use “Scan schedule with AI”.';

  @override
  String get pdfImportHelpTitle => 'How it works';

  @override
  String get pdfImportHelpBody =>
      'StudyBoard reads the PDF text on your device and recognizes day/time lists, BUAP schedules with day codes and tables with Monday–Friday columns. Review the preview, pick a section if the PDF contains several and remove any classes you do not need before importing.';

  @override
  String get pdfImportErrorEmpty => 'The file is empty.';

  @override
  String get pdfImportErrorTooLarge => 'The PDF exceeds the 20 MB limit.';

  @override
  String get pdfImportErrorNotPdf => 'The file is not a valid PDF.';

  @override
  String get pdfImportErrorTooManyPages =>
      'The PDF has too many pages (40 max).';

  @override
  String get pdfImportErrorUnreadable =>
      'The PDF could not be read. It may be damaged or password-protected.';

  @override
  String get pdfImportErrorNoText =>
      'This PDF has no selectable text (it looks scanned). Use “Scan schedule with AI” to import it from an image.';

  @override
  String get pdfImportErrorPicker => 'Could not open the file picker.';

  @override
  String get pdfImportErrorUnknown => 'The PDF could not be analyzed.';

  @override
  String get pdfImportErrorNoPeriod =>
      'Create an active period before importing.';

  @override
  String get pdfImportErrorImport => 'The classes could not be imported.';

  @override
  String get retry => 'Retry';

  @override
  String get screenLoadError =>
      'This screen could not be loaded. Check your connection and try again.';
}
