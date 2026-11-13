import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

enum PhotoSource { camera, gallery }

/// Elige o toma una foto y la devuelve reducida (null si se cancela).
typedef PickPhoto = Future<Uint8List?> Function(PhotoSource source);

/// Con `image_picker`: JPEG de máximo 512 px (unos 50–100 KB), dentro del
/// límite de 600 KB del backend.
Future<Uint8List?> pickProfilePhoto(PhotoSource source) async {
  final file = await ImagePicker().pickImage(
    source: switch (source) {
      PhotoSource.camera => ImageSource.camera,
      PhotoSource.gallery => ImageSource.gallery,
    },
    maxWidth: 512,
    maxHeight: 512,
    imageQuality: 80,
    preferredCameraDevice: CameraDevice.front,
  );
  return file?.readAsBytes();
}
