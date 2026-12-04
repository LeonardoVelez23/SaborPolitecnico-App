import 'package:flutter/foundation.dart';

/// Créditos de las fotos de producto (`assets/images/productos/`).
///
/// Desde el 04-12-2026 todas son CC0 o de dominio público (Wikimedia Commons,
/// Flickr, rawpixel y WordPress Photo Directory): ninguna exige mostrar el
/// crédito, pero se conserva el origen y se registran en el `LicenseRegistry`.
/// Las fotos se recortaron a 600×600 y se convirtieron a WebP.
/// Lista completa: `CREDITOS_IMAGENES.md`.
abstract final class ImageCredits {
  static const String package = 'Fotos de productos (CC0 y dominio público)';

  static const List<
    (String archivo, String autor, String licencia, String fuente)
  >
  all = [
    (
      'empanadas_de_carne.webp',
      'MI PERÚ',
      'Dominio público',
      'https://www.flickr.com/photos/134894678@N07/24163074516',
    ),
    (
      'tequenos_de_queso.webp',
      'Benoît Prieur',
      'CC0',
      'https://commons.wikimedia.org/wiki/File:Teque%C3%B1os_v%C3%A9n%C3%A9zu%C3%A9liens_%C3%A0_Arepado_(Lyon),_avril_2019.jpg',
    ),
    (
      'nachos_supremos.webp',
      'Juhele_CZ',
      'CC0',
      'https://www.flickr.com/photos/96541566@N06/54199461622',
    ),
    (
      'canastitas_de_verde_con_camaron.webp',
      'Portorricensis',
      'Dominio público',
      'https://commons.wikimedia.org/wiki/File:Aranitas_tostones.jpg',
    ),
    (
      'alitas_bbq_artesanales.webp',
      'Packer1028',
      'CC0',
      'https://commons.wikimedia.org/wiki/File:Boneless_chicken_wings_and_fries.jpg',
    ),
    (
      'bandeja_paisa.webp',
      'Wilfredo Rodríguez (Wilfredor)',
      'CC0',
      'https://commons.wikimedia.org/wiki/File:Bandeja_paisa,_plato_Colombiano.jpg',
    ),
    (
      'lomo_saltado_criollo.webp',
      'MI PERÚ',
      'Dominio público',
      'https://www.flickr.com/photos/134894678@N07/25528534673',
    ),
    (
      'churrasco_politecnico.webp',
      'Mohammed Kateregga',
      'CC0',
      'https://wordpress.org/photos/photo/5746ad2194/',
    ),
    (
      'seco_de_chivo_tradicional.webp',
      'Dtarazona',
      'Dominio público',
      'https://commons.wikimedia.org/wiki/File:Seco_de_Cabrito.JPG',
    ),
    (
      'pollo_a_la_plancha_con_champinones.webp',
      'Jon Sullivan',
      'Public domain',
      'https://commons.wikimedia.org/wiki/File:Chicken_mushrooms_sauces.jpg',
    ),
    (
      'hamburguesa_especial_sabor_poli.webp',
      'Red Lobster Lover Joe',
      'Dominio público',
      'https://www.flickr.com/photos/164188154@N05/54018783890',
    ),
    (
      'flan_de_caramelo_casero.webp',
      'Sin autor indicado',
      'CC0',
      'https://www.rawpixel.com/image/5960607/free-public-domain-cc0-photo',
    ),
    (
      'cheesecake_de_frutos_rojos.webp',
      'suzyhazelwood',
      'CC0',
      'https://www.flickr.com/photos/139228535@N05/34355029341',
    ),
    (
      'volcan_de_chocolate.webp',
      'sarahstierch',
      'CC0',
      'https://www.flickr.com/photos/7633518@N08/55004427430',
    ),
    (
      'tres_leches_de_maracuya.webp',
      'Swetha B Chandran',
      'CC0',
      'https://wordpress.org/photos/photo/8466aa9356/',
    ),
    (
      'helado_artesanal_de_paila.webp',
      'Dilip Modhavadiya',
      'CC0',
      'https://wordpress.org/photos/photo/7696a70db4/',
    ),
    (
      'limonada_de_coco_frappe.webp',
      'Sin autor indicado',
      'CC0',
      'https://www.rawpixel.com/image/3303699/free-photo-image-cocktail-milk-dessert',
    ),
    (
      'jugo_natural_de_maracuya.webp',
      'Bigul Malayi',
      'CC0',
      'https://wordpress.org/photos/photo/35267e3e92/',
    ),
    (
      'chicha_morada_tradicional.webp',
      'August Dominus',
      'CC0',
      'https://commons.wikimedia.org/wiki/File:Chicha_morada.jpg',
    ),
    (
      'cerveza_artesanal_poli_ipa.webp',
      'Sin autor indicado',
      'CC0',
      'https://www.rawpixel.com/image/5909459/image-background-public-domain-golden',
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
