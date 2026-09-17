import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/primary_button.dart';

class TaskNotCompletedDialog extends StatefulWidget {
  final int totalPending;
  final int dueTodayCount;
  final int overdueCount;
  final List<dynamic> tasks;

  const TaskNotCompletedDialog({
    super.key,
    this.totalPending = 0,
    this.dueTodayCount = 0,
    this.overdueCount = 0,
    this.tasks = const [],
  });

  static Future<String?> show(
    BuildContext context, {
    int totalPending = 0,
    int dueTodayCount = 0,
    int overdueCount = 0,
    List<dynamic> tasks = const [],
  }) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.sdpRadius),
        ),
        child: TaskNotCompletedDialog(
          totalPending: totalPending,
          dueTodayCount: dueTodayCount,
          overdueCount: overdueCount,
          tasks: tasks,
        ),
      ),
    );
  }

  @override
  State<TaskNotCompletedDialog> createState() => _TaskNotCompletedDialogState();
}

class _TaskNotCompletedDialogState extends State<TaskNotCompletedDialog> {
  final TextEditingController _ctrl = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) {
      setState(() {
        _errorText = 'Please provide a reason for incomplete tasks.';
      });
      return;
    }
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final tasksList = widget.tasks;

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.sdpSpace),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 56.sdpSize,
            height: 56.sdpSize,
            decoration: const BoxDecoration(
              color: Color(0xFFFFEBEE),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SvgPicture.asset(
                AppAssets.alert,
                width: 26.sdpIcon,
                height: 26.sdpIcon,
              ),
            ),
          ),
          SizedBox(height: 12.sdpSpace),
          PText.heading3(
            AppStrings.taskNotCompleted,
            fontWeight: FontWeight.w700,
            fontColor: AppColors.textDark,
            align: TextAlign.center,
          ),
          SizedBox(height: 6.sdpSpace),
          PText.subTitle(
            'You still have incomplete tasks assigned to you or your branch.',
            fontColor: AppColors.textGrey,
            align: TextAlign.center,
          ),
          SizedBox(height: 12.sdpSpace),

          // Statistics row
          Row(
            children: [
              Expanded(
                child: _buildBadge(
                  '${widget.totalPending}',
                  'Pending',
                  const Color(0xFFFFEBEE),
                  const Color(0xFFC62828),
                ),
              ),
              if (widget.dueTodayCount > 0) ...[
                SizedBox(width: 8.sdpSpace),
                Expanded(
                  child: _buildBadge(
                    '${widget.dueTodayCount}',
                    'Due Today',
                    const Color(0xFFFFF8E1),
                    const Color(0xFFF57F17),
                  ),
                ),
              ],
              if (widget.overdueCount > 0) ...[
                SizedBox(width: 8.sdpSpace),
                Expanded(
                  child: _buildBadge(
                    '${widget.overdueCount}',
                    'Overdue',
                    const Color(0xFFFFEBEE),
                    const Color(0xFFB71C1C),
                  ),
                ),
              ],
            ],
          ),

          // Preview list of tasks if available
          if (tasksList.isNotEmpty) ...[
            SizedBox(height: 12.sdpSpace),
            Container(
              constraints: BoxConstraints(maxHeight: 140.sdpSize),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(12.sdpRadius),
                border: Border.all(color: AppColors.border),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(
                  horizontal: 10.sdpSpace,
                  vertical: 8.sdpSpace,
                ),
                itemCount: tasksList.length,
                separatorBuilder: (context, index) => Divider(
                  height: 12.sdpSpace,
                  color: AppColors.border.withValues(alpha: 0.5),
                ),
                itemBuilder: (context, index) {
                  final task = tasksList[index] as Map<String, dynamic>;
                  final title = task['title'] as String? ?? 'Untitled Task';
                  final isOverdue = task['isOverdue'] == true;
                  final branchName = task['assignedBranchName'] as String?;
                  final deadline = task['deadlineTime'] as String? ?? task['dueDateString'] as String? ?? '';

                  return Row(
                    children: [
                      Icon(
                        isOverdue ? Icons.warning_amber_rounded : Icons.assignment_outlined,
                        size: 16.sdpIcon,
                        color: isOverdue ? const Color(0xFFC62828) : AppColors.primary,
                      ),
                      SizedBox(width: 8.sdpSpace),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PText.small(
                              title,
                              fontWeight: FontWeight.w600,
                              fontColor: AppColors.textDark,
                              maxLines: 1,
                            ),
                            if (branchName != null && branchName.isNotEmpty)
                              PText.extraSmall(
                                'Branch: $branchName',
                                fontColor: AppColors.textGrey,
                              ),
                          ],
                        ),
                      ),
                      if (deadline.isNotEmpty)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 6.sdpSpace, vertical: 2.sdpSpace),
                          decoration: BoxDecoration(
                            color: isOverdue ? const Color(0xFFFFEBEE) : Colors.white,
                            borderRadius: BorderRadius.circular(4.sdpRadius),
                            border: Border.all(
                              color: isOverdue ? const Color(0xFFEF9A9A) : AppColors.border,
                            ),
                          ),
                          child: PText.extraSmall(
                            deadline,
                            fontColor: isOverdue ? const Color(0xFFC62828) : AppColors.textGrey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],

          SizedBox(height: 14.sdpSpace),
          Align(
            alignment: Alignment.centerLeft,
            child: PText.small(
              'Reason for incomplete tasks *',
              fontWeight: FontWeight.w600,
              fontColor: AppColors.textDark,
            ),
          ),
          SizedBox(height: 6.sdpSpace),
          TextField(
            controller: _ctrl,
            maxLines: 3,
            onChanged: (_) {
              if (_errorText != null) {
                setState(() => _errorText = null);
              }
            },
            decoration: InputDecoration(
              hintText: 'Explain why tasks could not be completed...',
              hintStyle: AppFont.of(
                AppFontLevel.subTitle,
                color: const Color(0xFFBBBBBB),
              ),
              filled: true,
              fillColor: Colors.white,
              errorText: _errorText,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.sdpRadius),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.sdpRadius),
                borderSide: BorderSide(
                  color: _errorText != null ? Colors.red : AppColors.border,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.sdpRadius),
                borderSide: BorderSide(
                  color: _errorText != null ? Colors.red : AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
          SizedBox(height: 16.sdpSpace),
          PrimaryButton(
            label: AppStrings.submitAndCheckOut,
            onPressed: _handleSubmit,
          ),
          SizedBox(height: 10.sdpSpace),
          SizedBox(
            width: double.infinity,
            height: 44.sdpSize,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context, null),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.sdpRadius),
                ),
                side: const BorderSide(color: AppColors.border),
              ),
              child: PText.title(
                AppStrings.back,
                fontWeight: FontWeight.w600,
                fontColor: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String count, String label, Color bg, Color fg) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.sdpSpace, horizontal: 6.sdpSpace),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10.sdpRadius),
      ),
      child: Column(
        children: [
          PText.heading3(count, fontWeight: FontWeight.w800, fontColor: fg),
          SizedBox(height: 2.sdpSpace),
          PText.extraSmall(label, fontColor: fg, fontWeight: FontWeight.w600),
        ],
      ),
    );
  }
}