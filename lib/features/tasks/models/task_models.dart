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

/// Review state of a single proof submission, parsed defensively from the
/// raw API status value.
enum TaskSubmissionStatus {
  submitted,
  approved,
  rejected,
  cancelled,
  resubmissionRequested,
  unknown;

  static TaskSubmissionStatus fromString(String? raw) {
    final value = raw?.trim().toLowerCase().replaceAll('_', ' ');
    if (value == null || value.isEmpty) return TaskSubmissionStatus.unknown;
    return switch (value) {
      'approved' || 'completed' || 'accepted' || 'done' =>
        TaskSubmissionStatus.approved,
      'rejected' || 'declined' => TaskSubmissionStatus.rejected,
      'cancelled' || 'canceled' => TaskSubmissionStatus.cancelled,
      'resubmission requested' ||
      'resubmit requested' ||
      'resubmission' => TaskSubmissionStatus.resubmissionRequested,
      'submitted' || 'submit' || 'pending' || 'in review' =>
        TaskSubmissionStatus.submitted,
      _ => TaskSubmissionStatus.unknown,
    };
  }
}

class TaskSubmission {
  final String submittedBy;
  final String remark;
  final List<TaskMedia> media;

  /// When the employee submitted this proof.
  final String? submittedAt;

  /// When the reviewer decided on this submission (approved or sent back).
  final String? markedAt;

  /// Raw per-submission status from the API, e.g. "Submitted".
  final String? status;

  const TaskSubmission({
    required this.submittedBy,
    required this.remark,
    required this.media,
    this.submittedAt,
    this.markedAt,
    this.status,
  });

  TaskSubmissionStatus get submissionStatus =>
      TaskSubmissionStatus.fromString(status);

  /// The reviewer approved this submission.
  bool get wasApproved =>
      submissionStatus == TaskSubmissionStatus.approved;

  /// The submission was rejected/cancelled and a new one was requested.
  bool get wasSentBack =>
      submissionStatus == TaskSubmissionStatus.rejected ||
      submissionStatus == TaskSubmissionStatus.cancelled ||
      submissionStatus == TaskSubmissionStatus.resubmissionRequested;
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

  /// When the reviewer last marked this task's status, when the API provides
  /// it separately from the submissions.
  final String? markedAt;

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
    this.markedAt,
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
        submittedAt: _readNonEmpty(subMap, const [
          'submittedAt',
          'submitted_at',
          'submittedDate',
          'submitted_date',
          'createdAt',
          'created_at',
        ]),
        markedAt: _readNonEmpty(subMap, const [
          'markedAt',
          'marked_at',
          'reviewedAt',
          'reviewed_at',
        ]),
        status: subMap['status']?.toString(),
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
      markedAt: _readNonEmpty(json, const [
        'markedAt',
        'marked_at',
        'reviewedAt',
        'reviewed_at',
      ]),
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
    String? markedAt,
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
      markedAt: markedAt ?? this.markedAt,
    );
  }

  /// Milestone timeline built dynamically from the recorded task history:
  /// [createdAt] for the assignment, every submission's
  /// [TaskSubmission.submittedAt] for "Sent for Review", and the reviewer's
  /// [TaskSubmission.markedAt] for "Request for Submission" and
  /// "Task Completed" — in the order the events actually happened.
  ///
  /// A milestone is only added when its event exists in the data; the task
  /// due date is never used as a milestone date. Every milestone shares the
  /// same date/time format.
  List<Milestone> get milestones {
    final assignedAt = _formatMilestoneDate(createdAt);

    final taskAssigned = Milestone(
      title: 'Task Assigned',
      date: assignedAt ?? '—',
      state: MilestoneState.done,
    );

    // No proof submitted yet: the task was assigned and is still pending,
    // both dated from createdAt.
    if (submissions.isEmpty) {
      if (status == TaskStatus.completed) {
        return [
          taskAssigned,
          Milestone(
            title: 'Task Completed',
            date: _formatMilestoneDate(markedAt) ?? '—',
            state: MilestoneState.done,
          ),
        ];
      }
      return [
        taskAssigned,
        Milestone(
          title: 'Task Pending',
          date: assignedAt ?? '—',
          state: MilestoneState.active,
          danger: true,
        ),
      ];
    }

    final ordered = _chronologicalSubmissions;
    final timeline = <Milestone>[taskAssigned];
    var lastDecisionAt = '—';

    for (var i = 0; i < ordered.length; i++) {
      final submission = ordered[i];
      final isLast = i == ordered.length - 1;

      // Work out whether the reviewer already decided on this submission.
      // When the submission carries no explicit decision, infer it: the last
      // submission of a completed task was approved, the last submission of
      // a rejected task was sent back, and any earlier submission must have
      // been sent back because a later one exists.
      var sentBack = submission.wasSentBack;
      var approved = submission.wasApproved;
      if (isLast) {
        if (!sentBack && !approved) {
          if (status == TaskStatus.completed) {
            approved = true;
          } else if (status == TaskStatus.rejected) {
            sentBack = true;
          }
        }
      } else if (!sentBack && !approved) {
        sentBack = true;
      }

      final decisionAt =
          _formatMilestoneDate(
            submission.markedAt ?? (isLast ? markedAt : null),
          ) ??
          '—';

      // The latest submission still awaiting a review decision is the
      // current step of the lifecycle.
      final awaitingReview = isLast && !sentBack && !approved;
      timeline.add(
        Milestone(
          title: 'Sent for Review',
          date: _formatMilestoneDate(submission.submittedAt) ?? '—',
          state: awaitingReview ? MilestoneState.active : MilestoneState.done,
        ),
      );

      if (sentBack) {
        lastDecisionAt = decisionAt;
        timeline.add(
          Milestone(
            title: 'Request for Submission',
            date: decisionAt,
            state: MilestoneState.done,
          ),
        );
      }

      if (isLast && (approved || status == TaskStatus.completed)) {
        timeline.add(
          Milestone(
            title: 'Task Completed',
            date: decisionAt,
            state: MilestoneState.done,
          ),
        );
      }
    }

    // A rejection leaves the task waiting for a fresh submission — it
    // became pending again at the moment it was sent back.
    if (status == TaskStatus.rejected) {
      timeline.add(
        Milestone(
          title: 'Task Pending',
          date: lastDecisionAt,
          state: MilestoneState.active,
          danger: true,
        ),
      );
    }

    return timeline;
  }

  /// Submissions in the order they actually happened. When every submission
  /// has a parseable [TaskSubmission.submittedAt] they are sorted by it
  /// (ties keep their API order); otherwise the API order is trusted.
  List<TaskSubmission> get _chronologicalSubmissions {
    final times = submissions
        .map((s) => _tryParseMilestoneDate(s.submittedAt))
        .toList();
    if (times.any((t) => t == null)) return submissions;
    final order = List<int>.generate(submissions.length, (i) => i);
    order.sort((a, b) {
      final byTime = times[a]!.compareTo(times[b]!);
      return byTime != 0 ? byTime : a.compareTo(b);
    });
    return [for (final i in order) submissions[i]];
  }

  /// The single date/time format used by every milestone on the timeline.
  static final DateFormat _milestoneDateFormat = DateFormat(
    'dd MMM yyyy, hh:mm a',
  );

  /// Formats an event date/time for the milestone timeline, or null when the
  /// value is missing. Unparseable values are shown as-is so raw server data
  /// stays visible instead of being silently dropped.
  static String? _formatMilestoneDate(String? raw) {
    final parsed = _tryParseMilestoneDate(raw);
    if (parsed != null) {
      return _milestoneDateFormat.format(parsed.toLocal());
    }
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  static DateTime? _tryParseMilestoneDate(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return DateTime.tryParse(trimmed) ?? _parseDeadlineDate(trimmed);
  }

  /// First non-empty string value among [keys], for defensively reading
  /// optional API fields that may use different key spellings.
  static String? _readNonEmpty(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }
}

/// Server-computed task stats returned alongside `data.items` on
/// `GET /tasks/my` as `data.summary`. The Tasks tab renders these values
/// directly: they must NOT be derived from the visible item list because
/// pagination, status filters and server-side bucketing would make
/// client-side totals wrong.
class TaskSummary {
  final int totalCount;
  final int completedCount;
  final int pendingCount;
  final int rejectedCount;
  final int dueTodayCount;
  final int overdueCount;

  const TaskSummary({
    this.totalCount = 0,
    this.completedCount = 0,
    this.pendingCount = 0,
    this.rejectedCount = 0,
    this.dueTodayCount = 0,
    this.overdueCount = 0,
  });

  static const empty = TaskSummary();

  factory TaskSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) return empty;
    int read(String key) {
      final v = json[key];
      return v is num ? v.toInt() : 0;
    }

    return TaskSummary(
      totalCount: read('totalCount'),
      completedCount: read('completedTaskCount'),
      pendingCount: read('pendingTaskCount'),
      rejectedCount: read('rejectedTaskCount'),
      dueTodayCount: read('dueTodayCount'),
      overdueCount: read('overdueCount'),
    );
  }
}

/// Combined page payload for the Tasks tab: the item list plus the server's
/// summary block, so the caller can render both from one network round-trip.
class TaskListResult {
  final List<TaskAssignment> items;
  final TaskSummary summary;

  const TaskListResult({required this.items, required this.summary});

  static const empty = TaskListResult(items: [], summary: TaskSummary.empty);
}
