import 'package:flutter/material.dart';
import 'package:qr/qr.dart';

class PosterQr extends StatelessWidget {
  const PosterQr({super.key, required this.data, this.size = 60});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: '演出信息二维码',
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _QrPainter(data)),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data);

  final String data;
  late final QrImage image = QrImage(
    QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M),
  );

  @override
  void paint(Canvas canvas, Size size) {
    const quietZone = 4;
    final module = size.shortestSide / (image.moduleCount + 2 * quietZone);
    final ink = Paint()
      ..color = const Color(0xFF151418)
      ..isAntiAlias = false;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    for (var row = 0; row < image.moduleCount; row++) {
      for (var col = 0; col < image.moduleCount; col++) {
        if (image.isDark(row, col)) {
          canvas.drawRect(
            Rect.fromLTWH((col + quietZone) * module,
                (row + quietZone) * module, module, module),
            ink,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) => oldDelegate.data != data;
}
