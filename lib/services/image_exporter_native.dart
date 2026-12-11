import 'dart:typed_data';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:permission_handler/permission_handler.dart';

class ImageExporterPlatform {
  static Future<void> save(Uint8List pngBytes, String projectName) async {
    final status = await Permission.photos.request();
    if (status.isDenied || status.isPermanentlyDenied) {
      final storageStatus = await Permission.storage.request();
      if (storageStatus.isDenied || storageStatus.isPermanentlyDenied) {
        throw Exception('لم يتم منح إذن الوصول للمعرض');
      }
    }
    final safeName = projectName
        .replaceAll(RegExp(r'[^\w\u0600-\u06FF]+'), '_')
        .trim();
    final fileName = '${safeName}_${DateTime.now().millisecondsSinceEpoch}.png';
    await ImageGallerySaver.saveImage(
      pngBytes,
      name: fileName,
      quality: 100,
    );
  }
}
