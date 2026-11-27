import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

Future<String?> saveExportedFile({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) async {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    final outputPath = await FilePicker.platform.saveFile(
      dialogTitle: 'Simpan File',
      fileName: fileName,
    );
    if (outputPath == null) return null;
    final file = File(outputPath);
    await file.writeAsBytes(bytes, flush: true);
    return outputPath;
  }

  // Android / iOS: simpan ke folder dokumen aplikasi lalu tawarkan share/simpan
  final dir = await getApplicationDocumentsDirectory();
  final filePath = '${dir.path}${Platform.pathSeparator}$fileName';
  final file = File(filePath);
  await file.writeAsBytes(bytes, flush: true);

  await Share.shareXFiles(
    [XFile(filePath, mimeType: mimeType)],
    text: 'Ekspor $fileName',
  );
  return filePath;
}
