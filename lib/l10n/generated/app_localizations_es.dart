// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'StudyBoard';

  @override
  String get navHome => 'Inicio';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navSchedule => 'Horarios';

  @override
  String get navExplore => 'Explorar';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get subjectsSection => 'Materias';

  @override
  String get noSubjectsYet => 'Aún no hay materias';

  @override
  String get add => 'Agregar';

  @override
  String get backTooltip => 'Volver';

  @override
  String get quickAddTitle => '¿Qué quieres agregar?';

  @override
  String get quickAddPeriod => 'Periodo académico';

  @override
  String get quickAddPeriodSubtitle => 'Año escolar, semestre o trimestre';

  @override
  String get quickAddSubject => 'Materia';

  @override
  String get quickAddSubjectSubtitle => 'Con color, profesor y periodo';

  @override
  String get quickAddTask => 'Tarea';

  @override
  String get quickAddTaskSubtitle => 'Con fecha de entrega y prioridad';

  @override
  String get quickAddExam => 'Examen';

  @override
  String get quickAddExamSubtitle => 'Con fecha, hora y materia';

  @override
  String get quickAddReminder => 'Recordatorio';

  @override
  String get quickAddReminderSubtitle => 'Suelto o vinculado a una entrega';

  @override
  String get quickAddClass => 'Clase';

  @override
  String get quickAddClassSubtitle => 'Un bloque fijo en tu horario';

  @override
  String get quickAddFooter =>
      'Elige una acción para agregarla a tu planificador.';

  @override
  String get searchTitle => 'Buscar';

  @override
  String get searchHint =>
      'Busca periodos, materias, entregas, apuntes o grupos';

  @override
  String get searchClear => 'Limpiar búsqueda';

  @override
  String get searchPeriodsSection => 'Periodos académicos';

  @override
  String get searchNoResultsTitle => 'Sin resultados';

  @override
  String get searchNoResultsBody =>
      'Prueba con otro nombre o con menos palabras.';

  @override
  String searchTooltipShortcut(String shortcut) {
    return 'Buscar ($shortcut)';
  }

  @override
  String get searchEmptyTitle => 'Empieza a escribir';

  @override
  String get searchEmptyBody =>
      'Busca en tus periodos, materias, entregas, apuntes y grupos.';

  @override
  String get searchSubjectsSection => 'Materias';

  @override
  String get searchAssessmentsSection => 'Entregas y recordatorios';

  @override
  String get searchNotesSection => 'Apuntes';

  @override
  String get searchGroupsSection => 'Grupos de estudio';

  @override
  String get collapseSidebarTooltip => 'Contraer barra lateral';

  @override
  String get expandSidebarTooltip => 'Expandir barra lateral';

  @override
  String get selectPeriodTooltip => 'Cambiar de periodo';

  @override
  String get noPeriodShort => 'Sin periodo';

  @override
  String get periodMenuActiveLabel => 'Periodo activo';

  @override
  String get periodMenuManage => 'Gestionar periodos';

  @override
  String get periodMenuNew => 'Nuevo periodo';

  @override
  String get periodPickerTitle => 'Tus periodos';

  @override
  String get periodPickerEmpty =>
      'Aún no tienes periodos. Crea el primero para empezar.';

  @override
  String get greetingMorning => 'Buenos días';

  @override
  String get greetingAfternoon => 'Buenas tardes';

  @override
  String get greetingEvening => 'Buenas noches';

  @override
  String get homeNoPeriodTitle => 'Empieza por tu periodo académico';

  @override
  String get homeNoPeriodBody =>
      'Crea tu primer periodo para organizar materias, horarios y entregas.';

  @override
  String get homeCreatePeriod => 'Crear periodo';

  @override
  String get homeViewSchedule => 'Ver horario';

  @override
  String get homeThisWeek => 'Esta semana';

  @override
  String get homeUpcomingTitle => 'Próximas entregas';

  @override
  String get homeUpcomingEmpty =>
      'Cuando agregues tareas o exámenes, los verás aquí.';

  @override
  String get statClassesToday => 'Clases hoy';

  @override
  String get statUpcomingDeadlines => 'Entregas próximas';

  @override
  String get statPendingTasks => 'Tareas pendientes';

  @override
  String get statRemindersToday => 'Recordatorios hoy';

  @override
  String get rhythmTitle => 'Ritmo académico';

  @override
  String get rhythmSubtitle => 'Trabajo completado cada semana';

  @override
  String get rhythmEmptyTitle => 'Aún no hay impulso';

  @override
  String get rhythmEmptyBody =>
      'Completa tareas, exámenes o recordatorios y tu ritmo semanal aparecerá aquí.';

  @override
  String get railToday => 'Hoy';

  @override
  String get railNothingTitle => 'Nada programado';

  @override
  String get railNothingBody => 'No hay eventos en este día.';

  @override
  String get railPreviousMonth => 'Mes anterior';

  @override
  String get railNextMonth => 'Mes siguiente';

  @override
  String get exploreIntro =>
      'Todos los módulos de StudyBoard, en un solo lugar.';

  @override
  String get exploreQuickAccess => 'Acceso rápido';

  @override
  String get exploreScheduleGroup => 'Horario';

  @override
  String get exploreAcademic => 'Académico';

  @override
  String get exploreTools => 'Herramientas';

  @override
  String get moduleExams => 'Exámenes';

  @override
  String get moduleExamTimeline => 'Cronología de exámenes';

  @override
  String get moduleStudyGroups => 'Grupos de estudio';

  @override
  String get moduleNotes => 'Apuntes';

  @override
  String get moduleTasks => 'Tareas';

  @override
  String get moduleReminders => 'Recordatorios';

  @override
  String get moduleClassSchedules => 'Horarios de clase';

  @override
  String get moduleAcademicYear => 'Año académico';

  @override
  String get moduleBreaks => 'Recesos';

  @override
  String get moduleGrades => 'Calificaciones';

  @override
  String get moduleComparePeriods => 'Comparar periodos y promedio';

  @override
  String get moduleSubjects => 'Materias';

  @override
  String get moduleTeachers => 'Profesores';

  @override
  String get moduleFocusTimer => 'Temporizador de enfoque';

  @override
  String get moduleAgendas => 'Agendas';

  @override
  String get moduleAttendance => 'Asistencia';

  @override
  String get moduleGradeCalculator => 'Calculadora de calificaciones';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSubtitle =>
      'StudyBoard funciona sin cuenta y guarda todo en este dispositivo.';

  @override
  String get settingsAccountlessTitle => 'Sin cuenta, sin nube';

  @override
  String get settingsAccountlessBody =>
      'No necesitas correo ni contraseña. Tus datos se quedan aquí.';

  @override
  String get appearanceSection => 'Apariencia';

  @override
  String get themeLabel => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get dataSection => 'Datos';

  @override
  String get dataPeriodsTitle => 'Periodos académicos';

  @override
  String get dataPeriodsSubtitle => 'Crea, edita y activa tus periodos.';

  @override
  String get aboutSection => 'Acerca de';

  @override
  String get aboutDescription =>
      'Planificador académico open source para bachillerato y universidad. Local-first, sin cuentas y con licencia GPL-3.0-or-later.';

  @override
  String get versionLabel => 'Versión';

  @override
  String get licenseLabel => 'Licencia';

  @override
  String get licenseValue => 'GPL-3.0-or-later';

  @override
  String get periodsTitle => 'Periodos académicos';

  @override
  String get periodsSubtitle =>
      'Un periodo reúne tus materias, tu horario y tus entregas.';

  @override
  String get periodNewButton => 'Nuevo periodo';

  @override
  String get periodFormCreateTitle => 'Nuevo periodo';

  @override
  String get periodFormEditTitle => 'Editar periodo';

  @override
  String get periodFormCreateSubtitle =>
      'Ponle nombre y fechas. Podrás cambiarlo cuando quieras.';

  @override
  String get periodFormEditSubtitle =>
      'Actualiza el nombre, el tipo o las fechas de este periodo.';

  @override
  String get periodName => 'Nombre';

  @override
  String get periodNameHint => 'Ej. 2026-2027 o 2026-2';

  @override
  String get periodKind => 'Tipo';

  @override
  String get periodKindSchoolYear => 'Año escolar';

  @override
  String get periodKindSemester => 'Semestre';

  @override
  String get periodKindTrimester => 'Trimestre';

  @override
  String get periodKindQuarter => 'Cuatrimestre';

  @override
  String get periodKindOther => 'Otro';

  @override
  String get periodStartDate => 'Inicio';

  @override
  String get periodEndDate => 'Fin';

  @override
  String get periodSelectStart => 'Elegir fecha de inicio';

  @override
  String get periodSelectEnd => 'Elegir fecha de fin';

  @override
  String periodDateRange(String start, String end) {
    return 'Del $start al $end';
  }

  @override
  String get periodActiveBadge => 'Activo';

  @override
  String get periodActivate => 'Activar';

  @override
  String get periodActivateSwitch => 'Marcar como periodo activo';

  @override
  String get periodFirstActiveNote =>
      'Será tu periodo activo. Puedes cambiar de periodo cuando quieras.';

  @override
  String get periodActiveNote => 'Este es tu periodo activo.';

  @override
  String get periodOptionsTooltip => 'Opciones del periodo';

  @override
  String get periodEmptyTitle => 'Empieza por tu periodo académico';

  @override
  String get periodEmptyBody =>
      'Puedes crear un año escolar, un semestre o un trimestre. Todo lo demás se acomoda alrededor.';

  @override
  String get periodEmptyAction => 'Crear primer periodo';

  @override
  String get periodNameRequired => 'Escribe un nombre para el periodo.';

  @override
  String get periodNameTooLong =>
      'El nombre no puede superar los 80 caracteres.';

  @override
  String get periodNameDuplicate => 'Ya existe un periodo con ese nombre.';

  @override
  String get periodInvalidRange =>
      'La fecha de fin debe ser igual o posterior a la de inicio.';

  @override
  String get periodHasSubjects =>
      'No se puede eliminar un periodo con materias. Elimina o mueve sus materias primero.';

  @override
  String periodDeleteTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get periodDeleteBody =>
      'El periodo se quitará de tu planificador. Esta acción no se puede deshacer.';

  @override
  String get periodDeleteActiveBody =>
      'Es tu periodo activo. Si lo eliminas, otro de tus periodos pasará a estar activo.';

  @override
  String periodDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get periodSaved => 'Periodo guardado.';

  @override
  String get periodDeleted => 'Periodo eliminado.';

  @override
  String get periodActivated => 'Periodo activado.';

  @override
  String get periodActionError =>
      'No pudimos completar la acción. Inténtalo de nuevo.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get close => 'Cerrar';

  @override
  String get genericError =>
      'No pudimos guardar el cambio. Lo anterior sigue intacto.';

  @override
  String get subjectsTitle => 'Tus materias';

  @override
  String get subjectsSubtitle =>
      'Organiza tus materias con color, profesor y periodo.';

  @override
  String get subjectNewButton => 'Nueva materia';

  @override
  String get subjectEmptyTitle => 'Aún no hay materias';

  @override
  String get subjectEmptyBody =>
      'Agrega tu primera materia para empezar a organizar horarios, tareas y calificaciones.';

  @override
  String get subjectEmptyAction => 'Crear primera materia';

  @override
  String get subjectFormCreateTitle => 'Nueva materia';

  @override
  String get subjectFormCreateSubtitle => 'Se guardará en tu periodo activo.';

  @override
  String get subjectFormEditTitle => 'Editar materia';

  @override
  String get subjectFormEditSubtitle =>
      'Cambia el nombre, el profesor o el color.';

  @override
  String get subjectName => 'Nombre';

  @override
  String get subjectNameHint => 'Ej. Cálculo diferencial';

  @override
  String get subjectNameRequired => 'Escribe un nombre para la materia.';

  @override
  String get subjectNameTooLong =>
      'El nombre no puede superar los 120 caracteres.';

  @override
  String get subjectNameDuplicate =>
      'Ya tienes una materia con ese nombre en este periodo.';

  @override
  String get subjectTeacher => 'Profesor (opcional)';

  @override
  String get subjectTeacherHint => 'Ej. Dra. Laura Gómez';

  @override
  String get subjectColor => 'Color';

  @override
  String get subjectSaved => 'Materia guardada.';

  @override
  String get subjectDeleted => 'Materia eliminada.';

  @override
  String get subjectInUse =>
      'No se puede eliminar: tiene clases, tareas o registros asociados.';

  @override
  String subjectDeleteTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get subjectDeleteBody =>
      'La materia se quitará de tu planificador. Las clases y entregas asociadas deben eliminarse o moverse antes.';

  @override
  String get subjectNoPeriod =>
      'Crea o activa un periodo antes de agregar materias.';

  @override
  String get subjectNoTeacher => 'Sin profesor asignado';

  @override
  String get subjectOptionsTooltip => 'Opciones de la materia';

  @override
  String subjectCardClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clases',
      one: '1 clase',
      zero: 'Sin clases',
    );
    return '$_temp0';
  }

  @override
  String subjectCardPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pendientes',
      one: '1 pendiente',
      zero: 'Sin pendientes',
    );
    return '$_temp0';
  }

  @override
  String sidebarMoreSubjects(int count) {
    return '+$count más';
  }

  @override
  String get scheduleSubtitle =>
      'Organiza tus clases en vistas de día, semana y mes.';

  @override
  String get scheduleNewButton => 'Nueva clase';

  @override
  String get classNoSubjects =>
      'Primero crea una materia para poder agregar clases.';

  @override
  String get classEmptyTitle => 'Tu horario está vacío';

  @override
  String get classEmptyBody =>
      'Agrega tus clases con día, hora y aula para verlas aquí.';

  @override
  String get classEmptyAction => 'Agregar primera clase';

  @override
  String get scheduleViewDay => 'Día';

  @override
  String get scheduleViewWeek => 'Semana';

  @override
  String get scheduleViewMonth => 'Mes';

  @override
  String get scheduleEditHint => 'Toca un bloque para editarlo o eliminarlo.';

  @override
  String scheduleHourLabel(int hour) {
    return '$hour:00';
  }

  @override
  String get scheduleNoClassesDay => 'No tienes clases este día.';

  @override
  String scheduleTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get classFormCreateTitle => 'Nueva clase';

  @override
  String get classFormCreateSubtitle =>
      'Se repetirá cada semana en tu horario.';

  @override
  String get classFormEditTitle => 'Editar clase';

  @override
  String get classFormEditSubtitle => 'Ajusta la materia, el día o el horario.';

  @override
  String get classSubject => 'Materia';

  @override
  String get classSubjectMissing =>
      'Escribe o elige una materia para la clase.';

  @override
  String get classWeekday => 'Día';

  @override
  String get classStartTime => 'Inicio';

  @override
  String get classEndTime => 'Fin';

  @override
  String get classRoom => 'Aula (opcional)';

  @override
  String get classRoomHint => 'Ej. Aula 204';

  @override
  String get classInvalidTime =>
      'La hora de fin debe ser posterior a la de inicio.';

  @override
  String get classOverlap => 'Se cruza con otra clase de ese día.';

  @override
  String get classSaved => 'Clase guardada.';

  @override
  String get classDeleted => 'Clase eliminada.';

  @override
  String get classDeleteTitle => '¿Eliminar esta clase?';

  @override
  String get classDeleteBody => 'La clase se quitará de tu horario semanal.';

  @override
  String get agendaSubtitle =>
      'Tareas, exámenes y recordatorios organizados por día.';

  @override
  String get agendaEmptyTitle => 'Tu agenda está despejada';

  @override
  String get agendaEmptyBody =>
      'Agrega una tarea o un examen para empezar a planear tus entregas.';

  @override
  String get agendaEmptyAction => 'Agregar primera entrega';

  @override
  String get agendaFiltersAll => 'Todo';

  @override
  String get agendaFilterTasks => 'Tareas';

  @override
  String get agendaFilterExams => 'Exámenes';

  @override
  String get agendaFilterDone => 'Completadas';

  @override
  String get agendaToday => 'Hoy';

  @override
  String get agendaTomorrow => 'Mañana';

  @override
  String get agendaOverdueTitle => 'Vencidas';

  @override
  String get agendaOverdueEmpty => 'Nada vencido. Vas al día.';

  @override
  String get agendaRemindersTitle => 'Próximos recordatorios';

  @override
  String get agendaNoReminders => 'No tienes recordatorios programados.';

  @override
  String get agendaReminderHint =>
      'Los recordatorios se guardan contigo y se muestran aquí según su fecha.';

  @override
  String get agendaNoMatches => 'No hay elementos con este filtro.';

  @override
  String get agendaNoSubject => 'Sin materia';

  @override
  String get markDone => 'Marcar como completada';

  @override
  String get markPending => 'Marcar como pendiente';

  @override
  String get kindTask => 'Tarea';

  @override
  String get kindExam => 'Examen';

  @override
  String get kindOther => 'Otro';

  @override
  String get priorityNone => 'Sin prioridad';

  @override
  String get priorityLow => 'Baja';

  @override
  String get priorityMedium => 'Media';

  @override
  String get priorityHigh => 'Alta';

  @override
  String get assessmentFormCreateTaskTitle => 'Nueva tarea';

  @override
  String get assessmentFormCreateExamTitle => 'Nuevo examen';

  @override
  String get assessmentFormEditTitle => 'Editar entrega';

  @override
  String get assessmentFormCreateSubtitle =>
      'Agrega los detalles y no se te olvidará.';

  @override
  String get assessmentFormEditSubtitle =>
      'Actualiza la fecha, la prioridad o la nota.';

  @override
  String get assessmentKind => 'Tipo';

  @override
  String get assessmentTitle => 'Título';

  @override
  String get assessmentTitleHint => 'Ej. Ensayo final de historia';

  @override
  String get assessmentTitleRequired => 'Escribe un título.';

  @override
  String get assessmentTitleTooLong =>
      'El título no puede superar los 160 caracteres.';

  @override
  String get assessmentSubject => 'Materia';

  @override
  String get assessmentSubjectMissing => 'Elige una materia.';

  @override
  String get assessmentDueDate => 'Fecha de entrega';

  @override
  String get assessmentDueTime => 'Hora';

  @override
  String get assessmentAllDay => 'Todo el día';

  @override
  String get assessmentPriority => 'Prioridad';

  @override
  String get assessmentReminder => 'Recordatorio';

  @override
  String get reminderNone => 'Sin recordatorio';

  @override
  String get reminderOneHour => '1 hora antes';

  @override
  String get reminderOneDay => '1 día antes';

  @override
  String get assessmentGrade => 'Calificación (opcional)';

  @override
  String get assessmentGradeHint =>
      'Puedes agregarla ahora o más tarde desde el mismo formulario.';

  @override
  String get assessmentScore => 'Nota';

  @override
  String get assessmentMaxScore => 'Máximo';

  @override
  String get assessmentWeight => 'Peso';

  @override
  String get assessmentInvalidGrade =>
      'Revisa la nota: debe ser un número válido y el máximo y el peso deben ser mayores que cero.';

  @override
  String get assessmentNotes => 'Notas (opcional)';

  @override
  String get assessmentNotesHint => 'Instrucciones, temas o enlaces de estudio';

  @override
  String get assessmentSaved => 'Entrega guardada.';

  @override
  String get assessmentDeleted => 'Entrega eliminada.';

  @override
  String get assessmentDone => 'Entrega completada.';

  @override
  String get assessmentPending => 'Entrega marcada como pendiente.';

  @override
  String get assessmentOptionsTooltip => 'Opciones de la entrega';

  @override
  String assessmentDeleteTitle(String title) {
    return '¿Eliminar «$title»?';
  }

  @override
  String get assessmentDeleteBody =>
      'La entrega y sus recordatorios se quitarán de tu agenda.';

  @override
  String get gradesTitle => 'Calificaciones';

  @override
  String get gradesSubtitle =>
      'Promedios ponderados por materia y una calculadora rápida.';

  @override
  String get gradesOverall => 'Promedio general';

  @override
  String gradesGradedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entregas con nota',
      one: '1 entrega con nota',
      zero: 'Sin notas registradas',
    );
    return '$_temp0';
  }

  @override
  String get gradesPerSubject => 'Promedio por materia';

  @override
  String get gradesNoGradesTitle => 'Aún no hay notas';

  @override
  String get gradesNoGradesBody =>
      'Agrega una calificación a una tarea o examen y verás aquí tu promedio ponderado.';

  @override
  String get gradesCalculatorTitle => 'Calculadora de calificaciones';

  @override
  String get gradesCalculatorSubtitle =>
      'Prueba escenarios con nota, máximo y peso para cada componente.';

  @override
  String get gradesScore => 'Nota';

  @override
  String get gradesMax => 'Máximo';

  @override
  String get gradesWeightLabel => 'Peso';

  @override
  String get gradesAddComponent => 'Agregar componente';

  @override
  String get gradesRemoveComponent => 'Quitar componente';

  @override
  String get gradesResult => 'Resultado';

  @override
  String get gradesNoResult =>
      'Completa al menos una nota para ver el resultado ponderado.';

  @override
  String get attendanceTitle => 'Asistencia';

  @override
  String get attendanceSubtitle =>
      'Registra tu asistencia por materia y consulta tus porcentajes.';

  @override
  String get attendanceNoSubjectsTitle => 'Sin materias para registrar';

  @override
  String get attendanceNoSubjectsBody =>
      'Crea una materia y vuelve aquí para marcar tu asistencia.';

  @override
  String get attendanceOverall => 'Asistencia general';

  @override
  String attendanceRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
      zero: 'Sin registros',
    );
    return '$_temp0';
  }

  @override
  String attendanceRate(String rate) {
    return 'Asistencia: $rate%';
  }

  @override
  String get attendanceNoRecords => 'Sin registros todavía';

  @override
  String get attendanceToday => 'Hoy';

  @override
  String get attendanceDate => 'Fecha de asistencia';

  @override
  String get attendancePrevDay => 'Día anterior';

  @override
  String get attendanceNextDay => 'Día siguiente';

  @override
  String get attendancePresent => 'Presente';

  @override
  String get attendanceLate => 'Tarde';

  @override
  String get attendanceAbsent => 'Ausente';

  @override
  String get attendanceExcused => 'Justificada';

  @override
  String get attendanceHistory => 'Historial reciente';

  @override
  String get attendanceNoHistory =>
      'Cuando marques asistencia, verás el historial aquí.';

  @override
  String get attendanceSaved => 'Asistencia guardada.';

  @override
  String get attendanceCleared => 'Registro de asistencia quitado.';

  @override
  String get attendanceClear => 'Quitar registro';

  @override
  String get focusTitle => 'Temporizador de enfoque';

  @override
  String get focusSubtitle =>
      'Concéntrate en una tarea y registra tu tiempo de estudio.';

  @override
  String get focusModeFocus => 'Enfoque';

  @override
  String get focusModeShort => 'Descanso corto';

  @override
  String get focusModeLong => 'Descanso largo';

  @override
  String get focusStart => 'Iniciar';

  @override
  String get focusPause => 'Pausar';

  @override
  String get focusResume => 'Reanudar';

  @override
  String get focusReset => 'Reiniciar';

  @override
  String get focusSaveProgress => 'Guardar avance';

  @override
  String get focusSubject => 'Materia (opcional)';

  @override
  String get focusNoSubject => 'Sin materia';

  @override
  String get focusSessionSaved => 'Sesión de enfoque guardada.';

  @override
  String get focusProgressSaved => 'Avance guardado.';

  @override
  String get focusMinutesToday => 'Minutos hoy';

  @override
  String get focusSessionsCount => 'Sesiones';

  @override
  String get focusHistory => 'Sesiones recientes';

  @override
  String get focusHistoryEmpty => 'Todavía no hay sesiones guardadas.';

  @override
  String focusMinutesShort(int count) {
    return '$count min';
  }

  @override
  String get focusCompletedTitle => '¡Buen trabajo!';

  @override
  String get focusCompletedBody => 'Guardamos tu sesión de enfoque.';

  @override
  String get focusBreakHint =>
      'Los descansos no se guardan como sesiones de enfoque.';

  @override
  String get focusHint =>
      'Elige un bloque de tiempo y empieza. Puedes pausar o guardar tu avance.';

  @override
  String get dataExportTitle => 'Exportar calendario (.ics)';

  @override
  String get dataExportSubtitle =>
      'Descarga tus clases, tareas y exámenes para tu calendario.';

  @override
  String exportSaved(String path) {
    return 'Calendario exportado en $path';
  }

  @override
  String get exportEmpty =>
      'Tu periodo no tiene clases ni entregas para exportar.';

  @override
  String get exportError =>
      'No pudimos exportar el calendario. Inténtalo de nuevo.';

  @override
  String homeClassesTodayTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clases hoy',
      one: '1 clase hoy',
      zero: 'Hoy no hay clases',
    );
    return '$_temp0';
  }

  @override
  String get homeClassesTodayBody => 'Tu horario para hoy está despejado.';

  @override
  String homeNextClass(String subject, String time) {
    return 'Próxima clase: $subject a las $time';
  }

  @override
  String homeWeekDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entregas completadas esta semana',
      one: '1 entrega completada esta semana',
      zero: 'Sin trabajo registrado',
    );
    return '$_temp0';
  }

  @override
  String homeUpcomingSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entregas pendientes',
      one: '1 entrega pendiente',
      zero: 'Nada pendiente',
    );
    return '$_temp0';
  }

  @override
  String homeNextDue(String title, String date) {
    return 'Próxima: $title · $date';
  }

  @override
  String rhythmFocus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones de enfoque',
      one: '1 sesión de enfoque',
      zero: 'Sin sesiones de enfoque',
    );
    return '$_temp0';
  }

  @override
  String rhythmWeekDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entregas completadas esta semana',
      one: '1 entrega completada esta semana',
      zero: 'Sin entregas completadas',
    );
    return '$_temp0';
  }

  @override
  String get homeClassesDoneBody => 'Ya terminaron tus clases de hoy.';

  @override
  String get breaksTitle => 'Recesos';

  @override
  String get breaksSubtitle => 'Vacaciones y pausas del periodo activo.';

  @override
  String get breaksNewButton => 'Nuevo receso';

  @override
  String get breaksFormCreateTitle => 'Nuevo receso';

  @override
  String get breaksFormEditTitle => 'Editar receso';

  @override
  String get breaksFormSubtitle =>
      'Las clases dentro de estas fechas se ocultan y no se exportan al calendario.';

  @override
  String get breaksNameLabel => 'Nombre';

  @override
  String get breaksNameHint => 'p. ej., Semana Santa';

  @override
  String get breaksStartLabel => 'Inicio';

  @override
  String get breaksEndLabel => 'Fin';

  @override
  String get breaksNoteLabel => 'Nota (opcional)';

  @override
  String get breaksNameRequired => 'Escribe un nombre para el receso.';

  @override
  String get breaksNameTooLong => 'El nombre es demasiado largo.';

  @override
  String get breaksInvalidRange =>
      'La fecha de fin debe ser igual o posterior al inicio.';

  @override
  String get breaksSaved => 'Receso guardado.';

  @override
  String get breaksDeleted => 'Receso eliminado.';

  @override
  String breaksDeleteTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get breaksDeleteBody =>
      'Las clases volverán a aparecer en esas fechas.';

  @override
  String get breaksEmptyTitle => 'Sin recesos';

  @override
  String get breaksEmptyBody =>
      'Añade vacaciones o pausas para ocultar tus clases en esas fechas.';

  @override
  String breaksDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String breaksActiveToday(String name) {
    return 'Hoy estás de receso: $name';
  }

  @override
  String get notesTitle => 'Apuntes';

  @override
  String get notesSubtitle =>
      'Guarda ideas, resúmenes y archivos de tus materias.';

  @override
  String get notesNewButton => 'Nuevo apunte';

  @override
  String get notesFormCreateTitle => 'Nuevo apunte';

  @override
  String get notesFormEditTitle => 'Editar apunte';

  @override
  String get notesFormSubtitle => 'Se guarda solo en este dispositivo.';

  @override
  String get notesTitleLabel => 'Título';

  @override
  String get notesTitleRequired => 'Escribe un título para el apunte.';

  @override
  String get notesTitleTooLong => 'El título es demasiado largo.';

  @override
  String get notesBodyLabel => 'Contenido';

  @override
  String get notesBodyHint => 'Escribe tus ideas, resúmenes o referencias…';

  @override
  String get notesSubjectLabel => 'Materia (opcional)';

  @override
  String get notesNoSubject => 'Sin materia';

  @override
  String get notesSaved => 'Apunte guardado.';

  @override
  String get notesDeleted => 'Apunte eliminado.';

  @override
  String notesDeleteTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get notesDeleteBody => 'También se eliminarán sus adjuntos.';

  @override
  String get notesEmptyTitle => 'Sin apuntes';

  @override
  String get notesEmptyBody =>
      'Crea tu primer apunte para tenerlo siempre a mano.';

  @override
  String get notesFilterAll => 'Todas';

  @override
  String notesAttachmentsTitle(int count) {
    return 'Adjuntos ($count)';
  }

  @override
  String get notesAddAttachment => 'Adjuntar archivo';

  @override
  String get notesAttachmentAdded => 'Archivo adjuntado.';

  @override
  String get notesAttachmentDeleted => 'Adjunto eliminado.';

  @override
  String get notesAttachmentTooLarge => 'El archivo supera el límite de 10 MB.';

  @override
  String get notesAttachmentEmpty => 'El archivo está vacío.';

  @override
  String get notesAttachmentSave => 'Descargar';

  @override
  String notesAttachmentSaved(String location) {
    return 'Archivo guardado en $location.';
  }

  @override
  String notesAttachmentDeleteTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String notesUpdated(String date) {
    return 'Actualizado $date';
  }

  @override
  String get notesAttachmentPickerError =>
      'No se pudo abrir el selector de archivos.';

  @override
  String get notesAttachmentFailed => 'No se pudo adjuntar el archivo.';

  @override
  String get notesBodyEmpty => 'Sin contenido';

  @override
  String get groupsTitle => 'Grupos de estudio';

  @override
  String get groupsSubtitle =>
      'Organiza equipos, encuentros y personas de tus materias.';

  @override
  String get groupsNewButton => 'Nuevo grupo';

  @override
  String get groupsFormCreateTitle => 'Nuevo grupo';

  @override
  String get groupsFormEditTitle => 'Editar grupo';

  @override
  String get groupsFormSubtitle => 'Se guarda solo en este dispositivo.';

  @override
  String get groupsNameLabel => 'Nombre';

  @override
  String get groupsNameHint => 'p. ej., Cálculo II · equipo 3';

  @override
  String get groupsNameRequired => 'Escribe un nombre para el grupo.';

  @override
  String get groupsNameTooLong => 'El nombre es demasiado largo.';

  @override
  String get groupsDuplicateName => 'Ya existe un grupo con ese nombre.';

  @override
  String get groupsSubjectMissing =>
      'La materia seleccionada ya no está disponible.';

  @override
  String get groupsSubjectLabel => 'Materia (opcional)';

  @override
  String get groupsNoSubject => 'Sin materia';

  @override
  String get groupsMeetingLabel => 'Encuentro (opcional)';

  @override
  String get groupsMeetingHint => 'p. ej., Jueves 18:00 · Biblioteca';

  @override
  String get groupsDescriptionLabel => 'Descripción (opcional)';

  @override
  String get groupsDescriptionHint => 'Objetivo, temas o acuerdos del grupo…';

  @override
  String get groupsColorLabel => 'Color';

  @override
  String get groupsSaved => 'Grupo guardado.';

  @override
  String get groupsDeleted => 'Grupo eliminado.';

  @override
  String groupsDeleteTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get groupsDeleteBody => 'También se eliminarán sus integrantes.';

  @override
  String get groupsEmptyTitle => 'Sin grupos';

  @override
  String get groupsEmptyBody =>
      'Crea un grupo para organizar encuentros y personas.';

  @override
  String groupsMembersTitle(int count) {
    return 'Integrantes ($count)';
  }

  @override
  String get groupsNoMembers => 'Aún no hay integrantes.';

  @override
  String get groupsAddMember => 'Agregar integrante';

  @override
  String get groupsMemberFormTitle => 'Nuevo integrante';

  @override
  String get groupsMemberNameLabel => 'Nombre';

  @override
  String get groupsMemberNameHint => 'p. ej., Ana';

  @override
  String get groupsMemberContactLabel => 'Contacto (opcional)';

  @override
  String get groupsMemberContactHint => 'Correo, usuario o teléfono';

  @override
  String get groupsMemberNameRequired => 'Escribe el nombre del integrante.';

  @override
  String get groupsMemberNameTooLong => 'El nombre es demasiado largo.';

  @override
  String get groupsMemberContactTooLong => 'El contacto es demasiado largo.';

  @override
  String get groupsMemberSaved => 'Integrante agregado.';

  @override
  String get groupsMemberRemoved => 'Integrante eliminado.';

  @override
  String groupsRemoveMemberTitle(String name) {
    return '¿Quitar a «$name»?';
  }

  @override
  String get groupsRemoveMemberBody => 'Solo se quita de este grupo.';

  @override
  String get syncTitle => 'Sincronización autoalojable';

  @override
  String get syncSubtitle =>
      'Respalda y sincroniza tus datos con un servidor propio, solo cuando tú quieras.';

  @override
  String get syncPrivacyTitle => 'Opcional y explícita';

  @override
  String get syncPrivacyBody =>
      'StudyBoard no se conecta a nada por su cuenta. Al sincronizar, se envía una copia de tus datos al servidor que configures. La URL y el token se guardan sin cifrar en este dispositivo y solo se envían por HTTPS (o a localhost).';

  @override
  String get syncConnectionSection => 'Servidor de sincronización';

  @override
  String get syncUrlLabel => 'URL del servidor';

  @override
  String get syncUrlHint => 'https://mi-servidor.example/studyboard';

  @override
  String get syncTokenLabel => 'Token (opcional)';

  @override
  String get syncTokenHint => 'Se envía como Bearer si lo escribes';

  @override
  String get syncShowToken => 'Mostrar';

  @override
  String get syncHideToken => 'Ocultar';

  @override
  String get syncNow => 'Sincronizar ahora';

  @override
  String get syncProbe => 'Probar conexión';

  @override
  String get syncClear => 'Borrar configuración';

  @override
  String get syncWorking => 'Conectando con el servidor…';

  @override
  String syncLastSync(String date) {
    return 'Última sincronización: $date';
  }

  @override
  String get syncProbeFound =>
      'Conexión correcta. El servidor ya tiene una copia.';

  @override
  String get syncProbeEmpty =>
      'Conexión correcta. El servidor aún no tiene datos.';

  @override
  String syncResultSummary(int downloaded, int uploaded) {
    return 'Sincronización completada: $downloaded recibidos y $uploaded enviados.';
  }

  @override
  String get syncDone => 'Datos sincronizados.';

  @override
  String get syncCleared => 'Configuración de sincronización borrada.';

  @override
  String get syncClearTitle => '¿Borrar la configuración de sincronización?';

  @override
  String get syncClearBody =>
      'Se quitarán la URL, el token y la fecha de la última sincronización de este dispositivo. Tus datos locales no se tocan.';

  @override
  String get syncErrorNotConfigured => 'Escribe una URL http(s) válida.';

  @override
  String get syncErrorInsecure =>
      'Usa una URL https://. Solo se permite http:// en localhost.';

  @override
  String get syncErrorUnauthorized => 'El servidor rechazó el token.';

  @override
  String get syncErrorNetwork => 'No pudimos conectar con el servidor.';

  @override
  String get syncErrorServer => 'El servidor respondió con un error.';

  @override
  String get syncErrorInvalidResponse =>
      'La respuesta del servidor no es válida.';

  @override
  String get syncErrorFormat =>
      'La copia remota no tiene un formato compatible.';

  @override
  String get syncErrorLocal => 'No pudimos aplicar los datos sincronizados.';

  @override
  String get syncHelpTitle => '¿Cómo funciona?';

  @override
  String get syncHelpBody =>
      'Usa el protocolo GET/PUT del proyecto con el servidor de referencia tools/studyboard_sync_server.py o cualquier servicio compatible. Las filas se combinan por id y updated_at, y los borrados se propagan.';

  @override
  String get moduleAiScan => 'Escanear horario con IA';

  @override
  String get moduleSync => 'Sincronización propia';

  @override
  String get dataSyncTitle => 'Sincronización autoalojable';

  @override
  String get dataSyncSubtitle =>
      'Conecta un servidor propio y sincroniza cuando quieras.';

  @override
  String get dataAiScanTitle => 'Escanear horario con IA';

  @override
  String get dataAiScanSubtitle =>
      'Usa tu propia clave para importar clases desde una imagen.';

  @override
  String get dataGroupsTitle => 'Grupos de estudio';

  @override
  String get dataGroupsSubtitle =>
      'Organiza equipos, encuentros e integrantes.';

  @override
  String get scanTitle => 'Escanear horario con IA';

  @override
  String get scanSubtitle =>
      'Convierte una foto o captura de tu horario en clases, usando tu propia clave.';

  @override
  String get scanPrivacyTitle => 'Tu clave, tu proveedor';

  @override
  String get scanPrivacyBody =>
      'La imagen y la clave solo se envían al endpoint que configures. La clave se guarda sin cifrar en este dispositivo y solo se envía por HTTPS (o a localhost).';

  @override
  String get scanConfigSection => 'Proveedor de IA';

  @override
  String get scanEndpointLabel => 'Endpoint compatible con OpenAI';

  @override
  String get scanEndpointHint => 'https://api.openai.com/v1';

  @override
  String get scanModelLabel => 'Modelo';

  @override
  String get scanModelHint => 'gpt-4o-mini';

  @override
  String get scanApiKeyLabel => 'Clave de API';

  @override
  String get scanApiKeyHint => 'sk-…';

  @override
  String get scanSaveConfig => 'Guardar configuración';

  @override
  String get scanConfigSaved => 'Configuración de IA guardada.';

  @override
  String get scanImageSection => 'Imagen del horario';

  @override
  String get scanNoImageHint =>
      'Elige una imagen PNG, JPG o WebP de tu horario. Se analizará solo cuando pulses «Analizar».';

  @override
  String get scanPickImage => 'Elegir imagen';

  @override
  String get scanChangeImage => 'Cambiar imagen';

  @override
  String get scanAnalyze => 'Analizar';

  @override
  String get scanWorking => 'Analizando la imagen…';

  @override
  String scanPreviewSection(int count) {
    return 'Clases detectadas ($count)';
  }

  @override
  String scanPreviewSubtitle(String period) {
    return 'Se importarán en el periodo «$period».';
  }

  @override
  String get scanNoPeriodHint =>
      'Crea un periodo activo para importar las clases.';

  @override
  String scanImportButton(int count) {
    return 'Importar $count clases';
  }

  @override
  String get scanNoClasses => 'No se detectaron clases en la imagen.';

  @override
  String scanImportSummary(int imported, int skipped, int subjects) {
    return 'Se importaron $imported clases y se omitieron $skipped. Materias nuevas: $subjects.';
  }

  @override
  String get scanHelpTitle => 'Cómo funciona';

  @override
  String get scanHelpBody =>
      'Se envía la imagen al modelo que elijas con una petición de chat compatible con OpenAI. Las clases detectadas se muestran antes de importar; las materias nuevas se crean automáticamente y los bloques que se solapan se omiten.';

  @override
  String get scanErrorMissingKey => 'Escribe tu clave de API para continuar.';

  @override
  String get scanErrorInvalidEndpoint =>
      'El endpoint no es una URL http(s) válida.';

  @override
  String get scanErrorInsecureEndpoint =>
      'Usa un endpoint https://. Solo se permite http:// en localhost.';

  @override
  String get scanErrorImageTooLarge => 'La imagen supera el límite de 12 MB.';

  @override
  String get scanErrorEmptyImage => 'La imagen está vacía.';

  @override
  String get scanErrorNoImage => 'Elige una imagen primero.';

  @override
  String get scanErrorPicker => 'No se pudo abrir el selector de archivos.';

  @override
  String get scanErrorNetwork => 'No pudimos conectar con el proveedor de IA.';

  @override
  String get scanErrorUnauthorized => 'El proveedor rechazó la clave de API.';

  @override
  String get scanErrorRateLimited =>
      'El proveedor limitó las solicitudes. Intenta más tarde.';

  @override
  String get scanErrorServer => 'El proveedor respondió con un error.';

  @override
  String get scanErrorInvalidResponse =>
      'La respuesta del modelo no se pudo interpretar.';

  @override
  String get scanErrorNoPeriod => 'Crea un periodo activo antes de importar.';

  @override
  String get scanErrorImport => 'No se pudieron importar las clases.';

  @override
  String get gradesCompareButton => 'Comparar periodos';

  @override
  String get compareTitle => 'Comparar periodos';

  @override
  String get compareSubtitle =>
      'Compara tu promedio general y por materia entre periodos.';

  @override
  String get compareRefresh => 'Actualizar';

  @override
  String get compareLoadErrorTitle => 'No se pudo cargar la comparativa';

  @override
  String get compareLoadErrorBody =>
      'Intenta actualizar la página para volver a calcular los promedios.';

  @override
  String get compareRetry => 'Reintentar';

  @override
  String get compareNoGradesTitle => 'Aún no hay notas para comparar';

  @override
  String get compareNoGradesBody =>
      'Registra calificaciones en tus materias y aquí verás la comparación entre periodos.';

  @override
  String get compareGoToGrades => 'Ir a Calificaciones';

  @override
  String get compareOnePeriodHint =>
      'Solo hay un periodo con notas. Agrega calificaciones en otro periodo para comparar.';

  @override
  String get compareOverallTitle => 'Promedio general por periodo';

  @override
  String get compareSubjectsTitle => 'Comparativa por materia';

  @override
  String get compareSubjectsSubtitle =>
      'Promedios ponderados con la misma fórmula que Calificaciones.';

  @override
  String get compareNoSubjects =>
      'No hay materias con notas en estos periodos.';

  @override
  String get compareSubjectColumn => 'Materia';

  @override
  String get compareBestBadge => 'Mejor promedio';

  @override
  String get compareActiveBadge => 'Activo';

  @override
  String get classSubjectHint => 'Escribe o elige una materia';

  @override
  String get classSubjectExisting => 'Materias existentes';

  @override
  String classSubjectCreateHint(String name) {
    return 'Se creará la materia «$name».';
  }

  @override
  String get classWeekdays => 'Días';

  @override
  String get classWeekdaysHint => 'Elige uno o varios días.';

  @override
  String get classWeekdayMissing => 'Elige al menos un día para la clase.';

  @override
  String classOverlapOnDays(String days) {
    return 'Se cruza con otra clase en: $days.';
  }

  @override
  String get dataPdfImportTitle => 'Importar horario desde PDF';

  @override
  String get dataPdfImportSubtitle =>
      'Carga tus clases desde el PDF del horario de tu institución.';

  @override
  String get pdfImportTitle => 'Importar horario desde PDF';

  @override
  String get pdfImportSubtitle =>
      'Elige el PDF de tu horario (BUAP o cualquier institución) y carga sus clases en Horarios.';

  @override
  String get pdfImportPrivacyTitle => 'Procesamiento local';

  @override
  String get pdfImportPrivacyBody =>
      'El PDF se lee en tu dispositivo para extraer las clases. No se sube a ningún servidor ni necesita conexión.';

  @override
  String get pdfImportFileSection => 'Archivo PDF';

  @override
  String get pdfImportNoFileHint =>
      'Elige un PDF con texto seleccionable: el horario oficial de tu facultad, una captura exportada o el archivo que te compartió tu institución.';

  @override
  String get pdfImportPick => 'Elegir PDF';

  @override
  String get pdfImportChange => 'Cambiar PDF';

  @override
  String get pdfImportWorking => 'Analizando el horario…';

  @override
  String pdfImportPreviewSection(int count) {
    return 'Clases detectadas ($count)';
  }

  @override
  String get pdfImportSectionLabel => 'Sección del horario';

  @override
  String get pdfImportAllSections => 'Todas';

  @override
  String pdfImportImportButton(int count) {
    return 'Importar $count clases';
  }

  @override
  String get pdfImportNoClasses =>
      'No se encontraron clases en este PDF. Si es una imagen escaneada, usa «Escanear horario con IA».';

  @override
  String get pdfImportHelpTitle => 'Cómo funciona';

  @override
  String get pdfImportHelpBody =>
      'StudyBoard lee el texto del PDF en tu dispositivo y reconoce listas por día y hora, programaciones de la BUAP con claves de días y tablas con columnas de lunes a viernes. Revisa la vista previa, elige la sección si el PDF trae varias y quita las clases que no necesites antes de importar.';

  @override
  String get pdfImportErrorEmpty => 'El archivo está vacío.';

  @override
  String get pdfImportErrorTooLarge => 'El PDF supera el límite de 20 MB.';

  @override
  String get pdfImportErrorNotPdf => 'El archivo no es un PDF válido.';

  @override
  String get pdfImportErrorTooManyPages =>
      'El PDF tiene demasiadas páginas (máximo 40).';

  @override
  String get pdfImportErrorUnreadable =>
      'No se pudo leer el PDF. Puede estar dañado o protegido con contraseña.';

  @override
  String get pdfImportErrorNoText =>
      'Este PDF no tiene texto seleccionable (parece escaneado). Usa «Escanear horario con IA» para importarlo desde una imagen.';

  @override
  String get pdfImportErrorPicker =>
      'No se pudo abrir el selector de archivos.';

  @override
  String get pdfImportErrorUnknown => 'No se pudo analizar el PDF.';

  @override
  String get pdfImportErrorNoPeriod =>
      'Crea un periodo activo antes de importar.';

  @override
  String get pdfImportErrorImport => 'No se pudieron importar las clases.';

  @override
  String get retry => 'Reintentar';

  @override
  String get screenLoadError =>
      'No se pudo cargar esta pantalla. Revisa tu conexión e inténtalo de nuevo.';
}
