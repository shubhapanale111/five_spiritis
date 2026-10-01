import 'package:five_spirits/core/cache/cache_helper.dart';
import 'package:five_spirits/core/constants/app_routes.dart';
import 'package:five_spirits/core/services/push_notification_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'retains notification taps until an authenticated screen is ready',
    () async {
      SharedPreferences.setMockInitialValues({});
      await CacheHelper.init();

      const payload = {'type': 'TASK_ASSIGNED', 'taskId': 'task-42'};
      PushNotificationService.handleNotificationPayload(payload);

      expect(PushNotificationService.checkAndClearPendingNavigation(), payload);
      expect(PushNotificationService.checkAndClearPendingNavigation(), isNull);
    },
  );

  test('uses only the default and assigned branch topics', () {
    expect(PushNotificationService.topicNamesForBranch(' branch-42 '), [
      'FIVE_SPRITS',
      'branch-42',
    ]);
    expect(PushNotificationService.topicNamesForBranch(''), ['FIVE_SPRITS']);
  });

  test('resolves notification payloads to their intended destinations', () {
    final taskTarget = PushNotificationService.navigationTargetForPayload({
      'event': 'task_assigned',
      'taskId': 'task-42',
    });
    expect(taskTarget.route, AppRoutes.taskDetails);
    expect(taskTarget.arguments, {'taskId': 'task-42'});

    final attendanceTarget = PushNotificationService.navigationTargetForPayload(
      {'type': 'ATTENDANCE'},
    );
    expect(attendanceTarget.route, AppRoutes.attendanceListing);

    final fallbackTarget = PushNotificationService.navigationTargetForPayload({
      'type': 'UNKNOWN',
    });
    expect(fallbackTarget.route, AppRoutes.notifications);
  });
}
