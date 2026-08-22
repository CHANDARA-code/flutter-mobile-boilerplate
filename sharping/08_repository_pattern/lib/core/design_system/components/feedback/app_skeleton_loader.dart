import 'package:flutter/material.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_curves.dart';
import '../../tokens/app_radius.dart';

class AppSkeletonLoader extends StatefulWidget {
  const AppSkeletonLoader({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.semanticsLabel = 'Loading content',
  });

  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final String semanticsLabel;

  @override
  State<AppSkeletonLoader> createState() => _AppSkeletonLoaderState();
}

class _AppSkeletonLoaderState extends State<AppSkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: AppCurves.standard),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? AppRadius.radiusMd;

    return Semantics(
      label: widget.semanticsLabel,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (_, __) {
          return Container(
            width: widget.width,
            height: widget.height ?? 16.0,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment(_animation.value - 1, 0),
                end: Alignment(_animation.value + 1, 0),
                colors: const [
                  AppColors.gray200,
                  AppColors.gray100,
                  AppColors.gray200,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class AppSkeletonText extends StatelessWidget {
  const AppSkeletonText({
    super.key,
    this.lines = 3,
    this.lastLineWidth = 0.6,
    this.lineHeight = 14.0,
    this.spacing = 8.0,
  });

  final int lines;
  final double lastLineWidth;
  final double lineHeight;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(lines, (i) {
        final isLast = i == lines - 1;
        return Padding(
          padding: EdgeInsets.only(bottom: i < lines - 1 ? spacing : 0),
          child: FractionallySizedBox(
            widthFactor: isLast ? lastLineWidth : 1.0,
            child: AppSkeletonLoader(height: lineHeight),
          ),
        );
      }),
    );
  }
}

class AppSkeletonAvatar extends StatelessWidget {
  const AppSkeletonAvatar({super.key, this.size = 40.0});

  final double size;

  @override
  Widget build(BuildContext context) {
    return AppSkeletonLoader(
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(size / 2),
    );
  }
}
