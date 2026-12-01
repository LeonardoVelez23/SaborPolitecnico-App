# Paleta de color — SaborHub (app móvil)

Actualización del 01-12-2026 (antes crema clásica / verde abeto / rojo tomate): la marca usa **blanco piedra cálido**, **carbón cálido** y **naranja brasa** con la regla **60 / 30 / 10**, pensada para una app multi-restaurante donde las fotos de la comida son las protagonistas.

| Rol | Color | Hex | Proporción | Dónde |
|---|---|---|---|---|
| Principal | Blanco piedra cálido | `#F6F4F0` / `#FFFFFF` | 60 % | Fondos de pantalla y tarjetas limpias para destacar fotos de platos |
| Secundario | Carbón cálido | `#1C1917` | 30 % | Botones principales, foco, navegación seleccionada, enlaces, títulos destacados |
| Acento | Naranja brasa | `#C8431B` | 10 % | Solo lo que debe llamar la atención: contador del carrito, precios, totales e íconos destacados |

## Reglas de uso

- **El naranja brasa es escaso.** Solo va en el contador del carrito (`highlight`), en el asa del logo y en precios/totales (`highlightText`). No se usa en botones secundarios, fondos grandes ni para errores.
- **Los errores no son naranja brasa.** `danger` es un carmesí frío (`#B41E32`) para que "comprar" no se confunda con "algo salió mal".
- **Texto en naranja brasa**: para precios y montos se usa `highlightText` `#B33814` (6,0:1 sobre tarjetas blancas y 5,5:1 sobre fondo piedra).
- **Éxito en verde albahaca**: `#1F633F` en claro (`#6BD19A` en oscuro) para estados como «Abierto» o «Listo».
- **Botón principal**: fondo carbón cálido con texto blanco cálido (16,6:1).

## Tokens (`AppPalette`)

| Token | Claro | Oscuro | Uso |
|---|---|---|---|
| `bgPrimary` | `#F6F4F0` | `#121110` | Fondo de pantallas (Scaffold) |
| `bgSecondary` | `#FFFFFF` | `#1C1917` | Tarjetas, AppBar, inputs, barra de navegación |
| `bgTertiary` | `#EBE7E0` | `#292524` | Fondos alternos, chips |
| `accent` | `#1C1917` | `#F5F3EF` | Color de marca: botones, foco, enlaces, ítem activo |
| `onAccent` | `#FAF9F7` | `#1C1917` | Texto e íconos sobre `accent` |
| `accentLight` | `#44403C` | `#C7C1B8` | Acento secundario |
| `accentMuted` | carbón 8 % | hueso 14 % | Fondos suaves de acento, indicador de navegación |
| `highlight` | `#C8431B` | `#F2663B` | Acento naranja brasa en rellenos (insignias, íconos destacados, asa del logo); blanco encima 4,91:1 |
| `onHighlight` | `#FFFFFF` | `#121110` | Texto sobre `highlight` (contador del carrito) |
| `highlightText` | `#B33814` | `#FF8C66` | Precios y totales (texto en tono brasa) |
| `highlightMuted` | brasa 12 % | brasa 18 % | Fondos suaves de acento |
| `textPrimary` | `#1C1917` | `#F5F3EF` | Texto principal |
| `textSecondary` | `#57534E` | `#C7C1B8` | Texto secundario |
| `textMuted` | `#6B6660` | `#A39C93` | Placeholders, texto tenue |
| `border` | `#E2DDD5` | `#332E2B` | Divisores y tarjetas |
| `borderStrong` | `#7D766D` | `#8C857B` | Contorno de campos y controles (≥3:1 sobre los fondos, WCAG 1.4.11) |
| `success` | `#1F633F` | `#6BD19A` | Éxito / «Abierto» (≥4,5:1 sobre `successMuted`) |
| `warning` | `#8A4B08` | `#F4BC5E` | Advertencia (≥4,5:1 sobre `warningMuted`) |
| `danger` | `#B41E32` | `#FF8FA0` | Error / eliminar (carmesí frío) |
| `onDanger` | `#FFFFFF` | `#121110` | Texto sobre `danger` |
| `info` | `#1D568C` | `#8BBCF0` | Información (≥4,5:1 sobre `infoMuted`) |
| `disabledBg` / `disabledText` | `#E5E0D8` / `#6E6860` | `#2E2A27` / `#9E978E` | Botón deshabilitado |

Los estados tienen variante `...Muted` (≈10 % claro, ≈15 % oscuro) para fondos.

**Tema oscuro**: fondos carbón cálido / obsidiana; hueso cálido pasa a ser el color de marca (`accent`) y el naranja brasa se ilumina para mantener el contraste.

## Contraste verificado (WCAG 2.2)

| Par | Claro | Oscuro | Mínimo |
|---|---|---|---|
| `textPrimary` / `bgPrimary` | 15,9 | 17,0 | 4,5 |
| `textSecondary` / `bgPrimary` | 7,0 | 10,6 | 4,5 |
| `textMuted` / `bgPrimary` | 5,2 | 7,0 | 4,5 |
| `accent` / `bgPrimary` | 15,9 | 17,0 | 4,5 |
| `onAccent` / `accent` | 16,6 | 15,8 | 4,5 |
| `highlightText` / `bgSecondary` | 6,0 | 7,7 | 4,5 |
| `highlight` / `bgPrimary` (no texto) | 4,5 | 6,1 | 3,0 |
| `onHighlight` / `highlight` (contador) | 4,9 | 6,1 | 4,5 |
| `danger` / `bgSecondary` | 6,6 | 8,1 | 4,5 |
| `onDanger` / `danger` | 6,6 | 8,7 | 4,5 |

## Pendiente

- El módulo de administración (`admin/`) debe usar estos mismos tokens cuando se alinee el tema.
