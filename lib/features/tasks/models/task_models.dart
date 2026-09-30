// Tasks module data models — simulation only, no API.
// Mirrors docs/figma/05-tasks specs: TaskAssignment, TaskSubmission, TaskMedia, Milestones.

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
    final deadlineTime = json['deadlineTime']?.toString() ?? '';
    String dateLabel = rawDate;
    String deadlineLabel = deadlineTime;
    try {
      if (rawDate.isNotEmpty) {
        // Parse date as UTC and convert to local time
        final d = DateTime.parse(rawDate).toLocal();
        dateLabel =
            '${d.day} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.month - 1]} ${d.year} $deadlineTime'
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
    );
  }

  String get statusLabel => status.label;
  bool get isActionable =>
      status == TaskStatus.pending || status == TaskStatus.rejected;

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
    );
  }

  /// Milestone timeline derived from status — exact titles/dates per Figma specs.
  List<Milestone> get milestones {
    switch (status) {
      case TaskStatus.pending:
        return const [
          Milestone(
            title: 'Task Assigned',
            date: '18 Aug,  8:30 AM',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Task Pending',
            date: '18 Aug ,  9:15 AM',
            state: MilestoneState.active,
            danger: true,
          ),
          Milestone(
            title: 'Task Completed',
            date: 'Due date 18 Aug',
            state: MilestoneState.upcoming,
          ),
        ];
      case TaskStatus.inReview:
        return const [
          Milestone(
            title: 'Task Assigned',
            date: '18 Aug,  8:30 AM',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Sent for Review',
            date: '18 Aug,  9:15 AM',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'In Review',
            date: 'Due date 18 Aug',
            state: MilestoneState.active,
            danger: true,
          ),
        ];
      case TaskStatus.rejected:
        return const [
          Milestone(
            title: 'Task Assigned',
            date: '18 Aug,  8:30 AM',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Sent for Review',
            date: '18 Aug,  9:15 AM',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Request for resubmission',
            date: '19 Aug,  10:05 AM',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Task Pending',
            date: 'Due date 18 Aug',
            state: MilestoneState.active,
            danger: true,
          ),
          Milestone(
            title: 'Task Completed',
            date: 'Due date 18 Aug',
            state: MilestoneState.upcoming,
          ),
        ];
      case TaskStatus.resubmittedInReview:
        return const [
          Milestone(
            title: 'Task Assigned',
            date: '18 Aug,  8:30 AM',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Sent for Review',
            date: '18 Aug,  9:15 AM',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Request for resubmission',
            date: '18 Aug,  10:05 AM',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Sent for Review',
            date: '19 Aug,  9:15 AM',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'In Review',
            date: 'Due date 18 Aug',
            state: MilestoneState.active,
            danger: true,
          ),
        ];
      case TaskStatus.completed:
        return const [
          Milestone(
            title: 'Task Assigned',
            date: '18 Aug,  8:30 AM',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Sent for Review',
            date: '18 Aug,  9:15 AM',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Request for resubmission',
            date: '18 Aug,  10:05 AM',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Sent for Review',
            date: '19 Aug,  9:15 AM',
            state: MilestoneState.done,
          ),
          Milestone(
            title: 'Task Completed',
            date: '20 Aug,  9:00 PM',
            state: MilestoneState.done,
          ),
        ];
    }
  }
}
