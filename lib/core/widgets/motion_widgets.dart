import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';

/// Provides responsive, springy press-scale micro-interaction feedback for cards,
/// action tiles, and pills without altering layout constraints.
class TactileScaleTap extends StatefulWidget {
  const TactileScaleTap({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.975,
    this.enableHaptics = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool enableHaptics;

  @override
  State<TactileScaleTap> createState() => _TactileScaleTapState();
}

class _TactileScaleTapState extends State<TactileScaleTap> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null) return;
    if (_isPressed != value) {
      setState(() => _isPressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) {
        _setPressed(false);
        if (widget.enableHaptics && widget.onTap != null) {
          HapticFeedback.selectionClick();
        }
      },
      child: AnimatedScale(
        scale: _isPressed ? widget.pressedScale : 1.0,
        duration: Duration(milliseconds: _isPressed ? 90 : 180),
        curve: _isPressed ? Curves.easeOutCubic : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// Bounded once-per-mount staggered fade + upward glide entrance animation.
/// Settles cleanly within its duration so layout tests complete deterministically.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.delayPerStep = const Duration(milliseconds: 55),
    this.duration = const Duration(milliseconds: 360),
    this.offsetY = 14.0,
  });

  final Widget child;
  final int index;
  final Duration delayPerStep;
  final Duration duration;
  final double offsetY;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    final delayMs = (widget.index * widget.delayPerStep.inMilliseconds).clamp(
      0,
      260,
    );
    final totalDuration = Duration(
      milliseconds: widget.duration.inMilliseconds + delayMs,
    );
    _controller = AnimationController(vsync: this, duration: totalDuration);
    final startInterval = totalDuration.inMilliseconds > 0
        ? (delayMs / totalDuration.inMilliseconds).clamp(0.0, 0.7)
        : 0.0;
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Interval(startInterval, 1.0, curve: Curves.easeOutCubic),
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY / 100.0),
      end: Offset.zero,
    ).animate(curved);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Smoothly counts integer values up to [value] for metrics, streaks, and scores.
class AnimatedCounterText extends StatelessWidget {
  const AnimatedCounterText({
    super.key,
    required this.value,
    required this.style,
    this.suffix = '',
    this.prefix = '',
    this.duration = const Duration(milliseconds: 600),
  });

  final int value;
  final TextStyle style;
  final String prefix;
  final String suffix;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: value.toDouble(), end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        final rounded = animatedValue.round();
        return Text('$prefix$rounded$suffix', style: style);
      },
    );
  }
}

/// Animated circular readiness / score ring with smooth gradient arc and center stat.
class AnimatedReadinessRing extends StatelessWidget {
  const AnimatedReadinessRing({
    super.key,
    required this.progress,
    required this.centerLabel,
    this.centerSubLabel,
    this.size = 76,
    this.strokeWidth = 7.5,
    this.trackColor = const Color.fromRGBO(255, 255, 255, 0.16),
    this.arcStartColor = const Color(0xFF38BDF8),
    this.arcEndColor = const Color(0xFF34D399),
    this.centerTextColor = Colors.white,
    this.centerSubTextColor = const Color.fromRGBO(255, 255, 255, 0.78),
  });

  final double progress;
  final String centerLabel;
  final String? centerSubLabel;
  final double size;
  final double strokeWidth;
  final Color trackColor;
  final Color arcStartColor;
  final Color arcEndColor;
  final Color centerTextColor;
  final Color centerSubTextColor;

  @override
  Widget build(BuildContext context) {
    final target = progress.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _ReadinessRingPainter(
              progress: value,
              strokeWidth: strokeWidth,
              trackColor: trackColor,
              startColor: arcStartColor,
              endColor: arcEndColor,
            ),
            child: child,
          ),
        );
      },
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(strokeWidth + 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  centerLabel,
                  style: TextStyle(
                    color: centerTextColor,
                    fontSize: size * 0.24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    height: 1.05,
                  ),
                ),
                if (centerSubLabel != null) ...[
                  const SizedBox(height: 1),
                  Text(
                    centerSubLabel!,
                    style: TextStyle(
                      color: centerSubTextColor,
                      fontSize: (size * 0.125).clamp(8.5, 11.5),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadinessRingPainter extends CustomPainter {
  const _ReadinessRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.startColor,
    required this.endColor,
  });

  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color startColor;
  final Color endColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0.001) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + math.max(sweepAngle, 0.2),
        colors: [startColor, endColor],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);

    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _ReadinessRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.startColor != startColor ||
        oldDelegate.endColor != endColor;
  }
}

/// Smoothly animated progress bar with gradient fill and subtle rounded track.
class AnimatedLinearBar extends StatelessWidget {
  const AnimatedLinearBar({
    super.key,
    required this.value,
    this.height = 7,
    this.trackColor = AppColors.surfaceVariant,
    this.gradient = const LinearGradient(
      colors: [AppColors.primaryLight, AppColors.primary],
    ),
    this.duration = const Duration(milliseconds: 550),
  });

  final double value;
  final double height;
  final Color trackColor;
  final Gradient gradient;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 200.0;
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: target),
          duration: duration,
          curve: Curves.easeOutCubic,
          builder: (context, animatedFraction, _) {
            final fillWidth = maxWidth * animatedFraction.clamp(0.0, 1.0);
            return Container(
              height: height,
              width: maxWidth,
              decoration: BoxDecoration(
                color: trackColor,
                borderRadius: BorderRadius.circular(height),
              ),
              alignment: Alignment.centerLeft,
              child: fillWidth > 0
                  ? Container(
                      height: height,
                      width: fillWidth.clamp(height, maxWidth),
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: BorderRadius.circular(height),
                      ),
                    )
                  : const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}
