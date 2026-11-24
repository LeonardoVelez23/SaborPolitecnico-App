# Paleta de color — SaborHub (app móvil)

Decisión del 18-11-2026: la marca usa **crema clásica**, **verde abeto** y **rojo tomate** con la regla **60 / 30 / 10**.

| Rol | Color | Hex | Proporción | Dónde |
|---|---|---|---|---|
| Principal | Crema clásica | `#EEE2CB` | 60 % | Fondos de pantalla y superficies |
| Secundario | Verde abeto | `#1B4532` | 30 % | Botones principales, foco, navegación seleccionada, enlaces, títulos destacados |
| Acento | Rojo tomate | `#EE4129` | 10 % | Solo lo que debe llamar la atención: contador del carrito, precios y totales |

## Reglas de uso

- **El tomate es escaso.** Solo va en el contador del carrito (`highlight`) y en los precios y totales (`highlightText`). No se usa en botones, fondos grandes ni para errores.
- **Los errores no son tomate.** `danger` es un rojo vino (`#9F1D1D`) para que "comprar" no se confunda con "algo salió mal".
- **Texto en tomate**: el tomate puro da 3,0:1 sobre crema (sirve para íconos, insignias y texto grande, no para texto normal). Para precios y montos se usa `highlightText` `#B12A16` (5,1:1).
- **Tomate y verde no van juntos** (2,8:1): nunca texto tomate sobre verde ni al revés.
- **Botón principal**: fondo verde abeto con texto crema claro (9,7:1).

## Tokens (`AppPalette`)

| Token | Claro | Oscuro | Uso |
|---|---|---|---|
| `bgPrimary` | `#EEE2CB` | `#0E1C15` | Fondo de pantallas (Scaffold) |
| `bgSecondary` | `#F8F2E6` | `#15281E` | Tarjetas, AppBar, inputs, barra de navegación |
| `bgTertiary` | `#E3D3B4` | `#1F3629` | Fondos alternos, chips |
| `accent` | `#1B4532` | `#EEE2CB` | Color de marca: botones, foco, enlaces, ítem activo |
| `onAccent` | `#F8F2E6` | `#1B4532` | Texto e íconos sobre `accent` |
| `accentLight` | `#2F6B4D` | `#A9C7B5` | Acento secundario |
| `accentMuted` | verde 10 % | crema 16 % | Fondos suaves de acento, indicador de navegación |
| `highlight` | `#D9361F` | `#F2553D` | Acento tomate en rellenos (insignias, íconos destacados); blanco encima 4,67:1. El tomate puro `#EE4129` queda en el logo |
| `onHighlight` | `#FFFFFF` | `#0E1C15` | Texto sobre `highlight` (contador del carrito) |
| `highlightText` | `#B12A16` | `#FF8470` | Precios y totales (texto en tono tomate) |
| `highlightMuted` | tomate 12 % | tomate 18 % | Fondos suaves de acento tomate |
| `textPrimary` | `#1F2A24` | `#F1E9DA` | Texto principal |
| `textSecondary` | `#4B5A50` | `#C4BBA8` | Texto secundario |
| `textMuted` | `#5A6559` | `#A39B88` | Placeholders, texto tenue |
| `border` | `#CDBB97` | `#35503F` | Divisores y tarjetas |
| `borderStrong` | `#857452` | `#6A8A76` | Contorno de campos y controles (≥3:1 sobre los fondos, WCAG 1.4.11) |
| `success` | `#215F3A` | `#6CC795` | Éxito (≥4,5:1 sobre `successMuted`) |
| `warning` | `#7F4A00` | `#F2B65A` | Advertencia (≥4,5:1 sobre `warningMuted`) |
| `danger` | `#9F1D1D` | `#FF9A90` | Error / eliminar |
| `info` | `#22558F` | `#8BBCEB` | Información (≥4,5:1 sobre `infoMuted`) |
| `disabledBg` / `disabledText` | `#DDD1BA` / `#625B4C` | `#2C4436` / `#9A9484` | Botón deshabilitado |

Los estados tienen variante `...Muted` (≈10 % claro, ≈15 % oscuro) para fondos.

**Tema oscuro**: fondos verde abeto muy oscuros; la crema pasa a ser el color de marca (`accent`) y el tomate se aclara un poco para mantener el contraste.

## Contraste verificado (WCAG 2.2)

| Par | Claro | Oscuro | Mínimo |
|---|---|---|---|
| `textPrimary` / `bgPrimary` | 11,6 | 14,6 | 4,5 |
| `textSecondary` / `bgPrimary` | 5,7 | 9,2 | 4,5 |
| `textMuted` / `bgPrimary` | 4,8 | 6,4 | 4,5 |
| `accent` / `bgPrimary` | 8,4 | 13,7 | 4,5 |
| `onAccent` / `accent` | 9,7 | 8,4 | 4,5 |
| `highlightText` / `bgSecondary` | 5,9 | 6,5 | 4,5 |
| `highlight` / `bgPrimary` (no texto) | 3,0 | 5,1 | 3,0 |
| `onHighlight` / `highlight` (contador, texto pequeño en negrita) | 3,9 | 5,1 | 3,0 |
| `danger` / `bgSecondary` | 7,1 | 7,6 | 4,5 |

## Pendiente

- El logo (`SP_logo.jpg`) sigue en azul y naranja: no combina con la paleta nueva. Hace falta una versión del logo en verde abeto / tomate.
- El módulo de administración (`admin/`) debe usar estos mismos tokens cuando se construya.
