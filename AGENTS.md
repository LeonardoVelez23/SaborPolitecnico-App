# AGENTS.md — SaborHub

Guía para asistentes de IA y desarrolladores que trabajan en este proyecto.

## Proyecto

- App móvil en **Flutter** (paquete Dart: `sabor_politecnico`).
- Plataformas objetivo: **solo Android e iOS**. No agregar web ni escritorio.
- Identificador de la app: **`app.saborhub.com`** (Android `applicationId` e iOS bundle ID), igual al de la app SaborHub en Google Play Console y en Firebase (`saborhub-74a63`). Reemplazó a `com.saborpolitecnico.app` antes de publicar: **no cambiarlo nunca**. El esquema de enlaces `saborpolitecnico://` se mantiene.
- Nombre visible: **"SaborHub"** (renombrado el 17-11-2026 al pasar a plataforma de varios restaurantes).
- Gestor de estado: **flutter_bloc (Cubit)**. Mismo stack que `hvq_app_citas_movil`.

### Stack base

| Necesidad | Paquete | Dónde |
|---|---|---|
| Estado (ViewModels) | `flutter_bloc` + `equatable` | `features/*/presentation/viewmodels/` |
| Inyección de dependencias | `get_it` (`sl`) | `app/di/injection.dart` |
| Navegación | `go_router` | `app/router/` |
| HTTP | `dio` | `core/network/` |
| Token JWT | `flutter_secure_storage` | `core/session/token_storage.dart` |
| Tests | `flutter_test`, `bloc_test`, `mocktail` | `test/` |

## Flujo de Git

Al terminar cada tarea, registrar los cambios:

```bash
git add .
git commit -m "descripción de la tarea"
```

- El mensaje del commit describe brevemente la tarea realizada.
- Sin líneas de coautoría (`Co-Authored-By`) en los mensajes.

### Versiones y releases

- Se trabaja en `develop`; un PR de `develop` a `main` publica una versión.
- Al fusionarlo, `.github/workflows/release.yml` corre `flutter analyze` y `flutter test` y, si pasan, crea la etiqueta `vX.Y.Z` y un GitHub Release con las notas de los PRs. Lo mismo en `logrod_backend`.
- Salto por defecto: patch (`v1.2.3` → `v1.2.4`). Labels del PR: `release:minor`, `release:major` o `release:skip` (no publica). También se lanza a mano en Actions → Release.
- La versión vigente es la última etiqueta de git; el workflow no modifica `pubspec.yaml`. Para la tienda se compila con `flutter build appbundle --build-name=X.Y.Z --build-number=N`, con los valores que indica el release.

## Repositorios del ecosistema

| Componente | Repositorio |
|---|---|
| App móvil (este proyecto) | https://github.com/LeonardoVelez23/SaborPolitecnico-App.git |
| Backend (API) | https://github.com/LeonardoVelez23/SaborHub_backend.git (antes `logrod_backend`) |
| Módulo de administración web (personal; por construir) | https://github.com/LeonardoVelez23/SaborpolitecnicoAdmin.git |

- **Clientes → solo la app móvil. Personal → módulo de administración y, desde el 24-11-2026, también la app para la operación del local (mesero, cocina y caja; DERCAS M9).** La gestión (catálogo, usuarios, estadísticas) sigue solo en el módulo web. El antiguo frontend web `logrod_frontend` (Angular) está **descontinuado** (16-11-2026): no adaptarlo ni tomarlo como requisito; sirve solo de referencia histórica.

- La app móvil y el módulo de administración consumen la misma API (contrato OpenAPI en `GET /api/v1/openapi.json`). Los contratos de endpoints y modelos deben mantenerse alineados con `logrod_backend`.
- Ante dudas sobre la forma de los datos, revisar el backend antes de inventar campos en `data/models/`.

### Orquestación de agentes y memoria

Este repo vive en `SaborHub/movil/`, dentro de la carpeta raíz `SaborHub/` (sin git) que también contiene `backend/` y `admin/`. Los agentes de opencode (`orchestrator`, `design`, `backend`, `frontend`), sus skills y la configuración de Engram están en la raíz: ver **`../AGENTS.md`**. Abrir opencode o Claude Code desde `SaborHub/`.

> **Ampliación planificada:** la app será una **plataforma de varios restaurantes**, cada uno con sucursales y menú propio por sucursal (Restaurante → Sucursal). Diseño en DERCAS sección 12. Al escribir código nuevo, no asumir que hay un solo restaurante.

## Arquitectura

Clean Architecture organizada **por features**, con **MVVM** en la capa de presentación.

```
lib/
├── main.dart
├── app/            # Arranque: di/, router/, theme/
├── core/           # Común sin UI: constants/, errors/, network/, extensions/, utils/
├── shared/widgets/ # Widgets reutilizables entre features
└── features/<feature>/
    ├── data/
    │   ├── datasources/   # Acceso a API / almacenamiento local
    │   ├── models/        # DTOs (fromJson/toJson, toEntity)
    │   └── repositories/  # Implementaciones de los contratos de domain
    ├── domain/
    │   ├── entities/      # Objetos de negocio inmutables
    │   ├── repositories/  # Contratos abstractos
    │   └── usecases/      # Una acción de negocio por clase
    └── presentation/
        ├── viewmodels/    # Estado y lógica de UI
        ├── views/         # Pantallas
        └── widgets/       # Widgets propios del feature
```

Features actuales: `auth`, `legal`, `branches`, `menu`, `cart`, `orders`, `profile`.

### Navegación y pantallas

- Sin sesión: `/login`, `/registro`, `/recuperar-contrasenia`, `/registro/completar` y `/vincular-cuenta` (`AppRoutes.public`; las dos últimas vuelven al login sin su `extra`).
- **Ingreso con Google** (RF-49 a RF-51): `SocialSignIn` (`core/auth/`) da el token de ID de Firebase; `FirebaseSocialSignIn` es la única clase que usa `firebase_auth`/`google_sign_in` y se pasa en `main` (`configureDependencies(socialSignIn:)`; sin ella, `NoopSocialSignIn` y no hay botones). `SocialAuthRepository` aparte del `AuthRepository`. La sesión de Firebase solo vive mientras se completa el registro o se vincula; al terminar, al salir de esas pantallas y al cerrar la sesión de la app se cierra.
- Formularios: obligatorios con `FieldLabel(isRequired: true)` y `RequiredFieldsLegend`; contraseñas nuevas con `PasswordRequirements` y `newPasswordError` (no repetir la política en el `helperText`).
- Con sesión: barra inferior (`app/shell/main_shell.dart`, `StatefulShellRoute`) con `/menu`, `/carrito`, `/pedidos`, `/perfil`. Cada pestaña conserva su estado.
- Con o sin sesión: `/legal/terminos` y `/legal/privacidad` (`AppRoutes.isOpen`).
- **Personal en la app** (feature `staff`, RF-54, RF-56 a RF-59): el login acepta personal (la huella o rostro solo para clientes). `SessionCubit.user` guarda un `SessionUser` liviano (id, rol, nombre, sucursalId; solo en memoria). `redirectFor(status, location, user:)` separa las rutas: el cliente no entra a `/personal/*` y el personal no entra a las del cliente; cada rol va a su inicio y solo a sus pestañas (`StaffRole.tabs`): mesero `/personal/mesas`, `/personal/listos`, perfil; cocinero `/personal/cocina`, perfil; admin, cajero y empleado `/personal/pedidos`, mesas, perfil. Un solo `StatefulShellRoute` (`app/shell/staff_shell.dart`) con una rama por `StaffTab`; la barra muestra solo las del rol. `StaffOrdersViewModel` (pedidos; caja también `GET /pagos`) y `TablesViewModel` (`GET /mesas?sucursal_id`) se crean en el shell y se recargan cada 10 s en primer plano y al volver (`StaffAutoRefresh`). Reglas puras en `staff/domain/staff_rules.dart` (colas, acciones por rol, responsable RN-02, cobro RN-14). Mesa → detalle → "Nueva ronda" (`/personal/mesas/:id/ronda`): menú de la sucursal mediante `StaffMenuSource`, implementado en `app/di/staff_menu_adapter.dart` con `GetMenuUseCase` (así `staff` no importa `menu`), y `POST /pedidos` presencial con `mesa_id` sin cliente (consumidor final). Personal sin `sucursal_id`: aviso "usa el panel web".
- **Sucursales** (feature `branches`, RF-37): `BranchViewModel` se crea en el shell (`GET sucursales`, público). Al entrar elige la última sucursal usada en el teléfono (`flutter_secure_storage`, clave `sucursal_elegida`) o, si hay una sola, esa; si no, la pestaña Menú muestra la lista (`BranchesView`). **Sucursal más cercana**: en cada inicio de sesión de cliente, si hay 2+ sucursales con `latitud`/`longitud`, `LocateBranchesUseCase` pide la ubicación (`LocationProvider`, interfaz en `core/location/`; `DeviceLocationProvider` usa `geolocator` con precisión baja, 5 s y la última conocida; si el permiso se negó para siempre no insiste) y `BranchViewModel` elige y guarda la más cercana (haversine en `branches/domain/usecases/nearest_branch.dart`); el shell avisa «Te asignamos X, la más cercana» con «Cambiar», salvo que el carrito sea de otra sucursal (manda el carrito, `_followCart`). Sin permiso, ubicación o coordenadas, lo de siempre. La lista muestra la distancia («a 350 m», «a 1,2 km») y ordena por cercanía. **La ubicación no se guarda ni se envía.** Permisos: Android `ACCESS_COARSE_LOCATION`; iOS `NSLocationWhenInUseUsageDescription`. El título del menú (`BranchTitle`) abre `/menu/sucursales` para cambiarla. El menú pide `productos` y `categorias` con `?sucursal_id` (`MenuViewModel.showBranch`). Una sucursal cerrada muestra un aviso (se ve el menú, el servidor rechaza el pedido). **Un carrito es de una sola sucursal** (`Cart.sucursalId`, RF-39): al cambiar con productos de otra se pide confirmar y se vacía; si el carrito guardado es de otra sucursal, el menú pasa a esa (`_followCart` en `app/router`). Mis pedidos y Mis pagos muestran «Restaurante · Sucursal» (`OrderPlace`).
- **Carrito** (feature `cart`): `CartViewModel` se crea en el builder del `StatefulShellRoute` (vive mientras hay sesión) y la pestaña muestra el contador. **Se guarda en el servidor** (`GET/PUT carrito`): `load()` lo recupera al entrar (con precio y stock vigentes; lo no disponible se descarta) y cada cambio se guarda 500 ms después (`saveDelay`), reintentando si falla. Si la carga falló, antes de guardar lo vuelve a leer y combina (`Cart.mergedWith`) para no borrar lo guardado. Al enviar el pedido espera el guardado en curso; el servidor vacía el carrito al crear el pedido. El menú no importa el carrito: `MenuView(productAction:)` recibe el botón y `app/router` lo arma con `AddToCartButton` y `_toCartProduct` (único lugar que conoce ambos features). Tope por producto: el stock y 50 unidades (RN-06); el total definitivo lo calcula el servidor.
- **Mis pedidos** (feature `orders`): `OrdersViewModel` también se crea en el shell; el detalle (`/pedidos/:id`) usa los mismos datos de `GET /pedidos/mios`. Se actualiza cada 3 s solo mientras haya pedidos en curso y la app esté en primer plano (`OrdersAutoRefresh`); al enviar un pedido desde el carrito, el shell recarga la lista.
- **Pago con tarjeta** (RF-22, Payphone en ambiente de **pruebas**): el detalle del pedido muestra "Pagar con tarjeta" desde que se hace el pedido (si no está cancelado ni pagado). `POST pagos/payphone/preparar` devuelve la página de Payphone, que se abre en una pestaña del navegador dentro de la app (`url_launcher`, `LaunchMode.inAppBrowserView`: Custom Tabs / SFSafariViewController). **Nunca en un webview** (Payphone lo prohíbe: la app podría leer la tarjeta). El backend confirma con Payphone y registra el pago; la página de retorno vuelve con `saborpolitecnico://app/pedidos/<id>/pago` (intent-filter en Android con `launchMode="singleTask"`, `CFBundleURLTypes` en iOS). `PaymentReturnListener` cierra la pestaña y recarga Mis pedidos. **Resultado del pago** (`/pedidos/:id/pago`, `PaymentResultView`): monto, referencia (`Payphone <transacción>`), estado, método y fecha, leídos de `GET /pedidos/mios` (la app nunca decide el estado). Se abre por el enlace de retorno o, en Android, al cerrar la pestaña y volver a la app (`OrdersViewModel.awaitPaymentReturn` / `takeAwaitedPayment`); también tocando el pago en el detalle del pedido. El backend devuelve la URL de su página intermedia `/pagos/payphone/ir`, porque Payphone responde "No autorizado" si el pago no llega con el `Referer` del *Dominio web* registrado. La app nunca marca un pago como aprobado.
- **Mis pagos** (feature `orders`, `/perfil/pagos`): se abre desde Perfil; `PaymentsViewModel` con `GET /pagos/mios` (pagos registrados del cliente, sin los intentos con tarjeta fallidos), total aprobado del mes arriba y, al tocar un pago, el detalle del pedido.
- **Perfil** (feature `profile`, RF-06): `ProfileViewModel` también se crea en el shell (`GET /perfil`). Foto de perfil opcional: se elige con `image_picker` (cámara o galería) reducida a JPEG de 512 px y se envía en base64 a `PUT /perfil/foto` (máx. 600 KB en el backend); se quita con `DELETE /perfil/foto`. Sin foto se muestran las iniciales. `/perfil/editar` cambia nombres, apellidos, teléfono y tipo de cliente (la identificación y el correo no). `/perfil/contrasenia` pide el código a `auth/forgot-password` y cambia la contraseña con `PUT /perfil {contrasenia, otp}`. `TipoCliente` vive en `core/domain/` (lo usan `auth` y `profile`); su nombre traducido sale de `context.l10n.clientType(tipo)`.
- iOS: `NSCameraUsageDescription` y `NSPhotoLibraryUsageDescription` en `Info.plist` (sin ellos la App Store rechaza la app y la cámara se cierra). Android no necesita permisos (usa el selector del sistema).
- Validaciones de formularios en `core/utils/validators.dart` (las usan use cases y vistas; misma política de contraseñas que el backend).
- **Pantallas adaptables** (teléfonos de 320 dp, horizontal, tabletas y letra hasta ×2): el `padding` de cada lista o formulario va con `context.centered(...)` (`shared/widgets/responsive.dart`; listas hasta `ContentWidth.list` = 720 dp, formularios `ContentWidth.form` = 560 dp), así en tableta el contenido se centra y la lista se sigue desplazando desde cualquier punto. Nada de anchos fijos para texto: en filas con textos de largo variable usar `Expanded`/`Flexible` o `Wrap(alignment: WrapAlignment.spaceBetween)` (baja de línea si no cabe), nunca `Row` + `Spacer` con dos textos. Una pantalla nueva se agrega a `test/app/responsive_layout_test.dart`, que la dibuja en 5 tamaños y 2 tamaños de letra con la fuente Roboto real y falla ante cualquier desborde.
- Widgets comunes en `shared/widgets/`: `ErrorBanner`, `InfoBanner`, `PasswordField`, `PasswordRequirements`, `FieldLabel`, `BusyButton`, `LoadingView`, `MessageView`, `ProductImage`. Importes con `formatMoney` (`core/utils/money.dart`).

### Idiomas

- Español (por defecto) e inglés, según el idioma del dispositivo; cualquier otro idioma usa español (`appLocales` en `app/l10n/l10n.dart`).
- Textos en `lib/l10n/app_es.arb` (plantilla) y `app_en.arb`; se generan con `flutter gen-l10n` (o al compilar) en `lib/l10n/app_localizations*.dart`. **Ningún texto visible escrito en las vistas:** usar `context.l10n.clave`. Al agregar una clave, ponerla en los dos archivos (un test lo verifica).
- `domain` y `data` no conocen el idioma: los mensajes que genera la app son códigos `MessageCode` (`core/errors/message_code.dart`) dentro del `Failure` o devueltos por `Validators`. La vista los traduce con `context.l10n.failure(f)` y `context.l10n.validation(code)`. Los ViewModels guardan el `Failure`, no el texto.
- Los mensajes del backend y los textos legales llegan en español y se muestran tal cual.
- Los tests corren en español (`test/flutter_test_config.dart`); los `MaterialApp` de los tests llevan `localizationsDelegates` y `supportedLocales: appLocales`.

### Términos y política de datos (LOPDP)

- El backend los sirve en JSON (`GET /legal`, `/legal/terminos`, `/legal/privacidad`); la app los muestra con su tema (feature `legal`). No hay textos legales dentro de la app.
- El registro envía `acepta_terminos: true` y `version_legal` (de `GET /legal`); si el backend responde que se actualizaron, la app quita la aceptación y recarga la versión.

### Privacidad (requisitos de Google Play y App Store)

- **Perfil → Privacidad y datos** (`/perfil/privacidad`, feature `profile`): ver los datos guardados, descargarlos en JSON (`share_plus`) y **eliminar la cuenta** con la contraseña (`DELETE /privacidad/mi-cuenta`). Ambas tiendas exigen poder eliminar la cuenta desde la app.
- URLs públicas para las fichas de las tiendas (las sirve el backend, fuera de `/api/v1`): `<servidor>/legal/privacidad` (política), `<servidor>/legal/eliminar-cuenta` (enlace web de eliminación que pide Google Play) y `<servidor>/legal/terminos`.

### Regla de dependencias

```
presentation  →  domain  ←  data
```

- `domain` es **Dart puro**: no importa `package:flutter`, ni `data`, ni `presentation`, ni paquetes HTTP/BD.
- `presentation` solo habla con `domain` (use cases y entities), nunca con `data` directamente.
- `data` implementa los contratos de `domain` y convierte models ↔ entities.
- Un feature no importa archivos internos de otro feature. Lo compartido va en `core/` o `shared/`.
- Las dependencias se registran en `app/di/`.

### Flujo

```
View → ViewModel → UseCase → Repository (contrato) → RepositoryImpl → DataSource
```

- Las Views no contienen lógica de negocio; solo renderizan el estado del ViewModel y le delegan eventos.
- Los errores de `data` se convierten en `Failure` (definidos en `core/errors/`) antes de llegar a `presentation`.

### Base técnica (ya implementada)

- **API:** `ApiClient` (`core/network/api_client.dart`) sobre Dio. Devuelve solo el campo `data` de `{success, message, data}` (o el cuerpo completo si no trae `data`, como `auth/login` que responde `{success, message, token, user}`) y lanza `ServerException`, `NetworkException` o `UnauthorizedException`. Las rutas van sin barra inicial y relativas a `/api/v1` (ej. `productos`, `auth/login`). Las rutas públicas se llaman con `requiresAuth: false`.
- **URL base (nube, sin backend local, desde el 24-11-2026):** `ApiConstants.baseUrl` apunta al backend en Railway (`https://restaurantespambackend-production.up.railway.app/api/v1`), que usa la base de Supabase. Railway está en Serverless: la primera petición tras un rato sin uso tarda unos segundos (tiempos de espera de 30 s). Otro servidor: `flutter run --dart-define=API_BASE_URL=<url https>/api/v1`.
- **HTTP:** Android permite `http://` solo en debug/profile (`android/app/src/{debug,profile}/AndroidManifest.xml`); iOS tiene `NSAllowsLocalNetworking`. Release exige HTTPS.
- **Datos de la API:** los importes (`precio`, `valor_total`, `subtotal`, `valor`) llegan como número y los textos tal cual, sin HTML escapado (los `Text` de Flutter no interpretan HTML). Las contraseñas deben cumplir: 8+ caracteres, una mayúscula, un número y un carácter especial (validarlas también en el formulario).
- **Errores:** el repositorio captura `AppException` y devuelve `Failed(e.toFailure())`; en éxito devuelve `Success(valor)` (`core/utils/result.dart`).
- **Sesión:** `SessionCubit` (`unknown` / `authenticated` / `unauthenticated` / `expired`). `start(token)` tras el login, `end()` al cerrar sesión. Un 401 en una ruta protegida llama a `end()` automáticamente (RF-04).
- **Ingreso con huella o rostro** (`local_auth`): tras ingresar **con contraseña**, las pantallas del cliente (se crean en cada inicio de sesión) preguntan «¿Activar el inicio con huella o rostro?» (`BiometricOfferViewModel` + `BiometricOfferListener`, después del permiso de ubicación) si el teléfono tiene huella, no hay credencial guardada y no se respondió «Ahora no» (se guarda en el teléfono, clave `biometric_offer_declined`). El personal nunca lo ve. En Perfil solo está «Restablecer huella o rostro» (`BiometricResetTile`, que el router pasa a `ProfileView(biometricTile:)`; solo si el teléfono tiene huella): con confirmación borra la credencial, la revoca con `DELETE auth/biometrico` (si es de otra cuenta el servidor la ignora) y olvida el «Ahora no», así la próxima cuenta que entre con contraseña puede quedar como predeterminada. Al activarlo se pide la huella y `POST auth/biometrico/activar` entrega una credencial del dispositivo que se guarda cifrada (`BiometricCredentialStorage`, sobrevive al cierre de sesión). En el login aparece "Ingresar con huella o rostro": primero verifica el teléfono (`BiometricAuthenticator`, interfaz en `core/security/`) y luego `POST auth/biometrico` devuelve la sesión y una credencial nueva. **Nunca se guarda la contraseña** y la huella no sale del teléfono. Si el servidor la rechaza (revocada al cambiar la contraseña, 30 días sin uso), se borra y se pide la contraseña. Android: `MainActivity` es `FlutterFragmentActivity` y el manifiesto pide `USE_BIOMETRIC`; iOS: `NSFaceIDUsageDescription`.
- **Vencimiento de la sesión del cliente:** el backend emite el JWT por **20 minutos fijos desde el login** (`JWT_EXPIRES_CLIENTE`; el personal, 8 h), sin renovación. La app lee el `exp` del token (`core/session/jwt_expiry.dart`) y cierra la sesión al llegar; además la cierra tras **10 minutos sin tocar la pantalla** (`SessionCubit.inactivityTimeout`; **15 minutos para el personal**, `staffInactivityTimeout`, RN-41), también si estuvo en segundo plano (guarda el momento en `TokenStorage`). **Al abrir la app** (01-12-2026), `SessionCubit.restore()` recupera la sesión del **cliente** solo si el token sigue vigente y la app pasó a segundo plano hace menos de 10 minutos (así no se pierde cuando Android la cierra en segundo plano); si no, o si es personal, borra el token y pide iniciar sesión (la credencial biométrica, guardada aparte, se conserva). `app/session_activity.dart` avisa cada toque y los cambios de primer/segundo plano. Al vencer, el estado es `expired` y el login muestra "Tu sesión expiró". En los tests de widgets, cerrar el `SessionCubit` al final (tiene temporizadores).
- **Navegación:** `redirectFor` en `app/router/app_router.dart` manda al splash, al login o al menú según la sesión. Las rutas sin sesión se agregan a `AppRoutes.public`.
- **ViewModels:** son `Cubit<XState>` llamados `XViewModel`, con su estado en `x_state.dart` (inmutable, con `Equatable` incluyendo **todos** los campos). Las Views los leen con `BlocBuilder`/`BlocListener`.

## Colores de marca y tema

Paleta definida el 18-11-2026 (antes se tomaba de `logrod_frontend`, web descontinuada). Son los colores de la marca: el módulo de administración debe usar los mismos.

- Definidos en `lib/app/theme/app_colors.dart` (`AppColors`) y aplicados en `lib/app/theme/app_theme.dart` (`AppTheme.light`).
- **No usar colores hardcodeados** (`Color(0x...)`, `Colors.blue`) ni `AppColors` en vistas o widgets: usar `context.colors` (`AppPalette`, `app/theme/app_palette.dart`), que cambia entre claro y oscuro, o `Theme.of(context).colorScheme`.
- Si cambia un color de marca, actualizar `app_colors.dart`, esta tabla y el módulo de administración.

Paleta **60 / 30 / 10** (actualizada el 01-12-2026): blanco piedra cálido de base, carbón cálido de estructura/marca y naranja brasa como acento gastronómico escaso. Especificación completa, tema oscuro y contraste verificado: `docs/design/paleta.md`.

| Token | Hex (claro) | Uso | `AppColors` |
|---|---|---|---|
| Piedra cálido (60 %) | `#F6F4F0` | Fondo de pantallas (Scaffold) | `bgPrimary` |
| — | `#FFFFFF` | Tarjetas, AppBar, inputs, barra de navegación | `bgSecondary` |
| — | `#EBE7E0` | Fondos alternos, chips | `bgTertiary` |
| Carbón cálido (30 %) | `#1C1917` | Color de marca: botones, foco, enlaces, ítem activo | `accent` |
| — | `#FAF9F7` | Texto e íconos sobre `accent` | `onAccent` |
| — | `#44403C` / carbón 8 % | Acento secundario / fondos suaves de acento | `accentLight` / `accentMuted` |
| Naranja brasa (10 %) | `#C8431B` | Solo el contador del carrito e íconos destacados | `highlight` (`onHighlight` `#FFFFFF`) |
| — | `#B33814` | Precios y totales (brasa oscurecido, ≥4,5:1) | `highlightText` |
| — | `#1C1917` / `#57534E` / `#6B6660` | Texto principal / secundario / tenue | `textPrimary` / `textSecondary` / `textMuted` |
| — | `#E2DDD5` / `#7D766D` | Bordes y divisores / contorno de campos | `border` / `borderStrong` |
| — | `#1F633F` / `#8A4B08` / `#B41E32` / `#1D568C` | Éxito (albahaca) / advertencia / error (carmesí frío) / información | `success` / `warning` / `danger` / `info` |
| — | `#E5E0D8` / `#6E6860` | Botón deshabilitado (fondo / texto) | `disabledBg` / `disabledText` |

- **El naranja brasa es escaso**: no va en botones secundarios, fondos grandes ni errores (para errores se usa carmesí frío `#B41E32`).

Los estados (`success`, `warning`, `danger`, `info`) tienen variante `...Muted` al 10% de opacidad para fondos.

- **Tipografía:** Inter (paquete `google_fonts`).
- **Radios de borde** (`AppRadius`): `sm` 8, `md` 12, `lg` 16.
- **Tema claro y oscuro según el sistema** (`themeMode: ThemeMode.system`). La paleta oscura (`AppColorsDark`) usa fondos carbón cálido / obsidiana (`#121110` / `#1C1917`), hueso cálido como marca y naranja brasa luminoso (ver `docs/design/paleta.md`).
- **Login:** logo vectorial de SaborHub (`shared/widgets/saborhub_logo.dart`, `SaborHubLogo`): campana de servir carbón cálido con asa naranja brasa y una red de tres puntos (la plataforma que une restaurantes), y el nombre "Sabor" en carbón y "Hub" en naranja brasa oscuro. Se dibuja con `context.colors`, así funciona en claro y oscuro sin fondo blanco. SVG maestro en `assets/logo/saborhub_logo.svg` (misma geometría, caja 100 × 100). Desde el 24-11-2026 el login ya no muestra `SP_logo.jpg`.
- **Arranque y transiciones** (24-11-2026): el splash nativo muestra el símbolo de SaborHub de 115 dp sobre piedra cálido (`#F6F4F0`; oscuro `#121110`, `assets/logo/splash_symbol*.png`) y la `SplashView` de Flutter repite el mismo símbolo en el mismo lugar, hace aparecer el nombre (450 ms) y se ve al menos `splashMinimum` (650 ms, `main.dart`). Al ir al login el símbolo vuela con un `Hero` (`SaborHubLogo.symbolHeroTag`) y el resto del login entra con `Entrance` (`shared/widgets/entrance.dart`: fundido y 16 dp hacia arriba, escalonable). Entre pantallas: `FadeForwardsPageTransitionsBuilder` en Android y la de Cupertino en iOS (`pageTransitionsTheme` en `AppTheme`). **Toda animación respeta "reducir movimiento"** (`MediaQuery.disableAnimationsOf`).

## Assets

```
assets/
├── logo/    # Logo y símbolo vectorial de SaborHub
├── icons/   # Íconos propios (SVG/PNG)
└── images/  # Imágenes, ilustraciones, placeholders
```

### Logo del aplicativo

- **Ícono de la app (desde el 24-11-2026): el símbolo de SaborHub** (`assets/logo/saborhub_symbol.svg`, misma geometría que `SaborHubLogo`):
  - `logo_icon.png` (1024×1024, símbolo sobre piedra cálido `#F6F4F0`, sin transparencia; iOS y Android clásico) y `logo_icon_foreground.png` (transparente, símbolo dentro de la zona segura) con fondo adaptativo `#F6F4F0`: generados con ImageMagick desde el SVG y luego `dart run flutter_launcher_icons`.
  - `splash_symbol.png` / `splash_symbol_dark.png` (768×768, símbolo de 460 px = 115 dp) y `splash_symbol_android12*.png` (960×960): pantalla de arranque nativa (Android, incluido Android 12+, e iOS), generada con `dart run flutter_native_splash:create`. `logo_splash.png` y `SP_logo.jpg` ya no se usan.
  - La configuración de ambos está al final de `pubspec.yaml`. Si cambia el logo, regenerar las imágenes y volver a correr los dos comandos.

- Ya registradas en `pubspec.yaml`; un archivo nuevo dentro de estas carpetas no requiere cambios en `pubspec.yaml`.
- Nombres en `snake_case` (ej. `logo_icon.png`, `ic_cart.svg`, `empty_orders.png`).
- Referenciar las rutas desde constantes en `lib/core/constants/app_assets.dart`, no con strings sueltos en las vistas.

### Imágenes de productos

- Van **dentro de la app**, no en un servidor: `assets/images/productos/<imagen_codigo>.webp` (carpeta ya registrada en `pubspec.yaml`).
- El backend no envía URLs: cada producto trae `imagen_codigo` (minúsculas, números y `_`, máx. 60), p. ej. `bandeja_paisa`. Puede ser `null`.
- La ruta se arma con `AppAssets.producto(imagenCodigo)`, que devuelve `null` si no hay código o es inválido. Mostrar con `Image.asset(..., errorBuilder: ...)` y un placeholder si falta el archivo.
- Formato **WebP**, cuadrado (recomendado 600×600) y liviano (< 100 KB). El nombre del archivo debe ser exactamente el `imagen_codigo`.
- Un producto nuevo con imagen nueva requiere publicar una versión nueva de la app.
- Las 22 fotos actuales son de Wikimedia Commons con licencia libre. **Cada foto lleva su crédito** en `lib/core/constants/image_credits.dart` (registrado en el `LicenseRegistry`; desde el 01-12-2026 Perfil ya no muestra «Licencias y créditos», así que **antes de publicar hay que reemplazar las fotos CC BY / CC BY-SA por fotos propias** o volver a mostrar los créditos) y en `CREDITOS_IMAGENES.md`; un test exige que coincidan con los archivos. Al cambiar una foto, actualizar ambos.

## Convenciones de nombres

| Tipo | Archivo | Clase |
|---|---|---|
| Entity | `product.dart` | `Product` |
| Model | `product_model.dart` | `ProductModel` |
| Contrato repo | `menu_repository.dart` | `MenuRepository` |
| Implementación repo | `menu_repository_impl.dart` | `MenuRepositoryImpl` |
| DataSource | `menu_remote_datasource.dart` | `MenuRemoteDataSource` |
| UseCase | `get_products_usecase.dart` | `GetProductsUseCase` |
| ViewModel (Cubit) | `menu_viewmodel.dart` | `MenuViewModel` |
| Estado del ViewModel | `menu_state.dart` | `MenuState` |
| View | `menu_view.dart` | `MenuView` |

- Archivos en `snake_case`, clases en `PascalCase`.
- Imports con `package:sabor_politecnico/...` (no rutas relativas entre capas).

## Crear un feature nuevo

1. Crear `lib/features/<nombre>/` con las subcarpetas `data/`, `domain/` y `presentation/` de arriba.
2. Empezar por `domain`: entities → contrato del repositorio → use cases.
3. Implementar `data`: models → datasources → repository impl.
4. Implementar `presentation`: viewmodel → view → widgets.
5. Registrar dependencias en `app/di/` y la ruta en `app/router/`.
6. Agregar tests en `test/features/<nombre>/` replicando la estructura de `lib/`.

## Comandos

```bash
flutter pub get          # Instalar dependencias
flutter run              # Ejecutar en el dispositivo/emulador conectado
flutter analyze          # Análisis estático (debe quedar sin errores)
dart format .            # Formatear código
flutter test             # Ejecutar tests
```

Antes de dar una tarea por terminada: `flutter analyze` sin errores y `flutter test` en verde.

## Notas de plataforma

- iOS solo puede compilarse y firmarse en macOS con Xcode (o CI con runners macOS).
- Configuraciones nativas (permisos, íconos, notificaciones) van en `android/` e `ios/`.

@../SaborHub/DERCAS.md
@CLAUDE.md
 
 Se contempla realizar un apartado en el backend con los colores de la plataforma para constatar los termino sy condiciones del servicio o uso de la plataforma, adicional las politicas de proteccion de datos




### Firma para Google Play

- La versión release se firma con la **clave de subida** definida en `android/key.properties` (ignorado por git, igual que `*.jks`):
  ```
  storeFile=/ruta/fuera/del/repo/saborhub-upload.jks
  storePassword=...
  keyAlias=upload
  keyPassword=...
  ```
- Crear la clave una sola vez y respaldarla fuera del repo (si se pierde, hay que pedir a Google un reinicio de la clave de subida):
  `keytool -genkey -v -keystore ~/saborhub-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
- Sin `key.properties` la release se firma con la clave de depuración (solo para pruebas; Play la rechaza).
- Google Play firma la app final con su propia clave (Play App Signing): sus SHA-1 y SHA-256 (Play Console → Integridad de la app) van en Firebase para que funcione el ingreso con Google.
