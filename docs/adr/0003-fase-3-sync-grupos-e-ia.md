# ADR 0003 · Fase 3: grupos de estudio, sincronización autoalojable y escaneo con IA

- **Estado**: aceptado
- **Fecha**: 2026-12-22
- **Contexto**: StudyBoard ya tenía Fase 1 y Fase 2 con datos locales. Faltaban los grupos de estudio, una sincronización opcional sin cuentas ni servidor obligatorio y el escaneo de horarios con IA usando la clave de la persona usuaria. Todo debe seguir siendo local-first, opcional y explícito: nada se envía sin una acción de la persona usuaria.

## Decisión

### 1. Esquema Drift v4

Se añade la migración v3→v4 con dos tablas nuevas:

- **`study_groups`**: `id`, `period_id` (FK a `academic_periods`), `subject_id` opcional (FK a `subjects`), `name` (1–80), `description`, `meeting_note`, `color` ARGB opaco, `created_at`, `updated_at`, `deleted_at`.
- **`study_group_members`**: `id`, `group_id` (FK a `study_groups`), `name` (1–80), `contact` opcional (hasta 120), `created_at`, `updated_at`, `deleted_at`.

Se añaden los índices parciales `idx_study_groups_period (period_id, name) WHERE deleted_at IS NULL` e `idx_group_members_group (group_id) WHERE deleted_at IS NULL`. Se mantienen IDs UUIDv7, timestamps UTC en milisegundos y borrado lógico. `AppDatabase.schemaVersion` pasa a 4.

### 2. Grupos de estudio 100 % locales

- Un grupo pertenece a un periodo y puede enlazarse opcionalmente a una materia del mismo periodo.
- Nombre único por periodo ignorando mayúsculas y espacios; se valida también el nombre y el contacto de cada integrante.
- El borrado del grupo es lógico y marca también a todos sus integrantes como eliminados dentro de la misma transacción.
- Quitar un integrante solo lo elimina de ese grupo; no afecta a otros grupos.
- Los grupos no salen del dispositivo salvo que la persona usuaria sincronice explícitamente.

### 3. Sincronización opcional autoalojable

- **Configuración explícita**: URL `https` (se admite `http` solo en `localhost`/`127.0.0.1`/`::1` para servidores locales) y token opcional se guardan en `SharedPreferences`. La app no sondea ni sincroniza en segundo plano: solo al pulsar «Probar conexión» o «Sincronizar ahora».
- **Protocolo mínimo**: `GET <url>` devuelve el snapshot almacenado o `404` si no existe; `PUT <url>` reemplaza el snapshot. El token, si existe, se envía como `Authorization: Bearer <token>`. El cliente HTTP es inyectable para pruebas.
- **Snapshot completo**: JSON con `format: "studyboard-sync"`, `version: 1`, `exportedAt` y `tables`. Incluye las trece tablas en orden de dependencias de claves foráneas. Los `BLOB` de `attachments.data` se codifican en base64; los booleanos como 0/1.
- **Fusión last-write-wins**: por tabla y fila, la clave es `id`; gana el `updated_at` más reciente. Las filas locales que no están en remoto se conservan y se suben; las remotas que no están en local se añaden. Los borrados lógicos son filas normales, por lo que se propagan cuando su `updated_at` es más reciente.
- **Periodo activo**: si tras fusionar hay más de un periodo activo, gana el de `updated_at` más reciente (desempate por `id`); los demás se desactivan, se les asigna una marca `updated_at` posterior al máximo para que el cambio se propague y se limpia `is_active` antes de reinsertar para no violar el índice único parcial.
- **Ciclo de sincronización**: descargar snapshot remoto (o `null`), fusionar localmente, exportar el snapshot fusionado y subirlo. Un fallo de red, autenticación, formato o versión se traduce en un error tipado y localizado; nunca se borran datos locales por un fallo.
- **Servidor de referencia**: `tools/studyboard_sync_server.py` usa solo la biblioteca estándar de Python. Cada ruta URL es un espacio de nombres independiente (hash de la ruta), admite `--host`, `--port`, `--data-dir`, `--token` (o variables `STUDYBOARD_SYNC_*`), escritura atómica con `os.replace`, CORS para la build web y un límite de cuerpo de 128 MiB. Es una referencia autoalojable, no un servicio gestionado.
- **Límites conocidos**: el snapshot es completo (no incremental), los adjuntos aumentan el tamaño de la carga, el token se guarda en preferencias locales sin cifrado adicional y el servidor de referencia no termina TLS ni ofrece cuentas multiusuario. Se recomienda HTTPS y una red de confianza.

### 4. Escaneo de horarios con IA y clave propia

- **Configuración explícita**: endpoint compatible con OpenAI (por defecto `https://api.openai.com/v1`), modelo (por defecto `gpt-4o-mini`) y clave de API se guardan en preferencias locales. La clave solo se envía al endpoint configurado como `Authorization: Bearer`.
- **Flujo**: elegir una imagen (PNG/JPG/WebP/etc., máximo 12 MiB) con `file_selector`; previsualizarla; pulsar «Analizar» para enviarla como data URL base64 a `<endpoint>/chat/completions`; revisar las clases detectadas; pulsar «Importar» para crearlas en el periodo activo.
- **Respuesta esperada**: el prompt pide JSON con `classes` y, por clase, `subject`, `weekday` ISO (1 = lunes … 7 = domingo), `start` y `end` en `HH:mm`, más `room` y `teacher` opcionales. El parser tolera bloques Markdown, claves en español/inglés, nombres de día y horas de 12/24 h, y descarta entradas inválidas.
- **Importación**: reutiliza materias por nombre sin distinguir mayúsculas, crea las faltantes con el siguiente color de la paleta, valida día y rango horario antes de crear nada y omite clases que se solapen con bloques existentes o ya importados (sin crear materias huérfanas).
- **Privacidad**: la imagen y la clave solo se envían al endpoint elegido al pulsar «Analizar»; StudyBoard no intermedia ni recibe esos datos.

### 5. Interfaz y localización

- Nuevas rutas `/groups`, `/sync` y `/scan` bajo el shell común.
- Explorar habilita «Grupos de estudio», «Escanear horario con IA» y «Sincronización propia»; Ajustes añade accesos directos a los tres módulos.
- Todos los textos nuevos viven en `app_es.arb` y `app_en.arb` y se generan con `flutter gen-l10n`.
- Se reutilizan los iconos Phosphor existentes para no añadir glifos sin verificar.

## Consecuencias

- Positivo: la Fase 3 es opcional, inyectable y comprobable sin red real; las pruebas cubren CRUD de grupos, fusión LWW, periodo activo, errores HTTP, parser, escáner, importador y flujos de interfaz; el servidor de referencia se levanta sin dependencias.
- Negativo / a vigilar: el snapshot completo crece con adjuntos y historial; la fusión LWW por fila no resuelve conflictos a nivel de campo; no hay cifrado de extremo a extremo ni resolución de conflictos en servidor; el escaneo depende de la calidad del modelo y de la imagen.
- «Comparar periodos y promedio» se completó más tarde como parte de la Fase 2 en el [ADR 0004](0004-comparar-periodos-y-promedio.md); no forma parte de esta decisión.
