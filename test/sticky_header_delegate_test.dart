import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:five_spirits/core/widgets/sticky_header_delegate.dart';

void main() {
  test('uses the content minimum when it exceeds the preferred height', () {
    const delegate = StickyHeaderDelegate(
      child: SizedBox.shrink(),
      height: 80,
      minHeight: 120,
    );

    expect(delegate.minExtent, 120);
    expect(delegate.maxExtent, 120);
  });
}
