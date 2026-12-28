# Changelog

Todos los cambios relevantes de StudyBoard se documentan en este archivo.
El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y el versionado [SemVer](https://semver.org/lang/es/).

## [0.4.5] - 2026-12-28

Revisión de seguridad y pulido final antes de publicar.

### Seguridad

- **Solo HTTPS para credenciales**: la sincronización y el escaneo con IA rechazan URLs `http://` que no sean de localhost (`SyncErrorKind.insecureUrl` / `ScheduleScanErrorKind.insecureEndpoint`), de modo que el token, la clave y la imagen no viajan sin cifrar por la red. `http://localhost`, `127.0.0.1` y `::1` siguen permitidos para servidores locales.
- **Contenedor de macOS**: el servidor local rechaza peticiones cuya cabecera `Host` no sea `127.0.0.1:<puerto>` (mitiga DNS rebinding), añade `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer` y `X-Frame-Options: DENY`, y solo permite descargas del origen local o de URLs `blob:`/`data:`.
- **Servidor de sincronización de referencia**: comparación del token en tiempo constante (`hmac.compare_digest`), cabeceras `Cache-Control: no-store` y `nosniff`, validación de que el snapshot incluye `tables`, y aviso al arrancar si escucha fuera de localhost sin token.
- **Sitio web**: `web/_headers` añade cabeceras de seguridad (`nosniff`, `Referrer-Policy`, `X-Frame-Options`, `Permissions-Policy`) e `index.html` incluye `<meta name="referrer" content="no-referrer">`.
- **Avisos de privacidad**: las pantallas de sincronización y escaneo indican que la URL, el token y la clave se guardan sin cifrar en el dispositivo y solo se envían por HTTPS (o a localhost).

### Corregido

- El selector de adjuntos comprueba el tamaño del archivo antes de leerlo en memoria (límite de 10 MB) y muestra el aviso correspondiente; el selector de imágenes del escaneo hace lo mismo con el límite de 12 MB y solo acepta PNG, JPG, WebP y GIF.
- La respuesta del modelo de IA se limita a 300 clases para no saturar el horario.
- La cabecera de fecha de Agenda envuelve el texto para evitar desbordes con tamaños de texto grandes.
- Versión de la app a `0.4.5+9`.

## [0.4.4] - 2026-12-28

Importación local de horarios desde PDF, pensada para la programación de la BUAP y para horarios de cualquier institución.

### Añadido

- **Importar horario desde PDF**: nueva pantalla en Ajustes → Datos que lee en el dispositivo un PDF con texto seleccionable, muestra una vista previa de las clases detectadas (materia, día, hora, aula y profesor) y las importa en el periodo activo. Reutiliza el importador del escaneo con IA: crea las materias que falten y omite las clases que se solapan.
- Reconocimiento de programaciones de la BUAP con claves de días (`L A M J V S`, combinaciones como `LM`, `AV`, `LAMJV` y especiales `X`, `Y`, `XX`, `YY`), NRC y cupo, aulas como `1FM6/202` o `COM3/101` y docentes, además de listas de clases por día y hora en español e inglés y tablas con columnas de lunes a viernes.
- Detección de secciones o grupos: cuando el PDF incluye varias secciones, la vista previa permite elegir una o importarlas todas.
- Avisos claros para PDF vacíos, demasiado grandes (más de 20 MB), con más de 40 páginas, dañados o sin texto seleccionable (escaneados), con indicación de usar «Escanear horario con IA» en ese último caso.
- Extracción y análisis 100 % locales con `pdf_document` y `pdf_graphics` (Dart puro, compatible con web); el PDF no se sube a ningún servidor.
- Pruebas unitarias del analizador de PDF, de la extracción sobre PDFs reales generados en la prueba y de widgets del flujo completo (vista previa, cambio de sección, eliminación, importación, errores y falta de periodo activo).
- Versión de la app a `0.4.4+8`.

### Rendimiento

- **Carga inicial más ligera**: las secciones opcionales o pesadas (importar PDF, escaneo con IA, sincronización, comparar, notas, enfoque, calificaciones, asistencia, recesos y grupos) viven en chunks diferidos que se descargan al abrir la sección por primera vez; `main.dart.js` baja de 5,3 MB a 4,3 MB y el analizador de PDF (810 KB) solo se carga al usarlo. Si un chunk tarda o falla, se muestra una pantalla de espera con reintento.
- **Build web autocontenida**: `--no-web-resources-cdn` empaqueta CanvasKit en el propio sitio (sin peticiones a `gstatic.com`), y `--no-wasm-dry-run` evita la pasada Wasm de prueba al compilar.
- **Análisis de PDF sin bloquear la interfaz**: en escritorio y móvil el PDF se procesa en un isolate en segundo plano con `compute()`; en web se mantiene en el hilo principal.
- **Formato de fechas sin recrear objetos**: los `DateFormat` se cachean por idioma y patrón, evitando recompilar patrones en listas y rejillas.
- Prueba nueva de la pantalla de carga diferida (`DeferredPage`).

### Publicación

- Flujos de GitHub Actions: CI (formato, análisis, pruebas y build web), Release (adjunta DMG, `SHA256SUMS.txt` y `studyboard-web.zip` al publicar una etiqueta `v*`) y despliegue automático a GitHub Pages con el `--base-href` correcto.
- `web/_headers` con reglas de caché para Netlify y Cloudflare Pages, metadatos Open Graph/Twitter y manifiesto PWA ampliado.
- Guía de publicación en `docs/RELEASE.md` y READMEs actualizados.

## [0.4.3] - 2026-12-24

Pasada final de pulido: búsqueda global completa, atajos, accesibilidad y limpieza.

### Añadido

- **Búsqueda global ampliada**: ahora encuentra periodos, materias, entregas y recordatorios, apuntes y grupos de estudio, con resultados agrupados por sección, navegación directa a cada módulo y vaciado del campo con un botón. La coincidencia ignora mayúsculas y tildes (`calculo` encuentra «Cálculo»), admite varias palabras y busca también en descripciones, profesor, integrantes y notas de grupo.
- Atajo global `⌘K` / `Ctrl+K` para abrir la búsqueda; el tooltip de búsqueda de la barra lateral y la cabecera móvil muestra el atajo.
- Pantalla de carga con la marca de StudyBoard en `web/index.html` hasta el primer fotograma y aviso `noscript`.
- Arrastrar para desplazar con el ratón en web y escritorio, manteniendo el gesto táctil y el trackpad.
- Menú nativo de macOS localizado en español o inglés según el idioma preferido del sistema.
- Pruebas nuevas: lógica de coincidencia de búsqueda, búsqueda global y navegación desde resultados, estilo de avisos de error y prueba de humo responsive que recorre todas las rutas en móvil, escritorio y móvil con texto grande y datos sembrados.

### Cambiado

- Los avisos de error usan el color de peligro, icono de advertencia y permanecen más tiempo en pantalla.
- Formularios más cómodos: autofoco en el nombre al crear, mayúsculas automáticas según el campo y guardado con Intro en profesor, periodo y demás campos de texto.
- El horario y la tarjeta de periodo activo ya no desbordan con texto grande en pantallas pequeñas.
- Textos es/en nuevos para la búsqueda y limpieza de claves de «Próximamente» ya sin uso; versión de la app a `0.4.3+7`.

### Corregido

- Los botones de día anterior y siguiente en Asistencia ahora tienen los tooltips correctos.
- Eliminado el comentario desactualizado del modal «Agregar» y la rama inalcanzable de acciones «Próximamente».

### Eliminado

- Widget de marcador de posición sin uso y dependencias `flutter_local_notifications` y `timezone`, que no se utilizaban.

## [0.4.2] - 2026-12-23

Varias clases el mismo día y hora en distintos días desde un solo formulario.

### Añadido

- **Selección de varios días al crear una clase**: el formulario «Nueva clase» permite marcar lunes, miércoles, etc. y crea un bloque semanal por cada día seleccionado, con la misma materia, hora y aula. Al editar una clase existente se mantiene un solo día.
- El campo de días indica «Elige uno o varios días» y exige al menos uno; al abrir una clase nueva no hay ningún día preseleccionado para evitar añadir días por accidente.
- `ScheduleRepository.createBlocks` crea todos los bloques en una sola transacción y valida los solapamientos de todos los días antes de insertar: si un día se cruza, no se crea ninguno y el error indica los días en conflicto (por ejemplo, «Se cruza con otra clase en: lunes, miércoles.»).
- Pruebas de repositorio y de interfaz para creación en varios días, validación de selección vacía, error con días en conflicto, creación atómica y reintento.

### Cambiado

- Nuevos textos es/en para días, pista de selección, error sin día y solapamiento por día; versión de la app a `0.4.2+6`.

## [0.4.1] - 2026-12-22

Corrección al añadir clases: la materia se escribe directamente y se crea si no existe.

### Corregido

- El formulario de clase («Nueva clase») ya no obliga a elegir una materia existente de un desplegable: ahora tiene un campo de texto editable con la materia y acceso directo a las materias existentes como opciones. Si el nombre escrito no existe, se crea la materia al guardar.
- «Nueva clase», el botón «Agregar» → «Clase» y el estado vacío del horario funcionan aunque todavía no haya materias; ya no es necesario crearlas antes en otra pantalla.
- Al abrir una clase nueva, los campos de materia y aula siempre empiezan vacíos, sin conservar los valores de la clase anterior.
- Si falla el guardado de la clase (por ejemplo, por solapamiento), la materia recién creada se limpia para no dejar registros huérfanos.

### Añadido

- Pruebas de interfaz de creación de clases, materias nuevas desde el formulario, flujo de «Agregar» → «Clase», limpieza tras solapamiento y edición con cambio de materia.

### Cambiado

- Textos es/en nuevos para la materia escribible y la pista de creación; versión de la app a `0.4.1+5`.

## [0.4.0] - 2026-12-22

Cierre de la Fase 2: comparación de periodos y promedio.

### Añadido

- **Comparar periodos y promedio**: pantalla `/compare` con el promedio general de cada periodo, promedio ponderado por materia (misma fórmula que Calificaciones), mejor promedio destacado, indicador de periodo activo y tabla comparativa por materia emparejando nombres sin distinguir mayúsculas ni espacios externos.
- Accesos desde Explorar y desde la cabecera de Calificaciones.
- Lógica pura `summarizePeriod`, `buildSubjectComparison` y servicio inyectable `PeriodComparisonService`, con estados vacíos honestos cuando no hay periodos, notas o solo un periodo con notas.
- Pruebas unitarias y de interfaz de la comparativa (8 pruebas nuevas).
- ADR 0004 con la decisión de comparar periodos reutilizando `grade_math`.

### Cambiado

- Explorar habilita el último módulo pendiente; todos los módulos del directorio navegan a su función y se retiran las insignias de fase y los avisos de «no disponible».
- Se eliminan las claves de localización de insignias de fase ya sin uso.
- Versión de la app a `0.4.0+4`.

## [0.3.0] - 2026-12-22

Fase 3: grupos de estudio, sincronización opcional autoalojable y escaneo de horarios con IA usando clave propia. Todo sigue siendo local-first y opcional.

### Añadido

- **Grupos de estudio** por periodo, con materia opcional, color, descripción, nota de encuentro e integrantes con contacto opcional; validaciones, borrado lógico en cascada y pantalla propia.
- **Sincronización autoalojable** opcional: configuración explícita de URL y token, probar conexión, sincronizar ahora, última sincronización y borrado de configuración. Snapshot JSON completo (`studyboard-sync` v1) con adjuntos en base64, fusión last-write-wins por `id` y `updated_at`, propagación de borrados lógicos y resolución del periodo activo.
- **Servidor de sincronización de referencia** en `tools/studyboard_sync_server.py` (solo biblioteca estándar de Python), con espacios de nombres por ruta, token Bearer opcional, CORS y escritura atómica.
- **Escaneo de horarios con IA**: configuración de endpoint compatible con OpenAI, modelo y clave propia; selección y vista previa de imagen; petición de visión al pulsar «Analizar»; parser tolerante (JSON, bloques Markdown, claves es/en, horas 12/24 h); vista previa editable e importación que crea materias faltantes y omite solapamientos.
- **Esquema Drift v4** con `study_groups` y `study_group_members`, índices parciales y migración v3→v4.
- Rutas `/groups`, `/sync` y `/scan`; accesos desde Explorar y Ajustes; textos es/en.
- Pruebas de repositorio de grupos, sincronización (códec, servicio y cliente HTTP), escaneo (parser, cliente, importador) y flujos de interfaz de grupos, sincronización, escaneo y Ajustes.
- ADR 0003 con las decisiones de Fase 3 y documentación ES/EN actualizada.

### Cambiado

- El esquema de la base pasa a la versión 4; las instalaciones existentes migran sin perder datos.
- «Grupos de estudio» deja de estar pendiente en Explorar; se añaden «Escanear horario con IA» y «Sincronización propia». «Comparar periodos y promedio» sigue pendiente de Fase 2.
- Versión de la app a `0.3.0+3`.

## [0.2.0] - 2026-12-22

Fase 1 y Fase 2: planificador completo, local-first y sin cuentas.

### Añadido

- **Materias** con paleta propia, profesor opcional, edición y borrado lógico bloqueado si hay referencias vivas.
- **Horario** con bloques semanales, validación de horas/solapamientos y vistas día, semana y mes.
- **Tareas, exámenes y recordatorios** con tipo, fecha u hora, todo el día, prioridad, notas, recordatorio con anticipación y nota/máximo/peso.
- **Agenda** agrupada por días, con filtros (todo, tareas, exámenes, completadas), panel de vencidos y acciones rápidas.
- **Inicio** con datos reales: clases de hoy, próxima clase, entregas próximas, tareas pendientes, recordatorios, resumen semanal y ritmo académico.
- **Calificaciones** ponderadas por materia, promedio general y calculadora de componentes.
- **Asistencia** por materia y día (presente, tarde, ausente, justificada), porcentaje e historial.
- **Recesos** con rangos de fechas que ocultan clases en Inicio, rail y horario, y se excluyen del `.ics` con `EXDATE`.
- **Apuntes** con materia opcional y **adjuntos** de hasta 10 MB guardados en la base local, con descarga y eliminación.
- **Temporizador de enfoque** 25/5/15 con pausa, reinicio, materia opcional, guardado de avance e historial.
- **Exportación `.ics`** del periodo activo con clases recurrentes, entregas, recordatorios (`VALARM`), plegado de líneas RFC 5545 y guardado multiplataforma.
- Modal «Agregar» con todas las acciones habilitadas; sidebar con materias vivas; rail derecho con clases y entregas del día seleccionado.
- Base Drift v3 con `attendance_records`, `focus_sessions`, `period_breaks`, `notes`, `attachments` y columnas de calificación en `assessments`; migraciones v1→v2→v3.
- Contenedor macOS con soporte de descargas (`WKDownloadDelegate` + `NSSavePanel`) y DMG `StudyBoard-0.2.0.dmg`.
- Pruebas de repositorios (materias, horario, entregas, asistencia, enfoque, recesos, apuntes/adjuntos, promedios y `.ics`) y de interfaz (recesos, apuntes con adjuntos, enfoque y exportación).
- ADR 0002 con las decisiones de datos y servicios de Fase 1/2.

### Cambiado

- El esquema de la base pasa a la versión 3; las instalaciones existentes migran sin perder datos.
- Explorar enlaza los módulos disponibles; «Comparar periodos y promedio» y «Grupos de estudio» siguen etiquetados como pendientes/Fase 3.
- Versión de la app a `0.2.0+2` y documentación ES/EN actualizada.

## [Sin publicar]

### Añadido

- Ejecutable de macOS (`StudyBoard.app` y `StudyBoard-0.1.0.dmg`) con contenedor nativo en Swift y `WKWebView`, servidor local ligado a `127.0.0.1` y scripts `macos_app/build.sh`, `make-dmg.sh` e `install.sh` que no requieren Xcode.
- Icono de marca propio para web, Android, iOS, macOS y Windows.

## [0.1.0] - 2026-12-22

Primer incremento: base visual, datos locales y Periodos académicos.

### Añadido

- Shell responsive con sidebar expandible/colapsable, rail derecho con mini calendario, drawer móvil, barra inferior y FAB dentro del área de trabajo.
- Tema oscuro y claro con tokens `StudyBoardColors`, tipografía Plus Jakarta Sans empaquetada e iconos Phosphor empaquetados.
- Internacionalización es/en con `gen-l10n` y preferencias persistentes de tema e idioma.
- Navegación con `go_router` y atajos de teclado `⌘1–⌘5` / `Ctrl+1–5`.
- Base de datos Drift con las seis tablas del modelo (`academic_periods`, `subjects`, `class_blocks`, `schedule_exceptions`, `assessments`, `reminders`), claves foráneas, checks e índices; soporte web con `sqlite3.wasm` y `drift_worker.js`.
- Módulo de **Periodos académicos**: crear, editar, activar, cambiar desde el selector lateral y eliminar con confirmación; validaciones y reglas de dominio con pruebas.
- Pantallas de Inicio, Explorar (con módulos etiquetados como «Próximamente», «Fase 2» o «Fase 3»), Ajustes y marcadores de Agenda y Horarios.
- Modales globales «Agregar» y «Buscar» (búsqueda de periodos).
- Pruebas unitarias de esquema y repositorio, y pruebas de widgets de los flujos principales.
- Documentación: README (es/en), guía de contribución, código de conducta, ADR y licencia GPL-3.0-or-later.
