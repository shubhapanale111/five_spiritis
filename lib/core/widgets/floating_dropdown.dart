import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../utils/p_text.dart';
import '../utils/sdp.dart';

/// Forces the dropdown to open in a specific direction,
/// overriding automatic space detection.
enum DropdownForcePosition { top, bottom }

/// A single item in the [FloatingDropdown].
class FloatingDropdownItem<T> {
  final T value;
  final String label;

  const FloatingDropdownItem({required this.value, required this.label});
}

/// Floating dropdown overlay — appears near the field, never hides it.
/// Max [maxVisibleItems] shown; internal scroll when exceeded.
/// Smart position detection: opens above or below based on available space.
/// Pass [forcePosition] to override auto-detection.
class FloatingDropdown<T> {
  FloatingDropdown._();

  static OverlayEntry? _currentEntry;

  /// Dismiss any open dropdown.
  static void dismiss() {
    _currentEntry?.remove();
    _currentEntry = null;
  }

  /// Shows a floating dropdown anchored to [context]'s position.
  ///
  /// [items] — the options list.
  /// [selectedValue] — currently selected value (highlights it).
  /// [onSelected] — callback when user taps an item.
  /// [maxVisibleItems] — max items visible before scroll (default 10).
  /// [forcePosition] — null = auto-detect, otherwise top/bottom.
  /// [width] — dropdown width; null = match field width.
  static Future<void> show<T>({
    required BuildContext context,
    required RenderBox fieldRenderBox,
    required List<FloatingDropdownItem<T>> items,
    required ValueChanged<T> onSelected,
    T? selectedValue,
    int maxVisibleItems = 10,
    DropdownForcePosition? forcePosition,
    double? width,
  }) async {
    dismiss();

    final screenWidth = MediaQuery.of(context).size.width;
    final fieldSize = fieldRenderBox.size;
    final fieldPosition = localToGlobal(fieldRenderBox, Offset.zero);

    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final overlaySize = overlay.size;

    // Space available above and below the field
    final spaceAbove = fieldPosition.dy;
    final spaceBelow = overlaySize.height - fieldPosition.dy - fieldSize.height;

    // Each item is roughly 48px, plus 16px padding top+bottom
    final itemHeight = 48.0;
    final totalHeight = (items.length * itemHeight) + 16.0;
    final visibleHeight = totalHeight.clamp(
      0.0,
      maxVisibleItems * itemHeight + 16.0,
    );

    // Determine position
    bool openAbove;
    if (forcePosition == DropdownForcePosition.top) {
      openAbove = true;
    } else if (forcePosition == DropdownForcePosition.bottom) {
      openAbove = false;
    } else {
      // Auto-detect: prefer below, but flip if not enough space
      openAbove = spaceBelow < visibleHeight && spaceAbove > spaceBelow;
    }

    // Default width: screen width minus 20%
    final dropdownWidth = width ?? (screenWidth * 0.4);
    double left = fieldPosition.dx;
    double top;
    if (openAbove) {
      top = fieldPosition.dy - visibleHeight - 4.sdpSpace;
    } else {
      top = fieldPosition.dy + fieldSize.height + 4.sdpSpace;
    }

    // Clamp horizontal to stay within screen
    if (left + dropdownWidth > overlaySize.width) {
      left = overlaySize.width - dropdownWidth - 16.sdpSpace;
    }
    if (left < 16.sdpSpace) left = 16.sdpSpace;

    // Clamp vertical — if it would go off-screen, adjust
    if (top < 0) top = 8.sdpSpace;
    if (top + visibleHeight > overlaySize.height) {
      top = overlaySize.height - visibleHeight - 8.sdpSpace;
    }

    final entry = OverlayEntry(
      builder: (_) => Stack(
        children: [
          // Tap anywhere to dismiss
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: dismiss,
            ),
          ),
          // Dropdown card
          Positioned(
            left: left,
            top: top,
            width: dropdownWidth,
            child: _DropdownCard<T>(
              items: items,
              selectedValue: selectedValue,
              onSelected: (val) {
                dismiss();
                onSelected(val);
              },
              maxVisibleItems: maxVisibleItems,
            ),
          ),
        ],
      ),
    );

    _currentEntry = entry;
    Overlay.of(context).insert(entry);
  }

  static Offset localToGlobal(RenderBox box, Offset offset) {
    return box.localToGlobal(offset);
  }
}

class _DropdownCard<T> extends StatelessWidget {
  final List<FloatingDropdownItem<T>> items;
  final T? selectedValue;
  final ValueChanged<T> onSelected;
  final int maxVisibleItems;

  const _DropdownCard({
    required this.items,
    required this.onSelected,
    this.selectedValue,
    required this.maxVisibleItems,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxVisibleItems * 48.0 + 16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.sdpRadius),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.sdpRadius),
          child: ListView.builder(
            padding: EdgeInsets.symmetric(vertical: 8.sdpSpace),
            shrinkWrap: true,
            itemCount: items.length,
            itemBuilder: (_, i) {
              final item = items[i];
              final isSelected = item.value == selectedValue;
              return InkWell(
                onTap: () => onSelected(item.value),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.sdpSpace,
                    vertical: 12.sdpSpace,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: PText.title(
                          item.label,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontColor: isSelected
                              ? AppColors.primary
                              : AppColors.textDark,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isSelected)
                        const Icon(
                          Icons.check,
                          color: AppColors.primary,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
