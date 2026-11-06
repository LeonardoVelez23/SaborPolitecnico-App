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

## Pendiente

- [ ] Elegir gestor de estado (recomendado: Riverpod) y actualizar AGENTS.md.
- [ ] Configurar inyección de dependencias (`app/di/`).
- [ ] Configurar navegación (`app/router/`, ej. go_router).
- [ ] Cliente HTTP y manejo de errores (`core/network/`, `core/errors/`) apuntando a `logrod_backend`.
- [ ] Reemplazar la pantalla de contador de `main.dart` por la primera vista real.
- [ ] Implementar features: `auth` → `menu` → `cart` → `orders` → `profile`.
- [ ] Reemplazar `test/widget_test.dart` (test del contador) por tests reales.
