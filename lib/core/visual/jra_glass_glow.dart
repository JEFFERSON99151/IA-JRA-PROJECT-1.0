import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Reusable GPU neon overlay with a real backdrop blur layer.
/// Wrap existing Material cards rather than replacing their layout.
class JRAGlassGlow extends StatefulWidget {
  const JRAGlassGlow({
    super.key,
    required this.child,
    this.radius = 20,
    this.blur = 12,
    this.color = const Color(0xFF9B5CFF),
    this.borderColor,
  });

  final Widget child;
  final double radius;
  final double blur;
  final Color color;
  final Color? borderColor;

  @override
  State<JRAGlassGlow> createState() => _JRAGlassGlowState();
}

class _JRAGlassGlowState extends State<JRAGlassGlow>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final Future<ui.FragmentProgram> _program;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _program = ui.FragmentProgram.fromAsset('shaders/jra_neon_glow.frag');
    _ticker = createTicker((elapsed) {
      if (!mounted) return;
      setState(() => _elapsed = elapsed);
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          BackdropFilter(
            filter: ui.ImageFilter.blur(
              sigmaX: widget.blur,
              sigmaY: widget.blur,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.055),
                border: Border.all(
                  color: widget.borderColor ??
                      widget.color.withValues(alpha: 0.32),
                ),
                borderRadius: BorderRadius.circular(widget.radius),
              ),
              child: widget.child,
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: FutureBuilder<ui.FragmentProgram>(
                future: _program,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox.shrink();
                  return CustomPaint(
                    painter: _JraGlowPainter(
                      program: snapshot.data!,
                      seconds: _elapsed.inMicroseconds / 1000000.0,
                      color: widget.color,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _JraGlowPainter extends CustomPainter {
  _JraGlowPainter({
    required this.program,
    required this.seconds,
    required this.color,
  });

  final ui.FragmentProgram program;
  final double seconds;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final shader = program.fragmentShader();
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, seconds)
      ..setFloat(3, color.r)
      ..setFloat(4, color.g)
      ..setFloat(5, color.b)
      ..setFloat(6, color.a);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = shader,
    );
    shader.dispose();
  }

  @override
  bool shouldRepaint(covariant _JraGlowPainter oldDelegate) =>
      oldDelegate.seconds != seconds ||
      oldDelegate.color != color ||
      oldDelegate.program != program;
}
