# Ficha de Google Play

- `listing_es.md` / `listing_en.md`: nombre, descripción corta y descripción completa (con los límites de Play).
- `data_safety.md`: borrador del formulario «Seguridad de los datos», sacado de la política de privacidad y del código.
- `screenshots/`: 6 capturas de teléfono de 1080 × 1920 px (9:16), tema claro, en español: Locales, Menú, Carrito, Detalle del pedido, Perfil y Login. Datos de ejemplo; el mapa sale sin teselas (las de OpenStreetMap no se descargan en las pruebas).

## Regenerar las capturas

```bash
./tool/store_screenshots.sh
```

Descarga una vez la fuente Inter a `build/store_fonts/` (la app la toma de Google Fonts en tiempo de ejecución) y ejecuta `test/store/store_screenshots_test.dart` con `--update-goldens`. Ese test se salta en la suite normal (`flutter test`) salvo con `STORE_SCREENSHOTS=1`. Los datos de ejemplo están al inicio del test. Los mensajes «google_fonts was unable to load font» del log son esperados (no hay red en las pruebas; la fuente ya está cargada).
