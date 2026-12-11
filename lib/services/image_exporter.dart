import 'dart:typed_data';
import 'image_exporter_stub.dart'
    if (dart.library.io) 'image_exporter_native.dart'
    if (dart.library.html) 'image_exporter_web.dart';

class ImageExporter {
  static Future<void> saveToGallery(
      Uint8List pngBytes, String projectName) async {
    await ImageExporterPlatform.save(pngBytes, projectName);
  }
}
