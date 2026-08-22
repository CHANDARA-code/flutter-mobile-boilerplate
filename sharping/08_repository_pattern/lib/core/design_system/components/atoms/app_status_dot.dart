import 'package:flutter/material.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_curves.dart';

enum AppStatus { online, offline, away, busy, unknown }

class AppStatusDot extends StatefulWidget {
  const AppStatusDot({
    super.key,
    required this.status,
    this.size = 10.0,
    this.showPulse = false,
  });

  final AppStatus status;
  final double size;
  final bool showPulse;

  @override
  State<AppStatusDot> createState() => _AppStatusDotState();
}

class _AppStatusDotState extends State<AppStatusDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnim = Tween<double>(begin: 1.0, end: 2.5).animate(
      CurvedAnimation(parent: _controller, curve: AppCurves.decelerate),
    );
    _opacityAnim = Tween<double>(begin: 0.6, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: AppCurves.decelerate),
    );

    if (widget.showPulse && widget.status == AppStatus.online) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(AppStatusDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showPulse && widget.status == AppStatus.online) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _dotColor {
    switch (widget.status) {
      case AppStatus.online:
        return AppColors.success;
      case AppStatus.offline:
        return AppColors.gray400;
      case AppStatus.away:
        return AppColors.warning;
      case AppStatus.busy:
        return AppColors.error;
      case AppStatus.unknown:
        return AppColors.gray300;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _dotColor;
    final size = widget.size;

    return Semantics(
      label: widget.status.name,
      child: SizedBox(
        width: size * 3,
        height: size * 3,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (widget.showPulse && widget.status == AppStatus.online)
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
                        color: color,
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
                color: color,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
