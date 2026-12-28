# Guía de contribución · Contributing guide

Gracias por querer mejorar StudyBoard. Este documento está en español; las contribuciones en inglés también son bienvenidas.

## Antes de empezar

- Lee el [código de conducta](CODE_OF_CONDUCT.md).
- Revisa las [decisiones de arquitectura](docs/adr/), la [guía de publicación](docs/RELEASE.md) y el [README](README.md).
- Para cambios grandes, abre primero una propuesta (issue) explicando el problema y el enfoque. Así evitamos trabajo duplicado.
- StudyBoard no tiene planes de pago ni cuentas: no se aceptan funciones que dependan de servicios obligatorios, telemetría o muros de pago.

## Entorno

1. Instala Flutter 3.50.1 o superior (`flutter doctor` debe estar limpio para la plataforma que vayas a usar).
2. Prepara el proyecto:

   ```bash
   flutter pub get
   ```

3. Ejecuta la app y las pruebas:

   ```bash
   flutter run -d chrome
   flutter test
   flutter analyze
   ```

## Convenciones de código

- **Idioma**: código, identificadores y commits en inglés; textos de interfaz y documentación en español e inglés.
- **UI**: importa `package:material_ui/material_ui.dart` (Flutter 3.50+ separa Material en ese paquete). No uses `package:flutter/material.dart`.
- **Iconos**: usa `AppIconsRegular.*` / `AppIconsFill.*` de `lib/core/widgets/app_icons.dart`. Los iconos se empaquetan desde Phosphor (MIT) para funcionar sin conexión.
- **Colores y tipografía**: usa los tokens de `StudyBoardColors` y los estilos de `Theme.of(context).textTheme`; evita colores literales salvo en degradados y sombras decorativas justificadas.
- **Textos**: añade siempre las claves en `lib/l10n/app_es.arb` y `lib/l10n/app_en.arb` y ejecuta `flutter gen-l10n`. No dejes cadenas visibles escritas en widgets.
- **Estructura**: organiza por funcionalidad en `lib/features/<feature>/{domain,data,presentation}` y comparte utilidades en `lib/core/`.
- **Base de datos**: cualquier cambio de esquema requiere subir `schemaVersion`, añadir migración y actualizar pruebas. Usa borrado lógico (`deleted_at`) y UUIDv7.
- **Formato y análisis**: ejecuta `dart format .`, `flutter analyze` y `flutter test` antes de abrir un pull request. No debe haber errores ni avisos nuevos.

## Flujo de trabajo

1. Crea una rama desde `main`: `feat/materias`, `fix/periodos-fechas`, `docs/...`.
2. Implementa **una funcionalidad por incremento**, con sus pruebas unitarias y de widgets.
3. Actualiza `CHANGELOG.md` (sección «Sin publicar») y la documentación si cambia el comportamiento.
4. Si tocas datos o arquitectura, añade o actualiza un ADR en `docs/adr/`.
5. Abre el pull request describiendo el qué, el porqué y cómo probarlo.

## Commits y DCO

Usamos [Conventional Commits](https://www.conventionalcommits.org/):

```text
feat(periods): add active term picker
fix(shell): keep FAB inside the workspace on tablets
docs: document web database assets
test(periods): cover soft delete with subjects
```

Cada commit debe incluir la firma DCO:

```text
Signed-off-by: Nombre <correo@ejemplo.com>
```

Puedes añadirla automáticamente con `git commit -s`. Al firmar declaras que puedes contribuir con ese código bajo la licencia del proyecto.

## Pruebas

- **Unitarias de datos**: `test/features/...` con `AppDatabase.forTesting(NativeDatabase.memory())`.
- **Widgets**: usa `test/helpers/test_harness.dart` (base en memoria, preferencias simuladas y fuentes empaquetadas).
- No dependas de la red ni del reloj real: inyecta fechas cuando sea posible.

## Licencia

Al contribuir aceptas que tus aportes se publiquen bajo la licencia **GPL-3.0-or-later** del proyecto.
