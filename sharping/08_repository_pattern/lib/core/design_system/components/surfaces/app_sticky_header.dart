import 'package:flutter/material.dart';
import '../../theme/app_theme_extension.dart';

class AppStickyHeader extends StatelessWidget {
  const AppStickyHeader({
    super.key,
    required this.header,
    required this.body,
    this.headerColor,
    this.elevation = 2.0,
  });

  final Widget header;
  final Widget body;
  final Color? headerColor;
  final double elevation;

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final bg = headerColor ?? appTheme.surface;

    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _StickyHeaderDelegate(
            child: Material(
              color: bg,
              elevation: elevation,
              child: header,
            ),
            minHeight: 56,
            maxHeight: 80,
          ),
        ),
        SliverToBoxAdapter(child: body),
      ],
    );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _StickyHeaderDelegate({
    required this.child,
    required this.minHeight,
    required this.maxHeight,
  });

  final Widget child;
  final double minHeight;
  final double maxHeight;

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_StickyHeaderDelegate old) =>
      old.minHeight != minHeight ||
      old.maxHeight != maxHeight ||
      old.child != child;
}
