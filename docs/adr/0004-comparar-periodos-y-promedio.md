# ADR 0004 · Comparar periodos y promedio

- **Fecha**: 2026-12-22
- **Estado**: Aceptado
- **Contexto**: era el único módulo pendiente de la Fase 2 («Comparar periodos y promedio» en Explorar). La app ya calculaba promedios ponderados por materia y generales en Calificaciones y ya guardaba materias y calificaciones por periodo.

## Decisión

1. **Reutilizar la fórmula existente**: `summarizePeriod` agrupa las evaluaciones con nota por materia y aplica `weightedAverage` y `overallAverage` de `lib/features/grades/domain/grade_math.dart`. El promedio general de un periodo sigue siendo la media de los promedios por materia con notas, igual que en Calificaciones.
2. **Servicio inyectable**: `PeriodComparisonService` recibe `PeriodRepository`, `SubjectRepository` y `AssessmentRepository`, carga los periodos ordenados cronológicamente (fecha de inicio, creación e id como desempates) y devuelve un `PeriodGradeSummary` por periodo. Se expone con `FutureProvider.autoDispose` para recalcular al reabrir o pulsar «Actualizar».
3. **Comparativa por materia**: `buildSubjectComparison` empareja materias entre periodos por nombre recortado y en minúsculas (conservando acentos) y solo muestra filas con al menos una nota en algún periodo. La primera aparición define el color visible.
4. **Lectura sin datos**: sin periodos se ofrece crear uno; sin notas en ningún periodo se enlaza a Calificaciones; con un solo periodo con notas se muestra una pista y no se marca «mejor promedio» (no hay comparación real).
5. **Interfaz**: ruta `/compare` bajo el shell común, acceso desde Explorar y desde la cabecera de Calificaciones. El promedio general se muestra con barra proporcional, insignias de «Activo» y «Mejor promedio», y la tabla por materia permite desplazamiento horizontal cuando hay muchos periodos. Textos nuevos en `app_es.arb` y `app_en.arb`.

## Consecuencias

- Positivo: una sola fuente de verdad para el cálculo de promedios; la comparativa se prueba con lógica pura y con la base Drift en memoria; no requiere cambios de esquema ni red.
- Negativo / a vigilar: el emparejamiento por nombre puede unir materias homónimas dentro de un mismo periodo si se crean en periodos distintos con el mismo nombre; las diferencias de acentuación o idioma no se normalizan. La carga hace una consulta por periodo, aceptable para la escala local de la app.
- Al completar el último módulo, Explorar deja de necesitar estados de fase o avisos de módulo no disponible.
