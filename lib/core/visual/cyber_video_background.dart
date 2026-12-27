import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../theme/jra_theme.dart';

/// Selects a dedicated, locally bundled motion loop for every JRA theme.
class CyberVideoBackground extends StatefulWidget {
  final Widget child;
  final JRAThemeId themeId;

  const CyberVideoBackground({
    super.key,
    required this.child,
    required this.themeId,
  });

  @override
  State<CyberVideoBackground> createState() => _CyberVideoBackgroundState();
}

class _CyberVideoBackgroundState extends State<CyberVideoBackground>
    with SingleTickerProviderStateMixin {
  VideoPlayerController? _controller;
  late final AnimationController _fallbackAnimation;
  int _generation = 0;

  static const Map<JRAThemeId, String> _assets = {
    JRAThemeId.anonymous: 'assets/videos/anonymous.mp4',
    JRAThemeId.blood: 'assets/videos/blood.mp4',
    JRAThemeId.purple: 'assets/videos/purple.mp4',
    JRAThemeId.matrix: 'assets/videos/matrix.mp4',
    JRAThemeId.cyberBlue: 'assets/videos/cyberBlue.mp4',
    JRAThemeId.light: 'assets/videos/light.mp4',
    JRAThemeId.titanium: 'assets/videos/titanium.mp4',
    JRAThemeId.crimson: 'assets/videos/crimson.mp4',
    JRAThemeId.emerald: 'assets/videos/emerald.mp4',
    JRAThemeId.amoled: 'assets/videos/amoled.mp4',
    JRAThemeId.arctic: 'assets/videos/arctic.mp4',
    JRAThemeId.sunset: 'assets/videos/sunset.mp4',
  };

  @override
  void initState() {
    super.initState();
    _fallbackAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
    if (widget.themeId != JRAThemeId.paraNicolly) _loadThemeVideo();
  }

  @override
  void didUpdateWidget(covariant CyberVideoBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.themeId != widget.themeId) {
      if (widget.themeId == JRAThemeId.paraNicolly) {
        final previous = _controller;
        _controller = null;
        previous?.dispose();
      } else {
        _loadThemeVideo();
      }
    }
  }

  Future<void> _loadThemeVideo() async {
    final generation = ++_generation;
    final next = VideoPlayerController.asset(_assets[widget.themeId]!);
    try {
      await next.initialize().timeout(const Duration(seconds: 25));
      await next.setLooping(true);
      await next.setVolume(0);
      await next.play();
      if (!mounted || generation != _generation) {
        await next.dispose();
        return;
      }
      final previous = _controller;
      setState(() => _controller = next);
      await previous?.dispose();
    } catch (_) {
      await next.dispose();
      if (mounted && generation == _generation) {
        final previous = _controller;
        setState(() => _controller = null);
        await previous?.dispose();
      }
    }
  }

  @override
  void dispose() {
    _generation++;
    _fallbackAnimation.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final controller = _controller;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (controller != null && controller.value.isInitialized)
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: controller.value.size.width,
              height: controller.value.size.height,
              child: VideoPlayer(controller),
            ),
          )
        else
          AnimatedBuilder(
            animation: _fallbackAnimation,
            builder: (context, _) => CustomPaint(
              painter: _ThemeFallbackPainter(
                accent,
                _fallbackAnimation.value,
                widget.themeId,
              ),
            ),
          ),
        if (widget.themeId == JRAThemeId.paraNicolly)
          const ColoredBox(color: Color(0x22051A10)),
        if (widget.themeId != JRAThemeId.paraNicolly)
          ColoredBox(
          color: widget.themeId == JRAThemeId.light
              ? Colors.white.withValues(alpha: 0.04)
              : Colors.black.withValues(alpha: 0.42),
        ),
        widget.child,
      ],
    );
  }
}

class _ThemeFallbackPainter extends CustomPainter {
  final Color accent;
  final double progress;
  final JRAThemeId themeId;

  _ThemeFallbackPainter(this.accent, this.progress, this.themeId);

  @override
  void paint(Canvas canvas, Size size) {
    if (themeId == JRAThemeId.paraNicolly) {
      final bg = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF071B18), Color(0xFF123B2A), Color(0xFF04130F)],
        ).createShader(Offset.zero & size);
      canvas.drawRect(Offset.zero & size, bg);
      final mist = Paint()..color = const Color(0xFF79E6A0).withValues(alpha: 0.08);
      for (int i = 0; i < 7; i++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(size.width * ((i * 0.19 + progress * 0.05) % 1), size.height * (0.22 + i * 0.105)),
            width: size.width * 0.72,
            height: 34 + (i % 3) * 15,
          ),
          mist,
        );
      }
      final lily = Paint()..color = const Color(0xFF176B43).withValues(alpha: 0.85);
      for (int i = 0; i < 5; i++) {
        final x = size.width * ((i * 0.23 + 0.08) % 1);
        final y = size.height * (0.72 + (i % 3) * 0.075);
        canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: 92, height: 24), lily);
      }
      final glow = Paint()..color = const Color(0xFFB9FFC7).withValues(alpha: 0.72);
      for (int i = 0; i < 54; i++) {
        final x = (i * 83.7 + (progress * size.width * (0.18 + (i % 4) * 0.05))) % size.width;
        final y = (i * 47.3 + progress * size.height * (i.isEven ? 0.45 : -0.28)) % size.height;
        final r = 1.2 + (i % 4) * 0.55;
        canvas.drawCircle(Offset(x, y), r * 3.2, Paint()..color = const Color(0xFF58FF9A).withValues(alpha: 0.12));
        canvas.drawCircle(Offset(x, y), r, glow);
      }
      final silhouette = Paint()..color = const Color(0xFFB8EFC8).withValues(alpha: 0.13);
      canvas.drawOval(Rect.fromCenter(center: Offset(size.width * 0.5, size.height * 0.46), width: size.width * 0.24, height: size.height * 0.30), silhouette);
      canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.29), size.width * 0.075, silhouette);
      return;
    }
    final paint = Paint()
      ..color = accent.withValues(alpha: 0.20)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (int i = 0; i < 30; i++) {
      final x = (i * 71.0) % size.width;
      final y = ((progress * (size.height + 100) * (1 + i % 3)) +
              i * 83) %
          size.height;
      if (themeId == JRAThemeId.matrix) {
        final tp = TextPainter(
          text: TextSpan(
            text: i.isEven ? '01' : 'アイ',
            style: TextStyle(color: accent.withValues(alpha: 0.65), fontSize: 12),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x, y));
      } else {
        canvas.drawCircle(Offset(x, y), 1.5 + (i % 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ThemeFallbackPainter oldDelegate) =>
      oldDelegate.accent != accent ||
      oldDelegate.progress != progress ||
      oldDelegate.themeId != themeId;
}
