import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'poster_export_native.dart'
    if (dart.library.js_interop) 'poster_export_web.dart' as platform;

/// Captures only the poster inside [posterKey]'s RepaintBoundary.
Future<void> savePosterPng(
  BuildContext context,
  GlobalKey posterKey,
  String filename,
) async {
  await WidgetsBinding.instance.endOfFrame;
  if (!context.mounted) return;
  final boundary = posterKey.currentContext?.findRenderObject();
  if (boundary is! RenderRepaintBoundary || !boundary.hasSize) {
    throw StateError('海报尚未显示');
  }
  final image = await boundary.toImage(pixelRatio: 3);
  try {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) throw StateError('未能生成海报图片');
    if (!context.mounted) return;
    final cleanName =
        filename.trim().replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '-');
    final basename = cleanName.isEmpty ? '穩飛演出海報' : cleanName;
    final pngName =
        basename.toLowerCase().endsWith('.png') ? basename : '$basename.png';
    final box = context.findRenderObject() as RenderBox?;
    final origin =
        box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    await platform.exportPng(
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      pngName,
      origin,
    );
  } finally {
    image.dispose();
  }
}
