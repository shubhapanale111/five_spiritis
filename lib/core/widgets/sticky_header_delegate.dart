import 'package:flutter/material.dart';

/// Pinned sliver header delegate for fragment first-row sticky headers.
class StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;
  final double minHeight;

  const StickyHeaderDelegate({
    required this.child,
    this.height = 72,
    this.minHeight = 0,
  });

  double get _extent => height < minHeight ? minHeight : height;

  @override
  double get minExtent => _extent;
  @override
  double get maxExtent => _extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  // ponytail: must rebuild so stateful header content (e.g. salary filter pills) reflects taps.
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}
