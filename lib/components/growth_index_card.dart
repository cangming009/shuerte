import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class GrowthIndexCard extends StatelessWidget {
  const GrowthIndexCard({
    required this.score,
    required this.deltaLabel,
    this.points = const [0.72, 0.58, 0.64, 0.42, 0.36, 0.22],
    super.key,
  });

  final int score;
  final String deltaLabel;
  final List<double> points;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5377FF), Color(0xFF2F55E8)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.alpha(Colors.white, 0.28)),
        boxShadow: [
          BoxShadow(
            color: AppColors.alpha(AppColors.primary, 0.26),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '专注成长指数',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.alpha(Colors.white, 0.18),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.alpha(Colors.white, 0.22),
                  ),
                ),
                child: Text(
                  deltaLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$score',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 56,
                  height: 0.95,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 10),
              const Padding(
                padding: EdgeInsets.only(bottom: 5),
                child: Text(
                  '分',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.star_rounded,
                color: AppColors.yellow,
                size: 34,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 72,
            child: CustomPaint(
              painter: _TrendPainter(points),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('5/15', style: _AxisTextStyle()),
              Text('5/16', style: _AxisTextStyle()),
              Text('5/17', style: _AxisTextStyle()),
              Text('5/18', style: _AxisTextStyle()),
              Text('5/19', style: _AxisTextStyle()),
              Text('今天', style: _AxisTextStyle()),
            ],
          ),
        ],
      ),
    );
  }
}

class _AxisTextStyle extends TextStyle {
  const _AxisTextStyle()
      : super(
          color: const Color(0xCCFFFFFF),
          fontSize: 10,
          fontWeight: FontWeight.w700,
        );
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter(this.normalizedPoints);

  final List<double> normalizedPoints;

  @override
  void paint(Canvas canvas, Size size) {
    final source = normalizedPoints.isEmpty
        ? const [0.72, 0.58, 0.64, 0.42, 0.36, 0.22]
        : normalizedPoints;
    final points = List<Offset>.generate(source.length, (index) {
      final dx =
          source.length == 1 ? 0.0 : size.width * index / (source.length - 1);
      return Offset(dx, size.height * source[index].clamp(0.08, 0.92));
    });

    final gridPaint = Paint()
      ..color = AppColors.alpha(Colors.white, 0.18)
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i += 1) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }

    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.alpha(Colors.white, 0.18),
          AppColors.alpha(Colors.white, 0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fill, fillPaint);

    final linePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 3;
    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()..color = Colors.white;
    final dotBorder = Paint()
      ..color = AppColors.yellow
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final point in points) {
      canvas.drawCircle(point, 4, dotPaint);
      canvas.drawCircle(point, 4, dotBorder);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) {
    return oldDelegate.normalizedPoints != normalizedPoints;
  }
}
