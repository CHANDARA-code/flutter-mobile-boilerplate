import 'package:flutter/material.dart';

import '../responsive/responsive_layout.dart';

/// The three responsive viewport tiers.
enum ResponsiveSpacingTier {
  compact,
  regular,
  expanded,
}

/// An immutable token set providing adaptive spacing, margins, gutters, and insets
/// scaled for compact (mobile), regular (tablet), and expanded (desktop) viewports.
@immutable
class ResponsiveSpacing {
  const ResponsiveSpacing({
    required this.tier,
    required this.xxs,
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
    required this.gutter,
    required this.pagePadding,
    required this.cardPadding,
  });

  /// Resolves the ambient [ResponsiveSpacing] from the nearest [MediaQuery] width.
  factory ResponsiveSpacing.of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return ResponsiveSpacing.fromWidth(width);
  }

  /// Pure width-based resolution mapping viewport width to [ResponsiveSpacing].
  ///
  /// - `width > AppBreakpoints.tabletMax (1200.0)` -> [ResponsiveSpacing.expanded]
  /// - `width >= AppBreakpoints.mobileMax (768.0)` -> [ResponsiveSpacing.regular]
  /// - `else` -> [ResponsiveSpacing.compact]
  factory ResponsiveSpacing.fromWidth(double width) {
    if (width > AppBreakpoints.tabletMax) {
      return ResponsiveSpacing.expanded;
    } else if (width >= AppBreakpoints.mobileMax) {
      return ResponsiveSpacing.regular;
    } else {
      return ResponsiveSpacing.compact;
    }
  }

  /// Compact token preset for viewports < 768.0px.
  static const ResponsiveSpacing compact = ResponsiveSpacing(
    tier: ResponsiveSpacingTier.compact,
    xxs: 2.0,
    xs: 4.0,
    sm: 8.0,
    md: 12.0,
    lg: 16.0,
    xl: 20.0,
    xxl: 28.0,
    gutter: 12.0,
    pagePadding: EdgeInsets.all(16.0),
    cardPadding: EdgeInsets.all(12.0),
  );

  /// Regular token preset for viewports between 768.0px and 1200.0px.
  static const ResponsiveSpacing regular = ResponsiveSpacing(
    tier: ResponsiveSpacingTier.regular,
    xxs: 3.0,
    xs: 6.0,
    sm: 12.0,
    md: 16.0,
    lg: 24.0,
    xl: 32.0,
    xxl: 40.0,
    gutter: 16.0,
    pagePadding: EdgeInsets.all(24.0),
    cardPadding: EdgeInsets.all(16.0),
  );

  /// Expanded token preset for viewports > 1200.0px.
  static const ResponsiveSpacing expanded = ResponsiveSpacing(
    tier: ResponsiveSpacingTier.expanded,
    xxs: 4.0,
    xs: 8.0,
    sm: 16.0,
    md: 24.0,
    lg: 32.0,
    xl: 40.0,
    xxl: 48.0,
    gutter: 24.0,
    pagePadding: EdgeInsets.all(32.0),
    cardPadding: EdgeInsets.all(24.0),
  );

  /// The active viewport tier.
  final ResponsiveSpacingTier tier;

  /// Extra extra small spacing (compact: 2.0, regular: 3.0, expanded: 4.0).
  final double xxs;

  /// Extra small spacing (compact: 4.0, regular: 6.0, expanded: 8.0).
  final double xs;

  /// Small spacing (compact: 8.0, regular: 12.0, expanded: 16.0).
  final double sm;

  /// Medium spacing (compact: 12.0, regular: 16.0, expanded: 24.0).
  final double md;

  /// Large spacing (compact: 16.0, regular: 24.0, expanded: 32.0).
  final double lg;

  /// Extra large spacing (compact: 20.0, regular: 32.0, expanded: 40.0).
  final double xl;

  /// Extra extra large spacing (compact: 28.0, regular: 40.0, expanded: 48.0).
  final double xxl;

  /// Recommended gutter / inter-item spacing for lists and grids.
  final double gutter;

  /// Recommended outer container / page padding.
  final EdgeInsets pagePadding;

  /// Recommended inner container / card padding.
  final EdgeInsets cardPadding;

  // Insets (all sides)
  EdgeInsets get paddingXxs => EdgeInsets.all(xxs);
  EdgeInsets get paddingXs => EdgeInsets.all(xs);
  EdgeInsets get paddingSm => EdgeInsets.all(sm);
  EdgeInsets get paddingMd => EdgeInsets.all(md);
  EdgeInsets get paddingLg => EdgeInsets.all(lg);
  EdgeInsets get paddingXl => EdgeInsets.all(xl);
  EdgeInsets get paddingXxl => EdgeInsets.all(xxl);

  // Symmetric Horizontal
  EdgeInsets get horizontalXs => EdgeInsets.symmetric(horizontal: xs);
  EdgeInsets get horizontalSm => EdgeInsets.symmetric(horizontal: sm);
  EdgeInsets get horizontalMd => EdgeInsets.symmetric(horizontal: md);
  EdgeInsets get horizontalLg => EdgeInsets.symmetric(horizontal: lg);
  EdgeInsets get horizontalXl => EdgeInsets.symmetric(horizontal: xl);

  // Symmetric Vertical
  EdgeInsets get verticalXs => EdgeInsets.symmetric(vertical: xs);
  EdgeInsets get verticalSm => EdgeInsets.symmetric(vertical: sm);
  EdgeInsets get verticalMd => EdgeInsets.symmetric(vertical: md);
  EdgeInsets get verticalLg => EdgeInsets.symmetric(vertical: lg);
  EdgeInsets get verticalXl => EdgeInsets.symmetric(vertical: xl);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResponsiveSpacing &&
          runtimeType == other.runtimeType &&
          tier == other.tier &&
          xxs == other.xxs &&
          xs == other.xs &&
          sm == other.sm &&
          md == other.md &&
          lg == other.lg &&
          xl == other.xl &&
          xxl == other.xxl &&
          gutter == other.gutter &&
          pagePadding == other.pagePadding &&
          cardPadding == other.cardPadding;

  @override
  int get hashCode => Object.hash(
        tier,
        xxs,
        xs,
        sm,
        md,
        lg,
        xl,
        xxl,
        gutter,
        pagePadding,
        cardPadding,
      );

  @override
  String toString() =>
      'ResponsiveSpacing(tier: ${tier.name}, gutter: $gutter, pagePadding: $pagePadding, cardPadding: $cardPadding)';
}
