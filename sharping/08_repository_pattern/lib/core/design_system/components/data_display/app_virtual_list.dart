import 'package:flutter/material.dart';

/// A virtualized list widget using Flutter's ListView.builder for large datasets.
class AppVirtualList<T> extends StatelessWidget {
  const AppVirtualList({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.separatorBuilder,
    this.emptyWidget,
    this.loadingWidget,
    this.isLoading = false,
    this.controller,
    this.physics,
    this.padding,
    this.shrinkWrap = false,
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Widget Function(BuildContext context, int index)? separatorBuilder;
  final Widget? emptyWidget;
  final Widget? loadingWidget;
  final bool isLoading;
  final ScrollController? controller;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return loadingWidget ??
          const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      return emptyWidget ?? const SizedBox.shrink();
    }

    if (separatorBuilder != null) {
      return ListView.separated(
        controller: controller,
        physics: physics,
        padding: padding,
        shrinkWrap: shrinkWrap,
        itemCount: items.length,
        separatorBuilder: separatorBuilder!,
        itemBuilder: (ctx, i) => itemBuilder(ctx, items[i], i),
      );
    }

    return ListView.builder(
      controller: controller,
      physics: physics,
      padding: padding,
      shrinkWrap: shrinkWrap,
      itemCount: items.length,
      itemBuilder: (ctx, i) => itemBuilder(ctx, items[i], i),
    );
  }
}
