@AGENTS.md
@../SaborHub/DERCAS.md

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
- [x] **Orquestación de agentes** (17-11-2026) — cuatro agentes de opencode (`orchestrator` primary; `design`, `backend` y `frontend` subagentes sin `task` ni commits, permisos de edición por repo) con sus skills (`permission.skill`). **Viven en la carpeta raíz `ProyectosP/SaborHub/`** (sin git), que agrupa `backend/` (repo `SaborHub_backend`, antes `logrod_backend`), `admin/` y `movil/` (este repo), con `.agents/skills/`, `opencode.json` y `.engram/config.json` (proyecto `saborpolitecnico-app`). Ver `../AGENTS.md`.
- [x] **Tema y colores de marca** — tomados de `logrod_frontend/src/styles.css` (web hoy descontinuada):
  - `lib/app/theme/app_colors.dart` (`AppColors`)
  - `lib/app/theme/app_theme.dart` (`AppTheme.light`, `AppRadius`), fuente Inter con `google_fonts`
  - Aplicado en `lib/main.dart`.
- [x] **Verificación** — `flutter analyze` sin errores, `flutter test` en verde.
- [x] **Logo oficial** — `assets/logo/SP_logo.jpg`, documentado en AGENTS.md (Assets) y DERCAS.md (2.7 Identidad visual).
- [x] **Identificador de la app** — `com.saborpolitecnico.app` en Android e iOS (Google Play Console); nombre visible "SaborHub". Build debug de Android verificado.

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
  - Backend (`logrod_backend`, commit `d5922f8`): `Cliente` y `Empleado` ya no exponen `contrasenia` ni el OTP (`reset_password_token`) en ninguna respuesta.
  - 46 tests en verde.
- [x] **Desarrollo 100 % local** — la app apunta a `logrod_backend` en el PC (`10.0.2.2:3000` en emulador Android, `localhost:3000` en iOS; celular físico con `--dart-define=API_BASE_URL`). HTTP permitido solo en debug/profile; permiso `INTERNET` agregado al manifiesto principal.
  - Backend con PostgreSQL local en podman (`compose.yaml`, commit `7fe23bc`) + migración que faltaba para el OTP. Login verificado de punta a punta con `cliente@logrod.com` / `cliente123`.
- [x] **Backend: análisis completo y bloque 1 de seguridad** (`logrod_backend` commit `a49e36e`):
  - Corregido: escalada de privilegios por `cargo`, acceso a perfiles/pedidos/pagos ajenos, cliente que aprobaba su pago, OTP (HMAC, 5 intentos, `crypto`), límite de peticiones en `/auth`, `JWT_SECRET` obligatorio.
  - 28 tests con Vitest + Supertest (`npm test`, base `logrod_test`). Hallazgos pendientes: DERCAS sección 11, puntos 13–18.
- [x] **Backend bloque 2: pedidos y stock** (`logrod_backend` commit `8534aeb`, aplicado en Supabase y local):
  - Stock con bloqueo de fila (sin sobreventa), líneas del mismo producto agrupadas, cantidades enteras y máximo 50 por producto.
  - `cliente_id` del token, fecha y hora del servidor (America/Guayaquil); el cliente no asigna empleados.
  - `GET /pedidos/mios` (detalles con `imagen_codigo` y pago). El cliente no puede cancelar un pedido una vez hecho (`logrod_backend` commit `c25bf19`); solo el personal cancela.
  - Cancelar: stock devuelto una sola vez y pago aprobado → `reembolsado` (no suma ingresos). Índices en claves foráneas.
  - 60 tests en el backend. DERCAS sección 11, puntos 1, 2, 4, 13, 14 y 15 resueltos; nueva RN-19.
- [x] **Releases automáticos** (app y `logrod_backend` commit `40b9797`): al fusionar `develop` → `main`, el CI corre tests y crea la etiqueta `vX.Y.Z` y el GitHub Release (labels `release:minor`/`release:major`/`release:skip`). Ver AGENTS.md → Versiones y releases.
- [x] **Backend bloque 3: calidad** (`logrod_backend` commits `5b08d15` y `0051553`, aplicado en Supabase y local):
  - Errores: JSON mal formado y datos inválidos → 400; en producción los 500 no exponen mensajes internos.
  - Textos guardados sin HTML escapado (migración que restauró los existentes); los importes llegan como número.
  - Política de contraseñas en registro, alta de empleados y cambio de contraseña; rol vigente leído de la base en cada petición.
  - `forgot-password` no revela cuentas aunque falle el correo; CORS por lista de dominios; correo del OTP con colores de marca.
  - 79 tests en el backend. DERCAS sección 11, puntos 7, 16, 17, 18 y 20 resueltos.
- [x] **Backend en GitHub** (`logrod_backend` commit `ffcff56`): `develop` subido e integrado con la suite de tests de un compañero (con mocks); 148 tests en verde. `forgot-password` sigue con respuesta genérica (RNF-06). `origin` de ambos repos por SSH.
- [x] **Primer release del backend** — `v1.0.0` creado por el CI al fusionar el PR #15 (`develop` → `main`, commit `23d95e7`). Antes se integró `main` en `develop` (commit `e5a0c6b`): el admin cambia contraseñas ajenas sin OTP y `GET /pedidos` admite `?cliente_id`; 156 tests.
- [x] **Registro, recuperación y pantallas principales** (app; `logrod_backend` commit `34e2ffc`):
  - Backend: `GET /legal`, `/legal/terminos`, `/legal/privacidad` (JSON versionado) y el registro exige aceptarlos (`legal_version`, `legal_aceptado_en`; migración aplicada en Supabase y local). El personal crea clientes sin aceptar por ellos. 169 tests.
  - App: registro (RF-01) con casilla de términos y login automático; recuperar contraseña con OTP (RF-05); feature `legal`; barra inferior (Menú, Carrito, Mis pedidos, Perfil); menú funcional (RF-12) con filtro por categoría, precio, stock y placeholder de imagen. Carrito y Mis pedidos con estado vacío; Perfil con textos legales y cerrar sesión. 104 tests.
- [x] **Privacidad para las tiendas** (app; `logrod_backend` commit `0fde016`):
  - Eliminar cuenta desde Perfil → Privacidad y datos, con contraseña: el backend anonimiza los datos personales, marca `eliminado_en`, conserva pedidos y pagos anónimos, corta la sesión y no lo permite con pedidos en curso.
  - Descargar mis datos (JSON con `share_plus`): `GET /privacidad/mis-datos` (acceso y portabilidad, LOPDP).
  - Páginas públicas HTML con colores de marca: `/legal/privacidad`, `/legal/terminos`, `/legal/eliminar-cuenta` (URLs para las fichas de Google Play y App Store). Migración aplicada en Supabase y local. 181 tests backend, 112 app.
- [x] **Tema e idiomas según el sistema** (app):
  - Tema claro u oscuro (`AppPalette` con paleta oscura propia; las vistas usan `context.colors`). El logo va sobre blanco en ambos.
  - Español (por defecto) e inglés con ARB (`lib/l10n/`); `domain` y `data` devuelven `MessageCode` y la vista los traduce. Backend y textos legales siguen en español (en inglés se avisa). 120 tests.
- [x] **Carrito y crear pedido (RF-13/14)** (app): "Agregar" y − / + en cada producto del menú, contador en la pestaña, carrito con subtotales, total, modalidad (para retirar / consumir aquí) y `POST /pedidos`. Tope: stock y 50 unidades. Al enviarlo se vacía y lleva a Mis pedidos; los errores del servidor (p. ej. stock insuficiente) se muestran y el carrito se conserva. 131 tests.
- [x] **Mis pedidos (RF-26 a 28)** (app): lista con `GET /pedidos/mios` (en curso arriba, luego anteriores), estado con color, detalle con el avance (solicitado → entregado), productos, total y pago, y aviso si el restaurante lo canceló. Se actualiza cada 3 s mientras haya pedidos en curso y la app esté abierta; se detiene en segundo plano. 141 tests.
- [x] **Perfil (RF-06) y foto de perfil** (app; `logrod_backend` commit `b66d9e6`):
  - Backend: `GET/PUT /perfil` (cliente de la sesión, mismas reglas que `/clientes/:id`) y `GET/PUT/DELETE /perfil/foto` (JPEG/PNG/WebP en base64, máx. 600 KB, tipo por los bytes; tabla `FotosPerfil` con RLS, migración aplicada en Supabase y local). La foto entra en "Mis datos", se borra al eliminar la cuenta y aparece en la política de privacidad. 191 tests.
  - App: cabecera con foto o iniciales, nombre, correo y tipo; cambiar foto (cámara/galería, 512 px) o quitarla; editar nombres, apellidos, teléfono y tipo; cambiar contraseña con el código del correo. `TipoCliente` movido a `core/domain/`. 157 tests.
- [x] **Pago con tarjeta por Payphone (RF-22, ambiente de pruebas)** (app; `logrod_backend` commit `a7b007a`):
  - Backend: `POST /pagos/payphone/preparar` y página pública `GET /pagos/payphone/retorno` que confirma con Payphone, valida el monto y registra el pago (`aprobado`, o `reembolsado` si el pedido se canceló). Tabla `TransaccionesPayphone` con RLS (migración aplicada en Supabase y local). Se paga desde que el pedido está solicitado (RN-10 ajustada). Términos y política mencionan a Payphone. 204 tests.
  - App: botón "Pagar con tarjeta" en el detalle del pedido; pestaña del navegador dentro de la app (no webview) y vuelta con `saborpolitecnico://app/pedidos/<id>`. 164 tests.
- [x] **Imágenes de producto locales** (`logrod_backend` commit `65555da`): la API envía `imagen_codigo` en vez de `imagen_url`; se retiró la subida a Supabase Storage. En la app: `assets/images/productos/` y `AppAssets.producto()`. 10 tests nuevos en el backend (38 en total).
- [x] **Base de datos en Supabase** (proyecto `sxtfbzqdvyaqosishofp`; Supabase solo guarda los datos, el backend corre en Railway): `DATABASE_URL` del `.env` del backend apunta ahí (la URL local quedó comentada). Base vacía migrada.
  - Seed cargado (4 categorías, 22 productos, 10 usuarios de prueba).
  - RLS activado y permisos de `anon`/`authenticated` revocados (`logrod_backend` commits `c817712` y `0f7485a`): la API REST de Supabase ya no expone los datos. Base con 16 migraciones.
- [x] **Backend desplegado en Railway** (proyecto `resstaurant`, servicio `logrod_backend`, `logrod_backend` commit `c42899f`): `https://restaurantespambackend-production.up.railway.app`, rama `develop` (cada push redepliega), base de Supabase `sxtfbzqdvyaqosishofp`, `NODE_ENV=production`, `JWT_SECRET` propio, `CORS_ORIGIN` de la web vieja (cambiar al del módulo de administración). Plan **Free** con **Serverless** (se apaga sin uso; la primera petición tarda unos segundos). Verificado: health, productos, login, `/legal/*` y retorno de Payphone. Variables de Payphone aún sin cargar. En el proyecto solo queda este servicio: se borraron `logrod_frontend` (el código sigue en GitHub) y una base Postgres de Railway vacía (respaldo en `ProyectosP/respaldos/`).

- [x] **Payphone conectado y "Mis pagos"** (app; `logrod_backend` commits `fa21ed3`, `0abede3`, `82a51d8`):
  - `PAYPHONE_TOKEN` y `PAYPHONE_RESPONSE_URL` en `.env` y Railway; `PAYPHONE_STORE_ID` opcional (Payphone usa la tienda del token). App "Restaurante SP" (Web, Prueba) con un probador.
  - Payphone rechazaba ("No autorizado") el pago abierto sin `Referer`: el backend ahora devuelve su página `GET /pagos/payphone/ir`, que redirige al formulario desde el dominio registrado (solo a `*.payphonetodoesposible.com`). Verificado en el emulador: abre el formulario.
  - `GET /pagos/mios` (210 tests backend). App: Perfil → Mis pagos con total aprobado del mes, estado, método y referencia; tocar un pago abre el pedido. 173 tests.
  - **Resultado del pago en la app** (`logrod_backend` commit `78b65ed`): al volver de Payphone se abre `/pedidos/:id/pago` con monto, referencia, estado, método y fecha (también al cerrar la pestaña en Android, y desde el pago en el detalle del pedido). `GET /pedidos/mios` incluye `numero_referencia`. 211 tests backend, 181 app.
  - **Probado de punta a punta (16-11-2026)** en el emulador contra Railway: pedido 1 de $35.80 pagado con tarjeta; `TransaccionesPayphone` quedó `aprobada` con código de autorización y `Pagos` con un pago `aprobado` por el mismo monto. Un intento previo abandonado quedó `iniciada` (no genera pago).

- [x] **Fotos de los 22 productos** (app): de Wikimedia Commons con licencia libre (CC0, dominio público, CC BY, CC BY-SA), recortadas a 600×600 en WebP (14–95 KB, 1 MB en total) en `assets/images/productos/`. Créditos en `CREDITOS_IMAGENES.md` y en la app (Perfil → Licencias y créditos, `LicenseRegistry`). 175 tests.

- [x] **Sesión con vencimiento** (app; `logrod_backend` commit `cf564b6`): el JWT del cliente dura 20 minutos fijos desde el login (personal 8 h; `JWT_EXPIRES_CLIENTE`/`JWT_EXPIRES_PERSONAL`). La app cierra la sesión al vencer y tras 5 minutos sin tocar la pantalla (también en segundo plano o con la app cerrada) y el login avisa "Tu sesión expiró". 213 tests backend, 190 app.
- [x] **Ingreso con huella o rostro** (app; `logrod_backend` commit `40df1ca`, migración aplicada en Supabase): se activa en Perfil; el login muestra "Ingresar con huella o rostro". El backend entrega una credencial por dispositivo (solo guarda su SHA-256), la cambia en cada ingreso, vence a los 30 días sin uso y se revoca al cambiar la contraseña o eliminar la cuenta (máx. 5 dispositivos). Política de privacidad actualizada (`VERSION_LEGAL` 2026-11-16) y "Mis datos" lista los dispositivos. 223 tests backend, 206 app. Falta probarlo en un teléfono o emulador con huella registrada.
- [x] **Textos legales redactados con base en la ley** (`logrod_backend` commit `df03a23`, `VERSION_LEGAL` 2026-11-16.3): términos (15 secciones) y política de datos (13) citando la LOPDP (arts. 4, 7–10, 12–20, 24, 26, 34, 37, 39, 43, 46, 55–57), la Ley Orgánica de Defensa del Consumidor (arts. 4, 9, 41–43, 45) y la Ley de Comercio Electrónico (arts. 2, 45–49). Incluye bases legales por finalidad, encargados (Railway, Supabase, Brevo, Payphone), transferencia internacional, plazos de conservación, derechos con plazo de 15 días, vulneraciones (5 y 3 días) y menores. Siguen como borrador: faltan los datos del responsable y la revisión de un abogado.
- [x] **Carrito en la nube** (app; `logrod_backend` commit `2382caf`, migración aplicada en Supabase): tabla `CarritoItems`, `GET/PUT /carrito` (reemplaza el carrito completo, 1–50 por producto), se vacía al crear el pedido el cliente (no si lo crea el personal), aparece en "Mis datos" y se borra al eliminar la cuenta; política de datos actualizada (`VERSION_LEGAL` 2026-11-16.4). App: recupera el carrito al entrar y guarda cada cambio a los 500 ms, con reintento y combinación si no pudo leerlo. 239 tests backend, 214 app.
- [x] **DERCAS suficiente para reconstruir el sistema** (app; `logrod_backend` commit `b8c5b02`): contrato OpenAPI 3.1 de toda la API en `src/docs/openapi.js`, servido en `GET /api/v1/openapi.json`, con un test que falla si una ruta no está documentada (244 tests backend). DERCAS sección 13 nueva (convenciones de la API, esquema completo de la base, algoritmos, app y configuración nativa, variables de entorno, despliegue, semilla y verificación); corregidas 7.1, 7.3, 8.2 y 9.3; la aprobación pasa a la sección 14.
- [x] **Pantallas adaptables a cualquier dispositivo** (app): prueba automática que dibuja las 13 pantallas en 5 tamaños (teléfono de 320 dp, 360 dp, horizontal, tableta vertical y horizontal) y con letra normal y ×2, con Roboto real; falla ante cualquier desborde. Corregidos los desbordes con letra grande (tipo de cliente del registro, precio y stock del menú, cabecera y número de pedido en Mis pedidos, total del carrito) y el carrito en horizontal (el resumen se desplaza con los productos si la pantalla mide menos de 520 dp). En tabletas el contenido se centra (listas 720 dp, formularios 560 dp; `context.centered`). 228 tests.
- [x] **Backend en capas: pedidos y pagos** (`logrod_backend` commit `bc3fe07`, etapa 1 de la plataforma, sin cambios en la API): controladores solo HTTP; servicios con las reglas y transacciones (`pedidoService`, `pagoService`, `pagoTarjetaService`; reglas puras en `reglasPedido.js`); repositorios únicos que usan Sequelize (`src/repositories/`); contrato `PasarelaPago` con Payphone como implementación; `src/dependencias.js` une todo; `ErrorNegocio` lo responde el `errorHandler`. Tests unitarios con pasarela falsa y repositorios en memoria. README "Principios SOLID" y DERCAS 7.1 y RNF-16 actualizados.
  - **Productos y categorías** (`logrod_backend` commit `72e68a3`): `productoService` y `categoriaService` con `categoriaRepository`; los repositorios lanzan `RegistroDuplicado` en vez del error de Sequelize (servicios sin Sequelize). 263 tests backend.
  - **Clientes, empleados, perfil y privacidad** (`logrod_backend` commit `09303fe`): `clienteService`, `empleadoService`, `perfilService` y `privacidadService`; reglas comunes de cuentas en `services/cuentas.js` (política, OTP, dueño del perfil); bcrypt y OTP inyectados. El perfil ya no llama a otro controlador. 268 tests backend.
  - **Login, recuperación, sesión, biométrico y carrito** (`logrod_backend` commit `af7f9c2`): `authService`, `sesionService`, `biometricoService`, `carritoService` y `otpService` (fábricas con dependencias inyectadas). Ningún controlador, servicio ni middleware usa Sequelize. Los tests de rutas simulan `crearSesionService`. 275 tests backend.
- [x] **Restaurantes y sucursales, etapa 2** (`logrod_backend` commit `f9b79dc`, migración aplicada en Supabase y local): tablas `Restaurantes` y `Sucursales` (RLS); `sucursal_id` obligatorio en categorías, productos y pedidos; `restaurante_id`/`sucursal_id` en empleados; los datos actuales pasaron a «Sabor Politécnico / Principal» (4 categorías, 22 productos, 9 empleados). Nombre de categoría y código de producto únicos por sucursal. La sesión trae `restaurante_id` y `sucursal_id` vigentes (de la base, RN-21): el catálogo se crea en la sucursal de quien lo crea, el empleado nuevo en la del admin, y el pedido toma la de sus productos sin mezclar sucursales (RN-20, CA-34). La app no cambia. DERCAS 7.2, 12 y 13.3 actualizados. 281 tests backend.
- [x] **Restaurantes y sucursales, etapa 3** (`logrod_backend` commit `2e90615`, sin migración): alcance del personal (RN-21) aplicado en un solo lugar (`repositories/alcance.js`): cada empleado ve y modifica solo pedidos, pagos, productos, categorías, empleados y estadísticas de su sucursal; cargos nuevos `admin_restaurante` (todas las sucursales de su restaurante) y `superadmin` (plataforma), ambos con rol admin. Fuera del alcance: 404. Nadie asigna un cargo de más alcance (RN-24). Sucursal inactiva o restaurante suspendido no reciben pedidos (RN-22). Menú filtrable con `?sucursal_id`. Tests de aislamiento CA-32/CA-33. 292 tests backend.
- [x] **Gestión de restaurantes y sucursales** (`logrod_backend` commit `3d46b42`, sin migración): `/restaurantes` (crear y suspender solo superadmin; su admin_restaurante edita los datos) y `/sucursales` (admin_restaurante crea y edita las suyas; el admin de sucursal solo teléfono y horario). `GET /sucursales` público para la app (RF-37): activas de restaurantes activos, sin datos de pago, con `abierta` según el horario (`{"lunes": [["07:00","16:00"]]}`, hora local; `null` = sin restricción). Fuera de horario no se reciben pedidos (RN-22). Corregido un fallo de la etapa 3: `{ id, ...filtro }` dejaba que el filtro reemplazara el id (un cajero podía registrar pedidos con productos de otra sucursal); ahora `porId`. 299 tests backend.
- [x] **App con varias sucursales, etapa 5** (app; `logrod_backend` commit `085dd75`): feature `branches` con la lista de restaurantes y sucursales (`GET /sucursales`): con una sola la elige sola, si no recuerda la última o pide elegir; el título del menú permite cambiarla. Menú filtrado por `?sucursal_id` y aviso si la sucursal está cerrada. Carrito de una sola sucursal: al cambiar con productos de otra se confirma y se vacía; el backend rechaza un carrito mezclado. Mis pedidos y Mis pagos muestran restaurante y sucursal. Pantalla nueva en la prueba de tamaños (14). 300 tests backend, 242 app.
## Pendiente

- [ ] **Módulo de administración web** (`SaborpolitecnicoAdmin`, repo vacío; reemplaza a `logrod_frontend`, descontinuado el 16-11-2026): elegir tecnología y hosting y construir las pantallas de DERCAS 8.1 (pedidos, cocina y caja, catálogo con `imagen_codigo`, usuarios, dashboard, historial, perfil) contra `GET /api/v1/openapi.json`. Solo personal; exigir referencia en pagos con tarjeta o transferencia (RN-14) y mostrar `reembolsado`. Al publicarlo, poner su dominio en `CORS_ORIGIN` de Railway (hoy tiene el de la web vieja).

- [ ] **Plataforma de varios restaurantes** (decidido el 16-11-2026; diseño en DERCAS sección 12): Restaurante → Sucursal, una sola app, menú propio por sucursal, lista de sucursales en la app (recuerda la última), superadmin + admin de restaurante + personal por sucursal. Payphone: por ahora la cuenta actual para todos (StoreId por sucursal opcional); credenciales propias por restaurante más adelante. Etapas:
  1. Backend a capas (controlador → servicio → repositorio): **hecho** (16-11-2026) (README del backend, "Principios SOLID").
  2. Tablas `Restaurantes` y `Sucursales`; `sucursal_id` en categorías, productos y pedidos; restaurante/sucursal en empleados; migración a un restaurante y una sucursal iniciales. **Hecho.**
  3. Filtro por restaurante y sucursal en los repositorios y tests de aislamiento (CA-32 a CA-34); cargos `superadmin` y `admin_restaurante`. **Hecho**, con la gestión de restaurantes y sucursales (RF-35 a RF-37) y el horario en RN-22.
  4. Imágenes de producto al servidor con caché en la app.
  5. App: pantalla de restaurantes y sucursales, carrito por sucursal, restaurante y sucursal en Mis pedidos y Mis pagos. **Hecho.**
  6. Payphone con StoreId por sucursal y credenciales opcionales por restaurante; reportes por sucursal, restaurante y plataforma.
  7. Legal: contrato con cada restaurante, términos y política actualizados; validar con asesor la liquidación mientras se use una sola cuenta Payphone.
  8. Clientes por restaurante (decidido el 17-11-2026; DERCAS 12.1, RF-43 a RF-45, RN-26 a RN-28, CA-39 a CA-42): una cuenta global y una afiliación por restaurante (tabla `ClientesRestaurantes`, consentimiento antes del primer pedido, bloqueo por restaurante). **Backend hecho** (17-11-2026; migración `20261117000002-clientes-restaurantes` aplicada en local, **falta aplicarla en Supabase**; 315 tests). Falta la app (diálogo de afiliación ante el 409 `afiliacion_requerida` con `POST /afiliaciones` y «Mis restaurantes» en el perfil) y el módulo admin (clientes del restaurante, búsqueda exacta, afiliación presencial y bloqueo).

- [ ] Textos legales (`logrod_backend/src/legal/documentos.js`): completar razón social/RUC, dirección, teléfono y correo del responsable, y revisión de un abogado. Al cambiarlos, subir `VERSION_LEGAL`. Decidido (16-11-2026): sin delegado de protección de datos (no es sector público), precios con IVA incluido y DPA de Railway, Supabase y Brevo aceptados (forman parte de sus términos; opcional: firma formal desde el panel de cada uno).
- [ ] Paso a producción en Railway: plan Hobby, desactivar Serverless (siempre encendido), desplegar desde `main` y poner en `CORS_ORIGIN` el dominio del módulo de administración.
- [ ] Railway: `railway.json` (Config as Code) deja de funcionar el 2026-12-01; migrar con `railway config migrate` antes de esa fecha.
- [ ] Al publicar: backend en Supabase/servidor HTTPS y compilar la app con `--dart-define=API_BASE_URL=<url>/api/v1`.
- [ ] Supabase: cambiar las contraseñas por defecto del seed (`admin123`, etc.) y rotar la contraseña de la base.
- [ ] GitHub (app; backend ya funciona): crear las labels `release:minor`, `release:major` y `release:skip`, y poner Settings → Actions → General → Workflow permissions en *Read and write*.
- [ ] Al publicar en las tiendas: poner `<servidor>/legal/privacidad` como URL de la política, `<servidor>/legal/eliminar-cuenta` como enlace de eliminación (Google Play), y llenar "Seguridad de los datos" (Google) y "Privacidad de la app" (Apple).
- [ ] Ícono del launcher (`logo_icon.png` 1024×1024).
- [ ] Actualizar DERCAS 2.6: la app móvil ya no está fuera del alcance.
