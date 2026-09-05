import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../models/finance_models.dart';

class StatusFilterSheet extends StatelessWidget {
  final FinanceStatus? selected;

  const StatusFilterSheet({super.key, this.selected});

  static Future<FinanceStatus?> show(
    BuildContext context,
    FinanceStatus? selected,
  ) {
    return showModalBottomSheet<FinanceStatus>(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24.sdpRadius),
        ),
      ),
      builder: (_) => StatusFilterSheet(selected: selected),
    );
  }

  @override
  Widget build(BuildContext context) {
    const options = FinanceStatus.values;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final o in [null, ...options])
              ListTile(
                title: PText.title(
                  o == null ? 'All' : o.label,
                  fontWeight: FontWeight.w600,
                  fontColor: o == selected
                      ? AppColors.primary
                      : AppColors.textDark,
                ),
                onTap: () => Navigator.pop(context, o),
              ),
          ],
        ),
      ),
    );
  }
}