import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

/// Downloads a licensed looping motion background once and reuses the
/// cached file on later launches. A static fallback remains available offline.
class CyberVideoBackground extends StatefulWidget {
  final Widget child;

  const CyberVideoBackground({super.key, required this.child});

  @override
  State<CyberVideoBackground> createState() => _CyberVideoBackgroundState();
}

class _CyberVideoBackgroundState extends State<CyberVideoBackground> {
  VideoPlayerController? _controller;
  bool _ready = false;

  static const _glitchUrl =
      'https://freestockfootagearchive.com/wp-content/uploads/2020/10/Cyberpunk-Glitch-Motion-Background-Effect-Loop.mp4';
  static const _matrixUrl =
      'https://freestockfootagearchive.com/wp-content/uploads/2022/01/Cyber-Screen-Abstract-Digital-Dots-Effect-Loop.mp4';
  static const _gridUrl =
      'https://freestockfootagearchive.com/wp-content/uploads/2023/11/Technoflick-Grid-Abstract-Motion-Background-Loop.mp4';

  String _assetFor(Color accent) {
    final hsl = HSLColor.fromColor(accent);
    if (hsl.hue >= 95 && hsl.hue <= 160) return _matrixUrl;
    if (hsl.hue >= 175 && hsl.hue <= 225) return _gridUrl;
    return _glitchUrl;
  }

  String _fileNameFor(String url) {
    if (url == _matrixUrl) return 'jra_matrix_loop.mp4';
    if (url == _gridUrl) return 'jra_grid_loop.mp4';
    return 'jra_cyber_glitch_loop.mp4';
  }

  Future<File> _obtainVideo(String url) async {
    final directory = await getApplicationSupportDirectory();
    final file = File('${directory.path}/${_fileNameFor(url)}');
    if (await file.exists() && await file.length() > 1024 * 100) {
      return file;
    }

    final request = await HttpClient()
        .getUrl(Uri.parse(url))
        .timeout(const Duration(seconds: 20));
    final response =
        await request.close().timeout(const Duration(seconds: 30));
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('Download HTTP ${response.statusCode}');
    }
    await response.pipe(file.openWrite()).timeout(
          const Duration(minutes: 3),
        );
    if (!await file.exists() || await file.length() < 1024 * 100) {
      throw const HttpException('Video file is incomplete');
    }
    return file;
  }

  Future<void> _loadVideo() async {
    try {
      final accent = Theme.of(context).colorScheme.primary;
      final file = await _obtainVideo(_assetFor(accent));
      if (!mounted) return;

      final controller = VideoPlayerController.file(file);
      await controller.initialize().timeout(const Duration(seconds: 25));
      await controller.setLooping(true);
      await controller.setVolume(0);
      await controller.play();

      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _ready = true;
      });
    } catch (_) {
      // Keep the animated painter fallback; the app remains usable offline.
    }
  }

  @override
  void initState() {
    super.initState();
    _loadVideo();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_ready && _controller != null)
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _controller!.value.size.width,
              height: _controller!.value.size.height,
              child: VideoPlayer(_controller!),
            ),
          )
        else
          const ColoredBox(color: Color(0xFF05060A)),
        ColoredBox(color: Colors.black.withValues(alpha: 0.68)),
        ColoredBox(color: accent.withValues(alpha: 0.055)),
        widget.child,
      ],
    );
  }
}
