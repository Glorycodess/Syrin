import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../widgets/glass_ui.dart';
import '../widgets/results_bottom_sheet.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with TickerProviderStateMixin {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _currentCameraIndex = 0;
  bool _isInitialized = false;
  bool _isLoading = true;
  bool _isCapturing = false;
  int _scanMode = 0; // 0 = Photo, 1 = Barcode
  bool _flashOn = false;
  bool _showPermissionToast = false;

  late AnimationController _sheetAnimController;
  late Animation<double> _sheetSlide;
  late Animation<double> _sheetFade;

  @override
  void initState() {
    super.initState();
    _sheetAnimController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _sheetSlide = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _sheetAnimController, curve: Curves.easeOutCubic),
    );
    _sheetFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _sheetAnimController, curve: Curves.easeOut),
    );
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    setState(() {
      _isLoading = true;
      _showPermissionToast = false;
    });

    final status = await Permission.camera.request();
    if (!status.isGranted) {
      setState(() {
        _isLoading = false;
        _showPermissionToast = true;
      });
      _sheetAnimController.forward();
      return;
    }

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() {
          _isLoading = false;
        });
        _sheetAnimController.forward();
        return;
      }

      await _createController(0);

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _isLoading = false;
        });
        _sheetAnimController.forward();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _sheetAnimController.forward();
      }
    }
  }

  Future<void> _createController(int index) async {
    _controller?.dispose();
    _controller = CameraController(
      _cameras[index],
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    await _controller!.initialize();
    _currentCameraIndex = index;
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _isLoading || _isCapturing) return;
    HapticFeedback.lightImpact();
    setState(() => _isLoading = true);
    final next = (_currentCameraIndex + 1) % _cameras.length;
    await _createController(next);
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _sheetAnimController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    if (_controller == null ||
        !_controller!.value.isInitialized ||
        _isCapturing ||
        _scanMode != 0) {
      return;
    }

    HapticFeedback.lightImpact();
    setState(() => _isCapturing = true);

    try {
      final XFile file = await _controller!.takePicture();

      if (mounted) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => ResultsBottomSheet(
            imagePath: file.path,
            onClose: () => Navigator.of(context).pop(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Capture failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  void _dismissPermissionToast() {
    setState(() => _showPermissionToast = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildCameraArea(),
          if (_showPermissionToast) _buildPermissionToast(),
          _buildGlassBottomSheet(),
        ],
      ),
    );
  }

  Widget _buildCameraArea() {
    if (_isLoading && !_showPermissionToast && _cameras.isNotEmpty) {
      return _buildPlaceholder(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 36,
              height: 36,
              child: CircularProgressIndicator(
                color: Colors.white.withValues(alpha: 0.6),
                strokeWidth: 2,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Initializing camera...',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    if (!_isInitialized || _controller == null || _cameras.isEmpty) {
      return _buildPlaceholder(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_camera_outlined,
              size: 64,
              color: Colors.white.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Camera ready soon',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.width /
                _controller!.value.aspectRatio,
            child: CameraPreview(_controller!),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF2C2C2E),
            const Color(0xFF1C1C1E),
            const Color(0xFF0D0D0F),
          ],
        ),
      ),
      child: child,
    );
  }

  Widget _buildPermissionToast() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 24,
      right: 24,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -1),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _sheetAnimController,
            curve: Curves.easeOutCubic,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.white.withValues(alpha: 0.9),
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Camera permission required',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.95),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        openAppSettings();
                      },
                      child: Text(
                        'Settings',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close,
                        size: 20,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        _dismissPermissionToast();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassBottomSheet() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(_sheetSlide),
        child: FadeTransition(
          opacity: _sheetFade,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Scan your food',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Take a photo and I\'ll interpret it',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                        const SizedBox(height: 24),
                        GlassSegmentedControl(
                          options: const ['Photo', 'Barcode'],
                          selectedIndex: _scanMode,
                          onSelected: (i) {
                            HapticFeedback.lightImpact();
                            setState(() => _scanMode = i);
                          },
                        ),
                        const SizedBox(height: 24),
                        GlassPrimaryButton(
                          label: 'Scan',
                          isLoading: _isCapturing,
                          onPressed:
                              _scanMode == 0 && _isInitialized ? _capturePhoto : null,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GlassIconButton(
                              icon: Icons.photo_library_outlined,
                              onPressed: () {
                                // Gallery - no-op for now
                              },
                            ),
                            const SizedBox(width: 16),
                            GlassIconButton(
                              icon: Icons.cameraswitch_outlined,
                              onPressed: _cameras.length >= 2 ? _switchCamera : null,
                            ),
                            const SizedBox(width: 16),
                            GlassIconButton(
                              icon: _flashOn ? Icons.flash_on : Icons.flash_off,
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                setState(() => _flashOn = !_flashOn);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
