    import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0xFFD1DFE9)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (var i = 1; i < 5; i++) {
      final x = size.width * i / 5;
      final y = size.height * i / 5;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final path = Path()
      ..moveTo(size.width * .12, size.height * .82)
      ..cubicTo(size.width * .28, size.height * .62,
          size.width * .38, size.height * .72, size.width * .49, size.height * .45)
      ..cubicTo(size.width * .62, size.height * .20,
          size.width * .75, size.height * .30, size.width * .84, size.height * .12);

    canvas.drawPath(path, Paint()
      ..color = AppColors.primaryBlue
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke);

    canvas.drawCircle(Offset(size.width * .12, size.height * .82), 8,
        Paint()..color = AppColors.green);
    canvas.drawCircle(Offset(size.width * .84, size.height * .12), 8,
        Paint()..color = const Color(0xFFE35E55));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
