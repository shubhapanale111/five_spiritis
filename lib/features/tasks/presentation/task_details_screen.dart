import 'package:five_spirits/features/dashboard/presentation/dashboard_screen.dart';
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
import '../../../core/widgets/skeleton_loader.dart';
import '../../../data/repositories/task_repository.dart';
import '../data/mock_tasks.dart';
import '../models/task_models.dart';
import '../widgets/task_widgets.dart';
import 'submit_completion_screen.dart';

class TaskDetailsScreen extends StatefulWidget {
  final String taskId;

  const TaskDetailsScreen({super.key, required this.taskId});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  bool _loading = true;
  String? _error;
  TaskAssignment? _task;
  bool _pendingRefresh = false;

  @override
  void initState() {
    super.initState();
    _fetchTask();
    // Listen for submission result when coming back from submit completion screen
    DashboardScreen.tabNotifier.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    // Refresh when returning from submit completion
    if (mounted && _pendingRefresh) {
      setState(() => _pendingRefresh = false);
      _fetchTask();
    }
  }

  Future<void> _fetchTask() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final task = await resolveTaskRepository().getTaskById(widget.taskId);
      if (!mounted) return;
      if (task != null) {
        setState(() {
          _task = task;
          _loading = false;
        });
      } else {
        final mock = MockTasks.instance.byId(widget.taskId);
        setState(() {
          _task = mock;
          _loading = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      final mock = MockTasks.instance.byId(widget.taskId);
      if (mock != null) {
        setState(() {
          _task = mock;
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to load task details. Please try again.';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = _task;

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(
        title: AppStrings.taskDetails,
        subtitle: AppStrings.activeAssignment,
      ),
      body: _buildBody(task),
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
                  onPressed: () async {
                    final result = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute<bool>(
                        builder: (_) => SubmitCompletionScreen(
                          taskId: task.id,
                          taskTitle: task.title,
                          taskDate: task.dateLabel,
                        ),
                      ),
                    );
                    // Update status locally if submission was successful
                    if (result == true && mounted) {
                      setState(() {
                        _task = task.copyWith(status: TaskStatus.inReview);
                      });
                    } else if (result != null && mounted) {
                      // Force refresh from API
                      _fetchTask();
                    }
                  },
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildBody(TaskAssignment? task) {
    if (_loading) {
      return const _TaskDetailsSkeleton();
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.sdpSpace),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 48.sdpSize,
                color: AppColors.error,
              ),
              SizedBox(height: 12.sdpSpace),
              PText(
                _error!,
                level: AppFontLevel.subTitle,
                fontColor: AppColors.textGrey,
                align: TextAlign.center,
              ),
              SizedBox(height: 16.sdpSpace),
              ElevatedButton(
                onPressed: _fetchTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.sdpRadius),
                  ),
                ),
                child: const Text(
                  'Retry',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (task == null) {
      return const Center(
        child: PText(
          'Task not found',
          level: AppFontLevel.subTitle,
          fontColor: AppColors.textGrey,
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _fetchTask,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16.sdpSpace),
        children: [
          PText.appName(
            task.title,
            family: AppFontFamily.outfit,
            fontWeight: FontWeight.w800,
            fontColor: AppColors.textDark,
          ),
          SizedBox(height: 4.sdpSpace),
          PText.subTitle(task.dateLabel, fontColor: AppColors.textSoft),
          if (task.dueDateString != null || task.dueTime != null) ...[
            SizedBox(height: 4.sdpSpace),
            PText.subTitle(
              'Due: ${task.dueDateString ?? ''}${task.dueTime != null ? ' ${task.dueTime}' : ''}'.trim(),
              fontColor: AppColors.textSoft,
            ),
          ],
          SizedBox(height: 20.sdpSpace),
          TaskInfoCard(task: task),
          if (task.highPriority) ...[
            SizedBox(height: 16.sdpSpace),
            const HighPriorityNoticeCard(),
          ],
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
    );
  }
}

/// Page-load skeleton — shown while the task-details API is being called.
class _TaskDetailsSkeleton extends StatelessWidget {
  const _TaskDetailsSkeleton();

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: ListView(
        padding: EdgeInsets.all(16.sdpSpace),
        children: [
          const SkeletonBox(width: 210, height: 24, radius: 6),
          SizedBox(height: 8.sdpSpace),
          const SkeletonBox(width: 140, height: 12, radius: 6),
          SizedBox(height: 20.sdpSpace),
          _card(
            children: [
              const SkeletonBox(height: 16, radius: 6),
              SizedBox(height: 10.sdpSpace),
              const SkeletonBox(height: 14, radius: 6),
              SizedBox(height: 10.sdpSpace),
              const SkeletonBox(height: 14, radius: 6),
              SizedBox(height: 10.sdpSpace),
              const SkeletonBox(height: 14, radius: 6),
              SizedBox(height: 18.sdpSpace),
              const SkeletonBox(height: 34, radius: 10),
            ],
          ),
          SizedBox(height: 16.sdpSpace),
          _card(
            children: [
              const SkeletonBox(width: 130, height: 16, radius: 6),
              SizedBox(height: 16.sdpSpace),
              const SkeletonBox(height: 14, radius: 6),
              SizedBox(height: 10.sdpSpace),
              const SkeletonBox(height: 14, radius: 6),
              SizedBox(height: 10.sdpSpace),
              const SkeletonBox(width: 180, height: 14, radius: 6),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
