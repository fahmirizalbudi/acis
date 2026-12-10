import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class IndonesianFlagIcon extends StatelessWidget {
  const IndonesianFlagIcon({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE6E8E7), width: 1),
      ),
      child: ClipOval(
        child: Column(
          children: [
            Expanded(child: Container(color: AppColors.flagRed)),
            Expanded(child: Container(color: AppColors.surfaceWhite)),
          ],
        ),
      ),
    );
  }
}

class AmazonLogoMark extends StatelessWidget {
  const AmazonLogoMark({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _AmazonLogoPainter()),
    );
  }
}

class _AmazonLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 24.0;
    final scaleY = size.height / 24.0;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'a',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          fontFamily: 'Arial',
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, const Offset(6.5, 2.0));

    final smilePaint = Paint()
      ..color = const Color(0xFFFF9900)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final smilePath = Path()
      ..moveTo(5.0, 18.2)
      ..quadraticBezierTo(11.75, 21.3, 18.5, 17.8);
    canvas.drawPath(smilePath, smilePaint);

    final arrowPaint = Paint()
      ..color = const Color(0xFFFF9900)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final arrowPath = Path()
      ..moveTo(17.2, 17.0)
      ..lineTo(19.0, 17.6)
      ..lineTo(18.2, 19.3);
    canvas.drawPath(arrowPath, arrowPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class NetworkOrInitialsAvatar extends StatelessWidget {
  const NetworkOrInitialsAvatar({
    super.key,
    required this.imageUrl,
    required this.initials,
    this.size = 46,
    this.backgroundColor = AppColors.avatarFallbackBg,
  });

  final String imageUrl;
  final String initials;
  final double size;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Text(
              initials,
              style: TextStyle(
                color: AppColors.surfaceWhite,
                fontSize: size * 0.34,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        },
      ),
    );
  }
}
