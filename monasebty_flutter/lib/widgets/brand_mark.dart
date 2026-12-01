import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/i18n/locale_provider.dart';
import '../core/theme/app_theme.dart';

class MonasebtyLogoPainter extends CustomPainter {
  final Color primaryColor;
  final Color accentColor;

  const MonasebtyLogoPainter({
    this.primaryColor = AppColors.forest,
    this.accentColor = AppColors.gold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 52.0;
    final sy = size.height / 60.0;

    final archPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0 * ((sx + sy) / 2)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final archPath = Path()
      ..moveTo(7 * sx, 50 * sy)
      ..lineTo(7 * sx, 28 * sy)
      ..cubicTo(7 * sx, 19 * sy, 16 * sx, 14 * sy, 26 * sx, 6 * sy)
      ..cubicTo(36 * sx, 14 * sy, 45 * sx, 19 * sy, 45 * sx, 28 * sy)
      ..lineTo(45 * sx, 50 * sy);
    canvas.drawPath(archPath, archPaint);

    final ringLeftPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6 * ((sx + sy) / 2);
    canvas.drawCircle(Offset(21 * sx, 34 * sy), 9 * ((sx + sy) / 2), ringLeftPaint);

    final ringRightPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6 * ((sx + sy) / 2);
    canvas.drawCircle(Offset(31 * sx, 34 * sy), 9 * ((sx + sy) / 2), ringRightPaint);

    final basePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6 * ((sx + sy) / 2)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(19 * sx, 52 * sy), Offset(33 * sx, 52 * sy), basePaint);
  }

  @override
  bool shouldRepaint(covariant MonasebtyLogoPainter oldDelegate) =>
      oldDelegate.primaryColor != primaryColor || oldDelegate.accentColor != accentColor;
}

class BrandMark extends StatelessWidget {
  final double markSize;
  final bool showWordmark;
  final bool inverted;

  const BrandMark({
    super.key,
    this.markSize = 34,
    this.showWordmark = true,
    this.inverted = false,
  });

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>().locale;
    final textColor = inverted ? Colors.white : AppColors.forest;
    final primaryStroke = inverted ? Colors.white : AppColors.forest;
    final primaryName = locale == 'ar' ? 'مناسبتي' : 'Monasebty';
    final secondaryName = locale == 'ar' ? 'Monasebty' : 'مناسبتي';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(markSize * 52 / 60, markSize),
          painter: MonasebtyLogoPainter(
            primaryColor: primaryStroke,
            accentColor: AppColors.gold,
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                primaryName,
                style: AppTheme.displayStyle(
                  locale,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                  height: 1.0,
                ),
              ),
              Text(
                secondaryName,
                style: AppTheme.bodyStyle(
                  locale == 'ar' ? 'en' : 'ar',
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: inverted ? Colors.white70 : AppColors.muted,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
