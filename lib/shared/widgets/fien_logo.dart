import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The F!en wordmark, with the exact shapes of the design file.
class FienLogo extends StatelessWidget {
  final double height;

  const FienLogo({super.key, this.height = 60});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'F!en',
      image: true,
      child: CustomPaint(
        size: Size(height * _LogoPainter.width / _LogoPainter.height, height),
        // White in the design; dark on the light theme, to stay readable.
        painter: _LogoPainter(Theme.of(context).colorScheme.onSurface),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  // The size of the shapes below, in their own units.
  static const width = 147.95;
  static const height = 47.12;

  final Color letterColor;

  const _LogoPainter(this.letterColor);

  @override
  void paint(Canvas canvas, Size size) {
    final letters = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(0, 46.61)
      ..lineTo(0, 0)
      ..lineTo(35.47, 0)
      ..lineTo(35.47, 9.12)
      ..lineTo(10.64, 9.12)
      ..lineTo(10.64, 19.76)
      ..lineTo(31.67, 19.76)
      ..lineTo(31.67, 28.88)
      ..lineTo(10.64, 28.88)
      ..lineTo(10.64, 46.61)
      ..lineTo(0, 46.61)
      ..close()
      ..moveTo(101.33, 31.67)
      ..lineTo(69.92, 31.67)
      ..cubicTo(70.93, 36.48, 75.24, 39.01, 81.83, 39.01)
      ..cubicTo(87.15, 39.01, 91.45, 37.24, 95.25, 34.45)
      ..lineTo(100.07, 40.79)
      ..cubicTo(95.51, 44.84, 89.17, 47.12, 81.57, 47.12)
      ..cubicTo(67.89, 47.12, 59.03, 40.28, 59.03, 29.13)
      ..cubicTo(59.03, 18.24, 67.64, 10.89, 81.07, 10.89)
      ..cubicTo(94.24, 10.89, 101.84, 18.24, 101.33, 31.67)
      ..close()
      ..moveTo(69.92, 25.08)
      ..lineTo(90.95, 25.08)
      ..cubicTo(90.19, 20.77, 86.64, 18.49, 81.07, 18.49)
      ..cubicTo(75.49, 18.49, 71.44, 20.77, 69.92, 25.08)
      ..close()
      ..moveTo(108.17, 46.61)
      ..lineTo(108.17, 11.91)
      ..lineTo(118.05, 11.91)
      ..lineTo(118.05, 16.72)
      ..cubicTo(121.09, 12.92, 125.65, 10.89, 131.23, 10.89)
      ..cubicTo(141.87, 10.89, 147.95, 16.97, 147.95, 27.36)
      ..lineTo(147.95, 46.61)
      ..lineTo(137.56, 46.61)
      ..lineTo(137.56, 28.88)
      ..cubicTo(137.56, 22.55, 135.03, 19.51, 129.96, 19.51)
      ..cubicTo(123.37, 19.51, 118.56, 24.07, 118.56, 30.4)
      ..lineTo(118.56, 46.61)
      ..lineTo(108.17, 46.61)
      ..close();

    final exclamationMark = Path()
      ..moveTo(47.63, 0)
      ..cubicTo(52.29, 0, 56.07, 3.78, 56.07, 8.44)
      ..cubicTo(56.07, 16.04, 51.43, 25.33, 47.63, 33.19)
      ..cubicTo(43.83, 25.33, 39.18, 16.04, 39.18, 8.44)
      ..cubicTo(39.18, 3.78, 42.96, 0, 47.63, 0)
      ..close()
      ..moveTo(47.63, 46.61)
      ..cubicTo(50.14, 46.61, 52.19, 44.57, 52.19, 42.05)
      ..cubicTo(52.19, 39.53, 50.14, 37.49, 47.63, 37.49)
      ..cubicTo(45.11, 37.49, 43.07, 39.53, 43.07, 42.05)
      ..cubicTo(43.07, 44.57, 45.11, 46.61, 47.63, 46.61)
      ..close();

    canvas.scale(size.width / width, size.height / height);
    canvas.drawPath(letters, Paint()..color = letterColor);
    canvas.drawPath(exclamationMark, Paint()..color = AppTheme.discoveryAccent);
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) =>
      oldDelegate.letterColor != letterColor;
}
