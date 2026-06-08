import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'soft_card.dart';

class TrendChartCard extends StatelessWidget {
  const TrendChartCard({
    required this.title,
    required this.value,
    required this.color,
    super.key,
  });

  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 82,
            child: CustomPaint(
              painter: _SmallTrendPainter(color),
              size: Size.infinite,
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallTrendPainter extends CustomPainter {
  const _SmallTrendPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final points = <Offset>[
      Offset(0, size.height * 0.68),
      Offset(size.width * 0.16, size.height * 0.46),
      Offset(size.width * 0.32, size.height * 0.56),
      Offset(size.width * 0.5, size.height * 0.32),
      Offset(size.width * 0.66, size.height * 0.42),
      Offset(size.width * 0.82, size.height * 0.28),
      Offset(size.width, size.height * 0.2),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }

    final gridPaint = Paint()
      ..color = AppColors.alpha(AppColors.border, 0.75)
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i += 1) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.6;
    canvas.drawPath(path, paint);

    final dotFill = Paint()..color = Colors.white;
    final dotBorder = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final point in points) {
      canvas.drawCircle(point, 3.6, dotFill);
      canvas.drawCircle(point, 3.6, dotBorder);
    }
  }

  @override
  bool shouldRepaint(covariant _SmallTrendPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
