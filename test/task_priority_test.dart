import 'package:flutter_test/flutter_test.dart';
import 'package:five_spirits/features/tasks/models/task_models.dart';

void main() {
  test('uses API task priority instead of inferring it from task type', () {
    final task = TaskAssignment.fromJson({
      'taskType': 'One-Time',
      'priority': 'Medium',
    });

    expect(task.priority, 'Medium');
    expect(task.highPriority, isFalse);
  });

  test('formats the actual task deadline with its due time', () {
    final task = TaskAssignment.fromJson({
      'generatedDate': '2026-09-30T10:00:00.000Z',
      'dueDateString': '2026-10-01',
      'dueTime': '14:30',
    });

    expect(task.formattedDeadline, '1 Oct 2026, 02:30 PM');
  });
}
