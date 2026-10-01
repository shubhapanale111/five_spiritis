// Tasks module data models — simulation only, no API.
// Mirrors docs/figma/05-tasks specs: TaskAssignment, TaskSubmission, TaskMedia, Milestones.
import 'package:intl/intl.dart';

enum TaskStatus {
  pending,
  inReview,
  rejected,
  resubmittedInReview,
  completed;

  String get label => switch (this) {
    TaskStatus.pending => 'Pending',
    TaskStatus.inReview || TaskStatus.resubmittedInReview => 'In Review',
    TaskStatus.rejected => 'Rejected',
    TaskStatus.completed => 'Completed',
  };
}

class TaskMedia {
  final String id;
  final bool isVideo;
  final String url;

  const TaskMedia({required this.id, required this.isVideo, required this.url});
}

class TaskSubmission {
  final String submittedBy;
  final String remark;
  final List<TaskMedia> media;

  const TaskSubmission({
    required this.submittedBy,
    required this.remark,
    required this.media,
  });
}

enum MilestoneState { done, active, upcoming }

class Milestone {
  final String title;
  final String? date;
  final MilestoneState state;
  final bool danger;

  const Milestone({
    required this.title,
    this.date,
    required this.state,
    this.danger = false,
  });
}

class TaskAssignment {
  final String id;
  final String title;
  final String type;
  final String dateLabel; // format: "18 Aug 2026 08:30 Am"
  final String deadlineLabel; // format: "18 Aug"
  final String description;
  final String assignee;
  final String? priority;
  final bool highPriority;
  final String? resubmissionReason;
  final List<TaskSubmission> submissions;
  final TaskStatus status;
  final String? createdAt;
  final String? dueDateString;
  final String? dueTime;

  const TaskAssignment({
    required this.id,
    required this.title,
    required this.type,
    required this.dateLabel,
    required this.deadlineLabel,
    required this.description,
    required this.assignee,
    this.priority,
    required this.highPriority,
    this.resubmissionReason,
    required this.submissions,
    required this.status,
    this.createdAt,
    this.dueDateString,
    this.dueTime,
  });

  factory TaskAssignment.fromJson(Map<String, dynamic> json) {
    final rawPriority = json['priority']?.toString().trim();
    final priority = rawPriority == null || rawPriority.isEmpty
        ? null
        : rawPriority;
    final statusStr = json['status']?.toString() ?? 'Pending';
    final status = switch (statusStr.toLowerCase()) {
      'approved' || 'completed' => TaskStatus.completed,
      'submitted' ||
      'in review' ||
      'inreview' ||
      'in_review' => TaskStatus.inReview,
      'rejected' ||
      'resubmission requested' ||
      'resubmission_requested' => TaskStatus.rejected,
      _ => TaskStatus.pending,
    };

    final rawDate =
        json['generatedDate']?.toString() ??
        json['createdAt']?.toString() ??
        '';
    final dueTime = json['dueTime']?.toString() ?? '';
    String dateLabel = rawDate;
    String deadlineLabel = dueTime;
    try {
      if (rawDate.isNotEmpty) {
        // Parse date as UTC and convert to local time
        final d = DateTime.parse(rawDate).toLocal();
        dateLabel =
            '${d.day} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.month - 1]} ${d.year} $dueTime'
                .trim();
        deadlineLabel =
            'Due ${d.day} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.month - 1]}';
      }
    } catch (_) {}

    final rawSubmissions = (json['submissions'] as List?) ?? [];
    final submissions = rawSubmissions.map((s) {
      final subMap = Map<String, dynamic>.from(s as Map);
      final media = <TaskMedia>[];
      if (subMap['photoUrl'] != null &&
          subMap['photoUrl'].toString().isNotEmpty) {
        media.add(
          TaskMedia(
            id: 'p_${media.length}',
            isVideo: false,
            url: subMap['photoUrl'].toString(),
          ),
        );
      }
      if (subMap['videoUrl'] != null &&
          subMap['videoUrl'].toString().isNotEmpty) {
        media.add(
          TaskMedia(
            id: 'v_${media.length}',
            isVideo: true,
            url: subMap['videoUrl'].toString(),
          ),
        );
      }
      return TaskSubmission(
        submittedBy: subMap['submittedByName']?.toString() ?? 'Me',
        remark: subMap['remark']?.toString() ?? '',
        media: media,
      );
    }).toList();

    return TaskAssignment(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      type: json['taskType']?.toString() ?? 'Daily',
      dateLabel: dateLabel,
      deadlineLabel: deadlineLabel,
      description: json['description']?.toString() ?? '',
      assignee:
          json['assignedEmployeeName']?.toString() ??
          (json['assignedEmployee'] is Map
              ? json['assignedEmployee']['name']?.toString()
              : null) ??
          json['assignedBranchName']?.toString() ??
          (json['assignedBranch'] is Map
              ? json['assignedBranch']['name']?.toString()
              : null) ??
          'Me',
      priority: priority,
      highPriority: priority != null
          ? priority.toLowerCase() == 'high'
          : json['taskType'] == 'One-Time' ||
                json['status'] == 'Resubmission Requested',
      resubmissionReason:
          json['reviewNote']?.toString() ?? json['rejectReason']?.toString(),
      submissions: submissions,
      status: status,
      createdAt:
          json['createdAt']?.toString() ?? json['generatedDate']?.toString(),
      dueDateString: json['dueDateString']?.toString(),
      dueTime: dueTime,
    );
  }

  String get statusLabel => status.label;
  String get formattedDeadline {
    final rawDate = dueDateString?.trim() ?? '';
    final rawTime = dueTime?.trim() ?? '';
    if (rawDate.isEmpty) return deadlineLabel;

    DateTime? dueDate = DateTime.tryParse(rawDate);
    dueDate ??= _parseDeadlineDate(rawDate);
    if (dueDate == null) {
      return [rawDate, rawTime].where((part) => part.isNotEmpty).join(', ');
    }

    final localDate = dueDate.toLocal();
    final dateLabel = DateFormat('d MMM yyyy').format(localDate);
    final hasEmbeddedTime = RegExp(r'[T ]\d{1,2}:\d{2}').hasMatch(rawDate);
    if (rawTime.isEmpty && !hasEmbeddedTime) return dateLabel;

    final timeLabel = rawTime.isEmpty
        ? DateFormat('hh:mm a').format(localDate)
        : _formatDeadlineTime(rawTime);
    return '$dateLabel, $timeLabel';
  }

  bool get isActionable =>
      status == TaskStatus.pending || status == TaskStatus.rejected;

  static DateTime? _parseDeadlineDate(String value) {
    for (final pattern in [
      'd MMM yyyy',
      'dd MMM yyyy',
      'd MMMM yyyy',
      'dd/MM/yyyy',
      'd/M/yyyy',
    ]) {
      try {
        return DateFormat(pattern).parseStrict(value);
      } catch (_) {}
    }
    return null;
  }

  static String _formatDeadlineTime(String value) {
    for (final pattern in ['h:mm a', 'hh:mm a', 'HH:mm', 'HH:mm:ss']) {
      try {
        return DateFormat(
          'hh:mm a',
        ).format(DateFormat(pattern).parseStrict(value));
      } catch (_) {}
    }
    return value;
  }

  TaskAssignment copyWith({
    String? id,
    String? title,
    String? type,
    String? dateLabel,
    String? deadlineLabel,
    String? description,
    String? assignee,
    String? priority,
    bool? highPriority,
    String? resubmissionReason,
    List<TaskSubmission>? submissions,
    TaskStatus? status,
    String? createdAt,
    String? dueDateString,
    String? dueTime,
  }) {
    return TaskAssignment(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      dateLabel: dateLabel ?? this.dateLabel,
      deadlineLabel: deadlineLabel ?? this.deadlineLabel,
      description: description ?? this.description,
      assignee: assignee ?? this.assignee,
      priority: priority ?? this.priority,
      highPriority: highPriority ?? this.highPriority,
      resubmissionReason: resubmissionReason ?? this.resubmissionReason,
      submissions: submissions ?? this.submissions,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      dueDateString: dueDateString ?? this.dueDateString,
      dueTime: dueTime ?? this.dueTime,
    );
  }

  /// Milestone timeline derived from actual task data
  List<Milestone> get milestones {
    // Parse createdAt date for "Task Assigned" milestone
    String? assignedDate;
    if (createdAt != null && createdAt!.isNotEmpty) {
      try {
        final d = DateTime.parse(createdAt!).toLocal();
        assignedDate =
            '${d.day} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.month - 1]} ${d.year}';
      } catch (_) {
        assignedDate = createdAt;
      }
    }

    // Parse due date for "Due Date" milestone
    String? dueDate;
    if (dueDateString != null && dueDateString!.isNotEmpty) {
      dueDate = dueDateString;
    } else if (dueTime != null && dueTime!.isNotEmpty) {
      dueDate = 'Due $dueTime';
    }

    switch (status) {
      case TaskStatus.pending:
        return [
          Milestone(
            title: 'Task Assigned',
            date: assignedDate ?? '—',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Task Pending',
            date: assignedDate ?? '—',
            state: MilestoneState.active,
            danger: true,
          ),
          Milestone(
            title: 'Task Completed',
            date: dueDate ?? 'Due date —',
            state: MilestoneState.upcoming,
          ),
        ];
      case TaskStatus.inReview:
        return [
          Milestone(
            title: 'Task Assigned',
            date: assignedDate ?? '—',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Sent for Review',
            date: assignedDate ?? '—',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'In Review',
            date: dueDate ?? 'Due date —',
            state: MilestoneState.active,
            danger: true,
          ),
        ];
      case TaskStatus.rejected:
        return [
          Milestone(
            title: 'Task Assigned',
            date: assignedDate ?? '—',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Sent for Review',
            date: assignedDate ?? '—',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Request for resubmission',
            date: assignedDate ?? '—',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Task Pending',
            date: dueDate ?? 'Due date —',
            state: MilestoneState.active,
            danger: true,
          ),
          Milestone(
            title: 'Task Completed',
            date: dueDate ?? 'Due date —',
            state: MilestoneState.upcoming,
          ),
        ];
      case TaskStatus.resubmittedInReview:
        return [
          Milestone(
            title: 'Task Assigned',
            date: assignedDate ?? '—',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Sent for Review',
            date: assignedDate ?? '—',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Request for resubmission',
            date: assignedDate ?? '—',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Sent for Review',
            date: assignedDate ?? '—',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'In Review',
            date: dueDate ?? 'Due date —',
            state: MilestoneState.active,
            danger: true,
          ),
        ];
      case TaskStatus.completed:
        return [
          Milestone(
            title: 'Task Assigned',
            date: assignedDate ?? '—',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Sent for Review',
            date: assignedDate ?? '—',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Request for resubmission',
            date: assignedDate ?? '—',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Sent for Review',
            date: assignedDate ?? '—',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Task Completed',
            date: dueDate ?? '—',
            state: MilestoneState.done,
          ),
        ];
    }
  }
}
