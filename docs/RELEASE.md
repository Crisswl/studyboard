# Publicar StudyBoard · Release guide

Guía para preparar, construir y publicar StudyBoard (web, app de macOS y código fuente). Todas las comprobaciones y builds se pueden hacer en local; los flujos de `.github/workflows/` automatizan lo mismo en GitHub.

## 1. Antes de publicar (checklist)

1. **Versión** en los tres sitios, siempre alineada:
   - `pubspec.yaml` → `version: X.Y.Z+N`
   - `lib/core/app_info.dart` → `AppInfo.version`
   - `macos_app/Info.plist` → `CFBundleShortVersionString` y `CFBundleVersion`
2. **Changelog**: añade la entrada `## [X.Y.Z] - AAAA-MM-DD` en `CHANGELOG.md`.
3. **Calidad**:

   ```bash
   dart format --output=none --set-exit-if-changed lib test
   flutter analyze
   flutter test
   ```

4. **Build web optimizada** (CanvasKit local, sin CDN ni peticiones a terceros):

   ```bash
   flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
   ```

   Genera `build/web/` con `main.dart.js` y chunks diferidos (`main.dart.js_*.part.js`) que se cargan solo al abrir cada sección.

5. **App de macOS + DMG** (sin Xcode):

   ```bash
   bash macos_app/scripts/make-dmg.sh
   cat dist/SHA256SUMS.txt
   ```

   Produce `dist/StudyBoard-X.Y.Z.dmg` y actualiza `dist/SHA256SUMS.txt`.

6. **Prueba de humo**: instala con `bash macos_app/scripts/install.sh` y abre la app; comprueba Inicio, Horarios, Importar horario desde PDF, Explorar y Ajustes.

## 2. Subir el código a GitHub

El repositorio local ya está inicializado en la rama `main` con el commit inicial y la etiqueta `v0.4.4`:

```bash
# Crea primero el repositorio vacío en GitHub (o con `gh repo create`).
git remote add origin https://github.com/<usuario>/studyboard.git
git push -u origin main
git push origin --tags
```

Con `gh` autenticado:

```bash
gh repo create studyboard --public --source=. --remote=origin --push
git push origin --tags
```

`.gitignore` excluye `build/` y `dist/`, así que los binarios no se versionan: se adjuntan a la Release.

## 3. Automatización en GitHub Actions

| Flujo | Disparador | Qué hace |
| --- | --- | --- |
| `.github/workflows/ci.yml` | Push a `main` y pull requests | Formato, `flutter analyze`, `flutter test`, build web optimizada y artefacto `studyboard-web` |
| `.github/workflows/release.yml` | Etiquetas `v*` | Comprueba que la etiqueta coincide con `Info.plist`, construye el DMG en macOS y el zip web, y publica una Release con ambos adjuntos |
| `.github/workflows/pages.yml` | Push a `main` o manual | Construye la web con el `--base-href` correcto y la despliega en GitHub Pages |

Para publicar una versión:

```bash
git tag -a v0.4.4 -m "StudyBoard 0.4.4"
git push origin v0.4.4
```

La Release incluye:

- `StudyBoard-X.Y.Z.dmg`
- `SHA256SUMS.txt`
- `studyboard-web.zip` (contenido de `build/web/` listo para cualquier hosting estático)

### Activar GitHub Pages

En el repositorio: **Settings → Pages → Build and deployment → Source: GitHub Actions**. El flujo `pages.yml` calcula solo el `--base-href` (`/` si el repo es `<usuario>.github.io`, `/repo/` en el resto). La navegación de la app usa rutas con `#/`, así que no hacen falta reglas de reescritura en el servidor.

## 4. Publicar la web en otros hosts

Sube el **contenido** de `build/web/` (no la carpeta) generado con:

```bash
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
```

| Host | Configuración |
| --- | --- |
| **Netlify** | Build: `flutter build web --release --no-web-resources-cdn --no-wasm-dry-run` · Publish directory: `build/web`. Respeta `web/_headers` (se copia a `build/web/_headers`). |
| **Cloudflare Pages** | Build: `flutter build web --release --no-web-resources-cdn --no-wasm-dry-run` · Output: `build/web`. También aplica `_headers`. |
| **Vercel** | Build: `flutter build web --release --no-web-resources-cdn --no-wasm-dry-run` · Output: `build/web`. |
| **Servidor propio / nginx** | Sirve `build/web/` con `Cache-Control: no-cache` para `index.html` y `flutter_bootstrap.js`, y compresión gzip/brotli. |

Notas:

- Si se publica en un subdirectorio (`https://ejemplo.com/studyboard/`), añade `--base-href /studyboard/`.
- La build no descarga CanvasKit ni fuentes de CDNs: todo se sirve desde el propio sitio y la app funciona sin conexión una vez cargada.
- `web/_headers` está pensado para Netlify/Cloudflare Pages; otros hosts pueden ignorarlo.

## 5. Distribución de macOS

- El DMG se firma en modo **ad hoc** (`codesign --sign -`), no con Developer ID ni notarización de Apple. En otro Mac, Gatekeeper pedirá confirmar: clic derecho → **Abrir**, o `xattr -cr /Applications/StudyBoard.app`.
- Requiere macOS 13 o superior.
- Adjunta siempre `SHA256SUMS.txt` junto al DMG para que se pueda verificar la descarga con `shasum -a 256 StudyBoard-X.Y.Z.dmg`.
- La app sirve la build web desde un servidor local ligado a `127.0.0.1` y guarda los datos en el almacenamiento de la propia app.

## 6. Móvil y tiendas

Los proyectos `android/`, `ios/`, `macos/`, `windows/` y `linux/` son los targets estándar de Flutter y compilan con el toolchain de cada plataforma, pero **no** están configurados con iconos, identificadores ni firmas de tienda. Antes de publicar en Google Play o App Store:

1. Define un `applicationId`/bundle id propio (el contenedor macOS usa `app.studyboard.macos`).
2. Añade iconos y pantalla de arranque nativos.
3. Configura firma de release (keystore o certificados Apple) fuera del repositorio.
4. Revisa las dependencias nativas de `file_selector` y `path_provider`.

StudyBoard no usa cuentas, telemetría ni servicios obligatorios, así que no necesita claves de terceros ni ficheros de secretos.

## 7. Comprobaciones después de subir

- La URL publicada carga sin peticiones a dominios de terceros (revisa la pestaña Red del navegador).
- Crear un periodo, una clase y una tarea; recargar y comprobar que los datos persisten.
- Importar un PDF de horario desde Ajustes → Datos.
- En la Release: DMG, `SHA256SUMS.txt` y `studyboard-web.zip` presentes, y el hash coincide (`shasum -a 256 dist/StudyBoard-X.Y.Z.dmg`).
