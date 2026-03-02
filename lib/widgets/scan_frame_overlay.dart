import 'package:flutter/material.dart';

class ScanFrameOverlay extends StatelessWidget {
  const ScanFrameOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: ScanFramePainter(),
        size: Size.infinite,
      ),
    );
  }
}

class ScanFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cornerLength = 32.0;
    const strokeWidth = 3.0;
    const color = Color(0x80FFFFFF);

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final inset = 24.0;

    // Top-left corner
    canvas.drawPath(
      Path()
        ..moveTo(inset, inset + cornerLength)
        ..lineTo(inset, inset)
        ..lineTo(inset + cornerLength, inset),
      paint,
    );

    // Top-right corner
    canvas.drawPath(
      Path()
        ..moveTo(size.width - inset - cornerLength, inset)
        ..lineTo(size.width - inset, inset)
        ..lineTo(size.width - inset, inset + cornerLength),
      paint,
    );

    // Bottom-left corner
    canvas.drawPath(
      Path()
        ..moveTo(inset, size.height - inset - cornerLength)
        ..lineTo(inset, size.height - inset)
        ..lineTo(inset + cornerLength, size.height - inset),
      paint,
    );

    // Bottom-right corner
    canvas.drawPath(
      Path()
        ..moveTo(size.width - inset - cornerLength, size.height - inset)
        ..lineTo(size.width - inset, size.height - inset)
        ..lineTo(size.width - inset, size.height - inset - cornerLength),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
