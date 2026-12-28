# ADR 0002 · Modelo de datos y servicios para Fase 1 y Fase 2

- **Estado**: aceptado
- **Fecha**: 2026-12-22
- **Contexto**: StudyBoard ya tenía periodos académicos y la base visual. Faltaban materias, horario, entregas, agenda, calificaciones, asistencia, recesos, apuntes con adjuntos, temporizador de enfoque y exportación `.ics`, todo sin conexión ni cuentas.

## Decisión

### 1. Esquema Drift v3

Se amplía el esquema en dos migraciones incrementales:

- **v2**: `assessments` gana `score`, `max_score` y `weight` para promedios ponderados; se añaden `attendance_records` (una marca viva por materia y fecha ISO) y `focus_sessions` (duración en segundos y materia opcional).
- **v3**: se añaden `period_breaks` (rangos inclusivos `YYYY-MM-DD`), `notes` (apunte por periodo, materia opcional) y `attachments` (metadatos + bytes del archivo).

Todas las tablas mantienen IDs UUIDv7, timestamps UTC en milisegundos, borrado lógico, claves foráneas con `RESTRICT` y validaciones de dominio en los repositorios. Las fechas de calendario se guardan como `YYYY-MM-DD` para no depender de la zona horaria.

### 2. Adjuntos dentro de la base local

Los archivos adjuntos se guardan como `BLOB` en `attachments` con un límite de 10 MB. Así los apuntes siguen siendo autocontenidos, offline y portables sin depender de rutas externas ni de permisos del sistema. El selector de archivos usa `file_selector` (oficial de Flutter, con implementación web) y la descarga usa import condicional: `path_provider` en IO y `Blob` + `<a download>` en web.

### 3. Exportación `.ics` como función pura

`buildIcs` es una función pura que recibe periodo, materias, bloques, entregas, recordatorios y recesos. Genera un calendario RFC 5545 con `VEVENT` recurrentes (`RRULE`), `EXDATE` para clases dentro de recesos, `VALARM` para recordatorios, plegado de líneas a 75 octetos y CRLF. El guardado usa el mismo patrón de import condicional que los adjuntos (`path_provider`/`Blob`).

### 4. Contenedor macOS y descargas

El contenedor Swift de macOS añade `WKDownloadDelegate` y `NSSavePanel` para que las descargas generadas por la build web (`.ics` y adjuntos) se guarden donde elija la persona usuaria, manteniendo el servidor local ligado a `127.0.0.1`.

### 5. Recesos en la interfaz

Los recesos se aplican en Inicio (hero y métricas), el rail derecho, el horario (aviso del día) y la exportación `.ics`. Las vistas semanales/mensuales siguen mostrando el horario base; el aviso indica cuándo el día actual cae en un receso.

## Consecuencias

- Positivo: la Fase 1 y la Fase 2 comparten un único almacén local, las pruebas de repositorio cubren validaciones y la exportación `.ics` se prueba sin tocar el sistema de archivos.
- Negativo / a vigilar: los adjuntos aumentan el tamaño de la base (límite 10 MB por archivo); los cambios de esquema requieren regenerar `app_database.g.dart` con `build_runner`; el guardado de adjuntos en la base puede requerir cuidado con el almacenamiento del navegador.
- Comparar periodos y promedio se resolvió después en el [ADR 0004](0004-comparar-periodos-y-promedio.md) reutilizando la misma lógica de promedio ponderado. La Fase 3 (grupos de estudio, sincronización autoalojable y escaneo con IA) se documenta en el [ADR 0003](0003-fase-3-sync-grupos-e-ia.md).
