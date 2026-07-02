import 'dart:typed_data';

/// Non-web stub — mobile implementation TODO when emulator is available.
void previewFileBytes(Uint8List bytes, String mimeType) {
  throw UnsupportedError('previewFileBytes is only supported on web');
}

void downloadFileBytes(
  Uint8List bytes,
  String mimeType,
  String fileName,
) {
  throw UnsupportedError('downloadFileBytes is only supported on web');
}

void downloadTextFile(String content, String fileName) {
  throw UnsupportedError('downloadTextFile is only supported on web');
}
