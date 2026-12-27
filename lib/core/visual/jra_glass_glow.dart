import 'dart:ui' as ui;

import 'package:flutter/material.dart';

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
  late final AnimationController _animation;
  late final Future<ui.FragmentProgram> _program;

  @override
  void initState() {
    super.initState();
    _program = ui.FragmentProgram.fromAsset('shaders/jra_neon_glow.frag');
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _animation.dispose();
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
                color: widget.color.withOpacity(0.055),
                border: Border.all(
                  color: widget.borderColor ??
                      widget.color.withOpacity(0.32),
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
                      animation: _animation,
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
    required this.animation,
    required this.color,
  }) : super(repaint: animation);

  final ui.FragmentProgram program;
  final Animation<double> animation;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final shader = program.fragmentShader();
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, animation.value * 6.283185307)
      ..setFloat(3, color.red / 255.0)
      ..setFloat(4, color.green / 255.0)
      ..setFloat(5, color.blue / 255.0)
      ..setFloat(6, color.alpha / 255.0);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = shader,
    );
    shader.dispose();
  }

  @override
  bool shouldRepaint(covariant _JraGlowPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.program != program;
}
