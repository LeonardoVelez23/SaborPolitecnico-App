# Publicación automática en Google Play

Al fusionar un PR de `develop` en `main`, `.github/workflows/release.yml`:

1. corre `flutter analyze` y `flutter test`;
2. crea la etiqueta `vX.Y.Z` y el GitHub Release;
3. **job `play`**: compila el AAB firmado con la clave de subida (`--build-name=X.Y.Z`, `--build-number` = número de commits de `main`) y lo sube a la **prueba interna** de Google Play.

Si faltan los secretos, el paso 3 se salta con un aviso y los pasos 1 y 2 funcionan igual.

## Una sola vez

### 1. Primera versión a mano

La API de Google Play no puede crear la app. En Play Console: crear la app `app.saborhub.com`, ir a **Pruebas → Prueba interna → Crear versión** y subir el primer AAB compilado en local:

```bash
flutter build appbundle --release --build-name=1.0.0 --build-number=1
# build/app/outputs/bundle/release/app-release.aab
```

Tras esa subida, **Integridad de la app** muestra los SHA-1 y SHA-256 de Play App Signing: agregarlos en Firebase (`saborhub-74a63` → Configuración → app Android) para que funcione el ingreso con Google.

### 2. Cuenta de servicio de Google Play

1. Google Cloud Console (proyecto vinculado a Play) → **IAM → Cuentas de servicio → Crear**; luego **Claves → Agregar clave → JSON**.
2. Habilitar la **Google Play Android Developer API** en ese proyecto.
3. Play Console → **Usuarios y permisos → Invitar usuario** con el correo de la cuenta de servicio, permisos sobre la app SaborHub: *Ver información de la app*, *Publicar en pistas de prueba* y *Administrar versiones*.

### 3. Secretos del repositorio

GitHub → Settings → Secrets and variables → Actions → **New repository secret** (los pega el dueño; nunca van al código ni al chat):

| Secreto | Valor |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | `base64 -w0 ~/saborhub-upload.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | contraseña del almacén |
| `ANDROID_KEY_ALIAS` | `upload` |
| `ANDROID_KEY_PASSWORD` | contraseña de la clave |
| `PLAY_SERVICE_ACCOUNT_JSON` | contenido completo del JSON de la cuenta de servicio |

Para no mostrar la clave en pantalla: `base64 -w0 ~/saborhub-upload.jks | gh secret set ANDROID_KEYSTORE_BASE64`, y `gh secret set NOMBRE` para los demás (pide el valor sin mostrarlo).

### 4. Estado de la versión

Mientras la app no tenga ninguna versión publicada, Play solo acepta subidas en **borrador** (`draft`): el workflow las deja así y se envían a revisión desde Play Console. Cuando ya esté publicada, crear la variable del repositorio `PLAY_RELEASE_STATUS=completed` para que la prueba interna se publique sola.

## Notas

- El job usa el entorno `google-play`: en Settings → Environments se puede exigir aprobación manual antes de cada subida.
- El keystore se escribe en una carpeta temporal del runner y se borra al terminar, aun si falla.
- Pasar a producción sigue siendo manual (promover la versión desde Play Console).
