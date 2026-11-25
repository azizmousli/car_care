import 'dart:math' as math;

import 'package:flutter/material.dart';

class SplashWavePainter extends CustomPainter {
  const SplashWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final topGlow = Paint()
      ..shader =
          const RadialGradient(
            colors: [Color(0x663D8BFF), Color(0x003D8BFF)],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.9, size.height * 0.08),
              radius: size.width * 0.62,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * 0.9, size.height * 0.08),
      size.width * 0.62,
      topGlow,
    );

    final sideGlow = Paint()
      ..shader =
          const RadialGradient(
            colors: [Color(0x442F6FE4), Color(0x002F6FE4)],
          ).createShader(
            Rect.fromCircle(
              center: Offset(0, size.height * 0.42),
              radius: size.width * 0.7,
            ),
          );
    canvas.drawCircle(
      Offset(0, size.height * 0.42),
      size.width * 0.7,
      sideGlow,
    );

    final wave = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.68,
        size.width * 0.58,
        size.height * 0.80,
      )
      ..quadraticBezierTo(
        size.width * 0.86,
        size.height * 0.91,
        size.width,
        size.height * 0.74,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(wave, Paint()..color = const Color(0x660A1C44));

    final waveFront = Path()
      ..moveTo(0, size.height * 0.90)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.78,
        size.width,
        size.height * 0.92,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(waveFront, Paint()..color = const Color(0x551B3E78));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ShieldLogoPainter extends CustomPainter {
  const ShieldLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final shield = Path()
      ..moveTo(size.width * 0.50, size.height * 0.04)
      ..lineTo(size.width * 0.90, size.height * 0.18)
      ..quadraticBezierTo(
        size.width * 0.98,
        size.height * 0.46,
        size.width * 0.86,
        size.height * 0.66,
      )
      ..quadraticBezierTo(
        size.width * 0.72,
        size.height * 0.90,
        size.width * 0.50,
        size.height * 0.98,
      )
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.90,
        size.width * 0.14,
        size.height * 0.66,
      )
      ..quadraticBezierTo(
        size.width * 0.02,
        size.height * 0.46,
        size.width * 0.10,
        size.height * 0.18,
      )
      ..close();

    canvas.drawPath(
      shield.shift(const Offset(0, 10)),
      Paint()
        ..color = const Color(0x552B7FFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );

    canvas.save();
    canvas.clipPath(shield);
    canvas.drawPath(
      shield,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8EC4FF), Color(0xFF2F7BF6), Color(0xFF1450D4)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      shield,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.045
        ..color = Colors.white,
    );
    canvas.restore();

    final car = Paint()..color = Colors.white;
    final roof = Path()
      ..moveTo(size.width * 0.34, size.height * 0.46)
      ..lineTo(size.width * 0.40, size.height * 0.33)
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.26,
        size.width * 0.60,
        size.height * 0.33,
      )
      ..lineTo(size.width * 0.66, size.height * 0.46)
      ..close();
    canvas.drawPath(roof, car);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.22,
          size.height * 0.44,
          size.width * 0.56,
          size.height * 0.20,
        ),
        Radius.circular(size.width * 0.06),
      ),
      car,
    );

    final glass = Paint()..color = const Color(0xFF1B4EAA);
    final windshield = Path()
      ..moveTo(size.width * 0.40, size.height * 0.45)
      ..lineTo(size.width * 0.44, size.height * 0.36)
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.32,
        size.width * 0.56,
        size.height * 0.36,
      )
      ..lineTo(size.width * 0.60, size.height * 0.45)
      ..close();
    canvas.drawPath(windshield, glass);

    final lamp = Paint()..color = const Color(0xFFD7E8FF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.27,
          size.height * 0.50,
          size.width * 0.10,
          size.height * 0.055,
        ),
        const Radius.circular(3),
      ),
      lamp,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.63,
          size.height * 0.50,
          size.width * 0.10,
          size.height * 0.055,
        ),
        const Radius.circular(3),
      ),
      lamp,
    );

    canvas.drawCircle(
      Offset(size.width * 0.33, size.height * 0.66),
      size.width * 0.055,
      car,
    );
    canvas.drawCircle(
      Offset(size.width * 0.67, size.height * 0.66),
      size.width * 0.055,
      car,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SedanPainter extends CustomPainter {
  const SedanPainter({this.color = const Color(0xFF2F80ED)});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.52, h * 0.84),
        width: w * 0.72,
        height: h * 0.12,
      ),
      Paint()
        ..color = const Color(0x33264680)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    final body = Path()
      ..moveTo(w * 0.05, h * 0.58)
      ..quadraticBezierTo(w * 0.10, h * 0.48, w * 0.18, h * 0.46)
      ..lineTo(w * 0.26, h * 0.34)
      ..quadraticBezierTo(w * 0.34, h * 0.18, w * 0.48, h * 0.17)
      ..lineTo(w * 0.64, h * 0.17)
      ..quadraticBezierTo(w * 0.76, h * 0.19, w * 0.82, h * 0.34)
      ..lineTo(w * 0.90, h * 0.46)
      ..quadraticBezierTo(w * 0.99, h * 0.50, w * 0.99, h * 0.60)
      ..lineTo(w * 0.99, h * 0.68)
      ..quadraticBezierTo(w * 0.99, h * 0.76, w * 0.90, h * 0.76)
      ..lineTo(w * 0.12, h * 0.76)
      ..quadraticBezierTo(w * 0.03, h * 0.76, w * 0.03, h * 0.66)
      ..close();
    canvas.drawPath(body, Paint()..color = color);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.20, h * 0.56, w * 0.58, h * 0.045),
        const Radius.circular(6),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );

    final glass = Path()
      ..moveTo(w * 0.32, h * 0.46)
      ..lineTo(w * 0.38, h * 0.26)
      ..quadraticBezierTo(w * 0.46, h * 0.21, w * 0.52, h * 0.21)
      ..lineTo(w * 0.64, h * 0.22)
      ..quadraticBezierTo(w * 0.72, h * 0.25, w * 0.76, h * 0.38)
      ..lineTo(w * 0.78, h * 0.46)
      ..close();
    canvas.drawPath(glass, Paint()..color = const Color(0xFFD7ECFF));
    canvas.drawLine(
      Offset(w * 0.55, h * 0.22),
      Offset(w * 0.53, h * 0.46),
      Paint()
        ..color = color
        ..strokeWidth = math.max(2, w * 0.018)
        ..strokeCap = StrokeCap.round,
    );

    void wheel(double cx) {
      canvas.drawCircle(
        Offset(cx, h * 0.74),
        w * 0.085,
        Paint()..color = const Color(0xFF1C2838),
      );
      canvas.drawCircle(
        Offset(cx, h * 0.74),
        w * 0.048,
        Paint()..color = const Color(0xFF9BB0C6),
      );
      canvas.drawCircle(
        Offset(cx, h * 0.74),
        w * 0.018,
        Paint()..color = const Color(0xFFEAF3FB),
      );
    }

    wheel(w * 0.28);
    wheel(w * 0.75);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.90, h * 0.52, w * 0.055, h * 0.07),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFFE08A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.055, h * 0.52, w * 0.03, h * 0.08),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFFF5A6A),
    );
  }

  @override
  bool shouldRepaint(covariant SedanPainter oldDelegate) =>
      oldDelegate.color != color;
}

class RoadPainter extends CustomPainter {
  const RoadPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(-size.width * 0.05, size.height * 0.28)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.05,
        size.width * 0.62,
        size.height * 0.42,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.70,
        size.width * 1.05,
        size.height * 0.58,
      );

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.height * 0.42
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFD9EAF8),
    );

    final metric = path.computeMetrics().first;
    var distance = 0.0;
    const dash = 12.0;
    const gap = 10.0;
    final dashPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = Colors.white;
    while (distance < metric.length) {
      canvas.drawPath(
        metric.extractPath(distance, math.min(distance + dash, metric.length)),
        dashPaint,
      );
      distance += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SkylinePainter extends CustomPainter {
  const SkylinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const heights = [0.42, 0.62, 0.48, 0.78, 0.55, 0.7, 0.4, 0.58, 0.46];
    final band = size.width / heights.length;
    final paint = Paint()..color = const Color(0xFFC5DDF3);
    final window = Paint()..color = const Color(0xFFEAF5FF);
    for (var i = 0; i < heights.length; i++) {
      final buildingHeight = size.height * heights[i];
      final rect = Rect.fromLTWH(
        i * band + 3,
        size.height - buildingHeight,
        band - 6,
        buildingHeight,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        paint,
      );
      for (var y = rect.top + 8; y < rect.bottom - 8; y += 11) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(rect.left + 4, y, 4, 5),
            const Radius.circular(1),
          ),
          window,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RoutePainter extends CustomPainter {
  const RoutePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.18, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.62,
        size.width * 0.46,
        size.height * 0.46,
      );
    final metric = path.computeMetrics().first;
    var distance = 0.0;
    final dot = Paint()..color = const Color(0xFF2F7BF6);
    while (distance < metric.length) {
      final tangent = metric.getTangentForOffset(distance);
      if (tangent != null) {
        canvas.drawCircle(tangent.position, 2.2, dot);
      }
      distance += 9;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GaugePainter extends CustomPainter {
  const GaugePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 8;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const start = -math.pi * 0.78;
    const sweep = math.pi * 1.56;

    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFE4EEF8),
    );
    canvas.drawArc(
      rect,
      start,
      sweep * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [Color(0xFF8EBEFF), Color(0xFF2F7BF6)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant GaugePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
