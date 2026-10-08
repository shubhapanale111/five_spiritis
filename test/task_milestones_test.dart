import 'package:flutter_test/flutter_test.dart';
import 'package:five_spirits/features/tasks/models/task_models.dart';

void main() {
  // Offset-free ISO strings parse in the local zone, so the expected
  // milestone labels stay timezone-independent.
  test('task without submissions shows only assignment and pending', () {
    final task = TaskAssignment.fromJson({
      '_id': 't1',
      'title': 'Stock Audit',
      'status': 'Pending',
      'createdAt': '2026-08-18T08:30:00',
    });

    expect(task.milestones.length, 2);
    expect(task.milestones[0].title, 'Task Assigned');
    expect(task.milestones[0].state, MilestoneState.done);
    expect(task.milestones[0].date, '18 Aug 2026, 08:30 AM');
    expect(task.milestones[1].title, 'Task Pending');
    expect(task.milestones[1].state, MilestoneState.active);
    expect(task.milestones[1].danger, isTrue);
    expect(task.milestones[1].date, '18 Aug 2026, 08:30 AM');
  });

  test('submission awaiting review is the active milestone', () {
    final task = TaskAssignment.fromJson({
      '_id': 't2',
      'status': 'Submitted',
      'createdAt': '2026-08-19T09:00:00',
      'submissions': [
        {
          'submittedByName': 'Rahul Sharma',
          'submittedAt': '2026-08-19T15:45:00',
          'status': 'Submitted',
        },
      ],
    });

    expect(task.milestones.length, 2);
    expect(task.milestones[0].title, 'Task Assigned');
    expect(task.milestones[0].state, MilestoneState.done);
    expect(task.milestones[1].title, 'Sent for Review');
    expect(task.milestones[1].state, MilestoneState.active);
    expect(task.milestones[1].date, '19 Aug 2026, 03:45 PM');
  });

  test('rejected submission adds request milestone dated from markedAt', () {
    final task = TaskAssignment.fromJson({
      '_id': 't3',
      'status': 'Rejected',
      'createdAt': '2026-08-20T10:30:00',
      'submissions': [
        {
          'submittedAt': '2026-08-20T16:10:00',
          'markedAt': '2026-08-20T18:05:00',
          'status': 'Rejected',
        },
      ],
    });

    expect(
      task.milestones.map((m) => m.title),
      [
        'Task Assigned',
        'Sent for Review',
        'Request for Submission',
        'Task Pending',
      ],
    );
    expect(task.milestones[1].date, '20 Aug 2026, 04:10 PM');
    expect(task.milestones[1].state, MilestoneState.done);
    expect(task.milestones[2].date, '20 Aug 2026, 06:05 PM');
    expect(task.milestones[2].state, MilestoneState.done);
    expect(task.milestones[3].state, MilestoneState.active);
    expect(task.milestones[3].date, '20 Aug 2026, 06:05 PM');
  });

  test('full lifecycle maps every submission event in order', () {
    final task = TaskAssignment.fromJson({
      '_id': 't4',
      'status': 'Completed',
      'createdAt': '2026-08-21T11:00:00',
      'submissions': [
        {
          'submittedAt': '2026-08-21T15:20:00',
          'markedAt': '2026-08-21T17:00:00',
          'status': 'Rejected',
        },
        {
          'submittedAt': '2026-08-22T09:30:00',
          'markedAt': '2026-08-22T12:25:00',
          'status': 'Approved',
        },
      ],
    });

    expect(
      task.milestones.map((m) => m.title),
      [
        'Task Assigned',
        'Sent for Review',
        'Request for Submission',
        'Sent for Review',
        'Task Completed',
      ],
    );
    expect(
      task.milestones.map((m) => m.date).toList(),
      [
        '21 Aug 2026, 11:00 AM',
        '21 Aug 2026, 03:20 PM',
        '21 Aug 2026, 05:00 PM',
        '22 Aug 2026, 09:30 AM',
        '22 Aug 2026, 12:25 PM',
      ],
    );
    expect(
      task.milestones.every((m) => m.state == MilestoneState.done),
      isTrue,
    );
  });

  test('every milestone uses the same date/time format', () {
    final task = TaskAssignment.fromJson({
      '_id': 't5',
      'status': 'Completed',
      'createdAt': '2026-08-21T11:00:00',
      'submissions': [
        {
          'submittedAt': '2026-08-21T15:20:00',
          'markedAt': '2026-08-21T17:00:00',
          'status': 'Rejected',
        },
        {
          'submittedAt': '2026-08-22T09:30:00',
          'markedAt': '2026-08-22T12:25:00',
          'status': 'Approved',
        },
      ],
    });

    final pattern = RegExp(
      r'^\d{2} [A-Za-z]{3} \d{4}, \d{2}:\d{2} (AM|PM)$',
    );
    expect(
      task.milestones.every((m) => pattern.hasMatch(m.date ?? '')),
      isTrue,
    );
  });

  test('submissions are reordered by submittedAt when the API order differs', () {
    final task = TaskAssignment.fromJson({
      '_id': 't6',
      'status': 'Completed',
      'createdAt': '2026-08-21T11:00:00',
      'submissions': [
        {
          'submittedAt': '2026-08-22T09:30:00',
          'markedAt': '2026-08-22T12:25:00',
          'status': 'Approved',
        },
        {
          'submittedAt': '2026-08-21T15:20:00',
          'markedAt': '2026-08-21T17:00:00',
          'status': 'Rejected',
        },
      ],
    });

    expect(
      task.milestones.map((m) => m.title),
      [
        'Task Assigned',
        'Sent for Review',
        'Request for Submission',
        'Sent for Review',
        'Task Completed',
      ],
    );
    expect(task.milestones[1].date, '21 Aug 2026, 03:20 PM');
    expect(task.milestones[3].date, '22 Aug 2026, 09:30 AM');
    expect(task.milestones[4].date, '22 Aug 2026, 12:25 PM');
  });

  test('review decisions are inferred from the task status when missing', () {
    final task = TaskAssignment.fromJson({
      '_id': 't7',
      'status': 'Completed',
      'createdAt': '2026-08-21T11:00:00',
      'submissions': [
        {'submittedAt': '2026-08-21T15:20:00'},
        {
          'submittedAt': '2026-08-22T09:30:00',
          'markedAt': '2026-08-22T12:25:00',
        },
      ],
    });

    expect(
      task.milestones.map((m) => m.title),
      [
        'Task Assigned',
        'Sent for Review',
        'Request for Submission',
        'Sent for Review',
        'Task Completed',
      ],
    );
    expect(task.milestones[2].date, '—');
    expect(task.milestones[4].date, '22 Aug 2026, 12:25 PM');
  });
}
