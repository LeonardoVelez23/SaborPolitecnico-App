@AGENTS.md
@DERCAS.md

# Avances del proyecto

Registro de lo que ya está hecho. Actualizar al terminar cada tarea (y hacer commit, ver "Flujo de Git" en AGENTS.md).

## Completado

- [x] **Proyecto Flutter creado** — paquete `sabor_politecnico`, org `com.saborpolitecnico`.
- [x] **Solo Android e iOS** — eliminadas las carpetas `linux/`, `macos/`, `web/`, `windows/`.
- [x] **Estructura de carpetas** — Clean Architecture por features + MVVM en presentación:
  - `lib/app/` (`di/`, `router/`, `theme/`), `lib/core/`, `lib/shared/widgets/`
  - Features con `data/`, `domain/`, `presentation/`: `auth`, `menu`, `cart`, `orders`, `profile` (carpetas vacías con `.gitkeep`).
  - `test/core/` y `test/features/`.
- [x] **Documentación** — `AGENTS.md` (arquitectura, convenciones, flujo de Git, repositorios, colores), `CLAUDE.md`, `DERCAS.md`.
- [x] **Tema y colores de marca** — tomados de `logrod_frontend/src/styles.css`:
  - `lib/app/theme/app_colors.dart` (`AppColors`)
  - `lib/app/theme/app_theme.dart` (`AppTheme.light`, `AppRadius`), fuente Inter con `google_fonts`
  - Aplicado en `lib/main.dart`.
- [x] **Verificación** — `flutter analyze` sin errores, `flutter test` en verde.
- [x] **Logo oficial** — `assets/logo/SP_logo.jpg`, documentado en AGENTS.md (Assets) y DERCAS.md (2.7 Identidad visual).
- [x] **Identificador de la app** — `com.saborpolitecnico.app` en Android e iOS (Google Play Console); nombre visible "Sabor Politécnico". Build debug de Android verificado.

- [x] **Base técnica** (stack de `hvq_app_citas_movil`):
  - Estado con `flutter_bloc` (Cubit), DI con `get_it` (`app/di/injection.dart`), navegación con `go_router` (`app/router/`).
  - `ApiClient` sobre Dio con interceptor de JWT y cierre de sesión ante 401 (`core/network/`).
  - Errores: `AppException` → `Failure` y `Result` (`core/errors/`, `core/utils/result.dart`).
  - Sesión con `SessionCubit` y token en `flutter_secure_storage` (`core/session/`).
  - Splash con el logo (`app/splash/`); login y menú son pantallas temporales (`PlaceholderView`).
  - Eliminado el contador; 23 tests (cliente HTTP, interceptor, sesión, redirección y app).
- [x] **Login (RF-02)** — feature `auth` completo contra `POST /auth/login` (correo o identificación + contraseña):
  - Solo entra el rol `cliente`; el personal recibe un mensaje para usar el panel web.
  - Al iniciar sesión guarda el JWT y el router lleva al menú (temporal, con botón de cerrar sesión).
  - Backend (`logrod_backend`, commit `4785738`): `Cliente` y `Empleado` ya no exponen `contrasenia` ni el OTP (`reset_password_token`) en ninguna respuesta.
  - 46 tests en verde.
- [x] **Desarrollo 100 % local** — la app apunta a `logrod_backend` en el PC (`10.0.2.2:3000` en emulador Android, `localhost:3000` en iOS; celular físico con `--dart-define=API_BASE_URL`). HTTP permitido solo en debug/profile; permiso `INTERNET` agregado al manifiesto principal.
  - Backend con PostgreSQL local en podman (`compose.yaml`, commit `913daa7`) + migración que faltaba para el OTP. Login verificado de punta a punta con `cliente@logrod.com` / `cliente123`.

## Pendiente

- [ ] Implementar features: `auth` (registro, recuperar contraseña) → `menu` → `cart` → `orders` → `profile`.
- [ ] Términos y condiciones y política de protección de datos (LOPDP, RNF-21): textos servidos desde el backend con los colores de la plataforma, aceptación obligatoria en el registro guardando versión y fecha.
- [ ] Backend: `GET /pedidos/mios` y corregir las observaciones 1 a 5 de la sección 11 del DERCAS antes del feature `orders`.
- [ ] Backend: exigir `JWT_SECRET` (hoy tiene un valor por defecto en el código, obs. 6 del DERCAS) y configurarlo en Railway antes.
- [ ] Al publicar: backend en Supabase/servidor HTTPS y compilar la app con `--dart-define=API_BASE_URL=<url>/api/v1`.
- [ ] Ícono del launcher (`logo_icon.png` 1024×1024).
- [ ] Actualizar DERCAS 2.6: la app móvil ya no está fuera del alcance.
