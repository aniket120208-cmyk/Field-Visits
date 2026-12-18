import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class StorefrontArt extends StatelessWidget {
  const StorefrontArt({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 200,
      height: 136,
      child: CustomPaint(painter: _StorefrontPainter()),
    );
  }
}

class _StorefrontPainter extends CustomPainter {
  const _StorefrontPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 200;
    final scaleY = size.height / 136;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final sunPaint = Paint()..color = AppColors.gold.withValues(alpha: 0.9);
    canvas.drawCircle(const Offset(169, 23), 9, sunPaint);

    final cloudPaint = Paint()..color = const Color(0xFFECE4D6);
    canvas.drawCircle(const Offset(35, 25), 7, cloudPaint);
    canvas.drawCircle(const Offset(46, 21), 9, cloudPaint);
    canvas.drawCircle(const Offset(57, 26), 6, cloudPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(29, 25, 34, 8),
        const Radius.circular(4),
      ),
      cloudPaint,
    );

    canvas.drawOval(
      const Rect.fromLTWH(26, 116, 148, 11),
      Paint()..color = AppColors.ink.withValues(alpha: 0.08),
    );

    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(38, 48, 124, 71),
      const Radius.circular(5),
    );
    canvas.drawRRect(body, Paint()..color = AppColors.card);
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = AppColors.lineStrong,
    );

    final window = RRect.fromRectAndRadius(
      const Rect.fromLTWH(52, 78, 54, 30),
      const Radius.circular(4),
    );
    canvas.drawRRect(window, Paint()..color = AppColors.blueBg);
    canvas.drawRRect(
      window,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.forest,
    );

    final mullion = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.5)
      ..strokeWidth = 1.5;
    canvas.drawLine(const Offset(79, 80), const Offset(79, 106), mullion);
    canvas.drawLine(const Offset(53, 93), const Offset(105, 93), mullion);

    final jarPaint = Paint()..color = AppColors.terracotta;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(60, 97, 8, 8),
        const Radius.circular(2),
      ),
      jarPaint,
    );
    final jarPaintTwo = Paint()..color = AppColors.gold;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(90, 95, 7, 10),
        const Radius.circular(2),
      ),
      jarPaintTwo,
    );

    final door = RRect.fromRectAndRadius(
      const Rect.fromLTWH(118, 76, 27, 43),
      const Radius.circular(4),
    );
    canvas.drawRRect(door, Paint()..color = AppColors.forestDark);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(123, 81, 17, 15),
        const Radius.circular(2),
      ),
      Paint()..color = AppColors.greenBg,
    );
    canvas.drawCircle(
      const Offset(140.5, 101),
      1.8,
      Paint()..color = AppColors.gold,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(114, 117, 35, 4),
        const Radius.circular(2),
      ),
      Paint()..color = AppColors.lineStrong,
    );

    final stripes = [
      AppColors.forest,
      const Color(0xFFF5E7CC),
      AppColors.forest,
      const Color(0xFFF5E7CC),
      AppColors.forest,
      const Color(0xFFF5E7CC),
      AppColors.forest,
      const Color(0xFFF5E7CC),
    ];
    const awningLeft = 29.0;
    const awningWidth = 142.0;
    final stripeWidth = awningWidth / stripes.length;
    final awning = RRect.fromRectAndCorners(
      const Rect.fromLTWH(awningLeft, 36, awningWidth, 29),
      topLeft: const Radius.circular(9),
      topRight: const Radius.circular(9),
    );

    canvas.save();
    canvas.clipRRect(awning);
    for (var index = 0; index < stripes.length; index++) {
      canvas.drawRect(
        Rect.fromLTWH(
          awningLeft + stripeWidth * index,
          36,
          stripeWidth + 0.5,
          29,
        ),
        Paint()..color = stripes[index],
      );
    }
    canvas.drawRect(
      const Rect.fromLTWH(awningLeft, 36, awningWidth, 5),
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );
    canvas.restore();

    for (var index = 0; index < stripes.length; index++) {
      canvas.drawCircle(
        Offset(awningLeft + stripeWidth * (index + 0.5), 65),
        stripeWidth / 2,
        Paint()..color = stripes[index],
      );
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(163, 111, 14, 11),
        const Radius.circular(2),
      ),
      Paint()..color = AppColors.terracotta,
    );
    _drawLeaf(canvas, const Offset(169, 101), -0.42, AppColors.moss);
    _drawLeaf(canvas, const Offset(172, 98), -0.05, AppColors.forest);
    _drawLeaf(canvas, const Offset(176, 100), 0.38, AppColors.moss);

    final ground = Paint()
      ..color = AppColors.lineStrong
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(22, 124), const Offset(186, 124), ground);

    canvas.restore();
  }

  void _drawLeaf(Canvas canvas, Offset center, double angle, Color color) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 7.5, height: 19),
      Paint()..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StorefrontPainter oldDelegate) => false;
}
