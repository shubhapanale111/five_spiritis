import 'package:flutter/material.dart';

/// Pinned sliver header delegate for fragment first-row sticky headers.
class StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  const StickyHeaderDelegate({required this.child, this.height = 72});

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  // ponytail: must rebuild so stateful header content (e.g. salary filter pills) reflects taps.
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => true;
}
