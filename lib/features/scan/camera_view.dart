import 'dart:math';
import 'dart:ui' show ImageFilter;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';

typedef CaptureCallback = Future<void> Function(XFile file, String mode);

class CameraView extends StatefulWidget {
  final CaptureCallback onCapture;

  const CameraView({
    super.key,
    required this.onCapture,
  });

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView>
    with TickerProviderStateMixin {
  CameraController? _controller;
  bool _initializing = true;
  bool _captureInProgress = false;
  bool _flashOn = false;
  String _activeMode = 'Food';

  late final AnimationController _scanController;
  late final Animation<double> _scanPosition;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _scanPosition = CurvedAnimation(
      parent: _scanController,
      curve: Curves.easeInOut,
    );
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _initializing = false);
        return;
      }
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _initializing = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _initializing = false);
      }
    }
  }

  @override
  void dispose() {
    _scanController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _toggleFlash() async {
    if (_controller == null) return;
    try {
      _flashOn = !_flashOn;
      await _controller!.setFlashMode(
        _flashOn ? FlashMode.torch : FlashMode.off,
      );
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> _handleCapture() async {
    if (_controller == null ||
        !_controller!.value.isInitialized ||
        _captureInProgress) {
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _captureInProgress = true);
    try {
      final file = await _controller!.takePicture();
      await widget.onCapture(file, _activeMode);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Capture failed')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _captureInProgress = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_initializing) {
      return const Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.info_outline,
                size: 48,
                color: Colors.grey.shade500,
              ),
              const SizedBox(height: 16),
              const Text(
                'Camera not available on simulator.\nTest on iPhone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final accent = AppTheme.accent;

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: CameraPreview(_controller!),
        ),
        Positioned(
          top: 32,
          right: 32,
          child: IconButton(
            style: IconButton.styleFrom(
              backgroundColor: Colors.black.withOpacity(0.35),
            ),
            icon: Icon(
              _flashOn ? Icons.flash_on : Icons.flash_off,
              color: Colors.white,
            ),
            onPressed: _toggleFlash,
          ),
        ),
        Center(
          child: AnimatedBuilder(
            animation: _scanPosition,
            builder: (context, _) {
              return _ScanFrame(progress: _scanPosition.value);
            },
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 32,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ModeToggle(
                active: _activeMode,
                onSelect: (mode) {
                  setState(() => _activeMode = mode);
                },
              ),
              const SizedBox(height: 18),
              GestureDetector(
                onTap: _handleCapture,
                child: AnimatedScale(
                  scale: _captureInProgress ? 0.9 : 1,
                  duration: const Duration(milliseconds: 120),
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: accent.withOpacity(0.35),
                          blurRadius: 24,
                          spreadRadius: 2,
                          offset: const Offset(0, 6),
                        ),
                      ],
                      border: Border.all(
                        color: accent,
                        width: 4,
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 66,
                        height: 66,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Align food inside the frame',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black54,
                      offset: Offset(0, 1),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScanFrame extends StatelessWidget {
  final double progress;

  const _ScanFrame({required this.progress});

  @override
  Widget build(BuildContext context) {
    const size = 260.0;
    final accent = Colors.white;
    final lineY = progress * (size - 12);
    final pulse = 0.7 + 0.3 * sin(progress * pi);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: Colors.white.withOpacity(0.65),
                width: 1.6,
              ),
            ),
          ),
          _CornerBracket(
            alignment: Alignment.topLeft,
            color: accent.withOpacity(pulse),
          ),
          _CornerBracket(
            alignment: Alignment.topRight,
            color: accent.withOpacity(pulse),
          ),
          _CornerBracket(
            alignment: Alignment.bottomLeft,
            color: accent.withOpacity(pulse),
          ),
          _CornerBracket(
            alignment: Alignment.bottomRight,
            color: accent.withOpacity(pulse),
          ),
          Positioned(
            top: lineY,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Container(
                  height: 3,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.white.withOpacity(0.9),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withOpacity(0.12),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CornerBracket extends StatelessWidget {
  final Alignment alignment;
  final Color color;

  const _CornerBracket({
    required this.alignment,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    const L = 22.0;
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox(
          width: L,
          height: L,
          child: CustomPaint(
            painter: _BracketPainter(color),
          ),
        ),
      ),
    );
  }
}

class _BracketPainter extends CustomPainter {
  final Color color;

  _BracketPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke;

    final path1 = Path()
      ..moveTo(0, size.height * 0.6)
      ..lineTo(0, 0)
      ..lineTo(size.width * 0.6, 0);
    final path2 = Path()
      ..moveTo(size.width * 0.4, size.height)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width, size.height * 0.4);

    canvas.drawPath(path1, p);
    canvas.drawPath(path2, p);
  }

  @override
  bool shouldRepaint(covariant _BracketPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _ModeToggle extends StatelessWidget {
  final String active;
  final ValueChanged<String> onSelect;

  const _ModeToggle({
    required this.active,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppTheme.accent;
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.25),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: Colors.white.withOpacity(0.4),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _modeChip('Food', active == 'Food', accent),
              _modeChip('Barcode', active == 'Barcode', accent),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modeChip(String label, bool selected, Color accent) {
    return GestureDetector(
      onTap: () => onSelect(label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? accent : Colors.white,
          ),
        ),
      ),
    );
  }
}


