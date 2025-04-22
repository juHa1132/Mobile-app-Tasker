import 'dart:math';
import 'package:flutter/material.dart';

class ProgressCircle extends StatelessWidget {
  final double percent;
  final double size;
  final Color progressColor;
  final Color backgroundColor;
  final double strokeWidth;
  final TextStyle? percentTextStyle;

  const ProgressCircle({
    Key? key,
    required this.percent,
    this.size = 100.0,
    this.progressColor = Colors.blue,
    this.backgroundColor = Colors.grey,
    this.strokeWidth = 8.0,
    this.percentTextStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Upewnij się, że procent jest w zakresie 0-100
    final double validPercent = percent.clamp(0.0, 100.0);

    // Oblicz wartość dla CustomPainter (0.0 - 1.0)
    final double progress = validPercent / 100.0;

    // Domyślny styl tekstu, jeśli nie został podany
    final TextStyle textStyle = percentTextStyle ??
        TextStyle(
          fontSize: size / 4,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        );

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Koło postępu
          CustomPaint(
            size: Size(size, size),
            painter: ProgressArcPainter(
              progress: progress,
              progressColor: progressColor,
              backgroundColor: backgroundColor,
              strokeWidth: strokeWidth,
            ),
          ),
          // Tekst z procentem
          Text(
            '${validPercent.toInt()}%',
            style: textStyle,
          ),
        ],
      ),
    );
  }
}

class ProgressArcPainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color backgroundColor;
  final double strokeWidth;

  ProgressArcPainter({
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Środek koła
    final Offset center = Offset(size.width / 2, size.height / 2);
    // Promień koła
    final double radius = min(size.width / 2, size.height / 2) - strokeWidth / 2;

    // Rysowanie tła (pełne koło)
    final Paint backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Rysowanie postępu (łuk)
    final Paint progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Rysujemy łuk od góry (270 stopni) zgodnie z ruchem wskazówek zegara
    final double sweepAngle = 2 * pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2, // Początek łuku (góra)
      sweepAngle, // Kąt łuku (w radianach)
      false, // useCenter
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ProgressArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}