import 'package:flutter/foundation.dart';

/// Créditos de las fotos de producto (`assets/images/productos/`).
///
/// Vienen de Wikimedia Commons con licencias libres; las CC BY y CC BY-SA
/// exigen mostrar autor y licencia; se registran en el `LicenseRegistry`
/// (desde el 24-11-2026 Perfil ya no muestra la página de licencias). Las fotos se
/// recortaron a 600×600 y se convirtieron a WebP.
/// Lista completa: `CREDITOS_IMAGENES.md`.
abstract final class ImageCredits {
  static const String package = 'Fotos de productos (Wikimedia Commons)';

  static const List<
    (String archivo, String autor, String licencia, String fuente)
  >
  all = [
    (
      'empanadas_de_carne.webp',
      'Horacio Cambeiro',
      'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Bandeja_de_empanadas_argentinas_de_carne_fritas_servidas_con_limones.jpg',
    ),
    (
      'tequenos_de_queso.webp',
      'Rodolfo pimentel',
      'CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Teque%C3%B1os_Venezolanos.jpg',
    ),
    (
      'nachos_supremos.webp',
      'Missvain',
      'CC BY 4.0',
      'https://commons.wikimedia.org/wiki/File:Nachos_at_Maya_Restaurant_-_2021-10-03_-_Sarah_Stierch.jpg',
    ),
    (
      'canastitas_de_verde_con_camaron.webp',
      'Arlene Campusano',
      'CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Tostones_rellenos_con_camarones.jpg',
    ),
    (
      'alitas_bbq_artesanales.webp',
      'Packer1028',
      'CC0',
      'https://commons.wikimedia.org/wiki/File:Boneless_chicken_wings_and_fries.jpg',
    ),
    (
      'bandeja_paisa.webp',
      'Digitalizando el pasado',
      'CC BY-SA 2.0',
      'https://commons.wikimedia.org/wiki/File:Bandeja_Paisa_(32158390698).jpg',
    ),
    (
      'lomo_saltado_criollo.webp',
      'WikiHes',
      'CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Lomo-saltado-perudelights.jpg',
    ),
    (
      'churrasco_politecnico.webp',
      'Dtarazona',
      'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Bisteck_a_lo_pobre_2.JPG',
    ),
    (
      'seco_de_chivo_tradicional.webp',
      'Kevinmero',
      'CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Seco_de_chivo_(gastronom%C3%ADa_Ecuatoriana).jpg',
    ),
    (
      'pollo_a_la_plancha_con_champinones.webp',
      'Jon Sullivan',
      'Public domain',
      'https://commons.wikimedia.org/wiki/File:Chicken_mushrooms_sauces.jpg',
    ),
    (
      'hamburguesa_especial_sabor_poli.webp',
      'Zankopedia',
      'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Bacon_cheeseburger.JPG',
    ),
    (
      'flan_de_caramelo_casero.webp',
      'Juan Emilio Prades Bel',
      'CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Postre_dulce,_flan_con_caramelo.jpg',
    ),
    (
      'cheesecake_de_frutos_rojos.webp',
      'Rexness',
      'CC BY-SA 2.0',
      'https://commons.wikimedia.org/wiki/File:Berry_Cheesecake_(7263633496).jpg',
    ),
    (
      'volcan_de_chocolate.webp',
      'sanctumsolitude',
      'CC BY 2.0',
      'https://commons.wikimedia.org/wiki/File:Chocolate_lava_cake.jpg',
    ),
    (
      'tres_leches_de_maracuya.webp',
      'Struppig taucher',
      'CC BY 4.0',
      'https://commons.wikimedia.org/wiki/File:Tres_leches_cake,_Germany.jpg',
    ),
    (
      'helado_artesanal_de_paila.webp',
      'Remux',
      'CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Helado_de_paila_03.jpg',
    ),
    (
      'limonada_de_coco_frappe.webp',
      'Caldobasico',
      'CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Limonada_de_coco.jpg',
    ),
    (
      'jugo_natural_de_maracuya.webp',
      'Dr. Chinchu C.',
      'CC BY-SA 4.0',
      'https://commons.wikimedia.org/wiki/File:Passion_Fruit_juice.jpg',
    ),
    (
      'chicha_morada_tradicional.webp',
      'young shanahan from Bogotá, Colombia',
      'CC BY 2.0',
      'https://commons.wikimedia.org/wiki/File:Chicha_Morada_2017.jpg',
    ),
    (
      'cerveza_artesanal_poli_ipa.webp',
      'Zuffe',
      'CC BY-SA 3.0',
      'https://commons.wikimedia.org/wiki/File:Pilsner.jpg',
    ),
    (
      'cafe_espresso_doble.webp',
      'Berthold Werner',
      'Public domain',
      'https://commons.wikimedia.org/wiki/File:Espresso_BW_1.jpg',
    ),
    (
      'te_helado_de_durazno.webp',
      'Renee Comet (photographer)',
      'Public domain',
      'https://commons.wikimedia.org/wiki/File:NCI_iced_tea.jpg',
    ),
  ];
}

/// Una entrada por foto en la página de licencias (`showLicensePage`).
Stream<LicenseEntry> imageCreditLicenses() async* {
  for (final (archivo, autor, licencia, fuente) in ImageCredits.all) {
    yield LicenseEntryWithLineBreaks([
      ImageCredits.package,
    ], '$archivo\nAutor: $autor\nLicencia: $licencia\nFuente: $fuente');
  }
}
