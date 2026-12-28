# StudyBoard

**Tu semestre, en orden.** Planificador académico open source para bachillerato y universidad. Funciona sin conexión, sin cuentas y sin suscripciones: tus datos se quedan en tu dispositivo.

**[Pruébala en la web](https://crisswl.github.io/studyboard/)** · **[Descarga StudyBoard para macOS](https://github.com/Crisswl/studyboard/releases/latest)**

[English version](README.en.md) · [Guía de contribución](CONTRIBUTING.md) · [Código de conducta](CODE_OF_CONDUCT.md) · [Changelog](CHANGELOG.md)

## Por qué StudyBoard

- **Local-first**: todo se guarda en una base SQLite local (Drift). No hay servidor obligatorio ni telemetría.
- **Sin cuentas**: no hay registro, contraseña, anuncios ni planes «Pro». Todas las funciones son parte del proyecto.
- **Multiplataforma**: web, escritorio (macOS, Windows, Linux) y móvil (Android, iOS) con Flutter.
- **Bilingüe**: español e inglés, con fechas y textos localizados.
- **Tema oscuro y claro**: el modo oscuro es la referencia visual; el claro conserva la misma jerarquía y acentos.
- **Open source**: licencia GPL-3.0-or-later.

## Estado actual

Versión **0.4.5**: Fases 1, 2 y 3 completas, con datos locales y funciones opcionales que solo se activan con configuración explícita.

| Área | Estado |
| --- | --- |
| Shell responsive (sidebar, rail derecho, drawer móvil, barra inferior, FAB) | Disponible |
| Tema oscuro/claro y preferencias persistentes | Disponible |
| Internacionalización es/en | Disponible |
| Atajos de teclado (`⌘1–⌘5`, `⌘K` / `Ctrl+1–5`, `Ctrl+K`) | Disponible |
| Búsqueda global y modal «Agregar» | Disponible (periodos, materias, entregas y recordatorios, apuntes y grupos; con «Agregar» para clases y más) |
| **Periodos académicos** (crear, editar, activar, eliminar) | Disponible |
| **Materias** con color y profesor | Disponible |
| **Horario** en vistas día, semana y mes | Disponible |
| **Tareas, exámenes y recordatorios** con prioridad y notas | Disponible |
| **Agenda** por días con filtros y columna de vencidos | Disponible |
| **Calificaciones** ponderadas, promedio y calculadora | Disponible |
| **Asistencia** por materia y día | Disponible |
| **Recesos** que ocultan clases y se excluyen del `.ics` | Disponible |
| **Apuntes** con adjuntos guardados en la base local | Disponible |
| **Temporizador de enfoque** con historial y materia opcional | Disponible |
| **Exportación `.ics`** del periodo activo | Disponible |
| Inicio, Explorar y Ajustes | Disponibles con datos reales y estados vacíos honestos |
| **Grupos de estudio** con integrantes, materia opcional y nota de encuentro | Disponible |
| **Sincronización opcional autoalojable** (servidor propio + token) | Disponible (requiere configuración) |
| **Escaneo de horarios con IA** usando clave propia | Disponible (requiere configuración) |
| **Importar horario desde PDF** (BUAP o cualquier institución, local) | Disponible |
| **Comparar periodos y promedio** por materia | Disponible |

### Detalles de Periodos académicos

- Nombre de 1 a 80 caracteres, sin duplicados ignorando mayúsculas y espacios.
- Fechas `startDate <= endDate`, guardadas como `YYYY-MM-DD`.
- Tipos: año escolar, semestre, trimestre, cuatrimestre, bimestre y otro.
- Un solo periodo activo a la vez (índice único parcial en SQLite).
- El primer periodo se activa automáticamente; activar otro desactiva el anterior en una transacción.
- Borrado lógico; no se puede eliminar un periodo con materias vivas. Al eliminar el activo se activa el más reciente restante.

### Detalles de Fase 1 y Fase 2

- **Materias**: nombre único por periodo, color de la paleta propia y profesor opcional; no se pueden borrar mientras tengan clases, entregas, asistencia o sesiones de enfoque.
- **Horario**: bloques semanales con validación de horas y solapamientos por periodo; vistas día, semana y mes. Al crear una clase se escribe la materia directamente (o se elige una existente), se crea si aún no existe y se pueden marcar varios días (por ejemplo, lunes y miércoles) para repetir la misma materia, hora y aula.
- **Entregas**: tareas, exámenes y otros con fecha u hora, prioridad, notas, recordatorio opcional y nota/máximo/peso para el promedio.
- **Agenda**: agrupada por días, con filtros (todo, tareas, exámenes, completadas) y panel de vencidos.
- **Calificaciones**: promedio ponderado por materia y general, más calculadora de componentes.
- **Comparar periodos**: promedios generales y por materia entre todos los periodos, con la misma fórmula ponderada de Calificaciones, mejor promedio destacado y emparejamiento de materias por nombre sin distinguir mayúsculas.
- **Asistencia**: marca por materia y día (presente, tarde, ausente, justificada) con porcentaje e historial.
- **Recesos**: rangos inclusivos de fechas que ocultan clases en Inicio, rail y horario, y se excluyen del `.ics` mediante `EXDATE`.
- **Apuntes y adjuntos**: notas por materia con archivos de hasta 10 MB guardados dentro de la base local; se pueden descargar o eliminar.
- **Enfoque**: temporizador 25/5/15 con pausa, reinicio, materia opcional, guardado de avance e historial.
- **Exportación `.ics`**: calendario RFC 5545 con clases recurrentes, entregas, recordatorios (`VALARM`) y plegado de líneas.

### Detalles de Fase 3

- **Grupos de estudio**: se crean dentro del periodo activo, con materia opcional, color propio, descripción y nota de encuentro. Los integrantes tienen nombre y contacto opcional. El nombre del grupo es único por periodo; borrar un grupo elimina también a sus integrantes (borrado lógico). Todo queda en la base local.
- **Sincronización autoalojable**: escribe la URL de tu servidor y, si quieres, un token. Nada se envía hasta que pulses «Probar conexión» o «Sincronizar ahora». El cliente descarga un snapshot JSON completo (formato `studyboard-sync` v1), lo fusiona por `id` y `updated_at` (gana la versión más reciente), conserva los borrados lógicos y sube el resultado. Los conflictos de periodo activo se resuelven por la fecha más reciente. Los adjuntos viajan en base64.
- **Servidor de referencia**: `tools/studyboard_sync_server.py` usa solo la biblioteca estándar de Python, guarda un snapshot por ruta URL, admite token Bearer, CORS y escritura atómica. No es un servicio gestionado: para uso real, ponlo detrás de HTTPS.
- **Escaneo de horarios con IA**: configura un endpoint compatible con OpenAI, el modelo y tu propia clave (se guardan en este dispositivo). Elige una imagen de tu horario (hasta 12 MB); la imagen solo se envía al pulsar «Analizar». Revisa las clases detectadas, quita las que no quieras e impórtalas: las materias nuevas se crean automáticamente y las clases que se solapan se omiten.
- **Importar horario desde PDF**: en Ajustes → Datos elige el PDF del horario de tu institución (BUAP o cualquier otra). StudyBoard extrae el texto en tu dispositivo, sin conexión, y reconoce listas de clases por día y hora, programaciones de la BUAP con claves de días y tablas con columnas de lunes a viernes. Revisa la vista previa, elige la sección si el PDF trae varias y quita las clases que no necesites antes de importar; las materias nuevas se crean y las clases que se solapan se omiten. Los PDF escaneados sin texto seleccionable se derivan a «Escanear horario con IA».
- **Privacidad de las funciones opcionales**: StudyBoard no intermedia ni recibe tu clave de IA ni tus datos sincronizados; van directamente al proveedor o servidor que configures. El token y la clave se guardan en las preferencias locales de la app, sin cifrado adicional, así que protege tu dispositivo; la app solo envía credenciales por HTTPS (o a `localhost`).

#### Probar la sincronización con el servidor de referencia

```bash
python3 tools/studyboard_sync_server.py \
  --port 8787 \
  --token mi-token-secreto \
  --data-dir ./studyboard-sync-data
```

En la app, abre **Explorar → Sincronización propia** y usa `http://127.0.0.1:8787/studyboard` con el token `mi-token-secreto`. El protocolo y las decisiones están en el [ADR 0003](docs/adr/0003-fase-3-sync-grupos-e-ia.md).

## Requisitos

- Flutter **3.50.1** (Dart 3.14) o superior.
- Para escritorio y móvil, el toolchain habitual de cada plataforma (Xcode para macOS/iOS, Android Studio para Android, etc.).

Comprueba tu instalación:

```bash
flutter --version
flutter doctor
```

## Cómo ejecutar

```bash
cd studyboard
flutter pub get
```

### Web (recomendado para probar rápido)

```bash
flutter run -d chrome
```

La base de datos web usa `web/sqlite3.wasm` y `web/drift_worker.js`, ya incluidos en el repositorio.

### macOS

```bash
flutter run -d macos
```

### App de macOS lista para usar (.app / .dmg)

Para abrir StudyBoard como una aplicación nativa con doble clic —sin terminal y sin Xcode— hay un contenedor propio en Swift con `WKWebView`, al estilo de Kubo. Sirve la build web de Flutter desde un servidor local ligado solo a `127.0.0.1` y guarda los datos en el almacenamiento persistente de la app:

```bash
bash macos_app/build.sh              # genera build/StudyBoard.app
bash macos_app/scripts/make-dmg.sh   # genera dist/StudyBoard-<versión>.dmg + SHA256SUMS.txt
bash macos_app/scripts/install.sh    # instala en /Applications (o ~/Applications)
```

- Requiere solo macOS 13+, Flutter y las Command Line Tools de Apple (`swiftc`, `codesign`, `sips`, `iconutil`); no hace falta Xcode.
- La build puede compilarse sin conexión y la app no realiza conexiones salientes salvo las funciones opcionales de sincronización y escaneo con IA que configures y actives.
- Las descargas de la app (`.ics` y adjuntos) usan el panel nativo de guardado de macOS.
- El icono y los metadatos del paquete se definen en `macos_app/Info.plist` y `assets/branding/icon.png`.
- Para compilar abriendo la app con Xcode también está el target Flutter habitual: `flutter build macos --release`.

### Servidor web local

```bash
flutter run -d web-server --web-port 8080
```

### Móvil

```bash
flutter devices
flutter run -d <id-del-dispositivo>
```

### Compilar para producción

```bash
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
flutter build macos --release
```

La build web usa CanvasKit local (sin CDN ni peticiones a terceros), divide el código en chunks que se cargan al abrir cada sección y puede publicarse en cualquier hosting estático. La guía completa de publicación (GitHub, GitHub Pages, Netlify, Cloudflare Pages, DMG y checklist) está en [docs/RELEASE.md](docs/RELEASE.md).

## Pruebas

```bash
flutter test                # unitarias de BD/repositorio y de widgets
flutter analyze             # análisis estático
```

Las pruebas cubren:

- Esquema SQLite: trece tablas, índices, claves foráneas, checks e índice único de periodo activo.
- Repositorios: periodos, materias, horario, entregas y recordatorios, asistencia, enfoque, recesos, apuntes y adjuntos, y grupos de estudio con integrantes.
- Lógica pura: promedio ponderado y constructor `.ics` (incluido plegado de líneas y `EXDATE`).
- Sincronización: exportación/importación de snapshot con adjuntos en base64, fusión last-write-wins, propagación de borrados, resolución de periodo activo, errores HTTP y cliente/servicio con remoto falso.
- Escaneo con IA: parser de respuestas (JSON, bloques Markdown, claves es/en, horas 12/24 h), cliente OpenAI-compatible con HTTP simulado, importador con materias nuevas y solapamientos.
- Importación de horarios desde PDF: analizador de listas día/hora, programaciones BUAP con códigos de días, tablas por columnas y secciones; extracción real de texto desde PDFs generados en la prueba; tolerancia a archivos vacíos, no PDF, demasiado grandes, dañados o sin texto; y flujo de widgets con vista previa, selector de sección, errores y falta de periodo activo.
- Carga diferida: pantalla de espera y reintento para las secciones que viven en chunks separados.
- Flujos de interfaz: inicio con datos reales, periodos, recesos, apuntes con adjuntos, temporizador de enfoque, exportación `.ics`, grupos de estudio, sincronización, escaneo con vista previa e importación, importación desde PDF, shell móvil, idioma/tema y Explorar.

## Estructura del proyecto

```text
lib/
  app/                    Router, app raíz, tema y tokens de color
  core/                   Base de datos Drift, preferencias, fechas, widgets base, iconos
  features/
    periods/              Modelo, repositorio, providers y UI de periodos (domain/data/presentation)
    home/                 Panel de inicio
    shell/                Shell responsive: sidebar, rail derecho, drawer y barra inferior
    search/               Modales «Agregar» y «Buscar»
    explore/              Directorio de módulos
    settings/             Ajustes y acceso a periodos
    subjects/ schedule/ assessments/ agenda/   Fase 1 (domain/data/presentation)
    grades/ attendance/ breaks/ notes/ focus/ export/ compare/   Fase 2
    groups/ sync/ ai_scan/  Fase 3 (grupos, sincronización y escaneo con IA)
    schedule_import/      Importación local de horarios desde PDF
  l10n/                   ARB es/en y localizaciones generadas
assets/
  fonts/                  Plus Jakarta Sans (OFL) empaquetada
  icons/                  Phosphor Icons (MIT) empaquetadas
  branding/               Icono maestro de la marca
macos_app/                Contenedor nativo de macOS (Swift + WKWebView) y scripts .app/.dmg
tools/                    Servidor de sincronización de referencia (Python, solo stdlib)
docs/adr/                 Decisiones de arquitectura
docs/RELEASE.md           Guía de publicación (web, GitHub, DMG)
```

### Arquitectura

- **Feature-first en tres capas**: `domain` (modelos y contratos), `data` (Drift y repositorios) y `presentation` (Riverpod + widgets).
- **Riverpod 3** para estado e inyección de dependencias.
- **go_router** con `ShellRoute` compartido.
- **Drift** con trece tablas: `academic_periods`, `subjects`, `class_blocks`, `schedule_exceptions`, `assessments`, `reminders`, `attendance_records`, `focus_sessions`, `period_breaks`, `notes`, `attachments`, `study_groups`, `study_group_members`; IDs UUIDv7, marcas de tiempo UTC en milisegundos, borrado lógico y migraciones v1→v4.
- **Material 3** vía el paquete `material_ui` de Flutter 3.50+, con Phosphor empaquetado para funcionar sin conexión.
- Textos en `lib/l10n/app_es.arb` y `lib/l10n/app_en.arb`.

### Comandos de generación

```bash
flutter gen-l10n                  # regenera lib/l10n/generated/
dart run build_runner build       # regenera los archivos Drift *.g.dart
```

## Privacidad

StudyBoard no requiere conexión ni cuenta y funciona sin conexión. Los grupos de estudio se guardan solo en el dispositivo. La sincronización y el escaneo con IA son **opcionales** y solo se activan cuando configuras un servidor o proveedor y pulsas una acción explícita: en ese momento los datos (o la imagen del horario) se envían directamente al destino que elijas, sin intermediarios de StudyBoard. La URL, el token y la clave de API se guardan sin cifrado en las preferencias locales del dispositivo y solo se envían por HTTPS (o a `localhost`); no hay telemetría ni cuentas.

## Hoja de ruta

- **Fase 1 (MVP)** ✅: periodos académicos, materias con color/profesor, horario en vistas día/semana/mes, tareas, exámenes, recordatorios y agenda con filtros y vencidos.
- **Fase 2** ✅: calificaciones ponderadas, promedio y calculadora, asistencia, recesos, notas y adjuntos, temporizador de enfoque, exportación `.ics` y comparación de periodos y promedio.
- **Fase 3** ✅: sincronización opcional autoalojable, grupos de estudio y escaneo de horarios con IA usando clave propia.
- **Importación de horarios desde PDF** ✅: lectura local de PDFs de la BUAP o de cualquier institución, con vista previa, selección de sección e importación al periodo activo.
- **Publicación** ✅: build web optimizada y autocontenida, app de macOS con DMG, CI, Release y despliegue a GitHub Pages automatizados en `.github/workflows/`.

Consulta [CHANGELOG.md](CHANGELOG.md) para ver los incrementos ya publicados.

## Contribuir

Lee [CONTRIBUTING.md](CONTRIBUTING.md) y [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md). Se usa Conventional Commits y `Signed-off-by` (DCO) en los commits.

## Licencia

[GPL-3.0-or-later](LICENSE). Las fuentes Plus Jakarta Sans se distribuyen bajo SIL Open Font License y los iconos Phosphor bajo MIT; sus licencias están en `assets/fonts/OFL-PlusJakartaSans.txt` y `assets/icons/LICENSE-Phosphor.txt`.

StudyBoard es un proyecto original: nombre, símbolo, textos, iconografía y diseño son propios.
