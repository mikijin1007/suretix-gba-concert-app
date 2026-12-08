import 'dart:typed_data';
import 'dart:ui';

import 'package:share_plus/share_plus.dart';

Future<void> exportPng(Uint8List bytes, String filename, Rect? origin) async {
  await Share.shareXFiles(
    [XFile.fromData(bytes, mimeType: 'image/png')],
    fileNameOverrides: [filename],
    sharePositionOrigin: origin,
  );
}
