# AGENTS.md — SaborHub

Guía para asistentes de IA y desarrolladores que trabajan en este proyecto.

## Proyecto

- App móvil en **Flutter** (paquete Dart: `sabor_politecnico`).
- Plataformas objetivo: **solo Android e iOS**. No agregar web ni escritorio.
- Identificador de la app: **`com.saborpolitecnico.app`** (Android `applicationId` e iOS bundle ID). Registrado en Google Play Console: **no cambiarlo nunca**.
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
| Backend (API) | https://github.com/LeonardoVelez23/logrod_backend.git |
| Módulo de administración web (personal; por construir) | https://github.com/LeonardoVelez23/SaborpolitecnicoAdmin.git |

- **Clientes → solo la app móvil. Personal → solo el módulo de administración.** El antiguo frontend web `logrod_frontend` (Angular) está **descontinuado** (16-11-2026): no adaptarlo ni tomarlo como requisito; sirve solo de referencia histórica.

- La app móvil y el módulo de administración consumen la misma API (contrato OpenAPI en `GET /api/v1/openapi.json`). Los contratos de endpoints y modelos deben mantenerse alineados con `logrod_backend`.
- Ante dudas sobre la forma de los datos, revisar el backend antes de inventar campos en `data/models/`.

### Orquestación de agentes (opencode)

El trabajo se reparte entre cuatro agentes definidos en `.opencode/agent/`; `opencode.json` deja al orquestador como agente por defecto. Tras cambiar un agente hay que reiniciar opencode.

| Agente | Modo | Ámbito | Archivo |
|---|---|---|---|
| `orchestrator` | primary | Planifica, delega, revisa la integración, verifica y hace el commit | `.opencode/agent/orchestrator.md` |
| `design` | subagent | Flujos, pantallas, tokens, estados y accesibilidad; escribe solo en `docs/design/` | `.opencode/agent/design.md` |
| `backend` | subagent | Solo `logrod_backend`: endpoints, reglas, migraciones, OpenAPI y pruebas | `.opencode/agent/backend.md` |
| `frontend` | subagent | App Flutter (y el admin Angular 22 cuando exista); nunca el backend | `.opencode/agent/frontend.md` |

- **Skills por agente** (instaladas con `npx skills add` en `.agents/skills/`, ignorada por git, igual que `skills-lock.json`: en otro equipo se reinstalan con `npx skills add <repo> -s <skill> -a opencode -a claude-code -y`; repos: `anthropics/skills`, `flutter/agent-plugins`, `angular/angular`, `vercel-labs/agent-skills`, `addyosmani/web-quality-skills`, `addyosmani/agent-skills`, `wshobson/agents`, `antfu/skills`, `supabase/agent-skills`). Cada agente solo puede cargar las suyas (`permission.skill`), y si una contradice este documento, manda este documento:
  - `design`: `frontend-design`, `web-design-guidelines`, `accessibility`, `flutter-build-responsive-layout`.
  - `backend`: `nodejs-backend-patterns`, `api-and-interface-design`, `supabase`, `supabase-postgres-best-practices`, `vitest`.
  - `frontend`: `frontend-design`, `flutter-apply-architecture-best-practices`, `flutter-build-responsive-layout`, `flutter-fix-layout-issues`, `flutter-add-widget-test`, `flutter-setup-localization`, `angular-developer`, `web-design-guidelines`, `accessibility`, `vitest`.
  - `orchestrator`: todas, para revisar entregas.

- Formato de handoff obligatorio del orquestador: **Tarea / Contexto / Restricciones / Entregable / Verificación**.
- Orden: si cambia la API, `backend` primero y avisa del contrato; si cambia la interfaz, `design` primero; `frontend` consume al final. Backend y diseño pueden ir en paralelo.
- Cada especialista reporta archivos, pruebas ejecutadas y dudas; **no hacen commits**. El orquestador integra, corre `flutter analyze`/`flutter test`/`npm test` y hace un solo commit por tarea.
- Un agente no invade el ámbito de otro: si una tarea cruza repos, se divide.
- Permisos: los subagentes no pueden delegar (`task: deny`); `backend` y `frontend` solo editan su repo; `design` solo `docs/design/`.

#### Memoria persistente (Engram)

El proyecto está vinculado a Engram como `saborpolitecnico-app` (por el remoto de git). Los agentes usan su memoria para no repetir decisiones entre sesiones:

- **Antes de trabajar**: `mem_search`/`mem_context` sobre el tema; si ya hay una decisión o causa raíz registrada, respetarla.
- **Al terminar trabajo verificado**: `mem_save` de lo durable (decisiones, causas raíz, restricciones, pendientes) con `title`, `type`, `topic_key` y el formato **What / Why / Where / Learned**. Si el tema ya existe, `mem_update` en su lugar; no duplicar.
- **Al cerrar una sesión o handoff**: `mem_session_summary` (Goal / Instructions / Discoveries / Accomplished / Next Steps / Relevant Files).
- Nunca guardar secretos, tokens, contraseñas ni datos personales. Usar rutas relativas al repo, no absolutas.
- La memoria no sustituye a `AGENTS.md`/`DERCAS.md`: es contexto de trabajo, no la especificación del producto.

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

- Sin sesión: `/login`, `/registro`, `/recuperar-contrasenia` (`AppRoutes.public`).
- Con sesión: barra inferior (`app/shell/main_shell.dart`, `StatefulShellRoute`) con `/menu`, `/carrito`, `/pedidos`, `/perfil`. Cada pestaña conserva su estado.
- Con o sin sesión: `/legal/terminos` y `/legal/privacidad` (`AppRoutes.isOpen`).
- **Sucursales** (feature `branches`, RF-37): `BranchViewModel` se crea en el shell (`GET sucursales`, público). Al entrar elige la última sucursal usada en el teléfono (`flutter_secure_storage`, clave `sucursal_elegida`) o, si hay una sola, esa; si no, la pestaña Menú muestra la lista (`BranchesView`). El título del menú (`BranchTitle`) abre `/menu/sucursales` para cambiarla. El menú pide `productos` y `categorias` con `?sucursal_id` (`MenuViewModel.showBranch`). Una sucursal cerrada muestra un aviso (se ve el menú, el servidor rechaza el pedido). **Un carrito es de una sola sucursal** (`Cart.sucursalId`, RF-39): al cambiar con productos de otra se pide confirmar y se vacía; si el carrito guardado es de otra sucursal, el menú pasa a esa (`_followCart` en `app/router`). Mis pedidos y Mis pagos muestran «Restaurante · Sucursal» (`OrderPlace`).
- **Carrito** (feature `cart`): `CartViewModel` se crea en el builder del `StatefulShellRoute` (vive mientras hay sesión) y la pestaña muestra el contador. **Se guarda en el servidor** (`GET/PUT carrito`): `load()` lo recupera al entrar (con precio y stock vigentes; lo no disponible se descarta) y cada cambio se guarda 500 ms después (`saveDelay`), reintentando si falla. Si la carga falló, antes de guardar lo vuelve a leer y combina (`Cart.mergedWith`) para no borrar lo guardado. Al enviar el pedido espera el guardado en curso; el servidor vacía el carrito al crear el pedido. El menú no importa el carrito: `MenuView(productAction:)` recibe el botón y `app/router` lo arma con `AddToCartButton` y `_toCartProduct` (único lugar que conoce ambos features). Tope por producto: el stock y 50 unidades (RN-06); el total definitivo lo calcula el servidor.
- **Mis pedidos** (feature `orders`): `OrdersViewModel` también se crea en el shell; el detalle (`/pedidos/:id`) usa los mismos datos de `GET /pedidos/mios`. Se actualiza cada 3 s solo mientras haya pedidos en curso y la app esté en primer plano (`OrdersAutoRefresh`); al enviar un pedido desde el carrito, el shell recarga la lista.
- **Pago con tarjeta** (RF-22, Payphone en ambiente de **pruebas**): el detalle del pedido muestra "Pagar con tarjeta" desde que se hace el pedido (si no está cancelado ni pagado). `POST pagos/payphone/preparar` devuelve la página de Payphone, que se abre en una pestaña del navegador dentro de la app (`url_launcher`, `LaunchMode.inAppBrowserView`: Custom Tabs / SFSafariViewController). **Nunca en un webview** (Payphone lo prohíbe: la app podría leer la tarjeta). El backend confirma con Payphone y registra el pago; la página de retorno vuelve con `saborpolitecnico://app/pedidos/<id>/pago` (intent-filter en Android con `launchMode="singleTask"`, `CFBundleURLTypes` en iOS). `PaymentReturnListener` cierra la pestaña y recarga Mis pedidos. **Resultado del pago** (`/pedidos/:id/pago`, `PaymentResultView`): monto, referencia (`Payphone <transacción>`), estado, método y fecha, leídos de `GET /pedidos/mios` (la app nunca decide el estado). Se abre por el enlace de retorno o, en Android, al cerrar la pestaña y volver a la app (`OrdersViewModel.awaitPaymentReturn` / `takeAwaitedPayment`); también tocando el pago en el detalle del pedido. El backend devuelve la URL de su página intermedia `/pagos/payphone/ir`, porque Payphone responde "No autorizado" si el pago no llega con el `Referer` del *Dominio web* registrado. La app nunca marca un pago como aprobado.
- **Mis pagos** (feature `orders`, `/perfil/pagos`): se abre desde Perfil; `PaymentsViewModel` con `GET /pagos/mios` (pagos registrados del cliente, sin los intentos con tarjeta fallidos), total aprobado del mes arriba y, al tocar un pago, el detalle del pedido.
- **Perfil** (feature `profile`, RF-06): `ProfileViewModel` también se crea en el shell (`GET /perfil`). Foto de perfil opcional: se elige con `image_picker` (cámara o galería) reducida a JPEG de 512 px y se envía en base64 a `PUT /perfil/foto` (máx. 600 KB en el backend); se quita con `DELETE /perfil/foto`. Sin foto se muestran las iniciales. `/perfil/editar` cambia nombres, apellidos, teléfono y tipo de cliente (la identificación y el correo no). `/perfil/contrasenia` pide el código a `auth/forgot-password` y cambia la contraseña con `PUT /perfil {contrasenia, otp}`. `TipoCliente` vive en `core/domain/` (lo usan `auth` y `profile`); su nombre traducido sale de `context.l10n.clientType(tipo)`.
- iOS: `NSCameraUsageDescription` y `NSPhotoLibraryUsageDescription` en `Info.plist` (sin ellos la App Store rechaza la app y la cámara se cierra). Android no necesita permisos (usa el selector del sistema).
- Validaciones de formularios en `core/utils/validators.dart` (las usan use cases y vistas; misma política de contraseñas que el backend).
- **Pantallas adaptables** (teléfonos de 320 dp, horizontal, tabletas y letra hasta ×2): el `padding` de cada lista o formulario va con `context.centered(...)` (`shared/widgets/responsive.dart`; listas hasta `ContentWidth.list` = 720 dp, formularios `ContentWidth.form` = 560 dp), así en tableta el contenido se centra y la lista se sigue desplazando desde cualquier punto. Nada de anchos fijos para texto: en filas con textos de largo variable usar `Expanded`/`Flexible` o `Wrap(alignment: WrapAlignment.spaceBetween)` (baja de línea si no cabe), nunca `Row` + `Spacer` con dos textos. Una pantalla nueva se agrega a `test/app/responsive_layout_test.dart`, que la dibuja en 5 tamaños y 2 tamaños de letra con la fuente Roboto real y falla ante cualquier desborde.
- Widgets comunes en `shared/widgets/`: `ErrorBanner`, `InfoBanner`, `PasswordField`, `BusyButton`, `LoadingView`, `MessageView`, `ProductImage`. Importes con `formatMoney` (`core/utils/money.dart`).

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
- **URL base (por ahora, backend local):** `ApiConstants.baseUrl` apunta a `logrod_backend` corriendo en el PC (`npm run dev`, puerto 3000): `10.0.2.2` en emulador Android y `localhost` en simulador iOS. En un celular físico: `flutter run --dart-define=API_BASE_URL=http://<IP-del-PC>:3000/api/v1`. Cuando el backend se publique, se compila con `--dart-define=API_BASE_URL=<url https>/api/v1`.
- **HTTP local:** Android permite `http://` solo en debug/profile (`android/app/src/{debug,profile}/AndroidManifest.xml`); iOS tiene `NSAllowsLocalNetworking`. Release exige HTTPS.
- **Datos de la API:** los importes (`precio`, `valor_total`, `subtotal`, `valor`) llegan como número y los textos tal cual, sin HTML escapado (los `Text` de Flutter no interpretan HTML). Las contraseñas deben cumplir: 8+ caracteres, una mayúscula, un número y un carácter especial (validarlas también en el formulario).
- **Errores:** el repositorio captura `AppException` y devuelve `Failed(e.toFailure())`; en éxito devuelve `Success(valor)` (`core/utils/result.dart`).
- **Sesión:** `SessionCubit` (`unknown` / `authenticated` / `unauthenticated` / `expired`). `start(token)` tras el login, `end()` al cerrar sesión. Un 401 en una ruta protegida llama a `end()` automáticamente (RF-04).
- **Ingreso con huella o rostro** (`local_auth`): se activa en Perfil (interruptor `BiometricSettingTile`, del feature `auth`, que el router pasa a `ProfileView(biometricTile:)`). Al activarlo se pide la huella y `POST auth/biometrico/activar` entrega una credencial del dispositivo que se guarda cifrada (`BiometricCredentialStorage`, sobrevive al cierre de sesión). En el login aparece "Ingresar con huella o rostro": primero verifica el teléfono (`BiometricAuthenticator`, interfaz en `core/security/`) y luego `POST auth/biometrico` devuelve la sesión y una credencial nueva. **Nunca se guarda la contraseña** y la huella no sale del teléfono. Si el servidor la rechaza (revocada al cambiar la contraseña, 30 días sin uso), se borra y se pide la contraseña. Android: `MainActivity` es `FlutterFragmentActivity` y el manifiesto pide `USE_BIOMETRIC`; iOS: `NSFaceIDUsageDescription`.
- **Vencimiento de la sesión del cliente:** el backend emite el JWT por **20 minutos fijos desde el login** (`JWT_EXPIRES_CLIENTE`; el personal, 8 h), sin renovación. La app lee el `exp` del token (`core/session/jwt_expiry.dart`) y cierra la sesión al llegar; además la cierra tras **5 minutos sin tocar la pantalla** (`SessionCubit.inactivityTimeout`), también si estuvo en segundo plano o cerrada (guarda el último uso en `TokenStorage`). `app/session_activity.dart` avisa cada toque y los cambios de primer/segundo plano. Al vencer, el estado es `expired` y el login muestra "Tu sesión expiró". En los tests de widgets, cerrar el `SessionCubit` al final (tiene temporizadores).
- **Navegación:** `redirectFor` en `app/router/app_router.dart` manda al splash, al login o al menú según la sesión. Las rutas sin sesión se agregan a `AppRoutes.public`.
- **ViewModels:** son `Cubit<XState>` llamados `XViewModel`, con su estado en `x_state.dart` (inmutable, con `Equatable` incluyendo **todos** los campos). Las Views los leen con `BlocBuilder`/`BlocListener`.

## Colores de marca y tema

Tomados originalmente de las variables `:root` de `logrod_frontend/src/styles.css` (web descontinuada). Son los colores de la marca: el módulo de administración debe usar los mismos.

- Definidos en `lib/app/theme/app_colors.dart` (`AppColors`) y aplicados en `lib/app/theme/app_theme.dart` (`AppTheme.light`).
- **No usar colores hardcodeados** (`Color(0x...)`, `Colors.blue`) ni `AppColors` en vistas o widgets: usar `context.colors` (`AppPalette`, `app/theme/app_palette.dart`), que cambia entre claro y oscuro, o `Theme.of(context).colorScheme`.
- Si cambia un color de marca, actualizar `app_colors.dart`, esta tabla y el módulo de administración.

| Token | Hex | Uso | `AppColors` |
|---|---|---|---|
| `--accent` | `#1A365D` | Color principal de marca (botones, enlaces, foco) | `accent` |
| `--accent-hover` | `#0F233F` | Acento presionado | `accentHover` |
| `--accent-light` | `#4A6FA5` | Acento secundario | `accentLight` |
| `--accent-muted` | `#1A365D` al 8% | Fondos suaves de acento | `accentMuted` |
| `--bg-primary` | `#F9F9FF` | Fondo de pantallas (Scaffold) | `bgPrimary` |
| `--bg-secondary` | `#FFFFFF` | Tarjetas, AppBar, inputs | `bgSecondary` |
| `--bg-tertiary` | `#EDF2F7` | Fondos alternos, botón secundario | `bgTertiary` |
| `--text-primary` | `#111C2C` | Texto principal | `textPrimary` |
| `--text-secondary` | `#4A5568` | Texto secundario | `textSecondary` |
| `--text-muted` | `#718096` | Placeholders, texto tenue | `textMuted` |
| `--border-color` | `#E2E8F0` | Bordes y divisores | `border` |
| `--success` | `#10B981` | Éxito | `success` |
| `--warning` | `#F6AD55` | Advertencia | `warning` |
| `--danger` | `#EF4444` | Error / eliminar | `danger` |
| `--info` | `#3182CE` | Información | `info` |
| — | `#CBD5E1` / `#64748B` | Botón deshabilitado (fondo / texto) | `disabledBg` / `disabledText` |

Los estados (`success`, `warning`, `danger`, `info`) tienen variante `...Muted` al 10% de opacidad para fondos.

- **Tipografía:** Inter (paquete `google_fonts`).
- **Radios de borde** (`AppRadius`): `sm` 8, `md` 12, `lg` 16.
- **Tema claro y oscuro según el sistema** (`themeMode: ThemeMode.system`). La paleta oscura (`AppColorsDark`) es propia de la app, porque la marca no define tema oscuro: fondos azul noche y el azul de marca aclarado (`#8FB3E6`) para que contraste.
- El logo es un JPG con fondo blanco: en el splash y en el login va sobre fondo blanco (`colors.logoBackground`) también en oscuro.

## Assets

```
assets/
├── logo/    # Logo oficial de la app (SP_logo.jpg)
├── icons/   # Íconos propios (SVG/PNG)
└── images/  # Imágenes, ilustraciones, placeholders
```

### Logo del aplicativo

- **Logo oficial:** `assets/logo/SP_logo.jpg` (JPG, 2752×1536, fondo blanco). Es el logo de la app móvil y debe usarse en splash, login y cabeceras.
- Composición: birrete con libro abierto, tenedor y cuchara, vapor naranja y el texto "Sabor Politécnico" a la derecha.
- Sus colores coinciden con la paleta: azul oscuro `accent` (#1A365D), azul claro `accentLight` (#4A6FA5) y naranja `warning` (#F6AD55).
- Es horizontal: para el ícono del launcher (Android/iOS) hace falta una versión cuadrada solo con el símbolo, de 1024×1024 (pendiente: `logo_icon.png`).

- Ya registradas en `pubspec.yaml`; un archivo nuevo dentro de estas carpetas no requiere cambios en `pubspec.yaml`.
- Nombres en `snake_case` (ej. `logo_icon.png`, `ic_cart.svg`, `empty_orders.png`).
- Referenciar las rutas desde constantes en `lib/core/constants/app_assets.dart`, no con strings sueltos en las vistas.

### Imágenes de productos

- Van **dentro de la app**, no en un servidor: `assets/images/productos/<imagen_codigo>.webp` (carpeta ya registrada en `pubspec.yaml`).
- El backend no envía URLs: cada producto trae `imagen_codigo` (minúsculas, números y `_`, máx. 60), p. ej. `bandeja_paisa`. Puede ser `null`.
- La ruta se arma con `AppAssets.producto(imagenCodigo)`, que devuelve `null` si no hay código o es inválido. Mostrar con `Image.asset(..., errorBuilder: ...)` y un placeholder si falta el archivo.
- Formato **WebP**, cuadrado (recomendado 600×600) y liviano (< 100 KB). El nombre del archivo debe ser exactamente el `imagen_codigo`.
- Un producto nuevo con imagen nueva requiere publicar una versión nueva de la app.
- Las 22 fotos actuales son de Wikimedia Commons con licencia libre. **Cada foto lleva su crédito** en `lib/core/constants/image_credits.dart` (se muestra en Perfil → Licencias y créditos) y en `CREDITOS_IMAGENES.md`; un test exige que coincidan con los archivos. Al cambiar una foto, actualizar ambos.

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

@DERCAS.md
@CLAUDE.md
 
 Se contempla realizar un apartado en el backend con los colores de la plataforma para constatar los termino sy condiciones del servicio o uso de la plataforma, adicional las politicas de proteccion de datos



