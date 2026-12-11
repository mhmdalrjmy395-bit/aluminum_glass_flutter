import 'dart:typed_data';

class ImageExporterPlatform {
  static Future<void> save(Uint8List pngBytes, String projectName) async {
    throw UnsupportedError('Cannot save image on this platform.');
  }
}
