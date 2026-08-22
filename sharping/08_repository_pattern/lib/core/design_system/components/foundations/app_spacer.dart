import 'package:flutter/material.dart';
import '../../tokens/app_spacing.dart';

/// A token-bound spacing box widget for creating fixed dimensional or flexible space
/// between widgets. Automatically wrapped in [ExcludeSemantics] to prevent assistive
/// technology pollution.
class AppSpacer extends StatelessWidget {
  /// Custom dimensional spacer.
  const AppSpacer({
    super.key,
    this.width,
    this.height,
  }) : flex = null;

  /// Creates a vertical spacer with the specified height. Defaults to [AppSpacing.md] (12.0).
  const AppSpacer.vertical([
    double size = AppSpacing.md,
    Key? key,
  ])  : width = null,
        height = size,
        flex = null,
        super(key: key);

  /// Creates a horizontal spacer with the specified width. Defaults to [AppSpacing.md] (12.0).
  const AppSpacer.horizontal([
    double size = AppSpacing.md,
    Key? key,
  ])  : width = size,
        height = null,
        flex = null,
        super(key: key);

  /// Creates a flexible spacer for use within [Row], [Column], or [Flex].
  const AppSpacer.flex([
    this.flex = 1,
    Key? key,
  ])  : width = null,
        height = null,
        super(key: key);

  /// 2.0px spacer ([AppSpacing.xxs]).
  const AppSpacer.xxs({
    super.key,
    Axis axis = Axis.vertical,
  })  : width = axis == Axis.horizontal ? AppSpacing.xxs : null,
        height = axis == Axis.vertical ? AppSpacing.xxs : null,
        flex = null;

  /// 4.0px spacer ([AppSpacing.xs]).
  const AppSpacer.xs({
    super.key,
    Axis axis = Axis.vertical,
  })  : width = axis == Axis.horizontal ? AppSpacing.xs : null,
        height = axis == Axis.vertical ? AppSpacing.xs : null,
        flex = null;

  /// 8.0px spacer ([AppSpacing.sm]).
  const AppSpacer.sm({
    super.key,
    Axis axis = Axis.vertical,
  })  : width = axis == Axis.horizontal ? AppSpacing.sm : null,
        height = axis == Axis.vertical ? AppSpacing.sm : null,
        flex = null;

  /// 12.0px spacer ([AppSpacing.md]).
  const AppSpacer.md({
    super.key,
    Axis axis = Axis.vertical,
  })  : width = axis == Axis.horizontal ? AppSpacing.md : null,
        height = axis == Axis.vertical ? AppSpacing.md : null,
        flex = null;

  /// 16.0px spacer ([AppSpacing.lg]).
  const AppSpacer.lg({
    super.key,
    Axis axis = Axis.vertical,
  })  : width = axis == Axis.horizontal ? AppSpacing.lg : null,
        height = axis == Axis.vertical ? AppSpacing.lg : null,
        flex = null;

  /// 24.0px spacer ([AppSpacing.xl]).
  const AppSpacer.xl({
    super.key,
    Axis axis = Axis.vertical,
  })  : width = axis == Axis.horizontal ? AppSpacing.xl : null,
        height = axis == Axis.vertical ? AppSpacing.xl : null,
        flex = null;

  /// 32.0px spacer ([AppSpacing.xxl]).
  const AppSpacer.xxl({
    super.key,
    Axis axis = Axis.vertical,
  })  : width = axis == Axis.horizontal ? AppSpacing.xxl : null,
        height = axis == Axis.vertical ? AppSpacing.xxl : null,
        flex = null;

  /// Width of the spacer box in logical pixels.
  final double? width;

  /// Height of the spacer box in logical pixels.
  final double? height;

  /// Flex factor when used as a flex spacer in flex containers.
  final int? flex;

  @override
  Widget build(BuildContext context) {
    if (flex != null) {
      return Expanded(
        flex: flex!,
        child: const ExcludeSemantics(
          child: SizedBox.shrink(),
        ),
      );
    }
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
      ),
    );
  }
}
