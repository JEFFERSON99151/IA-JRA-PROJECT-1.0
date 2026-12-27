import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Plays the locally bundled cyber loop. The parent animated painter remains
/// visible as a fallback if the media codec cannot initialize.
class CyberVideoBackground extends StatefulWidget {
  final Widget child;

  const CyberVideoBackground({super.key, required this.child});

  @override
  State<CyberVideoBackground> createState() => _CyberVideoBackgroundState();
}

class _CyberVideoBackgroundState extends State<CyberVideoBackground> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final controller = VideoPlayerController.asset(
      'assets/videos/jra_cyber_glitch_loop.mp4',
    );
    try {
      await controller.initialize().timeout(const Duration(seconds: 20));
      await controller.setLooping(true);
      await controller.setVolume(0);
      await controller.play();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } catch (_) {
      await controller.dispose();
    }
  }

  @override
  void dispose() {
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
          const ColoredBox(color: Color(0xFF05060A)),
        ColoredBox(color: Colors.black.withValues(alpha: 0.70)),
        ColoredBox(color: accent.withValues(alpha: 0.07)),
        widget.child,
      ],
    );
  }
}
