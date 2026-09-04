import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/theme/app_font_family.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/mock_tasks.dart';
import '../models/task_models.dart';
import '../widgets/task_widgets.dart';

/// Task details screen — renders the exact Figma 05-tasks variants by task status:
/// - Pending: info + notice + milestones + "Submit Task" bottom button
/// - In Review / Resubmitted: + submission cards, no bottom button
/// - Rejected: + previous submission + resubmission reason + "Resubmit Task"
/// - Completed: two submissions, all milestones done, read-only
class TaskDetailsScreen extends StatelessWidget {
  final String taskId;

  const TaskDetailsScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MockTasks.instance,
      builder: (context, _) {
        final task = MockTasks.instance.byId(taskId);
        return Scaffold(
          backgroundColor: AppColors.scaffold,
          appBar: CommonAppBar(
            title: AppStrings.taskDetails,
            subtitle: AppStrings.activeAssignment,
          ),
          body: task == null
              ? const Center(
                  child: PText(
                    'Task not found',
                    level: AppFontLevel.subTitle,
                    fontColor: AppColors.textGrey,
                  ),
                )
              : ListView(
                  padding: EdgeInsets.all(16.sdpSpace),
                  children: [
                    PText.appName(
                      task.title,
                      family: AppFontFamily.outfit,
                      fontWeight: FontWeight.w800,
                      fontColor: AppColors.textDark,
                    ),
                    SizedBox(height: 4.sdpSpace),
                    PText.subTitle(
                      task.dateLabel,
                      fontColor: AppColors.textSoft,
                    ),
                    SizedBox(height: 20.sdpSpace),
                    TaskInfoCard(task: task),
                    if (task.highPriority) ...[
                      SizedBox(height: 16.sdpSpace),
                      const HighPriorityNoticeCard(),
                    ],
                    // Submission cards — one per round (task-details-2..5)
                    for (final submission in task.submissions) ...[
                      SizedBox(height: 16.sdpSpace),
                      SubmissionDetailsCard(
                        submission: submission,
                        onMediaTap: submission.media.isEmpty
                            ? null
                            : (media, index) => Navigator.pushNamed(
                                context,
                                AppRoutes.uploadedFilePreview,
                                arguments: {
                                  'taskTitle': task.title,
                                  'taskDate': task.dateLabel,
                                  'media': submission.media,
                                  'initialIndex': index,
                                },
                              ),
                      ),
                    ],
                    if (task.resubmissionReason != null) ...[
                      SizedBox(height: 16.sdpSpace),
                      ResubmissionReasonCard(reason: task.resubmissionReason!),
                    ],
                    SizedBox(height: 16.sdpSpace),
                    MilestonesTimeline(milestones: task.milestones),
                    SizedBox(height: 16.sdpSpace),
                  ],
                ),
          bottomNavigationBar: task != null && task.isActionable
              ? SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      16.sdpSpace,
                      8.sdpSpace,
                      16.sdpSpace,
                      16.sdpSpace,
                    ),
                    child: PrimaryButton(
                      label: task.status == TaskStatus.rejected
                          ? AppStrings.resubmitTask
                          : AppStrings.submitTask,
                      onPressed: () => Navigator.pushNamed(
                        context,
                        AppRoutes.submitCompletion,
                        arguments: {'taskId': task.id},
                      ),
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }
}
