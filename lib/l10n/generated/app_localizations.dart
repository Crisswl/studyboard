import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'StudyBoard'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// No description provided for @navAgenda.
  ///
  /// In es, this message translates to:
  /// **'Agenda'**
  String get navAgenda;

  /// No description provided for @navSchedule.
  ///
  /// In es, this message translates to:
  /// **'Horarios'**
  String get navSchedule;

  /// No description provided for @navExplore.
  ///
  /// In es, this message translates to:
  /// **'Explorar'**
  String get navExplore;

  /// No description provided for @navSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get navSettings;

  /// No description provided for @subjectsSection.
  ///
  /// In es, this message translates to:
  /// **'Materias'**
  String get subjectsSection;

  /// No description provided for @noSubjectsYet.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay materias'**
  String get noSubjectsYet;

  /// No description provided for @add.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get add;

  /// No description provided for @backTooltip.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get backTooltip;

  /// No description provided for @quickAddTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué quieres agregar?'**
  String get quickAddTitle;

  /// No description provided for @quickAddPeriod.
  ///
  /// In es, this message translates to:
  /// **'Periodo académico'**
  String get quickAddPeriod;

  /// No description provided for @quickAddPeriodSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Año escolar, semestre o trimestre'**
  String get quickAddPeriodSubtitle;

  /// No description provided for @quickAddSubject.
  ///
  /// In es, this message translates to:
  /// **'Materia'**
  String get quickAddSubject;

  /// No description provided for @quickAddSubjectSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Con color, profesor y periodo'**
  String get quickAddSubjectSubtitle;

  /// No description provided for @quickAddTask.
  ///
  /// In es, this message translates to:
  /// **'Tarea'**
  String get quickAddTask;

  /// No description provided for @quickAddTaskSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Con fecha de entrega y prioridad'**
  String get quickAddTaskSubtitle;

  /// No description provided for @quickAddExam.
  ///
  /// In es, this message translates to:
  /// **'Examen'**
  String get quickAddExam;

  /// No description provided for @quickAddExamSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Con fecha, hora y materia'**
  String get quickAddExamSubtitle;

  /// No description provided for @quickAddReminder.
  ///
  /// In es, this message translates to:
  /// **'Recordatorio'**
  String get quickAddReminder;

  /// No description provided for @quickAddReminderSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Suelto o vinculado a una entrega'**
  String get quickAddReminderSubtitle;

  /// No description provided for @quickAddClass.
  ///
  /// In es, this message translates to:
  /// **'Clase'**
  String get quickAddClass;

  /// No description provided for @quickAddClassSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Un bloque fijo en tu horario'**
  String get quickAddClassSubtitle;

  /// No description provided for @quickAddFooter.
  ///
  /// In es, this message translates to:
  /// **'Elige una acción para agregarla a tu planificador.'**
  String get quickAddFooter;

  /// No description provided for @searchTitle.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In es, this message translates to:
  /// **'Busca periodos, materias, entregas, apuntes o grupos'**
  String get searchHint;

  /// No description provided for @searchClear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar búsqueda'**
  String get searchClear;

  /// No description provided for @searchPeriodsSection.
  ///
  /// In es, this message translates to:
  /// **'Periodos académicos'**
  String get searchPeriodsSection;

  /// No description provided for @searchNoResultsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get searchNoResultsTitle;

  /// No description provided for @searchNoResultsBody.
  ///
  /// In es, this message translates to:
  /// **'Prueba con otro nombre o con menos palabras.'**
  String get searchNoResultsBody;

  /// No description provided for @searchTooltipShortcut.
  ///
  /// In es, this message translates to:
  /// **'Buscar ({shortcut})'**
  String searchTooltipShortcut(String shortcut);

  /// No description provided for @searchEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Empieza a escribir'**
  String get searchEmptyTitle;

  /// No description provided for @searchEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Busca en tus periodos, materias, entregas, apuntes y grupos.'**
  String get searchEmptyBody;

  /// No description provided for @searchSubjectsSection.
  ///
  /// In es, this message translates to:
  /// **'Materias'**
  String get searchSubjectsSection;

  /// No description provided for @searchAssessmentsSection.
  ///
  /// In es, this message translates to:
  /// **'Entregas y recordatorios'**
  String get searchAssessmentsSection;

  /// No description provided for @searchNotesSection.
  ///
  /// In es, this message translates to:
  /// **'Apuntes'**
  String get searchNotesSection;

  /// No description provided for @searchGroupsSection.
  ///
  /// In es, this message translates to:
  /// **'Grupos de estudio'**
  String get searchGroupsSection;

  /// No description provided for @collapseSidebarTooltip.
  ///
  /// In es, this message translates to:
  /// **'Contraer barra lateral'**
  String get collapseSidebarTooltip;

  /// No description provided for @expandSidebarTooltip.
  ///
  /// In es, this message translates to:
  /// **'Expandir barra lateral'**
  String get expandSidebarTooltip;

  /// No description provided for @selectPeriodTooltip.
  ///
  /// In es, this message translates to:
  /// **'Cambiar de periodo'**
  String get selectPeriodTooltip;

  /// No description provided for @noPeriodShort.
  ///
  /// In es, this message translates to:
  /// **'Sin periodo'**
  String get noPeriodShort;

  /// No description provided for @periodMenuActiveLabel.
  ///
  /// In es, this message translates to:
  /// **'Periodo activo'**
  String get periodMenuActiveLabel;

  /// No description provided for @periodMenuManage.
  ///
  /// In es, this message translates to:
  /// **'Gestionar periodos'**
  String get periodMenuManage;

  /// No description provided for @periodMenuNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo periodo'**
  String get periodMenuNew;

  /// No description provided for @periodPickerTitle.
  ///
  /// In es, this message translates to:
  /// **'Tus periodos'**
  String get periodPickerTitle;

  /// No description provided for @periodPickerEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes periodos. Crea el primero para empezar.'**
  String get periodPickerEmpty;

  /// No description provided for @greetingMorning.
  ///
  /// In es, this message translates to:
  /// **'Buenos días'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In es, this message translates to:
  /// **'Buenas tardes'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In es, this message translates to:
  /// **'Buenas noches'**
  String get greetingEvening;

  /// No description provided for @homeNoPeriodTitle.
  ///
  /// In es, this message translates to:
  /// **'Empieza por tu periodo académico'**
  String get homeNoPeriodTitle;

  /// No description provided for @homeNoPeriodBody.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primer periodo para organizar materias, horarios y entregas.'**
  String get homeNoPeriodBody;

  /// No description provided for @homeCreatePeriod.
  ///
  /// In es, this message translates to:
  /// **'Crear periodo'**
  String get homeCreatePeriod;

  /// No description provided for @homeViewSchedule.
  ///
  /// In es, this message translates to:
  /// **'Ver horario'**
  String get homeViewSchedule;

  /// No description provided for @homeThisWeek.
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get homeThisWeek;

  /// No description provided for @homeUpcomingTitle.
  ///
  /// In es, this message translates to:
  /// **'Próximas entregas'**
  String get homeUpcomingTitle;

  /// No description provided for @homeUpcomingEmpty.
  ///
  /// In es, this message translates to:
  /// **'Cuando agregues tareas o exámenes, los verás aquí.'**
  String get homeUpcomingEmpty;

  /// No description provided for @statClassesToday.
  ///
  /// In es, this message translates to:
  /// **'Clases hoy'**
  String get statClassesToday;

  /// No description provided for @statUpcomingDeadlines.
  ///
  /// In es, this message translates to:
  /// **'Entregas próximas'**
  String get statUpcomingDeadlines;

  /// No description provided for @statPendingTasks.
  ///
  /// In es, this message translates to:
  /// **'Tareas pendientes'**
  String get statPendingTasks;

  /// No description provided for @statRemindersToday.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios hoy'**
  String get statRemindersToday;

  /// No description provided for @rhythmTitle.
  ///
  /// In es, this message translates to:
  /// **'Ritmo académico'**
  String get rhythmTitle;

  /// No description provided for @rhythmSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Trabajo completado cada semana'**
  String get rhythmSubtitle;

  /// No description provided for @rhythmEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay impulso'**
  String get rhythmEmptyTitle;

  /// No description provided for @rhythmEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Completa tareas, exámenes o recordatorios y tu ritmo semanal aparecerá aquí.'**
  String get rhythmEmptyBody;

  /// No description provided for @railToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get railToday;

  /// No description provided for @railNothingTitle.
  ///
  /// In es, this message translates to:
  /// **'Nada programado'**
  String get railNothingTitle;

  /// No description provided for @railNothingBody.
  ///
  /// In es, this message translates to:
  /// **'No hay eventos en este día.'**
  String get railNothingBody;

  /// No description provided for @railPreviousMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get railPreviousMonth;

  /// No description provided for @railNextMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes siguiente'**
  String get railNextMonth;

  /// No description provided for @exploreIntro.
  ///
  /// In es, this message translates to:
  /// **'Todos los módulos de StudyBoard, en un solo lugar.'**
  String get exploreIntro;

  /// No description provided for @exploreQuickAccess.
  ///
  /// In es, this message translates to:
  /// **'Acceso rápido'**
  String get exploreQuickAccess;

  /// No description provided for @exploreScheduleGroup.
  ///
  /// In es, this message translates to:
  /// **'Horario'**
  String get exploreScheduleGroup;

  /// No description provided for @exploreAcademic.
  ///
  /// In es, this message translates to:
  /// **'Académico'**
  String get exploreAcademic;

  /// No description provided for @exploreTools.
  ///
  /// In es, this message translates to:
  /// **'Herramientas'**
  String get exploreTools;

  /// No description provided for @moduleExams.
  ///
  /// In es, this message translates to:
  /// **'Exámenes'**
  String get moduleExams;

  /// No description provided for @moduleExamTimeline.
  ///
  /// In es, this message translates to:
  /// **'Cronología de exámenes'**
  String get moduleExamTimeline;

  /// No description provided for @moduleStudyGroups.
  ///
  /// In es, this message translates to:
  /// **'Grupos de estudio'**
  String get moduleStudyGroups;

  /// No description provided for @moduleNotes.
  ///
  /// In es, this message translates to:
  /// **'Apuntes'**
  String get moduleNotes;

  /// No description provided for @moduleTasks.
  ///
  /// In es, this message translates to:
  /// **'Tareas'**
  String get moduleTasks;

  /// No description provided for @moduleReminders.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios'**
  String get moduleReminders;

  /// No description provided for @moduleClassSchedules.
  ///
  /// In es, this message translates to:
  /// **'Horarios de clase'**
  String get moduleClassSchedules;

  /// No description provided for @moduleAcademicYear.
  ///
  /// In es, this message translates to:
  /// **'Año académico'**
  String get moduleAcademicYear;

  /// No description provided for @moduleBreaks.
  ///
  /// In es, this message translates to:
  /// **'Recesos'**
  String get moduleBreaks;

  /// No description provided for @moduleGrades.
  ///
  /// In es, this message translates to:
  /// **'Calificaciones'**
  String get moduleGrades;

  /// No description provided for @moduleComparePeriods.
  ///
  /// In es, this message translates to:
  /// **'Comparar periodos y promedio'**
  String get moduleComparePeriods;

  /// No description provided for @moduleSubjects.
  ///
  /// In es, this message translates to:
  /// **'Materias'**
  String get moduleSubjects;

  /// No description provided for @moduleTeachers.
  ///
  /// In es, this message translates to:
  /// **'Profesores'**
  String get moduleTeachers;

  /// No description provided for @moduleFocusTimer.
  ///
  /// In es, this message translates to:
  /// **'Temporizador de enfoque'**
  String get moduleFocusTimer;

  /// No description provided for @moduleAgendas.
  ///
  /// In es, this message translates to:
  /// **'Agendas'**
  String get moduleAgendas;

  /// No description provided for @moduleAttendance.
  ///
  /// In es, this message translates to:
  /// **'Asistencia'**
  String get moduleAttendance;

  /// No description provided for @moduleGradeCalculator.
  ///
  /// In es, this message translates to:
  /// **'Calculadora de calificaciones'**
  String get moduleGradeCalculator;

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'StudyBoard funciona sin cuenta y guarda todo en este dispositivo.'**
  String get settingsSubtitle;

  /// No description provided for @settingsAccountlessTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin cuenta, sin nube'**
  String get settingsAccountlessTitle;

  /// No description provided for @settingsAccountlessBody.
  ///
  /// In es, this message translates to:
  /// **'No necesitas correo ni contraseña. Tus datos se quedan aquí.'**
  String get settingsAccountlessBody;

  /// No description provided for @appearanceSection.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get appearanceSection;

  /// No description provided for @themeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @languageLabel.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get languageLabel;

  /// No description provided for @languageSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get languageSystem;

  /// No description provided for @languageSpanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageEnglish.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @dataSection.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get dataSection;

  /// No description provided for @dataPeriodsTitle.
  ///
  /// In es, this message translates to:
  /// **'Periodos académicos'**
  String get dataPeriodsTitle;

  /// No description provided for @dataPeriodsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Crea, edita y activa tus periodos.'**
  String get dataPeriodsSubtitle;

  /// No description provided for @aboutSection.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get aboutSection;

  /// No description provided for @aboutDescription.
  ///
  /// In es, this message translates to:
  /// **'Planificador académico open source para bachillerato y universidad. Local-first, sin cuentas y con licencia GPL-3.0-or-later.'**
  String get aboutDescription;

  /// No description provided for @versionLabel.
  ///
  /// In es, this message translates to:
  /// **'Versión'**
  String get versionLabel;

  /// No description provided for @licenseLabel.
  ///
  /// In es, this message translates to:
  /// **'Licencia'**
  String get licenseLabel;

  /// No description provided for @licenseValue.
  ///
  /// In es, this message translates to:
  /// **'GPL-3.0-or-later'**
  String get licenseValue;

  /// No description provided for @periodsTitle.
  ///
  /// In es, this message translates to:
  /// **'Periodos académicos'**
  String get periodsTitle;

  /// No description provided for @periodsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Un periodo reúne tus materias, tu horario y tus entregas.'**
  String get periodsSubtitle;

  /// No description provided for @periodNewButton.
  ///
  /// In es, this message translates to:
  /// **'Nuevo periodo'**
  String get periodNewButton;

  /// No description provided for @periodFormCreateTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo periodo'**
  String get periodFormCreateTitle;

  /// No description provided for @periodFormEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar periodo'**
  String get periodFormEditTitle;

  /// No description provided for @periodFormCreateSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ponle nombre y fechas. Podrás cambiarlo cuando quieras.'**
  String get periodFormCreateSubtitle;

  /// No description provided for @periodFormEditSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Actualiza el nombre, el tipo o las fechas de este periodo.'**
  String get periodFormEditSubtitle;

  /// No description provided for @periodName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get periodName;

  /// No description provided for @periodNameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. 2026-2027 o 2026-2'**
  String get periodNameHint;

  /// No description provided for @periodKind.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get periodKind;

  /// No description provided for @periodKindSchoolYear.
  ///
  /// In es, this message translates to:
  /// **'Año escolar'**
  String get periodKindSchoolYear;

  /// No description provided for @periodKindSemester.
  ///
  /// In es, this message translates to:
  /// **'Semestre'**
  String get periodKindSemester;

  /// No description provided for @periodKindTrimester.
  ///
  /// In es, this message translates to:
  /// **'Trimestre'**
  String get periodKindTrimester;

  /// No description provided for @periodKindQuarter.
  ///
  /// In es, this message translates to:
  /// **'Cuatrimestre'**
  String get periodKindQuarter;

  /// No description provided for @periodKindOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get periodKindOther;

  /// No description provided for @periodStartDate.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get periodStartDate;

  /// No description provided for @periodEndDate.
  ///
  /// In es, this message translates to:
  /// **'Fin'**
  String get periodEndDate;

  /// No description provided for @periodSelectStart.
  ///
  /// In es, this message translates to:
  /// **'Elegir fecha de inicio'**
  String get periodSelectStart;

  /// No description provided for @periodSelectEnd.
  ///
  /// In es, this message translates to:
  /// **'Elegir fecha de fin'**
  String get periodSelectEnd;

  /// No description provided for @periodDateRange.
  ///
  /// In es, this message translates to:
  /// **'Del {start} al {end}'**
  String periodDateRange(String start, String end);

  /// No description provided for @periodActiveBadge.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get periodActiveBadge;

  /// No description provided for @periodActivate.
  ///
  /// In es, this message translates to:
  /// **'Activar'**
  String get periodActivate;

  /// No description provided for @periodActivateSwitch.
  ///
  /// In es, this message translates to:
  /// **'Marcar como periodo activo'**
  String get periodActivateSwitch;

  /// No description provided for @periodFirstActiveNote.
  ///
  /// In es, this message translates to:
  /// **'Será tu periodo activo. Puedes cambiar de periodo cuando quieras.'**
  String get periodFirstActiveNote;

  /// No description provided for @periodActiveNote.
  ///
  /// In es, this message translates to:
  /// **'Este es tu periodo activo.'**
  String get periodActiveNote;

  /// No description provided for @periodOptionsTooltip.
  ///
  /// In es, this message translates to:
  /// **'Opciones del periodo'**
  String get periodOptionsTooltip;

  /// No description provided for @periodEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Empieza por tu periodo académico'**
  String get periodEmptyTitle;

  /// No description provided for @periodEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Puedes crear un año escolar, un semestre o un trimestre. Todo lo demás se acomoda alrededor.'**
  String get periodEmptyBody;

  /// No description provided for @periodEmptyAction.
  ///
  /// In es, this message translates to:
  /// **'Crear primer periodo'**
  String get periodEmptyAction;

  /// No description provided for @periodNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para el periodo.'**
  String get periodNameRequired;

  /// No description provided for @periodNameTooLong.
  ///
  /// In es, this message translates to:
  /// **'El nombre no puede superar los 80 caracteres.'**
  String get periodNameTooLong;

  /// No description provided for @periodNameDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Ya existe un periodo con ese nombre.'**
  String get periodNameDuplicate;

  /// No description provided for @periodInvalidRange.
  ///
  /// In es, this message translates to:
  /// **'La fecha de fin debe ser igual o posterior a la de inicio.'**
  String get periodInvalidRange;

  /// No description provided for @periodHasSubjects.
  ///
  /// In es, this message translates to:
  /// **'No se puede eliminar un periodo con materias. Elimina o mueve sus materias primero.'**
  String get periodHasSubjects;

  /// No description provided for @periodDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»?'**
  String periodDeleteTitle(String name);

  /// No description provided for @periodDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'El periodo se quitará de tu planificador. Esta acción no se puede deshacer.'**
  String get periodDeleteBody;

  /// No description provided for @periodDeleteActiveBody.
  ///
  /// In es, this message translates to:
  /// **'Es tu periodo activo. Si lo eliminas, otro de tus periodos pasará a estar activo.'**
  String get periodDeleteActiveBody;

  /// No description provided for @periodDurationDays.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 día} other{{count} días}}'**
  String periodDurationDays(int count);

  /// No description provided for @periodSaved.
  ///
  /// In es, this message translates to:
  /// **'Periodo guardado.'**
  String get periodSaved;

  /// No description provided for @periodDeleted.
  ///
  /// In es, this message translates to:
  /// **'Periodo eliminado.'**
  String get periodDeleted;

  /// No description provided for @periodActivated.
  ///
  /// In es, this message translates to:
  /// **'Periodo activado.'**
  String get periodActivated;

  /// No description provided for @periodActionError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos completar la acción. Inténtalo de nuevo.'**
  String get periodActionError;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @genericError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos guardar el cambio. Lo anterior sigue intacto.'**
  String get genericError;

  /// No description provided for @subjectsTitle.
  ///
  /// In es, this message translates to:
  /// **'Tus materias'**
  String get subjectsTitle;

  /// No description provided for @subjectsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Organiza tus materias con color, profesor y periodo.'**
  String get subjectsSubtitle;

  /// No description provided for @subjectNewButton.
  ///
  /// In es, this message translates to:
  /// **'Nueva materia'**
  String get subjectNewButton;

  /// No description provided for @subjectEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay materias'**
  String get subjectEmptyTitle;

  /// No description provided for @subjectEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Agrega tu primera materia para empezar a organizar horarios, tareas y calificaciones.'**
  String get subjectEmptyBody;

  /// No description provided for @subjectEmptyAction.
  ///
  /// In es, this message translates to:
  /// **'Crear primera materia'**
  String get subjectEmptyAction;

  /// No description provided for @subjectFormCreateTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva materia'**
  String get subjectFormCreateTitle;

  /// No description provided for @subjectFormCreateSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Se guardará en tu periodo activo.'**
  String get subjectFormCreateSubtitle;

  /// No description provided for @subjectFormEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar materia'**
  String get subjectFormEditTitle;

  /// No description provided for @subjectFormEditSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cambia el nombre, el profesor o el color.'**
  String get subjectFormEditSubtitle;

  /// No description provided for @subjectName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get subjectName;

  /// No description provided for @subjectNameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Cálculo diferencial'**
  String get subjectNameHint;

  /// No description provided for @subjectNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para la materia.'**
  String get subjectNameRequired;

  /// No description provided for @subjectNameTooLong.
  ///
  /// In es, this message translates to:
  /// **'El nombre no puede superar los 120 caracteres.'**
  String get subjectNameTooLong;

  /// No description provided for @subjectNameDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes una materia con ese nombre en este periodo.'**
  String get subjectNameDuplicate;

  /// No description provided for @subjectTeacher.
  ///
  /// In es, this message translates to:
  /// **'Profesor (opcional)'**
  String get subjectTeacher;

  /// No description provided for @subjectTeacherHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Dra. Laura Gómez'**
  String get subjectTeacherHint;

  /// No description provided for @subjectColor.
  ///
  /// In es, this message translates to:
  /// **'Color'**
  String get subjectColor;

  /// No description provided for @subjectSaved.
  ///
  /// In es, this message translates to:
  /// **'Materia guardada.'**
  String get subjectSaved;

  /// No description provided for @subjectDeleted.
  ///
  /// In es, this message translates to:
  /// **'Materia eliminada.'**
  String get subjectDeleted;

  /// No description provided for @subjectInUse.
  ///
  /// In es, this message translates to:
  /// **'No se puede eliminar: tiene clases, tareas o registros asociados.'**
  String get subjectInUse;

  /// No description provided for @subjectDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»?'**
  String subjectDeleteTitle(String name);

  /// No description provided for @subjectDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'La materia se quitará de tu planificador. Las clases y entregas asociadas deben eliminarse o moverse antes.'**
  String get subjectDeleteBody;

  /// No description provided for @subjectNoPeriod.
  ///
  /// In es, this message translates to:
  /// **'Crea o activa un periodo antes de agregar materias.'**
  String get subjectNoPeriod;

  /// No description provided for @subjectNoTeacher.
  ///
  /// In es, this message translates to:
  /// **'Sin profesor asignado'**
  String get subjectNoTeacher;

  /// No description provided for @subjectOptionsTooltip.
  ///
  /// In es, this message translates to:
  /// **'Opciones de la materia'**
  String get subjectOptionsTooltip;

  /// No description provided for @subjectCardClasses.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin clases} =1{1 clase} other{{count} clases}}'**
  String subjectCardClasses(int count);

  /// No description provided for @subjectCardPending.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin pendientes} =1{1 pendiente} other{{count} pendientes}}'**
  String subjectCardPending(int count);

  /// No description provided for @sidebarMoreSubjects.
  ///
  /// In es, this message translates to:
  /// **'+{count} más'**
  String sidebarMoreSubjects(int count);

  /// No description provided for @scheduleSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Organiza tus clases en vistas de día, semana y mes.'**
  String get scheduleSubtitle;

  /// No description provided for @scheduleNewButton.
  ///
  /// In es, this message translates to:
  /// **'Nueva clase'**
  String get scheduleNewButton;

  /// No description provided for @classNoSubjects.
  ///
  /// In es, this message translates to:
  /// **'Primero crea una materia para poder agregar clases.'**
  String get classNoSubjects;

  /// No description provided for @classEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu horario está vacío'**
  String get classEmptyTitle;

  /// No description provided for @classEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Agrega tus clases con día, hora y aula para verlas aquí.'**
  String get classEmptyBody;

  /// No description provided for @classEmptyAction.
  ///
  /// In es, this message translates to:
  /// **'Agregar primera clase'**
  String get classEmptyAction;

  /// No description provided for @scheduleViewDay.
  ///
  /// In es, this message translates to:
  /// **'Día'**
  String get scheduleViewDay;

  /// No description provided for @scheduleViewWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get scheduleViewWeek;

  /// No description provided for @scheduleViewMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get scheduleViewMonth;

  /// No description provided for @scheduleEditHint.
  ///
  /// In es, this message translates to:
  /// **'Toca un bloque para editarlo o eliminarlo.'**
  String get scheduleEditHint;

  /// No description provided for @scheduleHourLabel.
  ///
  /// In es, this message translates to:
  /// **'{hour}:00'**
  String scheduleHourLabel(int hour);

  /// No description provided for @scheduleNoClassesDay.
  ///
  /// In es, this message translates to:
  /// **'No tienes clases este día.'**
  String get scheduleNoClassesDay;

  /// No description provided for @scheduleTimeRange.
  ///
  /// In es, this message translates to:
  /// **'{start} – {end}'**
  String scheduleTimeRange(String start, String end);

  /// No description provided for @classFormCreateTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva clase'**
  String get classFormCreateTitle;

  /// No description provided for @classFormCreateSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Se repetirá cada semana en tu horario.'**
  String get classFormCreateSubtitle;

  /// No description provided for @classFormEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar clase'**
  String get classFormEditTitle;

  /// No description provided for @classFormEditSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ajusta la materia, el día o el horario.'**
  String get classFormEditSubtitle;

  /// No description provided for @classSubject.
  ///
  /// In es, this message translates to:
  /// **'Materia'**
  String get classSubject;

  /// No description provided for @classSubjectMissing.
  ///
  /// In es, this message translates to:
  /// **'Escribe o elige una materia para la clase.'**
  String get classSubjectMissing;

  /// No description provided for @classWeekday.
  ///
  /// In es, this message translates to:
  /// **'Día'**
  String get classWeekday;

  /// No description provided for @classStartTime.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get classStartTime;

  /// No description provided for @classEndTime.
  ///
  /// In es, this message translates to:
  /// **'Fin'**
  String get classEndTime;

  /// No description provided for @classRoom.
  ///
  /// In es, this message translates to:
  /// **'Aula (opcional)'**
  String get classRoom;

  /// No description provided for @classRoomHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Aula 204'**
  String get classRoomHint;

  /// No description provided for @classInvalidTime.
  ///
  /// In es, this message translates to:
  /// **'La hora de fin debe ser posterior a la de inicio.'**
  String get classInvalidTime;

  /// No description provided for @classOverlap.
  ///
  /// In es, this message translates to:
  /// **'Se cruza con otra clase de ese día.'**
  String get classOverlap;

  /// No description provided for @classSaved.
  ///
  /// In es, this message translates to:
  /// **'Clase guardada.'**
  String get classSaved;

  /// No description provided for @classDeleted.
  ///
  /// In es, this message translates to:
  /// **'Clase eliminada.'**
  String get classDeleted;

  /// No description provided for @classDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar esta clase?'**
  String get classDeleteTitle;

  /// No description provided for @classDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'La clase se quitará de tu horario semanal.'**
  String get classDeleteBody;

  /// No description provided for @agendaSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tareas, exámenes y recordatorios organizados por día.'**
  String get agendaSubtitle;

  /// No description provided for @agendaEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu agenda está despejada'**
  String get agendaEmptyTitle;

  /// No description provided for @agendaEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Agrega una tarea o un examen para empezar a planear tus entregas.'**
  String get agendaEmptyBody;

  /// No description provided for @agendaEmptyAction.
  ///
  /// In es, this message translates to:
  /// **'Agregar primera entrega'**
  String get agendaEmptyAction;

  /// No description provided for @agendaFiltersAll.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get agendaFiltersAll;

  /// No description provided for @agendaFilterTasks.
  ///
  /// In es, this message translates to:
  /// **'Tareas'**
  String get agendaFilterTasks;

  /// No description provided for @agendaFilterExams.
  ///
  /// In es, this message translates to:
  /// **'Exámenes'**
  String get agendaFilterExams;

  /// No description provided for @agendaFilterDone.
  ///
  /// In es, this message translates to:
  /// **'Completadas'**
  String get agendaFilterDone;

  /// No description provided for @agendaToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get agendaToday;

  /// No description provided for @agendaTomorrow.
  ///
  /// In es, this message translates to:
  /// **'Mañana'**
  String get agendaTomorrow;

  /// No description provided for @agendaOverdueTitle.
  ///
  /// In es, this message translates to:
  /// **'Vencidas'**
  String get agendaOverdueTitle;

  /// No description provided for @agendaOverdueEmpty.
  ///
  /// In es, this message translates to:
  /// **'Nada vencido. Vas al día.'**
  String get agendaOverdueEmpty;

  /// No description provided for @agendaRemindersTitle.
  ///
  /// In es, this message translates to:
  /// **'Próximos recordatorios'**
  String get agendaRemindersTitle;

  /// No description provided for @agendaNoReminders.
  ///
  /// In es, this message translates to:
  /// **'No tienes recordatorios programados.'**
  String get agendaNoReminders;

  /// No description provided for @agendaReminderHint.
  ///
  /// In es, this message translates to:
  /// **'Los recordatorios se guardan contigo y se muestran aquí según su fecha.'**
  String get agendaReminderHint;

  /// No description provided for @agendaNoMatches.
  ///
  /// In es, this message translates to:
  /// **'No hay elementos con este filtro.'**
  String get agendaNoMatches;

  /// No description provided for @agendaNoSubject.
  ///
  /// In es, this message translates to:
  /// **'Sin materia'**
  String get agendaNoSubject;

  /// No description provided for @markDone.
  ///
  /// In es, this message translates to:
  /// **'Marcar como completada'**
  String get markDone;

  /// No description provided for @markPending.
  ///
  /// In es, this message translates to:
  /// **'Marcar como pendiente'**
  String get markPending;

  /// No description provided for @kindTask.
  ///
  /// In es, this message translates to:
  /// **'Tarea'**
  String get kindTask;

  /// No description provided for @kindExam.
  ///
  /// In es, this message translates to:
  /// **'Examen'**
  String get kindExam;

  /// No description provided for @kindOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get kindOther;

  /// No description provided for @priorityNone.
  ///
  /// In es, this message translates to:
  /// **'Sin prioridad'**
  String get priorityNone;

  /// No description provided for @priorityLow.
  ///
  /// In es, this message translates to:
  /// **'Baja'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In es, this message translates to:
  /// **'Media'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In es, this message translates to:
  /// **'Alta'**
  String get priorityHigh;

  /// No description provided for @assessmentFormCreateTaskTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva tarea'**
  String get assessmentFormCreateTaskTitle;

  /// No description provided for @assessmentFormCreateExamTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo examen'**
  String get assessmentFormCreateExamTitle;

  /// No description provided for @assessmentFormEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar entrega'**
  String get assessmentFormEditTitle;

  /// No description provided for @assessmentFormCreateSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Agrega los detalles y no se te olvidará.'**
  String get assessmentFormCreateSubtitle;

  /// No description provided for @assessmentFormEditSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Actualiza la fecha, la prioridad o la nota.'**
  String get assessmentFormEditSubtitle;

  /// No description provided for @assessmentKind.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get assessmentKind;

  /// No description provided for @assessmentTitle.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get assessmentTitle;

  /// No description provided for @assessmentTitleHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Ensayo final de historia'**
  String get assessmentTitleHint;

  /// No description provided for @assessmentTitleRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un título.'**
  String get assessmentTitleRequired;

  /// No description provided for @assessmentTitleTooLong.
  ///
  /// In es, this message translates to:
  /// **'El título no puede superar los 160 caracteres.'**
  String get assessmentTitleTooLong;

  /// No description provided for @assessmentSubject.
  ///
  /// In es, this message translates to:
  /// **'Materia'**
  String get assessmentSubject;

  /// No description provided for @assessmentSubjectMissing.
  ///
  /// In es, this message translates to:
  /// **'Elige una materia.'**
  String get assessmentSubjectMissing;

  /// No description provided for @assessmentDueDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de entrega'**
  String get assessmentDueDate;

  /// No description provided for @assessmentDueTime.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get assessmentDueTime;

  /// No description provided for @assessmentAllDay.
  ///
  /// In es, this message translates to:
  /// **'Todo el día'**
  String get assessmentAllDay;

  /// No description provided for @assessmentPriority.
  ///
  /// In es, this message translates to:
  /// **'Prioridad'**
  String get assessmentPriority;

  /// No description provided for @assessmentReminder.
  ///
  /// In es, this message translates to:
  /// **'Recordatorio'**
  String get assessmentReminder;

  /// No description provided for @reminderNone.
  ///
  /// In es, this message translates to:
  /// **'Sin recordatorio'**
  String get reminderNone;

  /// No description provided for @reminderOneHour.
  ///
  /// In es, this message translates to:
  /// **'1 hora antes'**
  String get reminderOneHour;

  /// No description provided for @reminderOneDay.
  ///
  /// In es, this message translates to:
  /// **'1 día antes'**
  String get reminderOneDay;

  /// No description provided for @assessmentGrade.
  ///
  /// In es, this message translates to:
  /// **'Calificación (opcional)'**
  String get assessmentGrade;

  /// No description provided for @assessmentGradeHint.
  ///
  /// In es, this message translates to:
  /// **'Puedes agregarla ahora o más tarde desde el mismo formulario.'**
  String get assessmentGradeHint;

  /// No description provided for @assessmentScore.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get assessmentScore;

  /// No description provided for @assessmentMaxScore.
  ///
  /// In es, this message translates to:
  /// **'Máximo'**
  String get assessmentMaxScore;

  /// No description provided for @assessmentWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get assessmentWeight;

  /// No description provided for @assessmentInvalidGrade.
  ///
  /// In es, this message translates to:
  /// **'Revisa la nota: debe ser un número válido y el máximo y el peso deben ser mayores que cero.'**
  String get assessmentInvalidGrade;

  /// No description provided for @assessmentNotes.
  ///
  /// In es, this message translates to:
  /// **'Notas (opcional)'**
  String get assessmentNotes;

  /// No description provided for @assessmentNotesHint.
  ///
  /// In es, this message translates to:
  /// **'Instrucciones, temas o enlaces de estudio'**
  String get assessmentNotesHint;

  /// No description provided for @assessmentSaved.
  ///
  /// In es, this message translates to:
  /// **'Entrega guardada.'**
  String get assessmentSaved;

  /// No description provided for @assessmentDeleted.
  ///
  /// In es, this message translates to:
  /// **'Entrega eliminada.'**
  String get assessmentDeleted;

  /// No description provided for @assessmentDone.
  ///
  /// In es, this message translates to:
  /// **'Entrega completada.'**
  String get assessmentDone;

  /// No description provided for @assessmentPending.
  ///
  /// In es, this message translates to:
  /// **'Entrega marcada como pendiente.'**
  String get assessmentPending;

  /// No description provided for @assessmentOptionsTooltip.
  ///
  /// In es, this message translates to:
  /// **'Opciones de la entrega'**
  String get assessmentOptionsTooltip;

  /// No description provided for @assessmentDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{title}»?'**
  String assessmentDeleteTitle(String title);

  /// No description provided for @assessmentDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'La entrega y sus recordatorios se quitarán de tu agenda.'**
  String get assessmentDeleteBody;

  /// No description provided for @gradesTitle.
  ///
  /// In es, this message translates to:
  /// **'Calificaciones'**
  String get gradesTitle;

  /// No description provided for @gradesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Promedios ponderados por materia y una calculadora rápida.'**
  String get gradesSubtitle;

  /// No description provided for @gradesOverall.
  ///
  /// In es, this message translates to:
  /// **'Promedio general'**
  String get gradesOverall;

  /// No description provided for @gradesGradedItems.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin notas registradas} =1{1 entrega con nota} other{{count} entregas con nota}}'**
  String gradesGradedItems(int count);

  /// No description provided for @gradesPerSubject.
  ///
  /// In es, this message translates to:
  /// **'Promedio por materia'**
  String get gradesPerSubject;

  /// No description provided for @gradesNoGradesTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay notas'**
  String get gradesNoGradesTitle;

  /// No description provided for @gradesNoGradesBody.
  ///
  /// In es, this message translates to:
  /// **'Agrega una calificación a una tarea o examen y verás aquí tu promedio ponderado.'**
  String get gradesNoGradesBody;

  /// No description provided for @gradesCalculatorTitle.
  ///
  /// In es, this message translates to:
  /// **'Calculadora de calificaciones'**
  String get gradesCalculatorTitle;

  /// No description provided for @gradesCalculatorSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Prueba escenarios con nota, máximo y peso para cada componente.'**
  String get gradesCalculatorSubtitle;

  /// No description provided for @gradesScore.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get gradesScore;

  /// No description provided for @gradesMax.
  ///
  /// In es, this message translates to:
  /// **'Máximo'**
  String get gradesMax;

  /// No description provided for @gradesWeightLabel.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get gradesWeightLabel;

  /// No description provided for @gradesAddComponent.
  ///
  /// In es, this message translates to:
  /// **'Agregar componente'**
  String get gradesAddComponent;

  /// No description provided for @gradesRemoveComponent.
  ///
  /// In es, this message translates to:
  /// **'Quitar componente'**
  String get gradesRemoveComponent;

  /// No description provided for @gradesResult.
  ///
  /// In es, this message translates to:
  /// **'Resultado'**
  String get gradesResult;

  /// No description provided for @gradesNoResult.
  ///
  /// In es, this message translates to:
  /// **'Completa al menos una nota para ver el resultado ponderado.'**
  String get gradesNoResult;

  /// No description provided for @attendanceTitle.
  ///
  /// In es, this message translates to:
  /// **'Asistencia'**
  String get attendanceTitle;

  /// No description provided for @attendanceSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Registra tu asistencia por materia y consulta tus porcentajes.'**
  String get attendanceSubtitle;

  /// No description provided for @attendanceNoSubjectsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin materias para registrar'**
  String get attendanceNoSubjectsTitle;

  /// No description provided for @attendanceNoSubjectsBody.
  ///
  /// In es, this message translates to:
  /// **'Crea una materia y vuelve aquí para marcar tu asistencia.'**
  String get attendanceNoSubjectsBody;

  /// No description provided for @attendanceOverall.
  ///
  /// In es, this message translates to:
  /// **'Asistencia general'**
  String get attendanceOverall;

  /// No description provided for @attendanceRecords.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin registros} =1{1 registro} other{{count} registros}}'**
  String attendanceRecords(int count);

  /// No description provided for @attendanceRate.
  ///
  /// In es, this message translates to:
  /// **'Asistencia: {rate}%'**
  String attendanceRate(String rate);

  /// No description provided for @attendanceNoRecords.
  ///
  /// In es, this message translates to:
  /// **'Sin registros todavía'**
  String get attendanceNoRecords;

  /// No description provided for @attendanceToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get attendanceToday;

  /// No description provided for @attendanceDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de asistencia'**
  String get attendanceDate;

  /// No description provided for @attendancePrevDay.
  ///
  /// In es, this message translates to:
  /// **'Día anterior'**
  String get attendancePrevDay;

  /// No description provided for @attendanceNextDay.
  ///
  /// In es, this message translates to:
  /// **'Día siguiente'**
  String get attendanceNextDay;

  /// No description provided for @attendancePresent.
  ///
  /// In es, this message translates to:
  /// **'Presente'**
  String get attendancePresent;

  /// No description provided for @attendanceLate.
  ///
  /// In es, this message translates to:
  /// **'Tarde'**
  String get attendanceLate;

  /// No description provided for @attendanceAbsent.
  ///
  /// In es, this message translates to:
  /// **'Ausente'**
  String get attendanceAbsent;

  /// No description provided for @attendanceExcused.
  ///
  /// In es, this message translates to:
  /// **'Justificada'**
  String get attendanceExcused;

  /// No description provided for @attendanceHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial reciente'**
  String get attendanceHistory;

  /// No description provided for @attendanceNoHistory.
  ///
  /// In es, this message translates to:
  /// **'Cuando marques asistencia, verás el historial aquí.'**
  String get attendanceNoHistory;

  /// No description provided for @attendanceSaved.
  ///
  /// In es, this message translates to:
  /// **'Asistencia guardada.'**
  String get attendanceSaved;

  /// No description provided for @attendanceCleared.
  ///
  /// In es, this message translates to:
  /// **'Registro de asistencia quitado.'**
  String get attendanceCleared;

  /// No description provided for @attendanceClear.
  ///
  /// In es, this message translates to:
  /// **'Quitar registro'**
  String get attendanceClear;

  /// No description provided for @focusTitle.
  ///
  /// In es, this message translates to:
  /// **'Temporizador de enfoque'**
  String get focusTitle;

  /// No description provided for @focusSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Concéntrate en una tarea y registra tu tiempo de estudio.'**
  String get focusSubtitle;

  /// No description provided for @focusModeFocus.
  ///
  /// In es, this message translates to:
  /// **'Enfoque'**
  String get focusModeFocus;

  /// No description provided for @focusModeShort.
  ///
  /// In es, this message translates to:
  /// **'Descanso corto'**
  String get focusModeShort;

  /// No description provided for @focusModeLong.
  ///
  /// In es, this message translates to:
  /// **'Descanso largo'**
  String get focusModeLong;

  /// No description provided for @focusStart.
  ///
  /// In es, this message translates to:
  /// **'Iniciar'**
  String get focusStart;

  /// No description provided for @focusPause.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get focusPause;

  /// No description provided for @focusResume.
  ///
  /// In es, this message translates to:
  /// **'Reanudar'**
  String get focusResume;

  /// No description provided for @focusReset.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar'**
  String get focusReset;

  /// No description provided for @focusSaveProgress.
  ///
  /// In es, this message translates to:
  /// **'Guardar avance'**
  String get focusSaveProgress;

  /// No description provided for @focusSubject.
  ///
  /// In es, this message translates to:
  /// **'Materia (opcional)'**
  String get focusSubject;

  /// No description provided for @focusNoSubject.
  ///
  /// In es, this message translates to:
  /// **'Sin materia'**
  String get focusNoSubject;

  /// No description provided for @focusSessionSaved.
  ///
  /// In es, this message translates to:
  /// **'Sesión de enfoque guardada.'**
  String get focusSessionSaved;

  /// No description provided for @focusProgressSaved.
  ///
  /// In es, this message translates to:
  /// **'Avance guardado.'**
  String get focusProgressSaved;

  /// No description provided for @focusMinutesToday.
  ///
  /// In es, this message translates to:
  /// **'Minutos hoy'**
  String get focusMinutesToday;

  /// No description provided for @focusSessionsCount.
  ///
  /// In es, this message translates to:
  /// **'Sesiones'**
  String get focusSessionsCount;

  /// No description provided for @focusHistory.
  ///
  /// In es, this message translates to:
  /// **'Sesiones recientes'**
  String get focusHistory;

  /// No description provided for @focusHistoryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay sesiones guardadas.'**
  String get focusHistoryEmpty;

  /// No description provided for @focusMinutesShort.
  ///
  /// In es, this message translates to:
  /// **'{count} min'**
  String focusMinutesShort(int count);

  /// No description provided for @focusCompletedTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Buen trabajo!'**
  String get focusCompletedTitle;

  /// No description provided for @focusCompletedBody.
  ///
  /// In es, this message translates to:
  /// **'Guardamos tu sesión de enfoque.'**
  String get focusCompletedBody;

  /// No description provided for @focusBreakHint.
  ///
  /// In es, this message translates to:
  /// **'Los descansos no se guardan como sesiones de enfoque.'**
  String get focusBreakHint;

  /// No description provided for @focusHint.
  ///
  /// In es, this message translates to:
  /// **'Elige un bloque de tiempo y empieza. Puedes pausar o guardar tu avance.'**
  String get focusHint;

  /// No description provided for @dataExportTitle.
  ///
  /// In es, this message translates to:
  /// **'Exportar calendario (.ics)'**
  String get dataExportTitle;

  /// No description provided for @dataExportSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Descarga tus clases, tareas y exámenes para tu calendario.'**
  String get dataExportSubtitle;

  /// No description provided for @exportSaved.
  ///
  /// In es, this message translates to:
  /// **'Calendario exportado en {path}'**
  String exportSaved(String path);

  /// No description provided for @exportEmpty.
  ///
  /// In es, this message translates to:
  /// **'Tu periodo no tiene clases ni entregas para exportar.'**
  String get exportEmpty;

  /// No description provided for @exportError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos exportar el calendario. Inténtalo de nuevo.'**
  String get exportError;

  /// No description provided for @homeClassesTodayTitle.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Hoy no hay clases} =1{1 clase hoy} other{{count} clases hoy}}'**
  String homeClassesTodayTitle(int count);

  /// No description provided for @homeClassesTodayBody.
  ///
  /// In es, this message translates to:
  /// **'Tu horario para hoy está despejado.'**
  String get homeClassesTodayBody;

  /// No description provided for @homeNextClass.
  ///
  /// In es, this message translates to:
  /// **'Próxima clase: {subject} a las {time}'**
  String homeNextClass(String subject, String time);

  /// No description provided for @homeWeekDone.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin trabajo registrado} =1{1 entrega completada esta semana} other{{count} entregas completadas esta semana}}'**
  String homeWeekDone(int count);

  /// No description provided for @homeUpcomingSummary.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Nada pendiente} =1{1 entrega pendiente} other{{count} entregas pendientes}}'**
  String homeUpcomingSummary(int count);

  /// No description provided for @homeNextDue.
  ///
  /// In es, this message translates to:
  /// **'Próxima: {title} · {date}'**
  String homeNextDue(String title, String date);

  /// No description provided for @rhythmFocus.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin sesiones de enfoque} =1{1 sesión de enfoque} other{{count} sesiones de enfoque}}'**
  String rhythmFocus(int count);

  /// No description provided for @rhythmWeekDone.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin entregas completadas} =1{1 entrega completada esta semana} other{{count} entregas completadas esta semana}}'**
  String rhythmWeekDone(int count);

  /// No description provided for @homeClassesDoneBody.
  ///
  /// In es, this message translates to:
  /// **'Ya terminaron tus clases de hoy.'**
  String get homeClassesDoneBody;

  /// No description provided for @breaksTitle.
  ///
  /// In es, this message translates to:
  /// **'Recesos'**
  String get breaksTitle;

  /// No description provided for @breaksSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Vacaciones y pausas del periodo activo.'**
  String get breaksSubtitle;

  /// No description provided for @breaksNewButton.
  ///
  /// In es, this message translates to:
  /// **'Nuevo receso'**
  String get breaksNewButton;

  /// No description provided for @breaksFormCreateTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo receso'**
  String get breaksFormCreateTitle;

  /// No description provided for @breaksFormEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar receso'**
  String get breaksFormEditTitle;

  /// No description provided for @breaksFormSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Las clases dentro de estas fechas se ocultan y no se exportan al calendario.'**
  String get breaksFormSubtitle;

  /// No description provided for @breaksNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get breaksNameLabel;

  /// No description provided for @breaksNameHint.
  ///
  /// In es, this message translates to:
  /// **'p. ej., Semana Santa'**
  String get breaksNameHint;

  /// No description provided for @breaksStartLabel.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get breaksStartLabel;

  /// No description provided for @breaksEndLabel.
  ///
  /// In es, this message translates to:
  /// **'Fin'**
  String get breaksEndLabel;

  /// No description provided for @breaksNoteLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota (opcional)'**
  String get breaksNoteLabel;

  /// No description provided for @breaksNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para el receso.'**
  String get breaksNameRequired;

  /// No description provided for @breaksNameTooLong.
  ///
  /// In es, this message translates to:
  /// **'El nombre es demasiado largo.'**
  String get breaksNameTooLong;

  /// No description provided for @breaksInvalidRange.
  ///
  /// In es, this message translates to:
  /// **'La fecha de fin debe ser igual o posterior al inicio.'**
  String get breaksInvalidRange;

  /// No description provided for @breaksSaved.
  ///
  /// In es, this message translates to:
  /// **'Receso guardado.'**
  String get breaksSaved;

  /// No description provided for @breaksDeleted.
  ///
  /// In es, this message translates to:
  /// **'Receso eliminado.'**
  String get breaksDeleted;

  /// No description provided for @breaksDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»?'**
  String breaksDeleteTitle(String name);

  /// No description provided for @breaksDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'Las clases volverán a aparecer en esas fechas.'**
  String get breaksDeleteBody;

  /// No description provided for @breaksEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin recesos'**
  String get breaksEmptyTitle;

  /// No description provided for @breaksEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Añade vacaciones o pausas para ocultar tus clases en esas fechas.'**
  String get breaksEmptyBody;

  /// No description provided for @breaksDays.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 día} other{{count} días}}'**
  String breaksDays(int count);

  /// No description provided for @breaksActiveToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy estás de receso: {name}'**
  String breaksActiveToday(String name);

  /// No description provided for @notesTitle.
  ///
  /// In es, this message translates to:
  /// **'Apuntes'**
  String get notesTitle;

  /// No description provided for @notesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Guarda ideas, resúmenes y archivos de tus materias.'**
  String get notesSubtitle;

  /// No description provided for @notesNewButton.
  ///
  /// In es, this message translates to:
  /// **'Nuevo apunte'**
  String get notesNewButton;

  /// No description provided for @notesFormCreateTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo apunte'**
  String get notesFormCreateTitle;

  /// No description provided for @notesFormEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar apunte'**
  String get notesFormEditTitle;

  /// No description provided for @notesFormSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Se guarda solo en este dispositivo.'**
  String get notesFormSubtitle;

  /// No description provided for @notesTitleLabel.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get notesTitleLabel;

  /// No description provided for @notesTitleRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un título para el apunte.'**
  String get notesTitleRequired;

  /// No description provided for @notesTitleTooLong.
  ///
  /// In es, this message translates to:
  /// **'El título es demasiado largo.'**
  String get notesTitleTooLong;

  /// No description provided for @notesBodyLabel.
  ///
  /// In es, this message translates to:
  /// **'Contenido'**
  String get notesBodyLabel;

  /// No description provided for @notesBodyHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe tus ideas, resúmenes o referencias…'**
  String get notesBodyHint;

  /// No description provided for @notesSubjectLabel.
  ///
  /// In es, this message translates to:
  /// **'Materia (opcional)'**
  String get notesSubjectLabel;

  /// No description provided for @notesNoSubject.
  ///
  /// In es, this message translates to:
  /// **'Sin materia'**
  String get notesNoSubject;

  /// No description provided for @notesSaved.
  ///
  /// In es, this message translates to:
  /// **'Apunte guardado.'**
  String get notesSaved;

  /// No description provided for @notesDeleted.
  ///
  /// In es, this message translates to:
  /// **'Apunte eliminado.'**
  String get notesDeleted;

  /// No description provided for @notesDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»?'**
  String notesDeleteTitle(String name);

  /// No description provided for @notesDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'También se eliminarán sus adjuntos.'**
  String get notesDeleteBody;

  /// No description provided for @notesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin apuntes'**
  String get notesEmptyTitle;

  /// No description provided for @notesEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primer apunte para tenerlo siempre a mano.'**
  String get notesEmptyBody;

  /// No description provided for @notesFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get notesFilterAll;

  /// No description provided for @notesAttachmentsTitle.
  ///
  /// In es, this message translates to:
  /// **'Adjuntos ({count})'**
  String notesAttachmentsTitle(int count);

  /// No description provided for @notesAddAttachment.
  ///
  /// In es, this message translates to:
  /// **'Adjuntar archivo'**
  String get notesAddAttachment;

  /// No description provided for @notesAttachmentAdded.
  ///
  /// In es, this message translates to:
  /// **'Archivo adjuntado.'**
  String get notesAttachmentAdded;

  /// No description provided for @notesAttachmentDeleted.
  ///
  /// In es, this message translates to:
  /// **'Adjunto eliminado.'**
  String get notesAttachmentDeleted;

  /// No description provided for @notesAttachmentTooLarge.
  ///
  /// In es, this message translates to:
  /// **'El archivo supera el límite de 10 MB.'**
  String get notesAttachmentTooLarge;

  /// No description provided for @notesAttachmentEmpty.
  ///
  /// In es, this message translates to:
  /// **'El archivo está vacío.'**
  String get notesAttachmentEmpty;

  /// No description provided for @notesAttachmentSave.
  ///
  /// In es, this message translates to:
  /// **'Descargar'**
  String get notesAttachmentSave;

  /// No description provided for @notesAttachmentSaved.
  ///
  /// In es, this message translates to:
  /// **'Archivo guardado en {location}.'**
  String notesAttachmentSaved(String location);

  /// No description provided for @notesAttachmentDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»?'**
  String notesAttachmentDeleteTitle(String name);

  /// No description provided for @notesUpdated.
  ///
  /// In es, this message translates to:
  /// **'Actualizado {date}'**
  String notesUpdated(String date);

  /// No description provided for @notesAttachmentPickerError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el selector de archivos.'**
  String get notesAttachmentPickerError;

  /// No description provided for @notesAttachmentFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo adjuntar el archivo.'**
  String get notesAttachmentFailed;

  /// No description provided for @notesBodyEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin contenido'**
  String get notesBodyEmpty;

  /// No description provided for @groupsTitle.
  ///
  /// In es, this message translates to:
  /// **'Grupos de estudio'**
  String get groupsTitle;

  /// No description provided for @groupsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Organiza equipos, encuentros y personas de tus materias.'**
  String get groupsSubtitle;

  /// No description provided for @groupsNewButton.
  ///
  /// In es, this message translates to:
  /// **'Nuevo grupo'**
  String get groupsNewButton;

  /// No description provided for @groupsFormCreateTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo grupo'**
  String get groupsFormCreateTitle;

  /// No description provided for @groupsFormEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar grupo'**
  String get groupsFormEditTitle;

  /// No description provided for @groupsFormSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Se guarda solo en este dispositivo.'**
  String get groupsFormSubtitle;

  /// No description provided for @groupsNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get groupsNameLabel;

  /// No description provided for @groupsNameHint.
  ///
  /// In es, this message translates to:
  /// **'p. ej., Cálculo II · equipo 3'**
  String get groupsNameHint;

  /// No description provided for @groupsNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para el grupo.'**
  String get groupsNameRequired;

  /// No description provided for @groupsNameTooLong.
  ///
  /// In es, this message translates to:
  /// **'El nombre es demasiado largo.'**
  String get groupsNameTooLong;

  /// No description provided for @groupsDuplicateName.
  ///
  /// In es, this message translates to:
  /// **'Ya existe un grupo con ese nombre.'**
  String get groupsDuplicateName;

  /// No description provided for @groupsSubjectMissing.
  ///
  /// In es, this message translates to:
  /// **'La materia seleccionada ya no está disponible.'**
  String get groupsSubjectMissing;

  /// No description provided for @groupsSubjectLabel.
  ///
  /// In es, this message translates to:
  /// **'Materia (opcional)'**
  String get groupsSubjectLabel;

  /// No description provided for @groupsNoSubject.
  ///
  /// In es, this message translates to:
  /// **'Sin materia'**
  String get groupsNoSubject;

  /// No description provided for @groupsMeetingLabel.
  ///
  /// In es, this message translates to:
  /// **'Encuentro (opcional)'**
  String get groupsMeetingLabel;

  /// No description provided for @groupsMeetingHint.
  ///
  /// In es, this message translates to:
  /// **'p. ej., Jueves 18:00 · Biblioteca'**
  String get groupsMeetingHint;

  /// No description provided for @groupsDescriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción (opcional)'**
  String get groupsDescriptionLabel;

  /// No description provided for @groupsDescriptionHint.
  ///
  /// In es, this message translates to:
  /// **'Objetivo, temas o acuerdos del grupo…'**
  String get groupsDescriptionHint;

  /// No description provided for @groupsColorLabel.
  ///
  /// In es, this message translates to:
  /// **'Color'**
  String get groupsColorLabel;

  /// No description provided for @groupsSaved.
  ///
  /// In es, this message translates to:
  /// **'Grupo guardado.'**
  String get groupsSaved;

  /// No description provided for @groupsDeleted.
  ///
  /// In es, this message translates to:
  /// **'Grupo eliminado.'**
  String get groupsDeleted;

  /// No description provided for @groupsDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»?'**
  String groupsDeleteTitle(String name);

  /// No description provided for @groupsDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'También se eliminarán sus integrantes.'**
  String get groupsDeleteBody;

  /// No description provided for @groupsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin grupos'**
  String get groupsEmptyTitle;

  /// No description provided for @groupsEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Crea un grupo para organizar encuentros y personas.'**
  String get groupsEmptyBody;

  /// No description provided for @groupsMembersTitle.
  ///
  /// In es, this message translates to:
  /// **'Integrantes ({count})'**
  String groupsMembersTitle(int count);

  /// No description provided for @groupsNoMembers.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay integrantes.'**
  String get groupsNoMembers;

  /// No description provided for @groupsAddMember.
  ///
  /// In es, this message translates to:
  /// **'Agregar integrante'**
  String get groupsAddMember;

  /// No description provided for @groupsMemberFormTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo integrante'**
  String get groupsMemberFormTitle;

  /// No description provided for @groupsMemberNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get groupsMemberNameLabel;

  /// No description provided for @groupsMemberNameHint.
  ///
  /// In es, this message translates to:
  /// **'p. ej., Ana'**
  String get groupsMemberNameHint;

  /// No description provided for @groupsMemberContactLabel.
  ///
  /// In es, this message translates to:
  /// **'Contacto (opcional)'**
  String get groupsMemberContactLabel;

  /// No description provided for @groupsMemberContactHint.
  ///
  /// In es, this message translates to:
  /// **'Correo, usuario o teléfono'**
  String get groupsMemberContactHint;

  /// No description provided for @groupsMemberNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre del integrante.'**
  String get groupsMemberNameRequired;

  /// No description provided for @groupsMemberNameTooLong.
  ///
  /// In es, this message translates to:
  /// **'El nombre es demasiado largo.'**
  String get groupsMemberNameTooLong;

  /// No description provided for @groupsMemberContactTooLong.
  ///
  /// In es, this message translates to:
  /// **'El contacto es demasiado largo.'**
  String get groupsMemberContactTooLong;

  /// No description provided for @groupsMemberSaved.
  ///
  /// In es, this message translates to:
  /// **'Integrante agregado.'**
  String get groupsMemberSaved;

  /// No description provided for @groupsMemberRemoved.
  ///
  /// In es, this message translates to:
  /// **'Integrante eliminado.'**
  String get groupsMemberRemoved;

  /// No description provided for @groupsRemoveMemberTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar a «{name}»?'**
  String groupsRemoveMemberTitle(String name);

  /// No description provided for @groupsRemoveMemberBody.
  ///
  /// In es, this message translates to:
  /// **'Solo se quita de este grupo.'**
  String get groupsRemoveMemberBody;

  /// No description provided for @syncTitle.
  ///
  /// In es, this message translates to:
  /// **'Sincronización autoalojable'**
  String get syncTitle;

  /// No description provided for @syncSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Respalda y sincroniza tus datos con un servidor propio, solo cuando tú quieras.'**
  String get syncSubtitle;

  /// No description provided for @syncPrivacyTitle.
  ///
  /// In es, this message translates to:
  /// **'Opcional y explícita'**
  String get syncPrivacyTitle;

  /// No description provided for @syncPrivacyBody.
  ///
  /// In es, this message translates to:
  /// **'StudyBoard no se conecta a nada por su cuenta. Al sincronizar, se envía una copia de tus datos al servidor que configures. La URL y el token se guardan sin cifrar en este dispositivo y solo se envían por HTTPS (o a localhost).'**
  String get syncPrivacyBody;

  /// No description provided for @syncConnectionSection.
  ///
  /// In es, this message translates to:
  /// **'Servidor de sincronización'**
  String get syncConnectionSection;

  /// No description provided for @syncUrlLabel.
  ///
  /// In es, this message translates to:
  /// **'URL del servidor'**
  String get syncUrlLabel;

  /// No description provided for @syncUrlHint.
  ///
  /// In es, this message translates to:
  /// **'https://mi-servidor.example/studyboard'**
  String get syncUrlHint;

  /// No description provided for @syncTokenLabel.
  ///
  /// In es, this message translates to:
  /// **'Token (opcional)'**
  String get syncTokenLabel;

  /// No description provided for @syncTokenHint.
  ///
  /// In es, this message translates to:
  /// **'Se envía como Bearer si lo escribes'**
  String get syncTokenHint;

  /// No description provided for @syncShowToken.
  ///
  /// In es, this message translates to:
  /// **'Mostrar'**
  String get syncShowToken;

  /// No description provided for @syncHideToken.
  ///
  /// In es, this message translates to:
  /// **'Ocultar'**
  String get syncHideToken;

  /// No description provided for @syncNow.
  ///
  /// In es, this message translates to:
  /// **'Sincronizar ahora'**
  String get syncNow;

  /// No description provided for @syncProbe.
  ///
  /// In es, this message translates to:
  /// **'Probar conexión'**
  String get syncProbe;

  /// No description provided for @syncClear.
  ///
  /// In es, this message translates to:
  /// **'Borrar configuración'**
  String get syncClear;

  /// No description provided for @syncWorking.
  ///
  /// In es, this message translates to:
  /// **'Conectando con el servidor…'**
  String get syncWorking;

  /// No description provided for @syncLastSync.
  ///
  /// In es, this message translates to:
  /// **'Última sincronización: {date}'**
  String syncLastSync(String date);

  /// No description provided for @syncProbeFound.
  ///
  /// In es, this message translates to:
  /// **'Conexión correcta. El servidor ya tiene una copia.'**
  String get syncProbeFound;

  /// No description provided for @syncProbeEmpty.
  ///
  /// In es, this message translates to:
  /// **'Conexión correcta. El servidor aún no tiene datos.'**
  String get syncProbeEmpty;

  /// No description provided for @syncResultSummary.
  ///
  /// In es, this message translates to:
  /// **'Sincronización completada: {downloaded} recibidos y {uploaded} enviados.'**
  String syncResultSummary(int downloaded, int uploaded);

  /// No description provided for @syncDone.
  ///
  /// In es, this message translates to:
  /// **'Datos sincronizados.'**
  String get syncDone;

  /// No description provided for @syncCleared.
  ///
  /// In es, this message translates to:
  /// **'Configuración de sincronización borrada.'**
  String get syncCleared;

  /// No description provided for @syncClearTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar la configuración de sincronización?'**
  String get syncClearTitle;

  /// No description provided for @syncClearBody.
  ///
  /// In es, this message translates to:
  /// **'Se quitarán la URL, el token y la fecha de la última sincronización de este dispositivo. Tus datos locales no se tocan.'**
  String get syncClearBody;

  /// No description provided for @syncErrorNotConfigured.
  ///
  /// In es, this message translates to:
  /// **'Escribe una URL http(s) válida.'**
  String get syncErrorNotConfigured;

  /// No description provided for @syncErrorInsecure.
  ///
  /// In es, this message translates to:
  /// **'Usa una URL https://. Solo se permite http:// en localhost.'**
  String get syncErrorInsecure;

  /// No description provided for @syncErrorUnauthorized.
  ///
  /// In es, this message translates to:
  /// **'El servidor rechazó el token.'**
  String get syncErrorUnauthorized;

  /// No description provided for @syncErrorNetwork.
  ///
  /// In es, this message translates to:
  /// **'No pudimos conectar con el servidor.'**
  String get syncErrorNetwork;

  /// No description provided for @syncErrorServer.
  ///
  /// In es, this message translates to:
  /// **'El servidor respondió con un error.'**
  String get syncErrorServer;

  /// No description provided for @syncErrorInvalidResponse.
  ///
  /// In es, this message translates to:
  /// **'La respuesta del servidor no es válida.'**
  String get syncErrorInvalidResponse;

  /// No description provided for @syncErrorFormat.
  ///
  /// In es, this message translates to:
  /// **'La copia remota no tiene un formato compatible.'**
  String get syncErrorFormat;

  /// No description provided for @syncErrorLocal.
  ///
  /// In es, this message translates to:
  /// **'No pudimos aplicar los datos sincronizados.'**
  String get syncErrorLocal;

  /// No description provided for @syncHelpTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo funciona?'**
  String get syncHelpTitle;

  /// No description provided for @syncHelpBody.
  ///
  /// In es, this message translates to:
  /// **'Usa el protocolo GET/PUT del proyecto con el servidor de referencia tools/studyboard_sync_server.py o cualquier servicio compatible. Las filas se combinan por id y updated_at, y los borrados se propagan.'**
  String get syncHelpBody;

  /// No description provided for @moduleAiScan.
  ///
  /// In es, this message translates to:
  /// **'Escanear horario con IA'**
  String get moduleAiScan;

  /// No description provided for @moduleSync.
  ///
  /// In es, this message translates to:
  /// **'Sincronización propia'**
  String get moduleSync;

  /// No description provided for @dataSyncTitle.
  ///
  /// In es, this message translates to:
  /// **'Sincronización autoalojable'**
  String get dataSyncTitle;

  /// No description provided for @dataSyncSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Conecta un servidor propio y sincroniza cuando quieras.'**
  String get dataSyncSubtitle;

  /// No description provided for @dataAiScanTitle.
  ///
  /// In es, this message translates to:
  /// **'Escanear horario con IA'**
  String get dataAiScanTitle;

  /// No description provided for @dataAiScanSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Usa tu propia clave para importar clases desde una imagen.'**
  String get dataAiScanSubtitle;

  /// No description provided for @dataGroupsTitle.
  ///
  /// In es, this message translates to:
  /// **'Grupos de estudio'**
  String get dataGroupsTitle;

  /// No description provided for @dataGroupsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Organiza equipos, encuentros e integrantes.'**
  String get dataGroupsSubtitle;

  /// No description provided for @scanTitle.
  ///
  /// In es, this message translates to:
  /// **'Escanear horario con IA'**
  String get scanTitle;

  /// No description provided for @scanSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Convierte una foto o captura de tu horario en clases, usando tu propia clave.'**
  String get scanSubtitle;

  /// No description provided for @scanPrivacyTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu clave, tu proveedor'**
  String get scanPrivacyTitle;

  /// No description provided for @scanPrivacyBody.
  ///
  /// In es, this message translates to:
  /// **'La imagen y la clave solo se envían al endpoint que configures. La clave se guarda sin cifrar en este dispositivo y solo se envía por HTTPS (o a localhost).'**
  String get scanPrivacyBody;

  /// No description provided for @scanConfigSection.
  ///
  /// In es, this message translates to:
  /// **'Proveedor de IA'**
  String get scanConfigSection;

  /// No description provided for @scanEndpointLabel.
  ///
  /// In es, this message translates to:
  /// **'Endpoint compatible con OpenAI'**
  String get scanEndpointLabel;

  /// No description provided for @scanEndpointHint.
  ///
  /// In es, this message translates to:
  /// **'https://api.openai.com/v1'**
  String get scanEndpointHint;

  /// No description provided for @scanModelLabel.
  ///
  /// In es, this message translates to:
  /// **'Modelo'**
  String get scanModelLabel;

  /// No description provided for @scanModelHint.
  ///
  /// In es, this message translates to:
  /// **'gpt-4o-mini'**
  String get scanModelHint;

  /// No description provided for @scanApiKeyLabel.
  ///
  /// In es, this message translates to:
  /// **'Clave de API'**
  String get scanApiKeyLabel;

  /// No description provided for @scanApiKeyHint.
  ///
  /// In es, this message translates to:
  /// **'sk-…'**
  String get scanApiKeyHint;

  /// No description provided for @scanSaveConfig.
  ///
  /// In es, this message translates to:
  /// **'Guardar configuración'**
  String get scanSaveConfig;

  /// No description provided for @scanConfigSaved.
  ///
  /// In es, this message translates to:
  /// **'Configuración de IA guardada.'**
  String get scanConfigSaved;

  /// No description provided for @scanImageSection.
  ///
  /// In es, this message translates to:
  /// **'Imagen del horario'**
  String get scanImageSection;

  /// No description provided for @scanNoImageHint.
  ///
  /// In es, this message translates to:
  /// **'Elige una imagen PNG, JPG o WebP de tu horario. Se analizará solo cuando pulses «Analizar».'**
  String get scanNoImageHint;

  /// No description provided for @scanPickImage.
  ///
  /// In es, this message translates to:
  /// **'Elegir imagen'**
  String get scanPickImage;

  /// No description provided for @scanChangeImage.
  ///
  /// In es, this message translates to:
  /// **'Cambiar imagen'**
  String get scanChangeImage;

  /// No description provided for @scanAnalyze.
  ///
  /// In es, this message translates to:
  /// **'Analizar'**
  String get scanAnalyze;

  /// No description provided for @scanWorking.
  ///
  /// In es, this message translates to:
  /// **'Analizando la imagen…'**
  String get scanWorking;

  /// No description provided for @scanPreviewSection.
  ///
  /// In es, this message translates to:
  /// **'Clases detectadas ({count})'**
  String scanPreviewSection(int count);

  /// No description provided for @scanPreviewSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Se importarán en el periodo «{period}».'**
  String scanPreviewSubtitle(String period);

  /// No description provided for @scanNoPeriodHint.
  ///
  /// In es, this message translates to:
  /// **'Crea un periodo activo para importar las clases.'**
  String get scanNoPeriodHint;

  /// No description provided for @scanImportButton.
  ///
  /// In es, this message translates to:
  /// **'Importar {count} clases'**
  String scanImportButton(int count);

  /// No description provided for @scanNoClasses.
  ///
  /// In es, this message translates to:
  /// **'No se detectaron clases en la imagen.'**
  String get scanNoClasses;

  /// No description provided for @scanImportSummary.
  ///
  /// In es, this message translates to:
  /// **'Se importaron {imported} clases y se omitieron {skipped}. Materias nuevas: {subjects}.'**
  String scanImportSummary(int imported, int skipped, int subjects);

  /// No description provided for @scanHelpTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo funciona'**
  String get scanHelpTitle;

  /// No description provided for @scanHelpBody.
  ///
  /// In es, this message translates to:
  /// **'Se envía la imagen al modelo que elijas con una petición de chat compatible con OpenAI. Las clases detectadas se muestran antes de importar; las materias nuevas se crean automáticamente y los bloques que se solapan se omiten.'**
  String get scanHelpBody;

  /// No description provided for @scanErrorMissingKey.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu clave de API para continuar.'**
  String get scanErrorMissingKey;

  /// No description provided for @scanErrorInvalidEndpoint.
  ///
  /// In es, this message translates to:
  /// **'El endpoint no es una URL http(s) válida.'**
  String get scanErrorInvalidEndpoint;

  /// No description provided for @scanErrorInsecureEndpoint.
  ///
  /// In es, this message translates to:
  /// **'Usa un endpoint https://. Solo se permite http:// en localhost.'**
  String get scanErrorInsecureEndpoint;

  /// No description provided for @scanErrorImageTooLarge.
  ///
  /// In es, this message translates to:
  /// **'La imagen supera el límite de 12 MB.'**
  String get scanErrorImageTooLarge;

  /// No description provided for @scanErrorEmptyImage.
  ///
  /// In es, this message translates to:
  /// **'La imagen está vacía.'**
  String get scanErrorEmptyImage;

  /// No description provided for @scanErrorNoImage.
  ///
  /// In es, this message translates to:
  /// **'Elige una imagen primero.'**
  String get scanErrorNoImage;

  /// No description provided for @scanErrorPicker.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el selector de archivos.'**
  String get scanErrorPicker;

  /// No description provided for @scanErrorNetwork.
  ///
  /// In es, this message translates to:
  /// **'No pudimos conectar con el proveedor de IA.'**
  String get scanErrorNetwork;

  /// No description provided for @scanErrorUnauthorized.
  ///
  /// In es, this message translates to:
  /// **'El proveedor rechazó la clave de API.'**
  String get scanErrorUnauthorized;

  /// No description provided for @scanErrorRateLimited.
  ///
  /// In es, this message translates to:
  /// **'El proveedor limitó las solicitudes. Intenta más tarde.'**
  String get scanErrorRateLimited;

  /// No description provided for @scanErrorServer.
  ///
  /// In es, this message translates to:
  /// **'El proveedor respondió con un error.'**
  String get scanErrorServer;

  /// No description provided for @scanErrorInvalidResponse.
  ///
  /// In es, this message translates to:
  /// **'La respuesta del modelo no se pudo interpretar.'**
  String get scanErrorInvalidResponse;

  /// No description provided for @scanErrorNoPeriod.
  ///
  /// In es, this message translates to:
  /// **'Crea un periodo activo antes de importar.'**
  String get scanErrorNoPeriod;

  /// No description provided for @scanErrorImport.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron importar las clases.'**
  String get scanErrorImport;

  /// No description provided for @gradesCompareButton.
  ///
  /// In es, this message translates to:
  /// **'Comparar periodos'**
  String get gradesCompareButton;

  /// No description provided for @compareTitle.
  ///
  /// In es, this message translates to:
  /// **'Comparar periodos'**
  String get compareTitle;

  /// No description provided for @compareSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Compara tu promedio general y por materia entre periodos.'**
  String get compareSubtitle;

  /// No description provided for @compareRefresh.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get compareRefresh;

  /// No description provided for @compareLoadErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la comparativa'**
  String get compareLoadErrorTitle;

  /// No description provided for @compareLoadErrorBody.
  ///
  /// In es, this message translates to:
  /// **'Intenta actualizar la página para volver a calcular los promedios.'**
  String get compareLoadErrorBody;

  /// No description provided for @compareRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get compareRetry;

  /// No description provided for @compareNoGradesTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay notas para comparar'**
  String get compareNoGradesTitle;

  /// No description provided for @compareNoGradesBody.
  ///
  /// In es, this message translates to:
  /// **'Registra calificaciones en tus materias y aquí verás la comparación entre periodos.'**
  String get compareNoGradesBody;

  /// No description provided for @compareGoToGrades.
  ///
  /// In es, this message translates to:
  /// **'Ir a Calificaciones'**
  String get compareGoToGrades;

  /// No description provided for @compareOnePeriodHint.
  ///
  /// In es, this message translates to:
  /// **'Solo hay un periodo con notas. Agrega calificaciones en otro periodo para comparar.'**
  String get compareOnePeriodHint;

  /// No description provided for @compareOverallTitle.
  ///
  /// In es, this message translates to:
  /// **'Promedio general por periodo'**
  String get compareOverallTitle;

  /// No description provided for @compareSubjectsTitle.
  ///
  /// In es, this message translates to:
  /// **'Comparativa por materia'**
  String get compareSubjectsTitle;

  /// No description provided for @compareSubjectsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Promedios ponderados con la misma fórmula que Calificaciones.'**
  String get compareSubjectsSubtitle;

  /// No description provided for @compareNoSubjects.
  ///
  /// In es, this message translates to:
  /// **'No hay materias con notas en estos periodos.'**
  String get compareNoSubjects;

  /// No description provided for @compareSubjectColumn.
  ///
  /// In es, this message translates to:
  /// **'Materia'**
  String get compareSubjectColumn;

  /// No description provided for @compareBestBadge.
  ///
  /// In es, this message translates to:
  /// **'Mejor promedio'**
  String get compareBestBadge;

  /// No description provided for @compareActiveBadge.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get compareActiveBadge;

  /// No description provided for @classSubjectHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe o elige una materia'**
  String get classSubjectHint;

  /// No description provided for @classSubjectExisting.
  ///
  /// In es, this message translates to:
  /// **'Materias existentes'**
  String get classSubjectExisting;

  /// No description provided for @classSubjectCreateHint.
  ///
  /// In es, this message translates to:
  /// **'Se creará la materia «{name}».'**
  String classSubjectCreateHint(String name);

  /// No description provided for @classWeekdays.
  ///
  /// In es, this message translates to:
  /// **'Días'**
  String get classWeekdays;

  /// No description provided for @classWeekdaysHint.
  ///
  /// In es, this message translates to:
  /// **'Elige uno o varios días.'**
  String get classWeekdaysHint;

  /// No description provided for @classWeekdayMissing.
  ///
  /// In es, this message translates to:
  /// **'Elige al menos un día para la clase.'**
  String get classWeekdayMissing;

  /// No description provided for @classOverlapOnDays.
  ///
  /// In es, this message translates to:
  /// **'Se cruza con otra clase en: {days}.'**
  String classOverlapOnDays(String days);

  /// No description provided for @dataPdfImportTitle.
  ///
  /// In es, this message translates to:
  /// **'Importar horario desde PDF'**
  String get dataPdfImportTitle;

  /// No description provided for @dataPdfImportSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Carga tus clases desde el PDF del horario de tu institución.'**
  String get dataPdfImportSubtitle;

  /// No description provided for @pdfImportTitle.
  ///
  /// In es, this message translates to:
  /// **'Importar horario desde PDF'**
  String get pdfImportTitle;

  /// No description provided for @pdfImportSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige el PDF de tu horario (BUAP o cualquier institución) y carga sus clases en Horarios.'**
  String get pdfImportSubtitle;

  /// No description provided for @pdfImportPrivacyTitle.
  ///
  /// In es, this message translates to:
  /// **'Procesamiento local'**
  String get pdfImportPrivacyTitle;

  /// No description provided for @pdfImportPrivacyBody.
  ///
  /// In es, this message translates to:
  /// **'El PDF se lee en tu dispositivo para extraer las clases. No se sube a ningún servidor ni necesita conexión.'**
  String get pdfImportPrivacyBody;

  /// No description provided for @pdfImportFileSection.
  ///
  /// In es, this message translates to:
  /// **'Archivo PDF'**
  String get pdfImportFileSection;

  /// No description provided for @pdfImportNoFileHint.
  ///
  /// In es, this message translates to:
  /// **'Elige un PDF con texto seleccionable: el horario oficial de tu facultad, una captura exportada o el archivo que te compartió tu institución.'**
  String get pdfImportNoFileHint;

  /// No description provided for @pdfImportPick.
  ///
  /// In es, this message translates to:
  /// **'Elegir PDF'**
  String get pdfImportPick;

  /// No description provided for @pdfImportChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar PDF'**
  String get pdfImportChange;

  /// No description provided for @pdfImportWorking.
  ///
  /// In es, this message translates to:
  /// **'Analizando el horario…'**
  String get pdfImportWorking;

  /// No description provided for @pdfImportPreviewSection.
  ///
  /// In es, this message translates to:
  /// **'Clases detectadas ({count})'**
  String pdfImportPreviewSection(int count);

  /// No description provided for @pdfImportSectionLabel.
  ///
  /// In es, this message translates to:
  /// **'Sección del horario'**
  String get pdfImportSectionLabel;

  /// No description provided for @pdfImportAllSections.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get pdfImportAllSections;

  /// No description provided for @pdfImportImportButton.
  ///
  /// In es, this message translates to:
  /// **'Importar {count} clases'**
  String pdfImportImportButton(int count);

  /// No description provided for @pdfImportNoClasses.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron clases en este PDF. Si es una imagen escaneada, usa «Escanear horario con IA».'**
  String get pdfImportNoClasses;

  /// No description provided for @pdfImportHelpTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo funciona'**
  String get pdfImportHelpTitle;

  /// No description provided for @pdfImportHelpBody.
  ///
  /// In es, this message translates to:
  /// **'StudyBoard lee el texto del PDF en tu dispositivo y reconoce listas por día y hora, programaciones de la BUAP con claves de días y tablas con columnas de lunes a viernes. Revisa la vista previa, elige la sección si el PDF trae varias y quita las clases que no necesites antes de importar.'**
  String get pdfImportHelpBody;

  /// No description provided for @pdfImportErrorEmpty.
  ///
  /// In es, this message translates to:
  /// **'El archivo está vacío.'**
  String get pdfImportErrorEmpty;

  /// No description provided for @pdfImportErrorTooLarge.
  ///
  /// In es, this message translates to:
  /// **'El PDF supera el límite de 20 MB.'**
  String get pdfImportErrorTooLarge;

  /// No description provided for @pdfImportErrorNotPdf.
  ///
  /// In es, this message translates to:
  /// **'El archivo no es un PDF válido.'**
  String get pdfImportErrorNotPdf;

  /// No description provided for @pdfImportErrorTooManyPages.
  ///
  /// In es, this message translates to:
  /// **'El PDF tiene demasiadas páginas (máximo 40).'**
  String get pdfImportErrorTooManyPages;

  /// No description provided for @pdfImportErrorUnreadable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer el PDF. Puede estar dañado o protegido con contraseña.'**
  String get pdfImportErrorUnreadable;

  /// No description provided for @pdfImportErrorNoText.
  ///
  /// In es, this message translates to:
  /// **'Este PDF no tiene texto seleccionable (parece escaneado). Usa «Escanear horario con IA» para importarlo desde una imagen.'**
  String get pdfImportErrorNoText;

  /// No description provided for @pdfImportErrorPicker.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el selector de archivos.'**
  String get pdfImportErrorPicker;

  /// No description provided for @pdfImportErrorUnknown.
  ///
  /// In es, this message translates to:
  /// **'No se pudo analizar el PDF.'**
  String get pdfImportErrorUnknown;

  /// No description provided for @pdfImportErrorNoPeriod.
  ///
  /// In es, this message translates to:
  /// **'Crea un periodo activo antes de importar.'**
  String get pdfImportErrorNoPeriod;

  /// No description provided for @pdfImportErrorImport.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron importar las clases.'**
  String get pdfImportErrorImport;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @screenLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar esta pantalla. Revisa tu conexión e inténtalo de nuevo.'**
  String get screenLoadError;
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
