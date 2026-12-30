import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class AnonymousBackground extends StatefulWidget {
  final Widget child;

  const AnonymousBackground({
    super.key,
    required this.child,
  });

  @override
  State<AnonymousBackground> createState() =>
      _AnonymousBackgroundState();
}

class _AnonymousBackgroundState extends State<AnonymousBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController animation;

  @override
  void initState() {
    super.initState();
    animation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: animation,
              builder: (context, _) {
                return CustomPaint(
                  painter: _CyberPainter(
                    progress: animation.value,
                    color: accent,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _CyberPainter extends CustomPainter {
  final double progress;
  final Color color;

  _CyberPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.13)
      ..strokeWidth = 1;

    // Linhas de grade discretas
    for (double x = 0; x < size.width; x += 42) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint..color = color.withValues(alpha: 0.025),
      );
    }

    for (double y = 0; y < size.height; y += 42) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint..color = color.withValues(alpha: 0.025),
      );
    }

    // Partículas em movimento
    for (int i = 0; i < 34; i++) {
      final seed = i * 17.31;
      final x = ((math.sin(seed) + 1) / 2) * size.width;
      final y = ((math.cos(seed * 2) + 1) / 2 * size.height +
              progress * size.height * (i.isEven ? 1 : -1)) %
          size.height;

      final radius = 1.0 + (i % 3) * 0.65;

      paint
        ..style = PaintingStyle.fill
        ..color = color.withValues(
          alpha: 0.10 + 0.13 * (0.5 + 0.5 * math.sin(progress * 6.28 + i)),
        );

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CyberPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color;
  }
}
