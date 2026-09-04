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
  final String url; // mock picsum thumbnail

  const TaskMedia({required this.id, required this.isVideo, required this.url});
}

class TaskSubmission {
  final String submittedBy; // e.g. "Rahul Sharma"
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
  final String
  dateLabel; // e.g. "18 Aug   2026  08:30 Am" — plain "18 Aug   2026 08:30 Am"
  final String deadlineLabel; // e.g. "18 Aug"
  final String description;
  final String assignee;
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
    required this.highPriority,
    this.resubmissionReason,
    required this.submissions,
    required this.status,
  });

  String get statusLabel => status.label;
  bool get isActionable =>
      status == TaskStatus.pending || status == TaskStatus.rejected;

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
