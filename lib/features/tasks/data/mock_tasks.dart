import 'package:flutter/foundation.dart';

import '../models/task_models.dart';

/// Mock tasks — in-memory simulation data.
/// ChangeNotifier singleton so the tab auto-refreshes on submit.

class MockTasks extends ChangeNotifier {
  static final MockTasks instance = MockTasks._();
  MockTasks._() {
    _initialTasks = List.unmodifiable(_tasks);
  }

  static const String _desc =
      'Conduct a stock audit to verify the physical inventory against the recorded stock quantities. Review stock levels, identify any shortages, excess quantities, damaged items, or discrepancies,and update the inventory records accordingly.';

  static const List<TaskMedia> _mediaA = [
    TaskMedia(
      id: 'a1',
      isVideo: false,
      url: 'https://picsum.photos/seed/task-a1/300/300',
    ),
    TaskMedia(
      id: 'a2',
      isVideo: false,
      url: 'https://picsum.photos/seed/task-a2/300/300',
    ),
    TaskMedia(
      id: 'a3',
      isVideo: false,
      url: 'https://picsum.photos/seed/task-a3/300/300',
    ),
    TaskMedia(
      id: 'a4',
      isVideo: true,
      url: 'https://picsum.photos/seed/task-a4/300/300',
    ),
    TaskMedia(
      id: 'a5',
      isVideo: true,
      url: 'https://picsum.photos/seed/task-a5/300/300',
    ),
  ];
  static const List<TaskMedia> _mediaB = [
    TaskMedia(
      id: 'b1',
      isVideo: false,
      url: 'https://picsum.photos/seed/task-b1/300/300',
    ),
    TaskMedia(
      id: 'b2',
      isVideo: true,
      url: 'https://picsum.photos/seed/task-b2/300/300',
    ),
  ];

  final List<TaskAssignment> _tasks = [
    TaskAssignment(
      id: 't1',
      title: 'Stock Audit',
      type: 'Daily',
      dateLabel: '18 Aug   2026   08:30 Am',
      deadlineLabel: '18 Aug',
      createdAt: '2026-08-18T08:30:00',
      description: _desc,
      assignee: 'Rahul Sharma/Dinesh Katare/Aniket Milmil',
      highPriority: true,
      submissions: const [],
      status: TaskStatus.pending,
    ),
    TaskAssignment(
      id: 't2',
      title: 'Prepare Quarterly Sales Report',
      type: 'Daily',
      dateLabel: '19 Aug   2026   09:00 Am',
      deadlineLabel: '19 Aug',
      createdAt: '2026-08-19T09:00:00',
      description:
          'Compile the quarterly spirits sales report with outlet-wise volumes, incentives,and pending collections, and share it with the regional manager before the deadline.',
      assignee: 'Rahul Sharma',
      highPriority: false,
      submissions: const [
        TaskSubmission(
          submittedBy: 'Rahul Sharma',
          remark: _desc,
          media: _mediaA,
          submittedAt: '2026-08-19T15:45:00',
          status: 'Submitted',
        ),
      ],
      status: TaskStatus.inReview,
    ),
    TaskAssignment(
      id: 't3',
      title: 'Warehouse Stock Count',
      type: 'Daily',
      dateLabel: '20 Aug   2026   10:30 Am',
      deadlineLabel: '20 Aug',
      createdAt: '2026-08-20T10:30:00',
      description:
          'Count all crates and boxes in the warehouse,and reconcilethe counts with the daily dispatch register.',
      assignee: 'Rahul Sharma/Dinesh Katare',
      highPriority: true,
      resubmissionReason: 'Upload proper media',
      submissions: const [
        TaskSubmission(
          submittedBy: 'Rahul Sharma',
          remark: _desc,
          media: _mediaA,
          submittedAt: '2026-08-20T16:10:00',
          markedAt: '2026-08-20T18:05:00',
          status: 'Rejected',
        ),
      ],
      status: TaskStatus.rejected,
    ),
    TaskAssignment(
      id: 't4',
      title: 'Store Check',
      type: 'Daily',
      dateLabel: '21 Aug   2026   11:00 Am',
      deadlineLabel: '21 Aug',
      createdAt: '2026-08-21T11:00:00',
      description: _desc,
      assignee: 'Rahul Sharma/Aniket Milmil',
      highPriority: true,
      resubmissionReason:
          'Conduct a stock audit to verify the physical inventory against the recorded stock quantities.',
      submissions: const [
        TaskSubmission(
          submittedBy: 'Rahul Sharma',
          remark: _desc,
          media: _mediaA,
          submittedAt: '2026-08-21T15:20:00',
          markedAt: '2026-08-21T17:00:00',
          status: 'Rejected',
        ),
        TaskSubmission(
          submittedBy: 'Aniket Milmil',
          remark: _desc,
          media: _mediaB,
          submittedAt: '2026-08-22T09:30:00',
          status: 'Submitted',
        ),
      ],
      status: TaskStatus.resubmittedInReview,
    ),
    TaskAssignment(
      id: 't5',
      title: 'Daily Route Coverage',
      type: 'Daily',
      dateLabel: '22 Aug   2026   08:00 Am',
      deadlineLabel: '22 Aug',
      createdAt: '2026-08-22T08:00:00',
      description:
          'Cover all assigned outlets on the delivery route,and record stock deliveriesand returns for each outlet.',
      assignee: 'Rahul Sharma/Dinesh Katare/Aniket Milmil',
      highPriority: false,
      resubmissionReason:
          'Conduct a stock audit to verify the physical inventory against the recorded stock quantities.',
      submissions: const [
        TaskSubmission(
          submittedBy: 'Rahul Sharma',
          remark: _desc,
          media: _mediaA,
          submittedAt: '2026-08-22T13:15:00',
          markedAt: '2026-08-22T15:00:00',
          status: 'Rejected',
        ),
        TaskSubmission(
          submittedBy: 'Aniket Milmil',
          remark: _desc,
          media: _mediaB,
          submittedAt: '2026-08-23T10:40:00',
          markedAt: '2026-08-23T12:25:00',
          status: 'Approved',
        ),
      ],
      status: TaskStatus.completed,
    ),
  ];
  late final List<TaskAssignment> _initialTasks;

  List<TaskAssignment> get tasks => List.unmodifiable(_tasks);
  List<TaskAssignment> get pendingTasks =>
      _tasks.where((t) => t.status == TaskStatus.pending).toList();
  List<TaskAssignment> get inReviewTasks => _tasks
      .where(
        (t) =>
            t.status == TaskStatus.inReview ||
            t.status == TaskStatus.resubmittedInReview,
      )
      .toList();
  List<TaskAssignment> get completedTasks =>
      _tasks.where((t) => t.status == TaskStatus.completed).toList();

  /// Last month (3rd month option) returns empty list for NoDataWidget.
  List<TaskAssignment> tasksByPeriod(String period) {
    switch (period) {
      case 'Today':
        return tasks;
      case 'This Week':
        return tasks;
      default:
        if (period == 'Aug' || period == 'August') return tasks;
        if (period == 'Jul' || period == 'July') return [];
        return [];
    }
  }

  TaskAssignment? byId(String id) {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Submit completion proof — pending → inReview, rejected → resubmittedInReview.
  void submitProof(
    String taskId, {
    required List<TaskMedia> media,
    required String remark,
  }) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;
    final t = _tasks[index];
    final newStatus = t.status == TaskStatus.rejected
        ? TaskStatus.resubmittedInReview
        : TaskStatus.inReview;
    final submission = TaskSubmission(
      submittedBy: 'Rahul Sharma',
      remark: remark.trim().isEmpty ? t.description : remark.trim(),
      media: media,
      submittedAt: DateTime.now().toIso8601String(),
    );
    // copyWith keeps every other field (createdAt, priority, due date, …)
    // intact instead of rebuilding the task from scratch.
    _tasks[index] = t.copyWith(
      submissions: [...t.submissions, submission],
      status: newStatus,
    );
    notifyListeners();
  }

  void clearSession() {
    _tasks
      ..clear()
      ..addAll(_initialTasks);
    notifyListeners();
  }
}
