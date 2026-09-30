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
}
