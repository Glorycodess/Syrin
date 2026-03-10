import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_theme.dart';

class SlideToStart extends StatefulWidget {
  final String label;
  final VoidCallback onComplete;

  const SlideToStart({
    super.key,
    required this.label,
    required this.onComplete,
  });

  @override
  State<SlideToStart> createState() => _SlideToStartState();
}

class _SlideToStartState extends State<SlideToStart>
    with TickerProviderStateMixin {
  double _progress = 0.0;

  late final AnimationController _snapController;
  late Animation<double> _snapAnimation;

  late final AnimationController _hintController;

  bool _isDragging = false;
  bool _hasCompleted = false;

  @override
  void initState() {
    super.initState();

    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );

    _hintController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _snapController.dispose();
    _hintController.dispose();
    super.dispose();
  }

  void _animateTo(
    double target, {
    Duration duration = const Duration(milliseconds: 220),
    Curve curve = Curves.easeOutCubic,
    VoidCallback? onEnd,
  }) {
    _snapController.stop();
    _snapController.duration = duration;

    _snapAnimation = Tween<double>(
      begin: _progress,
      end: target,
    ).animate(
      CurvedAnimation(
        parent: _snapController,
        curve: curve,
      ),
    )..addListener(() {
        if (mounted) {
          setState(() {
            _progress = _snapAnimation.value;
          });
        }
      });

    _snapController.forward(from: 0).whenCompleteOrCancel(() {
      if (onEnd != null && mounted) {
        onEnd();
      }
    });
  }

  Future<void> _complete() async {
    if (_hasCompleted) return;
    _hasCompleted = true;

    _hintController.stop();

    _animateTo(
      1.0,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      onEnd: () async {
        HapticFeedback.mediumImpact();
        widget.onComplete();

        await Future.delayed(const Duration(milliseconds: 120));

        if (!mounted) return;
        setState(() {
          _progress = 0.0;
          _hasCompleted = false;
          _isDragging = false;
        });
        _hintController.repeat(reverse: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppTheme.accent;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final trackWidth = constraints.maxWidth;
        const trackHeight = 60.0;
        const padding = 5.0;
        const knobSize = 50.0;
        final usable = trackWidth - knobSize - padding * 2;

        void handleUpdate(DragUpdateDetails details) {
          if (_hasCompleted) return;

          if (!_isDragging) {
            setState(() {
              _isDragging = true;
            });
          }

          _hintController.stop();

          setState(() {
            _progress += details.delta.dx / usable;
            _progress = _progress.clamp(0.0, 1.0);
          });
        }

        void handleEnd(DragEndDetails _) {
          if (_hasCompleted) return;

          setState(() {
            _isDragging = false;
          });

          if (_progress > 0.82) {
            _complete();
          } else {
            _animateTo(
              0.0,
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              onEnd: () {
                if (!_hasCompleted) {
                  _hintController.repeat(reverse: true);
                }
              },
            );
          }
        }

        final knobLeft = padding + usable * _progress;

        final trackBg = isDark
            ? Colors.white.withValues(alpha: 0.10)
            : Colors.white.withValues(alpha: 0.62);

        final trackBorder = isDark
            ? Colors.white.withValues(alpha: 0.18)
            : Colors.black.withValues(alpha: 0.06);

        final labelColor = isDark ? Colors.white : const Color(0xFF1A1D21);

        final fillColor = accent.withValues(alpha: isDark ? 0.12 : 0.18);

        final hintOffset = (!_isDragging && _progress == 0.0)
            ? Tween<double>(begin: 0, end: 7).evaluate(
                CurvedAnimation(
                  parent: _hintController,
                  curve: Curves.easeInOut,
                ),
              )
            : 0.0;

        return ClipRRect(
          borderRadius: BorderRadius.circular(trackHeight / 2),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragUpdate: handleUpdate,
              onHorizontalDragEnd: handleEnd,
              child: Container(
                height: trackHeight,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(trackHeight / 2),
                  border: Border.all(
                    color: trackBorder,
                    width: 1,
                  ),
                  color: trackBg,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.05),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 90),
                      curve: Curves.easeOut,
                      width: knobLeft + knobSize,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(trackHeight / 2),
                        gradient: LinearGradient(
                          colors: [
                            fillColor,
                            fillColor.withValues(alpha: isDark ? 0.05 : 0.03),
                          ],
                        ),
                      ),
                    ),
                    Center(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 120),
                        opacity: 1.0 - (_progress * 0.55),
                        child: Text(
                          widget.label,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: labelColor,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: knobLeft + hintOffset,
                      child: Container(
                        width: knobSize,
                        height: knobSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accent,
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: isDark ? 0.35 : 0.25),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}