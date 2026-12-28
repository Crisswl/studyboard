# ADR 0001 · Base técnica, arquitectura local-first y alcance por fases

- **Estado**: aceptado
- **Fecha**: 2026-12-21
- **Contexto**: definición inicial de StudyBoard, un planificador académico open source para bachillerato y universidad, sin cuentas ni dependencia de la nube.

## Decisión

### 1. Flutter multiplataforma con Material 3 separado

Se usa **Flutter 3.50.1 / Dart 3.14** para web, escritorio y móvil. A partir de Flutter 3.50, Material vive en el paquete `material_ui`; todas las UI importan `package:material_ui/material_ui.dart` y las localizaciones globales de Material/Cupertino se toman de `material_ui`/`cupertino_ui`.

### 2. Estado y navegación

- **Riverpod 3** para estado, inyección de dependencias y pruebas (proveedores sobrescribibles).
- **go_router** con un `ShellRoute` que comparte el shell responsive entre todas las secciones.

### 3. Almacenamiento local-first

- **SQLite con Drift** como única fuente de verdad. En web se usa `sqlite3.wasm` + `drift_worker.js`; en el resto, la base nativa vía `drift_flutter`.
- Esquema inicial con seis tablas (`academic_periods`, `subjects`, `class_blocks`, `schedule_exceptions`, `assessments`, `reminders`), ampliado en el [ADR 0002](0002-datos-fase-1-y-2.md); IDs **UUIDv7** en `TEXT`, marcas de tiempo UTC en milisegundos, borrado lógico con `deleted_at`, `CHECK` e índices parciales.
- Las fechas de calendario (inicio/fin de periodo) se guardan como `YYYY-MM-DD` para evitar ambigüedades de zona horaria.
- Un único periodo activo garantizado por el índice único parcial `idx_periods_one_active`; los cambios de activación se hacen en transacción.

### 4. Preferencias sin cuenta

Tema e idioma se guardan en `SharedPreferences`. No hay login, nube obligatoria ni telemetría.

### 5. Presentación y diseño

- Tema oscuro como referencia visual y tema claro con la misma jerarquía.
- Tokens propios en `StudyBoardColors` (`ThemeExtension`).
- Tipografía **Plus Jakarta Sans** (OFL) y set **Phosphor** (MIT) empaquetados como assets para funcionar sin conexión. Los iconos se declaran en `AppIconsRegular`/`AppIconsFill` como `IconData` propios porque `phosphor_flutter` 2.1.0 extiende `IconData`, que es `final` en Dart 3.14.
- Marca y textos originales; no se reutiliza marca, copy, iconos ni datos de terceros. Las funciones futuras se etiquetan «Próximamente», «Fase 2» o «Fase 3», nunca como planes de pago.

### 6. Internacionalización

`flutter_localizations` + `gen-l10n` con ARB (`app_es.arb` como plantilla y `app_en.arb`). Los textos visibles no se escriben directamente en widgets. Las fechas se formatean con `intl` tras `initializeDateFormatting()`.

### 7. Arquitectura feature-first

Cada funcionalidad se organiza en `domain` (modelos y contratos), `data` (Drift/repositorios) y `presentation` (providers y widgets). Lo transversal vive en `lib/core/`.

### 8. Entrega incremental y pruebas

Se implementa una funcionalidad por incremento, con pruebas unitarias de datos y pruebas de widgets, y documentación de cómo ejecutarlo. El primer incremento cubre shell, tema, i18n, base de datos y **Periodos académicos**.

### 9. Licenciamiento

**GPL-3.0-or-later**. Contribuciones con Conventional Commits y firma DCO (`Signed-off-by`).

## Consecuencias

- Positivo: funciona sin conexión, sin cuentas y con datos portables; las pruebas no necesitan servicios externos; el diseño responsive se comparte entre secciones.
- Negativo / a vigilar: el soporte web depende de WASM (requiere navegadores modernos); los cambios de esquema exigen migraciones versionadas; el paquete de iconos se actualiza manualmente al añadir iconos nuevos.
- La Fase 3 (sincronización autoalojable, grupos y escaneo con IA) queda fuera de este ADR y requerirá decisiones propias, siempre opcionales y con clave/instancia del usuario.
