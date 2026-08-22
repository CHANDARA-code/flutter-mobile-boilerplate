import 'package:flutter/material.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_curves.dart';

class AppPulseIndicator extends StatefulWidget {
  const AppPulseIndicator({
    super.key,
    this.color,
    this.size = 12.0,
    this.pulseColor,
    this.pulseDuration = const Duration(milliseconds: 1500),
  });

  final Color? color;
  final double size;
  final Color? pulseColor;
  final Duration pulseDuration;

  @override
  State<AppPulseIndicator> createState() => _AppPulseIndicatorState();
}

class _AppPulseIndicatorState extends State<AppPulseIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.pulseDuration,
    )..repeat();

    _scaleAnim = Tween<double>(begin: 1.0, end: 3.0).animate(
      CurvedAnimation(parent: _controller, curve: AppCurves.decelerate),
    );
    _opacityAnim = Tween<double>(begin: 0.7, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: AppCurves.decelerate),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dotColor = widget.color ?? AppColors.success;
    final ringColor = widget.pulseColor ?? dotColor.withValues(alpha: 0.3);
    final size = widget.size;

    return SizedBox(
      width: size * 3,
      height: size * 3,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (_, __) => Transform.scale(
              scale: _scaleAnim.value,
              child: Opacity(
                opacity: _opacityAnim.value,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: ringColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
