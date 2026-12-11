import 'dart:typed_data';
import 'package:web/web.dart' as web;
import 'dart:js_interop';

class ImageExporterPlatform {
  static Future<void> save(Uint8List pngBytes, String projectName) async {
    final safeName = projectName
        .replaceAll(RegExp(r'[^\w\u0600-\u06FF]+'), '_')
        .trim();
    final fileName = '${safeName}_${DateTime.now().millisecondsSinceEpoch}.png';

    final blob = web.Blob([pngBytes.toJS].toJS, web.BlobPropertyBag(type: 'image/png'));
    final url = web.URL.createObjectURL(blob);

    final anchor = web.document.createElement('a') as web.HTMLAnchorElement
      ..href = url
      ..style.display = 'none'
      ..download = fileName;

    web.document.body?.appendChild(anchor);
    anchor.click();
    web.document.body?.removeChild(anchor);
    web.URL.revokeObjectURL(url);
  }
}
