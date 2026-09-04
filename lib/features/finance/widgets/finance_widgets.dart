import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/floating_dropdown.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/common_text_field.dart';
import '../models/finance_models.dart';

/// Status -> title/icon colors (matches 08-finance PNGs).
Color financeStatusColor(FinanceStatus s) => switch (s) {
  FinanceStatus.pending => AppColors.primary,
  FinanceStatus.approved => AppColors.leaf,
  FinanceStatus.rejected => AppColors.error,
  FinanceStatus.cancel => AppColors.amber,
  FinanceStatus.closed => AppColors.leaf,
};

String financeStatusIcon(FinanceStatus s) => switch (s) {
  FinanceStatus.pending => AppAssets.statusPending,
  FinanceStatus.approved => AppAssets.statusApproved,
  FinanceStatus.closed => AppAssets.statusApproved,
  FinanceStatus.rejected => AppAssets.statusRejected,
  FinanceStatus.cancel => AppAssets.statusCancel,
};

/// Formats raw user input into Indian grouping (e.g. `15000` -> `15,000`).
/// Digits only in, grouped digits out (no ₹ — the field prefix shows that).
/// Empty stays empty; safe to call on every keystroke (converges, no loop).
String formatInrDigits(String input) {
  final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return '';
  if (digits.length <= 3) return digits;
  final last3 = digits.substring(digits.length - 3);
  var head = digits.substring(0, digits.length - 3);
  final parts = <String>[];
  while (head.length > 2) {
    parts.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  parts.insert(0, head);
  return '${parts.join(',')},$last3';
}

/// Digits-only + Indian grouping in a SINGLE input transaction.
/// Replaces the old digitsOnly-formatter + onChanged-rewrite pair, which
/// fought each other mid-keystroke (formatter stripped the commas the
/// rewrite had just inserted) and could leave the field un-enterable.
class InrAmountFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final formatted = formatInrDigits(digits);
    // ponytail: untouched when nothing changed — preserves IME selection
    // and composition instead of yanking the cursor every keystroke.
    if (formatted == newValue.text) return newValue;
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Info banner (tanLight bg + info.svg) used on forms + pending screens.
/// Pass [backgroundColor] (e.g. statCard tint) to match stats-card styling.
class FinanceInfoAlert extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  final Color iconColor;
  final Color textColor;
  const FinanceInfoAlert({
    super.key,
    required this.text,
    this.backgroundColor = AppColors.tanLight,
    this.iconColor = AppColors.primary,
    this.textColor = AppColors.textGrey,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16.sdpRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            AppAssets.info,
            width: 20.sdpIcon,
            height: 20.sdpIcon,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
          ),
          SizedBox(width: 12.sdpSpace),
          Expanded(
            child: PText.subTitle(text, fontColor: textColor),
          ),
        ],
      ),
    );
  }
}

/// Horizontal label (grey) / value (black bold) rows with dividers.
/// [filled] true -> tan bg (modals); false -> white card with shadow (screens).
class KeyValueDetailsCard extends StatelessWidget {
  final String? title;
  final List<({String label, String value})> rows;
  final bool filled;
  const KeyValueDetailsCard({
    super.key,
    this.title,
    required this.rows,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: filled ? AppColors.tanLight : Colors.white,
        borderRadius: BorderRadius.circular(24.sdpRadius),
        boxShadow: filled
            ? null
            : [
                const BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            PText.title(title!, fontWeight: FontWeight.w700),
            SizedBox(height: 12.sdpSpace),
          ],
          for (var i = 0; i < rows.length; i++) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                PText.subTitle(
                  rows[i].label,
                  fontColor: AppColors.textGrey,
                ),
                SizedBox(width: 12.sdpSpace),
                Flexible(
                  child: PText.subTitle(
                    rows[i].value,
                    fontWeight: FontWeight.w700,
                    align: TextAlign.right,
                  ),
                ),
              ],
            ),
            if (i != rows.length - 1)
              Divider(height: 24.sdpSpace, color: AppColors.borderLight),
          ],
        ],
      ),
    );
  }
}

/// Big status header card: tinted icon circle + colored title + grey subtitle.
class StatusHeaderCard extends StatelessWidget {
  final FinanceStatus status;
  final String title;
  final String subtitle;
  const StatusHeaderCard({
    super.key,
    required this.status,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final c = financeStatusColor(status);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.sdpRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          SvgPicture.asset(
            financeStatusIcon(status),
            width: 64.sdpSize,
            height: 64.sdpSize,
          ),
          SizedBox(height: 16.sdpSpace),
          PText.heading3(title, fontWeight: FontWeight.w700, fontColor: c),
          SizedBox(height: 4.sdpSpace),
          PText.subTitle(
            subtitle,
            fontColor: AppColors.textGrey,
            align: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Vertical 2-3 node status timeline (tan dots + line, colored end labels).
class StatusTimeline extends StatelessWidget {
  final List<TimelineEntry> items;
  const StatusTimeline({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.sdpRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PText.title('Status Timeline', fontWeight: FontWeight.w700),
          SizedBox(height: 16.sdpSpace),
          for (var i = 0; i < items.length; i++)
            _node(items[i], last: i == items.length - 1),
        ],
      ),
    );
  }

  Widget _node(TimelineEntry e, {required bool last}) {
    final c = financeStatusColor(e.status);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 14.sdpSize,
              height: 14.sdpSize,
              decoration: BoxDecoration(
                color: e.hollow ? Colors.transparent : AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
              ),
            ),
            if (!last)
              Container(width: 2, height: 40.sdpSize, color: AppColors.primary),
          ],
        ),
        SizedBox(width: 12.sdpSpace),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 24.sdpSpace),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PText.subTitle(
                  e.title,
                  fontWeight: FontWeight.w700,
                  fontColor: e.hollow || e.status == FinanceStatus.pending
                      ? (e.title == 'Request Submitted'
                            ? AppColors.textDark
                            : AppColors.primary)
                      : c,
                ),
                SizedBox(height: 2.sdpSpace),
                PText.small(
                  e.subtitle,
                  fontColor: e.hollow && e.title != 'Request Submitted'
                      ? AppColors.primary
                      : AppColors.textGrey,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Loan repayment schedule table (tan header, Upcoming tan / Paid green).
class RepaymentScheduleTable extends StatelessWidget {
  final List<RepaymentRow> rows;
  const RepaymentScheduleTable({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.sdpRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PText.title('Repayment Schedule', fontWeight: FontWeight.w700),
          SizedBox(height: 12.sdpSpace),
          ClipRRect(
            borderRadius: BorderRadius.circular(12.sdpRadius),
            child: Column(
              children: [
                Container(
                  color: AppColors.tanLight,
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.sdpSpace,
                    vertical: 10.sdpSpace,
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _H('Salary Month'),
                      ),
                      Expanded(child: _H('Deduction')),
                      Expanded(
                        child: _H('Status', align: TextAlign.right),
                      ),
                    ],
                  ),
                ),
                for (var i = 0; i < rows.length; i++)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.sdpSpace,
                      vertical: 10.sdpSpace,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: i == rows.length - 1
                            ? BorderSide.none
                            : const BorderSide(color: AppColors.borderLight),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: PText.subTitle(rows[i].month),
                        ),
                        Expanded(
                          child: PText.subTitle(
                            rows[i].deduction,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Expanded(
                          child: PText.subTitle(
                            rows[i].paid ? 'Paid' : 'Upcoming',
                            fontWeight: FontWeight.w600,
                            fontColor: rows[i].paid
                                ? AppColors.leaf
                                : AppColors.primary,
                            align: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _H extends StatelessWidget {
  final String text;
  final TextAlign align;
  const _H(this.text, {this.align = TextAlign.left});
  @override
  Widget build(BuildContext context) =>
      PText.small(text, fontWeight: FontWeight.w700, align: align);
}

/// Loan repayment progress card (title + % + amount + bar).
class RepaymentProgressBar extends StatelessWidget {
  final FinanceRequest request;
  const RepaymentProgressBar({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final pc = request.progressPc;
    final full = pc == 100;
    final fill = full ? AppColors.leaf : AppColors.primary;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.sdpRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PText.title('Repayment Progress', fontWeight: FontWeight.w700),
              PText.subTitle(
                '$pc%',
                fontColor: AppColors.textGrey,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
          SizedBox(height: 8.sdpSpace),
          PText.subTitle(request.paidAmount, fontWeight: FontWeight.w700),
          SizedBox(height: 8.sdpSpace),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: pc / 100,
              minHeight: 8,
              backgroundColor: AppColors.tanLight,
              valueColor: AlwaysStoppedAnimation<Color>(fill),
            ),
          ),
          if (full) ...[
            SizedBox(height: 8.sdpSpace),
            PText.small(
              'Your employee loan has been fully repaid.',
              fontColor: AppColors.leaf,
              fontWeight: FontWeight.w600,
            ),
          ],
        ],
      ),
    );
  }
}

/// Label + tap-to-open field wired to the shared [FloatingDropdown] overlay.
class FinanceDropdownField<T> extends StatelessWidget {
  final String label;
  final String? value;
  final String hint;
  final List<FloatingDropdownItem<T>> items;
  final T? selectedValue;
  final ValueChanged<T> onSelected;
  const FinanceDropdownField({
    super.key,
    required this.label,
    required this.hint,
    required this.items,
    required this.onSelected,
    this.value,
    this.selectedValue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PText.medium(label),
        SizedBox(height: 6.sdpSpace),
        Builder(
          builder: (fieldContext) => GestureDetector(
            onTap: () {
              final box =
                  fieldContext.findRenderObject() as RenderBox?;
              if (box == null) return;
              FloatingDropdown.show<T>(
                context: fieldContext,
                fieldRenderBox: box,
                items: items,
                selectedValue: selectedValue,
                onSelected: onSelected,
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 12.sdpSpace,
                vertical: 14.sdpSpace,
              ),
              decoration: BoxDecoration(
                color: AppColors.tanLight,
                borderRadius: BorderRadius.circular(12.sdpRadius),
                border: Border.all(color: AppColors.primary),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: PText.subTitle(
                      value ?? hint,
                      fontWeight: FontWeight.w600,
                      fontColor: value == null
                          ? AppColors.textGrey
                          : AppColors.textDark,
                    ),
                  ),
                  SvgPicture.asset(
                    AppAssets.chevronDown,
                    width: 20.sdpIcon,
                    height: 20.sdpIcon,
                    colorFilter: const ColorFilter.mode(
                      AppColors.textGrey,
                      BlendMode.srcIn,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Salary-hub action tile (icon circle + title + chevron).
class FinanceActionTile extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const FinanceActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24.sdpRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24.sdpRadius),
        child: Container(
          padding: EdgeInsets.all(16.sdpSpace),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24.sdpRadius),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44.sdpSize,
                height: 44.sdpSize,
                decoration: const BoxDecoration(
                  color: AppColors.tanLight,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: SvgPicture.asset(
                    icon,
                    width: 20.sdpIcon,
                    height: 20.sdpIcon,
                    colorFilter: const ColorFilter.mode(
                      AppColors.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.sdpSpace),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PText.subTitle(title, fontWeight: FontWeight.w700),
                    PText.small(subtitle, fontColor: AppColors.textGrey),
                  ],
                ),
              ),
              SvgPicture.asset(
                AppAssets.rightChevron,
                width: 20.sdpIcon,
                height: 20.sdpIcon,
                colorFilter: const ColorFilter.mode(
                  AppColors.textGrey,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool> showFinanceConfirm({
  required BuildContext context,
  required String title,
  required String subtitle,
  required List<({String label, String value})> rows,
  required String infoText,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black54,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(
        horizontal: MediaQuery.of(ctx).size.width * 0.05,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.sdpRadius),
      ),
      child: SizedBox(
        width: MediaQuery.of(ctx).size.width * 0.9,
        child: Padding(
          padding: EdgeInsets.all(24.sdpSpace),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              SvgPicture.asset(
                AppAssets.statusRequestSent,
                width: 64.sdpSize,
                height: 64.sdpSize,
              ),
              SizedBox(height: 16.sdpSpace),
              PText.heading3(
                title,
                fontWeight: FontWeight.w700,
                align: TextAlign.center,
              ),
              SizedBox(height: 4.sdpSpace),
              PText.subTitle(subtitle, fontColor: AppColors.textGrey),
              SizedBox(height: 16.sdpSpace),
              KeyValueDetailsCard(rows: rows, filled: true),
              SizedBox(height: 12.sdpSpace),
              FinanceInfoAlert(text: infoText),
              SizedBox(height: 16.sdpSpace),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'Cancel',
                      onPressed: () => Navigator.pop(context, false),
                    ),
                  ),
                  SizedBox(width: 12.sdpSpace),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Confirm & Submit',
                      onPressed: () => Navigator.pop(context, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    ),
  );
  return ok ?? false;
}

/// Cancel dialog with comment field. Returns comment, or null if dismissed.
Future<String?> showCancelRequestDialog({
  required BuildContext context,
  required String amount,
  required String date,
}) {
  final comment = TextEditingController();
  return showDialog<String>(
    context: context,
    barrierColor: Colors.black54,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(
        horizontal: MediaQuery.of(ctx).size.width * 0.05,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.sdpRadius),
      ),
      child: SizedBox(
        width: MediaQuery.of(ctx).size.width * 0.9,
        child: Padding(
          padding: EdgeInsets.all(24.sdpSpace),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              SvgPicture.asset(
                AppAssets.statusRequestSent,
                width: 64.sdpSize,
                height: 64.sdpSize,
              ),
              SizedBox(height: 16.sdpSpace),
              PText.heading3('Cancel Request?', fontWeight: FontWeight.w700),
              SizedBox(height: 4.sdpSpace),
              PText.subTitle(
                'Are you sure you want to cancel this salary advance request?',
                fontColor: AppColors.textGrey,
                align: TextAlign.center,
              ),
              SizedBox(height: 16.sdpSpace),
              KeyValueDetailsCard(
                filled: true,
                rows: [
                  (label: 'Requested Amount', value: amount),
                  (label: 'Request Date', value: date),
                ],
              ),
              SizedBox(height: 12.sdpSpace),
              CommonTextField(
                controller: comment,
                label: 'Comment',
                hint: 'Enter reason for cancel',
                maxLines: 3,
              ),
              SizedBox(height: 16.sdpSpace),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'Cancel',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  SizedBox(width: 12.sdpSpace),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Confirm & Submit',
                      onPressed: () => Navigator.pop(context, comment.text),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    ),
  );
}

/// Success dialog with single action (matches advance-request-sent-success).
Future<void> showFinanceSuccess({
  required BuildContext context,
  required String title,
  required String buttonText,
  required VoidCallback onAction,
}) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black54,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(
        horizontal: MediaQuery.of(ctx).size.width * 0.05,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.sdpRadius),
      ),
      child: SizedBox(
        width: MediaQuery.of(ctx).size.width * 0.9,
        child: Padding(
          padding: EdgeInsets.all(32.sdpSpace),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            SvgPicture.asset(
              AppAssets.statusApproved,
              width: 64.sdpSize,
              height: 64.sdpSize,
            ),
            SizedBox(height: 24.sdpSpace),
            PText.heading3(
              title,
              fontWeight: FontWeight.w700,
              align: TextAlign.center,
            ),
            SizedBox(height: 24.sdpSpace),
            PrimaryButton(
              label: buttonText,
              onPressed: () {
                Navigator.pop(context);
                onAction();
              },
            ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Status filter bottom sheet (All/Pending/Approved/Rejected/Cancel/Closed).
Future<FinanceStatus?> showStatusFilterSheet(
  BuildContext context,
  FinanceStatus? selected,
) {
  const options = FinanceStatus.values;
  return showModalBottomSheet<FinanceStatus>(
    context: context,
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(24.sdpRadius),
      ),
    ),
    builder: (_) => SafeArea(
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
    ),
  );
}
