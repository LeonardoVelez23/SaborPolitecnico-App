# Revisión UX/UI y Accesibilidad — App móvil SaborHub (Cliente y Personal M9)

- **Fecha:** 2026-11-24
- **Ámbito:** App móvil Flutter (`SaborPolitecnico App/`, Android e iOS) — flujos de cliente y operación de personal (M9).
- **Ejecutado por:** Agente `ux-ui` (reglas de `.opencode/agent/ux-ui.md` + skills `design-qa`, `apple-hig-expert`, `onboarding-cro`, `flutter-build-responsive-layout`) en paralelo con `flutter_a11y_agent` (WCAG 2.2 AA).
- **Fuentes de verdad verificadas:** `AGENTS.md`, `docs/design/paleta.md`, `DERCAS.md`, `lib/main.dart`, `lib/app/` (theme, router, splash, `MainShell`, `StaffShell`, `SessionActivity`), `lib/shared/widgets/`, `lib/l10n/app_es.arb`, `lib/l10n/app_en.arb`, `ios/Runner/Info.plist`, `test/app/responsive_layout_test.dart` y todas las vistas y ViewModels en `lib/features/{auth,branches,menu,cart,orders,profile,legal,staff}/presentation/`.
- **Restricción cumplida:** Solo diagnóstico y especificación; sin modificaciones al código de producción (implementa `frontend`; los ajustes de tokens se coordinan con `design` en `docs/design/paleta.md`).

---

## 1. Resumen ejecutivo

### Qué está bien construido (conservar)
- **Identidad y arranque coherentes:** Paleta 60/30/10 (`AppPalette` claro/oscuro), logo vectorial adaptable `SaborHubLogo` sin fondo blanco, continuidad splash nativo → `SplashView` → `Hero` al login y respeto base a `MediaQuery.disableAnimationsOf` en `SplashView`, `_fadePage` y `Entrance`.
- **Arquitectura responsive sólida:** `context.centered(...)` (`ContentWidth.list` 720 dp / `ContentWidth.form` 560 dp), suite `responsive_layout_test.dart` en 5 tamaños × 2 escalas tipográficas con Roboto real, `ErrorBanner` e `InfoBanner` con `Semantics(liveRegion: true)` y `_ReadOnly` legible en `EditProfileView`.
- **Seguridad y privacidad bien resueltas:** Payphone en `LaunchMode.inAppBrowserView` (nunca WebView), descarga JSON con `sharePositionOrigin` para iPad, eliminación de cuenta con contraseña y `AutofillGroup` en login y registro.
- **Operación M9 enfocada por rol:** Pestañas diferenciadas por `StaffRole`, reglas puras en `StaffRules`, orden FIFO en cocina y umbrales de espera a los 20 y 40 min.

### Resumen de hallazgos por prioridad

| Prioridad | Cantidad | Criterio |
|---|---:|---|
| **P1** | **13** | Bloquea, rompe flujo, impide leer controles críticos o incumple requisitos legales / WCAG 2.2 AA |
| **P2** | **18** | Fricción notable de usabilidad, consistencia de marca, accesibilidad, plataforma iOS/Android o prevención de errores |
| **P3** | **6** | Pulido de movimiento, microcopy, semántica avanzada e higiene de tokens y pruebas |
| **Total** | **37** | Verificados en código con archivo y líneas exactas |

---

## 2. Hallazgos priorizados por flujo

### A. Arranque, Auth y Onboarding

#### [P1] UX-01 — Acción `"Cambiar"` del `SnackBar` prácticamente invisible en ambos temas (WCAG 1.4.3)

> **Falso positivo (verificado 24-11-2026):** `inversePrimary` no está definido y Flutter usa `onPrimary` (`onAccent`), así que la acción da 13,3:1 en claro y 9:1 en oscuro. Sin cambios.
- **Evidencia:** `lib/app/theme/app_theme.dart:21-37, 172-179`, `lib/app/router/app_router.dart:401-411`.
- **Problema:** `SnackBarThemeData` fija `backgroundColor: p.textPrimary` (`#1F2A24` claro / `#F1E9DA` oscuro) sin `actionTextColor` ni `ColorScheme.inversePrimary`. `SnackBarAction` cae a `colorScheme.primary` (`p.accent`): `#1B4532` sobre `#1F2A24` en claro (**~1.3:1**) y `#EEE2CB` sobre `#F1E9DA` en oscuro (**~1.1:1**).
- **Impacto:** El botón `"Cambiar"` del aviso de sucursal más cercana no se lee ni en claro ni en oscuro.
- **Propuesta:**
  - En `ColorScheme` (`app_theme.dart`): definir `inverseSurface: p.textPrimary`, `onInverseSurface: p.bgSecondary`, `inversePrimary: brightness == Brightness.light ? p.bgPrimary : p.onAccent`.
  - En `SnackBarThemeData`: añadir `actionTextColor: brightness == Brightness.light ? p.bgPrimary : p.onAccent` (**11.6:1** claro / **8.4:1** oscuro).
- **Verificación:** Mostrar el `SnackBar` de sucursal cercana en claro y oscuro y comprobar contraste ≥ 4.5:1 en `"Cambiar"`.

#### [P1] UX-02 — Error del servidor en `RegisterView` queda fuera de pantalla al enviar desde el final

> **Corregido (24-11-2026):** al fallar, la lista sube hasta el `ErrorBanner` (sin animar con «reducir movimiento») y el error se anuncia con `SemanticsService.sendAnnouncement`.
- **Evidencia:** `lib/features/auth/presentation/views/register_view.dart:75-91, 173-182`.
- **Problema:** `ErrorBanner` está al inicio del `ListView`, antes de 7 campos y `_LegalConsent`. Al pulsar `Crear cuenta` abajo en 360×800 o con letra ×2, si el backend rechaza el registro el banner aparece fuera del viewport sin desplazamiento automático.
- **Impacto:** Abandono del registro por sensación de botón inerte.
- **Propuesta:** Añadir `ScrollController` y `BlocListener<RegisterViewModel, RegisterState>` (`listenWhen: (a, b) => b.error != null && a.error != b.error`) que ejecute `animateTo(0, duration: const Duration(milliseconds: 250), curve: Curves.easeOutCubic)` (o `jumpTo(0)` si `MediaQuery.disableAnimationsOf(context)`).
- **Verificación:** En 360×800, bajar al botón, disparar error simulado y confirmar scroll automático al banner y anuncio de lector de pantalla.

#### [P2] UX-12 — Botón `Crear cuenta` deshabilitado en silencio mientras cargan términos o falta aceptar casilla

> **Corregido (24-11-2026):** indicador "Cargando términos y condiciones…" mientras carga; bajo "Crear cuenta" se explica por qué está inactivo (cargando, error o falta aceptar); Enter en la confirmación envía el formulario. Prueba: `test/features/auth/presentation/register_view_test.dart`.
- **Evidencia:** `lib/features/auth/presentation/views/register_view.dart:160-182, 261-274`.
- **Problema:** Durante `legalStatus == loading` (frecuente en cold start de Railway), checkbox y botón quedan inactivos sin indicador de carga. Sin aceptar términos, el botón deshabilitado no explica qué falta ni con `Semantics(hint: ...)`. Además `register_confirm` (L165) carece de `onSubmitted`.
- **Impacto:** Fricción en el alta y percepción de pantalla bloqueada.
- **Propuesta:**
  - Mostrar `CircularProgressIndicator.adaptive(strokeWidth: 2)` + `registerTermsLoading` (`es`: `"Cargando términos y condiciones…"` / `en`: `"Loading terms and conditions…"`) cuando `legalStatus == loading`.
  - Mantener `Crear cuenta` activo con `legalStatus == ready`; si `!state.acceptedTerms`, mostrar `msgMustAcceptTerms` en `context.colors.danger` bajo la casilla. Conectar `onSubmitted: (_) => _submit()` en `register_confirm`.
- **Verificación:** Retrasar `GET /legal` 3 s (feedback visible); enviar sin aceptar términos (error inline claro).

#### [P2] UX-13 — Mensajes biométricos desactualizados, subtítulo solo para clientes e ícono de huella fijo en iOS

> **Corregido (24-11-2026):** `msgBiometricRevoked` ya no remite a Perfil; `loginSubtitle` neutro (cliente y personal); se quitó `loginOr` sin usar; ícono de rostro (`Icons.face_outlined`) si `getAvailableBiometrics()` trae `face`, huella en los demás casos.
- **Evidencia:** `lib/l10n/app_es.arb:24, 148, 153, 155`, `lib/l10n/app_en.arb:24, 110, 115, 117`, `lib/features/auth/presentation/views/login_view.dart:200-210`, `lib/features/auth/presentation/widgets/biometric_offer_listener.dart:51`.
- **Problema:** `msgBiometricRevoked` remite a "activarlo en Perfil" (ya no existe interruptor en Perfil, solo "Restablecer"; se activa al iniciar con contraseña); `loginSubtitle` habla solo de clientes pese a M9; `loginOr` existe en los ARB sin usarse; `Icons.fingerprint` se muestra fijo en iPhones con Face ID (Apple HIG).
- **Propuesta:**
  - Actualizar ARB:
    - `msgBiometricRevoked`: `es` `"El ingreso con huella o rostro venció o cambió tu contraseña. Inicia sesión con tu contraseña para volver a activarlo."` / `en` `"Fingerprint or face sign-in expired or your password changed. Sign in with your password to turn it on again."`
    - `loginSubtitle`: `es` `"Inicia sesión con tu cuenta de SaborHub."` / `en` `"Sign in to your SaborHub account."`
  - Intercalar separador con `context.l10n.loginOr` entre `BusyButton` y el botón biométrico en `LoginView:200-210`.
  - Usar ícono acorde a plataforma (`TargetPlatform.iOS` → `Icons.face_outlined` / consulta a `getAvailableBiometrics()`).
- **Verificación:** Provocar `biometricRevoked` y revisar textos e ícono en Android e iOS.

#### [P2] UX-14 — Campo OTP en `RecoverPasswordView` sin filtro de dígitos y reenvío sin enfriamiento

> **Corregido (24-11-2026):** `recover_otp` solo acepta dígitos; "Reenviar código" con espera de 60 s y cuenta regresiva; `counterText: ''` en `ChangePasswordView`. Prueba: `test/features/auth/presentation/recover_password_view_test.dart`.
- **Evidencia:** `lib/features/auth/presentation/views/recover_password_view.dart:148-162, 195-198` (comparar con `lib/features/profile/presentation/views/change_password_view.dart:97-99`).
- **Problema:** `recover_otp` no filtra solo dígitos (pegar `"123-456"` falla) y `recoverResend` no tiene cooldown visible.
- **Propuesta:** Añadir `inputFormatters: [FilteringTextInputFormatter.digitsOnly]` en `recover_otp`, ocultar `counterText: ''` también en `ChangePasswordView:101-104`, y añadir cooldown de 30 s (`recoverResendIn`: `es` `"Reenviar código en {seconds} s"` / `en` `"Resend code in {seconds}s"`).
- **Verificación:** Pegar código con guiones/espacios y comprobar limpieza; validar cuenta regresiva en Reenviar.

#### [P3] UX-26 — Solapamiento entre `SnackBar` de sucursal cercana y diálogo biométrico en primer login

> **Corregido (24-11-2026):** la oferta de huella espera a que se cierre el aviso de la sucursal cercana (`_beforeBiometricOffer` en `app_router.dart`, máximo 15 s).
- **Evidencia:** `lib/app/router/app_router.dart:148-160, 378-412`.
- **Problema:** `_announceNearest` y `BiometricOfferListener` se disparan a la vez en el primer login; el `SnackBar` con `"Cambiar"` queda tapado por el scrim del `AlertDialog` y expira antes de cerrarlo.
- **Propuesta:** Diferir la oferta biométrica hasta que se cierre el aviso de sucursal o mostrar la sucursal asignada como banner descartable cuando exista oferta biométrica pendiente.
- **Verificación:** Primer login con ubicación concedida y sin biometría: ambos mensajes se muestran en secuencia sin solaparse.

---

### B. Sucursales y Menú

#### [P1] UX-03 — Categoría filtrada sin productos deja `MenuView` en blanco

> **Corregido (24-11-2026):** con `visibleProducts` vacío se muestra un mensaje con «Ver todos», que quita el filtro.
- **Evidencia:** `lib/features/menu/presentation/views/menu_view.dart:45-89`.
- **Problema:** Solo se comprueba `state.products.isEmpty` (L45). Si `state.visibleProducts.isEmpty` para la categoría seleccionada, se renderiza un `ListView` vacío sin mensaje ni acción para volver a `"Todos"`.
- **Propuesta:** Renderizar `MessageView` con `Icons.restaurant_menu_outlined` y claves nuevas:
  - `menuCategoryEmptyTitle`: `es` `"Sin productos en esta categoría"` / `en` `"No items in this category"`
  - `menuCategoryEmptyMessage`: `es` `"Prueba con otra categoría o mira todo el menú."` / `en` `"Try another category or browse the full menu."`
  - `menuShowAll`: `es` `"Ver todos"` / `en` `"Show all"` → `viewModel.selectCategory(null)`.
- **Verificación:** Elegir categoría vacía en `MenuView` y verificar estado vacío con botón `"Ver todos"`.

#### [P1] UX-04 — `_CategoryChips` con `SizedBox(height: 56)` fijo recorta los chips con letra ×2 (WCAG 1.4.4)

> **Corregido (24-11-2026):** fila horizontal sin alto fijo (`SingleChildScrollView` + `Row`), crece con la letra.
- **Evidencia:** `lib/features/menu/presentation/views/menu_view.dart:104-125`.
- **Problema:** `SizedBox(height: 56)` recorta verticalmente los `ChoiceChip` con `TextScaler.linear(2.0)` de forma silenciosa (sin disparar `RenderFlex overflowed`).
- **Propuesta:** Reemplazar por `SingleChildScrollView(scrollDirection: Axis.horizontal, padding: context.centered(const EdgeInsets.symmetric(horizontal: 16, vertical: 8)), child: Row(children: [...]))`.
- **Verificación:** Renderizar `MenuView` en 320×568 con `TextScaler.linear(2.0)` y confirmar cero recortes en chips.

#### [P1] UX-16 / A11Y-02 — `BranchTitle` en `AppBar` con área táctil < 48 dp y recorte de 2 líneas a escala ×2 (WCAG 2.5.8 / 1.4.4)

> **Corregido en parte (24-11-2026):** área táctil de 48 dp de alto como mínimo. El recorte de 2 líneas con escala ×2 queda pendiente.
- **Evidencia:** `lib/features/branches/presentation/widgets/branch_title.dart:17-53`.
- **Problema:** `InkWell` sin `minHeight: 48` (~38–40 dp en escala 1×) ni `borderRadius`; además 2 líneas de texto dentro de un `AppBar` estándar de 56 dp se comprimen o recortan a escala ×2.
- **Propuesta:** Envolver en `ConstrainedBox(constraints: const BoxConstraints(minHeight: 48))`, `InkWell(borderRadius: BorderRadius.circular(AppRadius.sm))`, `Semantics(button: true, label: '${branch.restauranteNombre}, ${branch.nombre}', hint: context.l10n.branchChange)` y permitir `toolbarHeight` adaptable o subtítulo colapsable a escala > 1.5×.
- **Verificación:** `tester.getSize` ≥ 48 dp de alto; sin recortes a `TextScaler.linear(2.0)`.

#### [P1] UX-17 / A11Y-01 — `Opacity(0.55)` en `ProductCard` agotado baja el contraste bajo 4.5:1 (WCAG 1.4.3)

> **Corregido (24-11-2026):** solo la foto se atenúa; nombre y precio pasan a `textSecondary` (6,55:1 claro, 8,14:1 oscuro; antes 2,45–3,41:1).
- **Evidencia:** `lib/features/menu/presentation/widgets/product_card.dart:23-24, 44-51, 94-124`.
- **Problema:** Atenuar toda la tarjeta con `Opacity(0.55)` desploma el contraste compuesto en claro (`textPrimary` **3.41:1**, `textSecondary` **2.45:1**, `highlightText` **2.59:1**, `danger` **2.84:1**) y en oscuro (`textSecondary` **3.47:1**, `highlightText` **2.86:1**, `danger` **3.23:1**). Además `maxLines: 2` trunca descripciones largas sin forma de leerlas completas.
- **Propuesta:** Quitar `Opacity(0.55)` de la tarjeta y aplicarlo solo a `ProductImage`; dejar textos y `_StockBadge` `"Agotado"` al 100 % de opacidad (diferenciando con `bgTertiary` si se desea). Opcionalmente, abrir un `ModalBottomSheet` al tocar la tarjeta con foto ampliada y descripción completa.
- **Verificación:** Comprobar contraste ≥ 4.5:1 en todos los textos de un producto agotado en claro y oscuro.

#### [P2] UX-15 — Sucursal cerrada permite llenar el carrito para fallar recién al enviar el pedido

> **Corregido (24-11-2026):** con la sucursal cerrada, `AddToCartButton` muestra "Cerrado" deshabilitado con pista para el lector de pantalla; si ya había cantidad solo deja quitar. Pendiente: aviso en `CartView` si el carrito guardado es de una sucursal cerrada.
- **Evidencia:** `lib/app/router/app_router.dart:323-331`, `lib/features/menu/presentation/views/menu_view.dart:60-66`.
- **Problema:** Con `branch.abierta == false`, `AddToCartButton` sigue activo; el usuario arma todo el carrito y solo recibe error del servidor al confirmar.
- **Propuesta:** En `app_router.dart:329-330` pasar `productAction: branch.abierta ? ... : null` y usar un banner `warning` (`warningMuted`/`warning`, `Icons.schedule_outlined`) tanto en `MenuView` como en `CartView` si el carrito guardado pertenece a una sucursal cerrada.
- **Verificación:** Abrir una sucursal cerrada: menú en solo lectura con aviso ámbar; carrito previo de esa sucursal bloquea el envío con explicación.

#### [P3] UX-27 — Pull-to-refresh silencioso en `BranchesView` y vacíos descentrados (`SizedBox(height: 120)`)

> **Corregido (24-11-2026):** `BranchesView` con `BlocConsumer` (avisa si falla al recargar); `RefreshableMessageView` reemplaza los `SizedBox(height: 80/120)` en las 6 vistas vacías.
- **Evidencia:** `lib/features/branches/presentation/views/branches_view.dart:24-45`, `menu_view.dart:49`, `orders_view.dart:36`, `payments_view.dart:40`, `tables_view.dart:35`, `staff_orders_list.dart:58`.
- **Problema:** `BranchesView` usa `BlocBuilder` (no muestra `SnackBar` si falla un refresh) y los vacíos empujan `MessageView` con `SizedBox(height: 80/120)` fijo (se corta en horizontal `800×360`).
- **Propuesta:** Cambiar `BranchesView` a `BlocConsumer` y crear `RefreshableMessageView` en `lib/shared/widgets/status_views.dart` usando `LayoutBuilder` + `SingleChildScrollView(AlwaysScrollableScrollPhysics)` + `ConstrainedBox(minHeight: constraints.maxHeight)` + `Center`.
- **Verificación:** Pull-to-refresh sin red en `BranchesView` muestra aviso; vacíos centrados en `800×360`.

---

### C. Carrito, Pedidos y Payphone

#### [P1] UX-05 — `QuantityStepper` menor a 48×48 dp (`VisualDensity.compact`), sin contexto semántico ni `"Deshacer"` (WCAG 2.5.8 / 4.1.2)

> **Corregido en parte (24-11-2026):** botones de 48×48 dp. El contexto semántico y «Deshacer» quedan pendientes.
- **Evidencia:** `lib/features/cart/presentation/widgets/quantity_stepper.dart:33-57`, `lib/features/cart/presentation/views/cart_view.dart:265-274`.
- **Problema:** `VisualDensity.compact` reduce ambos `IconButton` a **40×40 dp** (< 48 dp Android / < 44 pt iOS). Los tooltips no indican el producto ni la cantidad (`"Cantidad: N"`), y bajar de 1 a 0 elimina el producto sin opción de deshacer.
- **Propuesta:**
  - Quitar `VisualDensity.compact` y fijar `constraints: const BoxConstraints(minWidth: 48, minHeight: 48)`.
  - Pasar `productName` a `QuantityStepper` y `AddToCartButton` para etiquetas semánticas claras; envolver la cantidad en `Semantics(liveRegion: true, label: ...)`.
  - Al quitar desde 1 en `CartView`, mostrar `SnackBar` (`cartItemRemoved`: `es` `"Se quitó {product} del carrito"` / `en` `"Removed {product} from cart"`) con acción `"Deshacer"` (`undo`: `es` `"Deshacer"` / `en` `"Undo"`).
- **Verificación:** `tester.getSize` ≥ 48×48 dp y prueba de borrado + `"Deshacer"`.

#### [P1] UX-06 — `CartView` omite la sucursal del pedido, muestra nota de pago obsoleta y no lleva al detalle del pedido

> **Corregido (24-11-2026):** el carrito muestra «Pedido en Restaurante · Sucursal», la nota dice que se puede pagar con tarjeta desde el detalle o en caja, y al pedir abre `/pedidos/:id`.
- **Evidencia:** `lib/features/cart/presentation/views/cart_view.dart:25-34, 106-177`, `lib/l10n/app_es.arb:181`, `lib/l10n/app_en.arb:143`.
- **Problema:** (1) No muestra a qué **restaurante / sucursal** se enviará el pedido; (2) `cartTotalNote` dice *"El pago se registra cuando confirmen tu pedido"*, contradiciendo Payphone disponible desde `solicitado`; (3) tras pedir navega a `AppRoutes.orders` en lugar de `AppRoutes.orderDetail(state.placedOrder!.id)`.
- **Propuesta:** Añadir cabecera con `Icons.storefront_outlined` y `Restaurante · Sucursal`; navegar a `AppRoutes.orderDetail(state.placedOrder!.id)` al crear pedido; actualizar `cartTotalNote`:
  - `es`: `"El total final se calcula con los precios vigentes. Al enviar el pedido podrás pagarlo con tarjeta o en caja."`
  - `en`: `"The final total uses current prices. Once placed, you can pay by card or at the counter."`
- **Verificación:** Verificar visibilidad de sucursal en carrito y aterrizaje directo en `/pedidos/<id>` con botón de Payphone disponible.

#### [P1] A11Y-03 — Línea de tiempo de estados (`_StatusSteps`) sin semántica de completado/actual/pendiente (WCAG 1.3.1 / 1.4.1)

> **Corregido (24-11-2026):** cada paso se anuncia como «completado», «estado actual» (`selected`) o «pendiente».
- **Evidencia:** `lib/features/orders/presentation/views/order_detail_view.dart:247-291`.
- **Problema:** Los 5 pasos se diferencian solo por el ícono visual (`check_circle`, `radio_button_checked`, `radio_button_unchecked`) sin `semanticLabel`. TalkBack/VoiceOver lee los 5 estados idénticos sin indicar en cuál está el pedido.
- **Propuesta:** Envolver cada paso en `Semantics(label: '${context.orderStatusLabel(step)}, $stepState', excludeSemantics: true)` con claves l10n `orderStepCompleted` (`Completado`/`Completed`), `orderStepCurrent` (`Paso actual`/`Current step`) y `orderStepPending` (`Pendiente`/`Pending`).
- **Verificación:** Inspección de árbol semántico en widget test de `OrderDetailView`.

#### [P2] UX-18 — `Row` + `Spacer` en pago de `OrderDetailView`, `context.go` rompe Atrás en `Mis pagos`, y `PaymentResultView` sin `Reintentar`

> **Corregido (24-11-2026):** `Wrap` en el pago de `OrderDetailView` y en las filas de `PaymentResultView`; "Mis pagos" abre el pedido con `context.push` en `/perfil/pagos/:id` (Atrás vuelve al historial); si falla la carga al volver de Payphone se muestra el error con "Reintentar". Pendiente: `OrderDetailView(orderId: 41)` en `responsive_layout_test.dart`.
- **Evidencia:** `lib/features/orders/presentation/views/order_detail_view.dart:192-210`, `lib/features/orders/presentation/views/payments_view.dart:127`, `lib/features/orders/presentation/views/payment_result_view.dart:52-54, 128-136`, `test/app/responsive_layout_test.dart:462-465`.
- **Problema:** (1) `order_detail_view.dart:192-201` incumple `AGENTS.md:103` (`Row` + `Spacer`) y no estaba probado porque `responsive_layout_test.dart` solo renderiza `orderId: 42` (sin pago); (2) `payment_result_view.dart:128-136` usa `Row` rígido que comprime etiquetas a ×2; (3) `payments_view.dart:127` usa `context.go` saltando de pestaña; (4) `payment_result_view.dart:52-54` sin botón `Reintentar` si falla la red al volver de Payphone.
- **Propuesta:** Cambiar a `Wrap` / `Flexible` en `OrderDetailView` y `PaymentResultView`, agregar `OrderDetailView(orderId: 41)` a `responsive_layout_test.dart`, añadir `MessageView.error(..., onRetry: _reload)` en `PaymentResultView` y usar `context.push` / `context.canPop()`.
- **Verificación:** `responsive_layout_test.dart` en verde con `orderId: 41`; simular error de red al volver de Payphone y reintentar.

#### [P2] UX-19 — Monto duplicado en `PaymentResultView` y referencia Payphone no copiable

> **Corregido (24-11-2026):** se quitó la fila de monto repetida; la referencia es seleccionable y tiene botón "Copiar referencia" con `SnackBar`.
- **Evidencia:** `lib/features/orders/presentation/views/payment_result_view.dart:160-188`.
- **Problema:** El monto aparece en cabecera y repetido en la fila 1; la referencia (`Payphone ...`) no se puede copiar ni seleccionar.
- **Propuesta:** Envolver `_Result` en `SelectionArea` y añadir `IconButton` de 48×48 (`Icons.copy_outlined`, `paymentCopyReference` / `paymentReferenceCopied`) junto a `payment.referencia`.
- **Verificación:** Copiar referencia y comprobar portapapeles + `SnackBar`.

#### [P2] A11Y-04 — Umbral fijo de resumen en `CartView` (`520`) no escala con texto ×2

> **Corregido (24-11-2026):** el umbral de 520 dp se multiplica por la escala de texto (1–2).
- **Evidencia:** `lib/features/cart/presentation/views/cart_view.dart:183, 217`.
- **Problema:** `_minHeightForFixedSummary = 520` es constante; en pantallas de 640–720 dp con letra ×2, el resumen fijo consume casi toda la altura dejando muy poco espacio para los productos.
- **Propuesta:** Escalar el umbral con `520 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0)`.
- **Verificación:** Probar `CartView` con 4 productos en 360×720 a escala ×2: el resumen pasa a ser desplazable junto con la lista.

#### [P3] UX-28 — Inconsistencia de `highlightText` en importes de `PaymentsView` y `StaffOrderCard`

> **Corregido (24-11-2026):** montos en `highlightText` y peso 700 en `PaymentsView`, `StaffOrderCard` y el pago de `OrderDetailView`.
- **Evidencia:** `lib/features/orders/presentation/views/payments_view.dart:181-186`, `lib/features/staff/presentation/widgets/staff_order_card.dart:115-120`, `docs/design/paleta.md:9, 32`.
- **Propuesta:** Aplicar `color: context.colors.highlightText` a los montos en `_PaymentTile:183` y `StaffOrderCard:117` (conservando `colors.accent` sobre `accentMuted` en `_MonthTotal`).

---

### D. Perfil, Privacidad y Cumplimiento Legal

#### [P1] UX-07 — `ChangePasswordView`: `"Reenviar código"` desmonta el formulario y correo vacío si perfil no cargó

> **Corregido (24-11-2026):** estado `resendingCode` (el formulario sigue visible); sin correo se ofrece reintentar y el ViewModel nunca envía a un correo vacío.
- **Evidencia:** `lib/features/profile/presentation/viewmodels/change_password_viewmodel.dart:14-16`, `change_password_state.dart:15-17`, `change_password_view.dart:39, 74-83, 90, 139-144`, `lib/app/router/app_router.dart:266-274`.
- **Problema:** Al pulsar `"Reenviar código"`, `sendingCode` hace `state.codeSent == false` y **desmonta todo el `Form`**. Además `correo: profile?.correo ?? ''` envía vacío si `ProfileViewModel` aún no cargó o falló; falta `unfocus()` en `_change()` y `TextInputAction.next` en `password_otp`.
- **Propuesta:** Introducir estado `resendingCode` (o bandera `bool codeSent` persistente) con spinner inline y cooldown de 30 s; leer `correo` reactivamente desde `ProfileViewModel` (con `LoadingView`/`MessageView.error` si falta); añadir `unfocus()` y `TextInputAction.next`.
- **Verificación:** Reenviar código desde el paso 2 sin perder lo escrito; abrir `/perfil/contrasenia` con perfil fallido.

#### [P1] UX-08 — `EditProfileView` atrapada en `LoadingView` infinito si falló `GET /perfil`

> **Corregido (24-11-2026):** si falla la carga, `MessageView.error` con «Reintentar».
- **Evidencia:** `lib/features/profile/presentation/views/edit_profile_view.dart:23-29, 65-79, 148-159`, `profile_view.dart:87-94`.
- **Problema:** Si `ProfileViewModel` está en `failure` con `profile == null`, `EditProfileView` ignora el fallo y muestra spinner infinito. Además falta `TextInputAction.done` + `onFieldSubmitted` en `edit_telefono` y `unfocus()` en `_save()`.
- **Propuesta:** Manejar `state.status == ProfileStatus.failure && state.profile == null` mostrando `MessageView.error(failure: state.error, onRetry: ...)`, ajustar `buildWhen`, y completar acciones de teclado y `unfocus()`.
- **Verificación:** Fallar `GET /perfil`, abrir `EditProfileView` y confirmar `MessageView.error` con `Reintentar`.

#### [P1] UX-09 — Créditos legales CC BY / CC BY-SA de las 22 fotos de productos inaccesibles en la UI

> **Corregido (24-11-2026):** Perfil → «Licencias y créditos» abre `showLicensePage`.
- **Evidencia:** `lib/features/profile/presentation/views/profile_view.dart:120-133`, `lib/main.dart:17`, `lib/core/constants/image_credits.dart:6-8`, `AGENTS.md:223`.
- **Problema:** Aunque las atribuciones de Wikimedia Commons se registran en `LicenseRegistry`, no hay enlace en Perfil para abrir `showLicensePage`, incumpliendo la atribución requerida por CC BY / CC BY-SA antes de publicar en tiendas.
- **Propuesta:** Añadir `ListTile` al final de `Información legal` (`profileLicenses`: `es` `"Créditos y licencias"` / `en` `"Credits and licenses"`) que llame a `showLicensePage(...)`.
- **Verificación:** Perfil → Créditos y licencias muestra las 22 atribuciones de Wikimedia Commons.

#### [P2] UX-20 — Diálogos destructivos en verde de marca en vez de `danger` y nombre antiguo en exportación JSON

> **Parcial (24-11-2026):** exportación renombrada a `mis-datos-saborhub.json`. Pendiente: `BusyButton` destructivo en `danger` y `onSubmitted` en `privacy_delete_password`.
- **Evidencia:** `lib/features/profile/presentation/views/privacy_view.dart:67, 218-243`, `cart_view.dart:77-81`, `staff_orders_list.dart:125-129`, `busy_button.dart:17-25`.
- **Problema:** Eliminar cuenta, vaciar carrito y cancelar pedido confirman con botones en verde abeto (`accent`) en vez de `danger`; `privacy_view.dart:67` exporta `'mis-datos-sabor-politecnico.json'`; `privacy_delete_password` no tiene `onSubmitted`.
- **Propuesta:** Añadir `bool destructive = false` a `BusyButton` (fondo `context.colors.danger`, texto `colorScheme.onError`), renombrar el export a `'mis-datos-saborhub.json'` y conectar `onSubmitted`.
- **Verificación:** Confirmar color `danger` con contraste ≥ 4.5:1 en claro/oscuro y nombre del archivo exportado.

#### [P2] UX-21 — `BiometricResetTile` sin estado ni progreso, hoja de foto sin scroll en ×2 y error de perfil genérico

> **Pendiente.**
- **Evidencia:** `lib/features/auth/presentation/widgets/biometric_reset_tile.dart:28-39`, `profile_view.dart:161-205, 231-243, 274`.
- **Propuesta:** Mostrar estado configurado/no configurado y spinner en `trailing` de `BiometricResetTile`; envolver la hoja de foto en `SingleChildScrollView`; mostrar `l10n.failure(state.error!)` bajo `profileLoadError`; sustituir `colorScheme.onPrimary` por `context.colors.onAccent` en `profile_view.dart:274`.
- **Verificación:** Abrir hoja de foto en 320×568 a escala ×2 sin overflow.

---

### E. Personal en la App (M9)

#### [P1] UX-10 — `TakeOrderView` sin confirmación al descartar ronda (`PopScope`), sin filtros de categoría ni aviso de stock bajo

> **Corregido en parte (24-11-2026):** `PopScope` pide confirmación si la ronda tiene productos. Los filtros de categoría y el aviso de stock quedan pendientes.
- **Evidencia:** `lib/features/staff/presentation/views/take_order_view.dart:44-106, 124-165, 176-207`.
- **Problema:** (1) Salir atrás con `state.units > 0` pierde toda la comanda sin confirmar; (2) lista plana sin filtro de categorías; (3) sin aviso visual cuando `0 < maxUnits <= 5`; (4) `SizedBox(width: 28)` en L142 parte cantidades de 2 dígitos a escala ×2 y `_SendBar` (L181-204) se comprime en 320 dp ×2.
- **Propuesta:** Envolver en `PopScope(canPop: state.units == 0)` con `AlertDialog.adaptive` (`staffDiscardRoundTitle`/`Message`/`Confirm`); añadir barra horizontal de `ChoiceChip` de categorías; mostrar `" · Quedan N"` en `warning` cuando `maxUnits <= 5`; cambiar `SizedBox(width: 28)` a `ConstrainedBox(minWidth: 28)` y hacer `_SendBar` adaptable (`Wrap` o columna con `BusyButton` a escalas altas).
- **Verificación:** Seleccionar ítems y pulsar atrás (pide confirmar); probar `12` unidades en 320×568 a ×2 sin partir número ni desbordar.

#### [P1] UX-11 — Personal sin badges en `StaffShell`, errores silenciosos en polling y botones de tarjeta sin spinner

> **Pendiente:** fuera del alcance de esta ronda.
- **Evidencia:** `lib/app/shell/staff_shell.dart:40-71`, `staff_orders_viewmodel.dart:55-65`, `tables_viewmodel.dart:34-38`, `staff_order_card.dart:140-163`.
- **Problema:** (1) Sin `Badge.count` en `Listos`, `Cocina` y `Pedidos`; (2) si se cae la red tras la primera carga, el polling falla en silencio y el personal no sabe que dejó de ver nuevos pedidos; (3) botones de `StaffOrderCard` se deshabilitan sin spinner mientras `busy`.
- **Propuesta:** Añadir `Badge.count` en `StaffShell` (con `Semantics` descriptivo); añadir `bool refreshFailed` en `StaffOrdersState`/`TablesState` con banner `warning` (`staffOfflineBanner`: `es` `"Sin actualizar. Revisa la conexión."` / `en` `"Not updating. Check your connection."`) + `Reintentar`; usar `BusyButton` en la acción principal de `StaffOrderCard`.
- **Verificación:** Cortar red en `KitchenView` y verificar banner en ≤ 10 s; confirmar badge en `Listos` al marcar un pedido listo.

#### [P1] UX-22 — `ChargeSheet` (caja) sin `SafeArea`/`SingleChildScrollView`, `SegmentedButton` apretado y error sin `liveRegion` (WCAG 1.4.4 / 4.1.3)

> **Corregido en parte (24-11-2026):** `SafeArea` + `SingleChildScrollView`. El `SegmentedButton` y la `liveRegion` del error quedan pendientes.
- **Evidencia:** `lib/features/staff/presentation/widgets/charge_sheet.dart:52-55, 73-153`, `test/app/responsive_layout_test.dart:498-557`.
- **Problema:** `Column` sin `SingleChildScrollView` ni `SafeArea(top: false)` desborda con teclado abierto + texto ×2; `SegmentedButton` de 3 opciones trunca `"Transferencia"` en 320 dp ×2; no muestra mesa/canal en cabecera; el error en L129-136 no usa `ErrorBanner` ni `liveRegion` y su botón en estado `_sending` oculta la etiqueta semántica.
- **Propuesta:** Envolver en `SafeArea(top: false)` + `SingleChildScrollView`; mostrar `context.staffPlaceLabel(order)` + total en `highlightText`; usar `Wrap` de `ChoiceChip` cuando `textScaler > 1.3` o pantalla estrecha; usar `ErrorBanner` y `BusyButton`; agregar `ChargeSheet` a `responsive_layout_test.dart`.
- **Verificación:** Probar `ChargeSheet` en 320×568 con teclado abierto y `TextScaler.linear(2.0)`.

#### [P2] A11Y-05 — Urgencia en `StaffOrderCard` comunicada solo por color (WCAG 1.4.1)

> **Corregido (24-11-2026):** a partir de 20 min se suma ícono y texto ("Demorado" / "Urgente" a 40 min), no solo color.
- **Evidencia:** `lib/features/staff/presentation/widgets/staff_order_card.dart:86-94`, `staff_labels.dart:63-67`.
- **Problema:** `staffUrgencyColor(minutes)` cambia a `warning` (≥ 20 min) o `danger` (≥ 40 min) sin ícono ni etiqueta textual/semántica.
- **Propuesta:** Mostrar ícono (`Icons.schedule` / `Icons.priority_high`) y etiqueta semántica (`demorado` / `urgente`) cuando `!order.estado.isFinal && minutes >= 20`.
- **Verificación:** Revisar tarjeta con ≥ 20 y ≥ 40 min en escala de grises y lector de pantalla.

#### [P2] UX-23 — Tablero de caja sin filtros rápidos, chip con radio inconsistente y `Sucursal #id` técnico en `StaffProfileView`

> **Pendiente.**
- **Evidencia:** `lib/features/staff/presentation/views/staff_queue_views.dart:8-20`, `staff_order_card.dart:52-81, 113-133`, `staff_profile_view.dart:57-85`.
- **Propuesta:** Añadir `ChoiceChip` locales en `StaffBoardView` (`Todos`, `Por cobrar`, `Listos`); unificar `BorderRadius.circular(AppRadius.sm)` en `StaffOrderCard:70` y usar `Wrap` en L52-81 y L113-133 para ×2; fijar `color: context.colors.accent` y `FittedBox(fit: BoxFit.scaleDown)` en el avatar de `StaffProfileView:57-61` (y `ProfileAvatar:24-25, 65-72`); mostrar nombre de sucursal en lugar de `Sucursal #id` en cuanto `SessionUser` lo exponga.

#### [P3] UX-29 — Tarjetas de `TablesView` con alturas desiguales, truncamiento `maxLines: 1` y sin ícono de ocupación

> **Corregido (24-11-2026):** nombre de mesa en 2 líneas con elipsis e ícono de libre/ocupada. Pendiente: alto mínimo uniforme.
- **Evidencia:** `lib/features/staff/presentation/views/tables_view.dart:57-70, 93-139`.
- **Propuesta:** `ConstrainedBox(minHeight: 108)` en `_TableTile`, permitir 2 líneas en nombre de mesa con texto ×2, y agregar ícono (`Icons.event_seat_outlined` / `Icons.check_circle_outline`) junto al estado.

---

### F. Movimiento, Transiciones y Plataformas (Android Material 3 / iOS HIG)

#### [P2] A11Y-06 — `Hero` en `SaborHubLogo` y transición de `450 ms` siguen activos con "Reducir movimiento" (WCAG 2.3.3)

> **Corregido (24-11-2026):** con "reducir movimiento" `SaborHubLogo` no crea el `Hero` (la transición `_fadePage` ya era instantánea). Prueba en `test/app/splash_view_test.dart`.
- **Evidencia:** `lib/shared/widgets/saborhub_logo.dart:43-44`, `lib/app/router/app_router.dart:540-556`.
- **Problema:** Con `MediaQuery.disableAnimationsOf(context) == true`, `SaborHubLogo` mantiene el `Hero` y `_fadePage` mantiene `transitionDuration: 450 ms`, por lo que el vuelo del logo entre Splash y Login sigue ejecutándose.
- **Propuesta:** Omitir `Hero` en `SaborHubLogo` cuando `MediaQuery.disableAnimationsOf(context)` sea `true` y pasar `Duration.zero` a `transitionDuration` en `_fadePage`.
- **Verificación:** Activar "Reducir movimiento" en dispositivo/test y confirmar transición instantánea sin desplazamiento Hero.

#### [P2] UX-25 — Sin esqueletos para cold start Serverless, `AddToCartButton` sin micro-transición/háptica, `Entrance` lento (520 ms) y sin `.adaptive` en iOS

> **Pendiente.**
- **Evidencia:** `lib/shared/widgets/status_views.dart:7-13`, `add_to_cart_button.dart:25-41`, `entrance.dart:10`, `login_view.dart:101-103`, `menu_view.dart:69`.
- **Propuesta:**
  - Crear `lib/shared/widgets/skeletons.dart` (bloques `bgSecondary`/`bgTertiary`, pulso suave 1000 ms estático con `disableAnimations`) para `MenuView`, `BranchesView` y `OrdersView`.
  - Envolver `AddToCartButton` en `AnimatedSwitcher(duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 180), switchInCurve: Curves.easeOutCubic)` + `HapticFeedback.lightImpact()` / `selectionClick()`.
  - Reducir `Entrance.duration` de `520 ms` a `340 ms` y `offset` de `16` a `12` (`delay: 0.25` en `LoginView`).
  - Usar `RefreshIndicator.adaptive`, `CircularProgressIndicator.adaptive()` en `LoadingView` y `AlertDialog.adaptive` en confirmaciones simples (Apple HIG).

---

### G. Contraste, Tokens de Marca, Formularios y Semántica Global

#### [P1] A11Y-01 / UX-24 — Incumplimientos de contraste WCAG 2.2 AA en `AppColors` / `AppTheme` (coordinar con `design`)

> **Corregido (24-11-2026):** `onDanger` oscuro 2,04→8,6:1; `highlight` claro `#D9361F` (blanco 3,87→4,67:1); `success`/`warning`/`info` claros oscurecidos (≥5,0:1 sobre su *Muted en ambos fondos); `borderStrong` para campos (claro 1,5–1,7→3,55–4,08:1; oscuro 1,75–1,98→4,07–4,61:1). Fijado por `test/app/app_theme_test.dart`.
- **Evidencia:** `lib/app/theme/app_colors.dart:25-26, 37, 40-47, 76, 82`, `lib/app/theme/app_theme.dart:21-37, 118, 138-171`, `docs/design/paleta.md`.
- **Hallazgos medidos:**
  1. `ColorScheme.onError` en oscuro: `#FFFFFF` sobre `#FF9A90` = **2.04:1** (< 4.5:1) → usar `onDanger: #0E1C15` (**8.60:1**).
  2. Badge del carrito claro (`onHighlight` sobre `highlight`): `#FFFFFF` sobre `#EE4129` = **3.87:1** (< 4.5:1) → oscurecer `highlight` claro a `#D12F19` (**5.08:1**).
  3. Estados compuestos sobre `*Muted` en claro: `success` (`#2D7A4C` → **3.62–4.14:1**), `info` (`#2A65A8` → **4.07:1**), `warning` (`#9A5B00` → **4.23–4.26:1**) → ajustar a `#1E6139` (≥ 5.02:1), `#1E5799` (4.92:1) y `#8A5000` (5.07:1).
  4. Bordes de inputs y `OutlinedButton` (`border`, WCAG 1.4.11 ≥ 3.0:1): `#CDBB97` sobre claro da **1.47–1.69:1** y `#35503F` sobre oscuro da **1.75–1.98:1** → introducir token `inputBorder` (`#857659` claro: **3.46–3.98:1**; `#607E6C` oscuro: **3.47–3.93:1**), manteniendo `border` suave solo para divisores decorativos.
  5. En `AppTheme`: añadir `focusedErrorBorder` (`AppRadius.sm`), `secondaryContainer: p.accentMuted` / `onSecondaryContainer: p.accent` (evita saturación verde en `FilledButton.tonalIcon`), `labelTextStyle` en `navigationBarTheme` y `minimumSize: const Size(48, 48)` en `filledButtonTheme`/`outlinedButtonTheme`.
- **Nota de coordinación:** Como estos valores afectan `docs/design/paleta.md` y los tokens `--sh-*` de `admin/`, aprobar primero con el agente `design` antes de aplicar en `frontend`.

#### [P2] A11Y-07 — Formularios: `errorMaxLines` truncado a 1 línea, foco perdido tras error y live regions incompletas (WCAG 3.3.1 / 4.1.3)

> **Parcial (24-11-2026):** `errorMaxLines: 3` y `helperMaxLines: 4` en el tema; `container: true` en `ErrorBanner` e `InfoBanner`. Pendiente: mover el foco al primer campo con error.
- **Evidencia:** `lib/app/theme/app_theme.dart:130-154`, `lib/shared/widgets/error_banner.dart:12-13`, `info_banner.dart:12-13`, `login_view.dart:45-46`, `register_view.dart:51-52`, `recover_password_view.dart:40-47`.
- **Propuesta:** Añadir `errorMaxLines: 3` y `helperMaxLines: 4` en `InputDecorationTheme`; añadir `container: true` junto a `liveRegion: true` en `ErrorBanner` e `InfoBanner`; en `_submit()` validar antes de hacer `unfocus()` y mover el foco al primer `FocusNode` con error.

#### [P2] A11Y-08 — `BusyButton`, `LoadingView`, badge del carrito y botones repetidos sin etiquetas semánticas completas (WCAG 4.1.2 / 2.4.6)

> **Parcial (24-11-2026):** `BusyButton` ocupado se anuncia "[etiqueta], Cargando"; `LoadingView` con `semanticsLabel`. Pendiente: badge del carrito y botones de `StaffOrderCard`.
- **Evidencia:** `lib/shared/widgets/busy_button.dart:17-25`, `status_views.dart:11-12`, `main_shell.dart:61-66`, `staff_order_card.dart:140-162`.
- **Propuesta:** En `BusyButton` envolver con `Semantics(label: busy ? '$label, ${context.l10n.loading}' : null, excludeSemantics: busy)`; añadir `semanticsLabel: context.l10n.loading` en `LoadingView`; añadir etiqueta descriptiva al badge del carrito (`cartBadgeLabel(count)`) y `#order.id` en `Semantics` de los botones de `StaffOrderCard`.

#### [P3] UX-30 / A11Y-09 — Imágenes decorativas, encabezados semánticos, `MergeSemantics` y pruebas automatizadas de a11y

> **Parcial (24-11-2026):** `excludeFromSemantics` en `ProductImage` y se eliminó `AppPalette.logoBackground`. Pendiente: avatar, encabezados `header: true`, `MergeSemantics` y pruebas `meetsGuideline`.
- **Evidencia:** `product_image.dart:22-27`, `profile_avatar.dart:31-37`, `profile_view.dart:249-281, 314`, `saborhub_logo.dart:35-51`, `app_palette.dart:32`, `test/app/app_theme_test.dart:51`, `test/app/responsive_layout_test.dart:410-557`.
- **Propuesta:**
  - `excludeFromSemantics: true` en `ProductImage` y `ProfileAvatar`; `excludeSemantics: true` en el avatar interactivo de `ProfileView:249` y `CustomPaint` de `SaborHubLogo` cuando `showName == true`.
  - `Semantics(header: true)` en cabeceras de sección (`LoginView`, `BranchesView`, `OrdersView`, `OrderDetailView`, `ProfileView`, `PrivacyView`, `LegalView`) y `MergeSemantics` en tarjetas clicables (`_BranchCard`, `_OrderCard`, `_PaymentTile`, `_TableTile`, `_ReadOnly`).
  - Limpiar token huérfano `AppPalette.logoBackground` (coordinado con `design` en `docs/design/paleta.md:64`).
  - Ampliar `responsive_layout_test.dart` (`ChangePasswordView`, `StaffProfileView`, `ChargeSheet`, `OrderDetailView(orderId: 41)`) y añadir `meetsGuideline(textContrastGuideline / androidTapTargetGuideline / iOSTapTargetGuideline / labeledTapTargetGuideline)` en widget tests, subiendo el umbral de `app_theme_test.dart:51` a `>= 4.5`.

---

## 3. Plan ordenado de implementación para `frontend` (y coordinación con `design`)

### Fase 1 — Críticos (P1: accesibilidad bloqueante, flujos rotos y legal)
1. **Tokens y tema (`design` → `frontend`):** Corregir `SnackBarThemeData.actionTextColor` + `inversePrimary` (`UX-01`), `onError` oscuro, `highlight`/`success`/`info`/`warning` y `inputBorder` (`A11Y-01` / `UX-24`) y actualizar `docs/design/paleta.md` + `app_theme_test.dart`.
2. **Perfil y cumplimiento legal (`frontend`):** Restaurar acceso a `showLicensePage` en `ProfileView` (`UX-09`), corregir estado de error en `EditProfileView` (`UX-08`) y estado `resendingCode` + lectura reactiva de correo en `ChangePasswordView` (`UX-07`).
3. **Auth y Menú (`frontend`):** Auto-scroll al `ErrorBanner` en `RegisterView` (`UX-02`), estado vacío de categoría en `MenuView` (`UX-03`), `_CategoryChips` sin altura fija (`UX-04`), `BranchTitle` ≥ 48 dp (`UX-16`), quitar `Opacity(0.55)` global de `ProductCard` (`UX-17`).
4. **Carrito y Pedidos (`frontend`):** `QuantityStepper` ≥ 48×48 dp + `"Deshacer"` (`UX-05`), sucursal visible + nota actualizada + navegación al detalle en `CartView` (`UX-06`), estado semántico en `_StatusSteps` (`A11Y-03`).
5. **Personal M9 (`frontend`):** `PopScope` + categorías + stock bajo en `TakeOrderView` (`UX-10`), badges en `StaffShell` + banner de polling offline + spinner en `StaffOrderCard` (`UX-11`), scroll/`SafeArea`/`Wrap` en `ChargeSheet` (`UX-22`).

### Fase 2 — Usabilidad, accesibilidad y plataformas (P2)
6. **Formularios y semántica global:** `errorMaxLines: 3`, foco en primer error, `container: true` en banners (`A11Y-07`), etiquetas semánticas en `BusyButton`/`LoadingView`/badge/tarjetas (`A11Y-08`), escala de `_minHeightForFixedSummary` (`A11Y-04`).
7. **Flujos de Auth y Sucursal cerrada:** `RegisterView` carga de términos/validación inline (`UX-12`), textos biométricos + ícono iOS (`UX-13`), OTP `digitsOnly` + cooldown (`UX-14`), menú en solo lectura si sucursal cerrada (`UX-15`).
8. **Pedidos, Perfil y Personal:** `Wrap` + `Reintentar` + `push` en pagos (`UX-18`), copiar referencia Payphone (`UX-19`), botones destructivos en `danger` + `mis-datos-saborhub.json` (`UX-20`), `BiometricResetTile` y hoja de foto (`UX-21`), urgencia con ícono en `StaffOrderCard` (`A11Y-05`), filtros de caja y radios (`UX-23`).
9. **Movimiento y iOS/Android:** Respetar `disableAnimations` en `Hero` y `_fadePage` (`A11Y-06`), esqueletos para cold start, `AnimatedSwitcher` + háptica en carrito, `Entrance` a 340 ms y widgets `.adaptive` (`UX-25`).

### Fase 3 — Pulido y cobertura (P3)
10. Secuencia `SnackBar` sucursal vs oferta biométrica (`UX-26`), `RefreshableMessageView` + `BranchesView` `BlocConsumer` (`UX-27`), `highlightText` unificado (`UX-28`), `TablesView` alturas uniformes + íconos (`UX-29`), `excludeFromSemantics`, `header: true`, `MergeSemantics`, limpieza de `logoBackground` y tests `meetsGuideline` (`UX-30` / `A11Y-09`).

### Verificación requerida al cerrar cada fase
- En `SaborPolitecnico App/`: `flutter analyze` sin errores y `flutter test` en verde (incluyendo los nuevos casos en `test/app/responsive_layout_test.dart` y `test/app/app_theme_test.dart`).
