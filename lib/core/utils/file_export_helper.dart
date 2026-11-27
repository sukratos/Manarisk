import 'dart:typed_data';
import 'file_export_io.dart' if (dart.library.js_interop) 'file_export_web.dart'
    as impl;

/// Menyimpan/mengunduh file lintas platform:
/// - Web: langsung mengunduh melalui browser
/// - Windows: membuka dialog "Save As" native
/// - Android: menyimpan & membuka Share Sheet agar bisa disimpan/dikirim
Future<String?> saveExportedFile({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) {
  return impl.saveExportedFile(
    bytes: bytes,
    fileName: fileName,
    mimeType: mimeType,
  );
}
