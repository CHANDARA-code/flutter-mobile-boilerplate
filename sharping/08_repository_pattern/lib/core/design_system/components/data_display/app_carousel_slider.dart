import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_curves.dart';
import '../../tokens/app_durations.dart';
import '../../tokens/app_haptics.dart';
import '../../tokens/app_radius.dart';

class AppCarouselSlider extends StatefulWidget {
  const AppCarouselSlider({
    super.key,
    required this.items,
    this.height = 200.0,
    this.autoPlay = false,
    this.autoPlayInterval = const Duration(seconds: 4),
    this.showIndicators = true,
    this.showArrows = true,
    this.viewportFraction = 1.0,
    this.onPageChanged,
  });

  final List<Widget> items;
  final double height;
  final bool autoPlay;
  final Duration autoPlayInterval;
  final bool showIndicators;
  final bool showArrows;
  final double viewportFraction;
  final ValueChanged<int>? onPageChanged;

  @override
  State<AppCarouselSlider> createState() => _AppCarouselSliderState();
}

class _AppCarouselSliderState extends State<AppCarouselSlider> {
  late PageController _controller;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: widget.viewportFraction);
    if (widget.autoPlay && widget.items.isNotEmpty) {
      _startAutoPlay();
    }
  }

  void _startAutoPlay() {
    Future.delayed(widget.autoPlayInterval, () {
      if (!mounted) return;
      final next = (_currentPage + 1) % widget.items.length;
      _controller.animateToPage(
        next,
        duration: AppDurations.slow,
        curve: AppCurves.standard,
      );
      _startAutoPlay();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: Stack(
            children: [
              PageView.builder(
                controller: _controller,
                itemCount: widget.items.length,
                onPageChanged: (i) {
                  setState(() => _currentPage = i);
                  widget.onPageChanged?.call(i);
                },
                itemBuilder: (_, i) => widget.items[i],
              ),
              if (widget.showArrows && widget.items.length > 1) ...[
                Positioned(
                  left: 8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: GestureDetector(
                      onTap: () {
                        if (_currentPage > 0) {
                          AppHaptics.light();
                          _controller.previousPage(
                            duration: AppDurations.normal,
                            curve: AppCurves.standard,
                          );
                        }
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: Colors.black38,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.chevron_left, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: GestureDetector(
                      onTap: () {
                        if (_currentPage < widget.items.length - 1) {
                          AppHaptics.light();
                          _controller.nextPage(
                            duration: AppDurations.normal,
                            curve: AppCurves.standard,
                          );
                        }
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: Colors.black38,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.chevron_right, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (widget.showIndicators && widget.items.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.items.length, (i) {
              final isSelected = i == _currentPage;
              return GestureDetector(
                onTap: () {
                  AppHaptics.selection();
                  _controller.animateToPage(
                    i,
                    duration: AppDurations.normal,
                    curve: AppCurves.standard,
                  );
                },
                child: AnimatedContainer(
                  duration: AppDurations.fast,
                  curve: AppCurves.standard,
                  width: isSelected ? 20 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.radiusFull,
                    color: isSelected ? appTheme.primary : AppColors.gray300,
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}
