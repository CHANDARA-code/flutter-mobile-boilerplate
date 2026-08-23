import 'package:flutter/material.dart';

import '../responsive/responsive_layout.dart';
import 'app_spacing.dart';

/// Responsive spacing tier returned by [ResponsiveSpacing.of].
enum SpacingTier { compact, regular, expanded }

/// Breakpoint-adaptive spacing token set.
///
/// | Tier     | Viewport       | Base gutter | Content pad | Card gap |
/// |----------|---------------|-------------|-------------|----------|
/// | compact  | < 768 px      | 8 dp        | 12 dp       | 8 dp     |
/// | regular  | 768 – 1200 px | 16 dp       | 24 dp       | 12 dp    |
/// | expanded | > 1200 px     | 24 dp       | 32 dp       | 16 dp    |
@immutable
class ResponsiveSpacingData {
  const ResponsiveSpacingData({
    required this.tier,
    required this.gutter,
    required this.contentPadding,
    required this.cardGap,
    required this.sectionGap,
  });

  /// Which breakpoint tier this data represents.
  final SpacingTier tier;

  /// Horizontal gutter between items in a row.
  final double gutter;

  /// Horizontal padding applied to screen-edge content.
  final double contentPadding;

  /// Vertical gap between cards / list items.
  final double cardGap;

  /// Vertical gap between major page sections.
  final double sectionGap;

  /// Horizontal [EdgeInsets] using [contentPadding].
  EdgeInsets get horizontalInsets =>
      EdgeInsets.symmetric(horizontal: contentPadding);

  /// All-sides [EdgeInsets] using [contentPadding].
  EdgeInsets get allInsets => EdgeInsets.all(contentPadding);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResponsiveSpacingData &&
          runtimeType == other.runtimeType &&
          tier == other.tier;

  @override
  int get hashCode => tier.hashCode;
}

/// Factory for viewport-adaptive spacing tokens.
///
/// Usage (anywhere you have a [BuildContext]):
/// ```dart
/// final spacing = context.responsiveSpacing;
/// Padding(padding: spacing.horizontalInsets, child: ...)
/// ```
abstract class ResponsiveSpacing {
  static const ResponsiveSpacingData _compact = ResponsiveSpacingData(
    tier: SpacingTier.compact,
    gutter: AppSpacing.sm,       // 8
    contentPadding: AppSpacing.md, // 12
    cardGap: AppSpacing.sm,      // 8
    sectionGap: AppSpacing.xl,   // 24
  );

  static const ResponsiveSpacingData _regular = ResponsiveSpacingData(
    tier: SpacingTier.regular,
    gutter: AppSpacing.lg,       // 16
    contentPadding: AppSpacing.xl, // 24
    cardGap: AppSpacing.md,      // 12
    sectionGap: AppSpacing.xxl,  // 32
  );

  static const ResponsiveSpacingData _expanded = ResponsiveSpacingData(
    tier: SpacingTier.expanded,
    gutter: AppSpacing.xl,       // 24
    contentPadding: AppSpacing.xxl, // 32
    cardGap: AppSpacing.lg,      // 16
    sectionGap: 48.0,
  );

  /// Returns the [ResponsiveSpacingData] for the current viewport width.
  static ResponsiveSpacingData of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= AppBreakpoints.tabletMax) return _expanded;
    if (width >= AppBreakpoints.mobileMax) return _regular;
    return _compact;
  }

  /// Returns the compact data (for testing without a BuildContext).
  static ResponsiveSpacingData compact() => _compact;

  /// Returns the regular data (for testing without a BuildContext).
  static ResponsiveSpacingData regular() => _regular;

  /// Returns the expanded data (for testing without a BuildContext).
  static ResponsiveSpacingData expanded() => _expanded;
}
