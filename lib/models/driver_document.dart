import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Keep the validated bytes so the upload does not need to reopen a temporary file.
class DriverDocument {
  const DriverDocument._(this.name, this.bytes);

  static const _extensions = ['jpg', 'jpeg', 'png'];
  static const _maxBytes = 2 * 1024 * 1024;
  static const _tooLarge = 'Ukuran foto maksimal 2 MB.';

  final String name;
  final Uint8List bytes;

  static Future<DriverDocument?> pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: _extensions,
    );
    if (file == null) return null;
    if ((file.lengthSync() ?? 0) > _maxBytes) {
      throw const FormatException(_tooLarge);
    }
    return fromStream(file.name, file.readAsByteStream());
  }

  static Future<DriverDocument> fromStream(
    String name,
    Stream<Uint8List> chunks,
  ) async {
    if (!name.contains('.') ||
        !_extensions.contains(name.split('.').last.toLowerCase())) {
      throw const FormatException('Pilih foto JPG, JPEG, atau PNG.');
    }
    final data = BytesBuilder();
    await for (final chunk in chunks) {
      if (data.length + chunk.length > _maxBytes) {
        throw const FormatException(_tooLarge);
      }
      data.add(chunk);
    }
    if (data.isEmpty) throw const FormatException('Berkas foto kosong.');
    return DriverDocument._(name, data.takeBytes());
  }
}
