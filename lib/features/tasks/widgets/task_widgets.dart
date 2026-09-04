import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../models/task_models.dart';

/// Outlined grey status chip (Pending/In Review/...) or filled red priority chip (High).
class StatusChip extends StatelessWidget {
  final String label;
  final bool outlined;
  final bool filled;

  const StatusChip(
    this.label, {
    super.key,
    this.outlined = false,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 10.sdpSpace,
        vertical: 4.sdpSpace,
      ),
      decoration: BoxDecoration(
        color: filled ? AppColors.dangerChip : Colors.transparent,
        borderRadius: BorderRadius.circular(20.sdpRadius),
        border: outlined ? Border.all(color: AppColors.border) : null,
      ),
      child: PText.small(
        label,
        fontWeight: FontWeight.w600,
        fontColor: filled ? AppColors.error : AppColors.textGrey,
      ),
    );
  }
}

/// White rounded card with TASK TYPE / DEADLINE (red), status + priority chips,
/// DESCRIPTION and ASSIGN TO — with borderLight dividers per Figma.
class TaskInfoCard extends StatelessWidget {
  final TaskAssignment task;

  const TaskInfoCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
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
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PText.label(
                      AppStrings.taskTypeLabel,
                      fontWeight: FontWeight.w500,
                      fontColor: AppColors.textSoft,
                    ),
                    SizedBox(height: 4.sdpSpace),
                    PText.subTitle(
                      task.type,
                      fontWeight: FontWeight.w600,
                      fontColor: AppColors.textDark,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PText.label(
                      AppStrings.deadlineUpper,
                      fontWeight: FontWeight.w500,
                      fontColor: AppColors.textSoft,
                    ),
                    SizedBox(height: 4.sdpSpace),
                    PText.subTitle(
                      task.deadlineLabel,
                      fontWeight: FontWeight.w700,
                      fontColor: AppColors.error,
                    ),
                  ],
                ),
              ),
              StatusChip(task.statusLabel, outlined: true),
              if (task.highPriority) ...[
                SizedBox(width: 8.sdpSpace),
                StatusChip(AppStrings.highPriority, filled: true),
              ],
            ],
          ),
          SizedBox(height: 12.sdpSpace),
          Divider(color: AppColors.borderLight, height: 1),
          SizedBox(height: 12.sdpSpace),
          PText.label(
            AppStrings.descriptionLabel,
            fontWeight: FontWeight.w500,
            fontColor: AppColors.textSoft,
          ),
          SizedBox(height: 4.sdpSpace),
          PText.medium(
            task.description,
            fontColor: AppColors.textBody,
            height: 1.5,
          ),
          SizedBox(height: 12.sdpSpace),
          Divider(color: AppColors.borderLight, height: 1),
          SizedBox(height: 12.sdpSpace),
          PText.label(
            AppStrings.assignToLabel,
            fontWeight: FontWeight.w500,
            fontColor: AppColors.textSoft,
          ),
          SizedBox(height: 4.sdpSpace),
          PText.medium(
            task.assignee,
            fontWeight: FontWeight.w600,
            fontColor: AppColors.textDark,
          ),
        ],
      ),
    );
  }
}

/// Red-tinted high priority penalty notice card.
class HighPriorityNoticeCard extends StatelessWidget {
  const HighPriorityNoticeCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: AppColors.dangerLight,
        borderRadius: BorderRadius.circular(12.sdpRadius),
        border: Border.all(color: AppColors.dangerBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            AppAssets.warningTriangle,
            width: 28.sdpIcon,
            height: 28.sdpIcon,
          ),
          SizedBox(width: 12.sdpSpace),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PText.title(
                  AppStrings.highPriorityNotice,
                  fontWeight: FontWeight.w600,
                  fontColor: AppColors.error,
                ),
                SizedBox(height: 4.sdpSpace),
                PText.small(
                  AppStrings.highPriorityNoticeMsg,
                  fontColor: AppColors.dangerDark,
                  height: 1.4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Square rounded thumbnail with optional video play overlay.

class MediaTile extends StatelessWidget {
  final TaskMedia media;
  final double size; // px
  final bool selected;
  final VoidCallback? onTap;

  const MediaTile({
    super.key,
    required this.media,
    this.size = 64,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size.sdpSize,
        height: size.sdpSize,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.sdpRadius),
          border: selected
              ? Border.all(color: AppColors.primary, width: 2)
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8.sdpRadius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _isFilePath(media.url)
                  ? Image.file(File(media.url), fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: AppColors.borderLight, child: Icon(Icons.image, color: AppColors.textGrey, size: 20)))
                  : CachedNetworkImage(
                      imageUrl: media.url,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: AppColors.borderLight),
                      errorWidget: (_, __, ___) => Container(color: AppColors.borderLight, child: Icon(Icons.image, color: AppColors.textGrey, size: 20)),
                    ),
              if (media.isVideo)
                Container(
                  color: Colors.black26,
                  alignment: Alignment.center,
                  child: SvgPicture.asset(
                    AppAssets.playCircle,
                    width: 28.sdpIcon,
                    height: 28.sdpIcon,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White card showing a task submission: MEDIA thumbnails grid + REMARK + SUBMITTED BY.
class SubmissionDetailsCard extends StatelessWidget {
  final TaskSubmission submission;
  final void Function(TaskMedia media, int index)? onMediaTap;

  const SubmissionDetailsCard({
    super.key,
    required this.submission,
    this.onMediaTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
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
          PText.label(
            AppStrings.mediaUpper,
            fontWeight: FontWeight.w500,
            fontColor: AppColors.textSoft,
          ),
          SizedBox(height: 8.sdpSpace),
          Wrap(
            spacing: 8.sdpSpace,
            runSpacing: 8.sdpSpace,
            children: [
              for (var i = 0; i < submission.media.length; i++)
                MediaTile(
                  media: submission.media[i],
                  size: 64,
                  onTap: onMediaTap == null
                      ? null
                      : () => onMediaTap!(submission.media[i], i),
                ),
            ],
          ),
          SizedBox(height: 12.sdpSpace),
          Divider(color: AppColors.borderLight, height: 1),
          SizedBox(height: 12.sdpSpace),
          PText.label(
            AppStrings.remarkUpper,
            fontWeight: FontWeight.w500,
            fontColor: AppColors.textSoft,
          ),
          SizedBox(height: 4.sdpSpace),
          PText.medium(
            submission.remark,
            fontColor: AppColors.textBody,
            height: 1.5,
          ),
          SizedBox(height: 12.sdpSpace),
          Divider(color: AppColors.borderLight, height: 1),
          SizedBox(height: 12.sdpSpace),
          PText.label(
            AppStrings.submittedByUpper,
            fontWeight: FontWeight.w500,
            fontColor: AppColors.textSoft,
          ),
          SizedBox(height: 4.sdpSpace),
          PText.subTitle(
            submission.submittedBy,
            fontWeight: FontWeight.w600,
            fontColor: AppColors.textDark,
          ),
        ],
      ),
    );
  }
}

/// White card showing the reviewer's resubmission request reason.

class ResubmissionReasonCard extends StatelessWidget {
  final String reason;

  const ResubmissionReasonCard({super.key, required this.reason});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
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
          PText.label(
            AppStrings.requestForResubmissionUpper,
            fontWeight: FontWeight.w500,
            fontColor: AppColors.textSoft,
          ),
          SizedBox(height: 4.sdpSpace),
          PText.medium(
            reason,
            fontWeight: FontWeight.w500,
            fontColor: AppColors.textDark,
          ),
        ],
      ),
    );
  }
}

/// Vertical milestone timeline — done ✓ brown filled, active ◎ brown ring, upcoming ○ grey.
class MilestonesTimeline extends StatelessWidget {
  final List<Milestone> milestones;

  const MilestonesTimeline({super.key, required this.milestones});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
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
          PText.heading4(AppStrings.milestones, fontWeight: FontWeight.w700),
          SizedBox(height: 16.sdpSpace),
          for (var i = 0; i < milestones.length; i++)
            _step(milestones[i], isLast: i == milestones.length - 1),
        ],
      ),
    );
  }

  Widget _step(Milestone m, {required bool isLast}) {
    final done = m.state == MilestoneState.done;

    final active = m.state == MilestoneState.active;

    final upcoming = m.state == MilestoneState.upcoming;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 28.sdpSize,
              height: 28.sdpSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done
                    ? AppColors.primary
                    : (upcoming ? AppColors.greyDot : Colors.transparent),
                border: active
                    ? Border.all(color: AppColors.primary, width: 2.5)
                    : null,
              ),
              child: done
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : (active
                        ? Center(
                            child: Container(
                              width: 10.sdpSize,
                              height: 10.sdpSize,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : null),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 38.sdpSize,
                color: done ? AppColors.primary : AppColors.border,
              ),
          ],
        ),
        SizedBox(width: 12.sdpSpace),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 2.sdpSpace),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PText.title(
                  m.title,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                  fontColor: upcoming
                      ? AppColors.textDisabled
                      : AppColors.textDark,
                ),
                SizedBox(height: 2.sdpSpace),
                PText.small(
                  m.date ?? '',
                  fontColor: m.danger
                      ? AppColors.error
                      : (upcoming
                            ? AppColors.textDisabled
                            : AppColors.textSoft),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

bool _isFilePath(String url) => url.startsWith('/') || url.startsWith('file://');

/// Task card shown on the Tasks dashboard tab.
class TaskCard extends StatelessWidget {
  final TaskAssignment task;

  final VoidCallback onTap;

  const TaskCard({super.key, required this.task, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.sdpRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.sdpRadius),
        child: Container(
          padding: EdgeInsets.all(16.sdpSpace),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.sdpRadius),
            border: Border.all(color: AppColors.borderLight),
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
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PText.title(task.title, fontWeight: FontWeight.w700),
                        SizedBox(height: 4.sdpSpace),
                        PText.small(
                          task.dateLabel,
                          fontColor: AppColors.textSoft,
                        ),
                      ],
                    ),
                  ),
                  StatusChip(task.statusLabel, outlined: true),
                  if (task.highPriority) ...[
                    SizedBox(width: 8.sdpSpace),
                    StatusChip(AppStrings.highPriority, filled: true),
                  ],
                ],
              ),
              SizedBox(height: 12.sdpSpace),
              Divider(color: AppColors.borderLight, height: 1),
              SizedBox(height: 12.sdpSpace),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PText.label(
                          AppStrings.taskTypeLabel,
                          fontColor: AppColors.textSoft,
                        ),
                        SizedBox(height: 2.sdpSpace),
                        PText.medium(task.type, fontWeight: FontWeight.w600),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PText.label(
                          AppStrings.deadlineUpper,
                          fontColor: AppColors.textSoft,
                        ),
                        SizedBox(height: 2.sdpSpace),
                        PText.medium(
                          task.deadlineLabel,
                          fontWeight: FontWeight.w600,
                          fontColor: AppColors.error,
                        ),
                      ],
                    ),
                  ),
                  SvgPicture.asset(
                    AppAssets.rightChevron,
                    width: 18.sdpIcon,
                    height: 18.sdpIcon,
                    colorFilter: ColorFilter.mode(
                      AppColors.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
