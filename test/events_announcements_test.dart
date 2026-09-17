import 'package:flutter_test/flutter_test.dart';
import 'package:five_spirits/core/base/json_source.dart';
import 'package:five_spirits/data/models/event_model.dart';
import 'package:five_spirits/data/models/announcement_model.dart';
import 'package:five_spirits/features/profile/bloc/events_cubit.dart';
import 'package:five_spirits/features/profile/bloc/announcements_cubit.dart';

void main() {
  group('EventModel Tests', () {
    test('deserialize and verify getters', () {
      final now = DateTime.now();
      final todayStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      final json = {
        '_id': 'event-1',
        'title': 'Birthday Celebration',
        'description': 'Happy Birthday Avinash!',
        'eventType': 'Birthday',
        'eventDate': todayStr,
        'eventTime': '10:00 AM',
        'active': true,
      };

      final event = EventModel.fromJson(JsonSource(json));
      expect(event.id, 'event-1');
      expect(event.title, 'Birthday Celebration');
      expect(event.isBirthday, true);
      expect(event.isAnniversary, false);
      expect(event.isToday, true);
      expect(event.toJson()['eventType'], 'Birthday');
    });
  });

  group('AnnouncementModel Tests', () {
    test('deserialize and verify priority and timeAgo', () {
      final json = {
        '_id': 'ann-1',
        'title': 'System Maintenance',
        'description': 'Server downtime on Sunday.',
        'priority': 'High',
        'createdAt': DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String(),
      };

      final ann = AnnouncementModel.fromJson(JsonSource(json));
      expect(ann.id, 'ann-1');
      expect(ann.title, 'System Maintenance');
      expect(ann.isHighPriority, true);
      expect(ann.timeAgo, contains('min ago'));
      expect(ann.toJson()['priority'], 'High');
    });
  });

  group('EventsCubit Tests', () {
    test('initial state and fallback load', () async {
      final cubit = EventsCubit();
      expect(cubit.state.events, isEmpty);
      await cubit.loadEvents();
      expect(cubit.state.events.isNotEmpty, true);
    });
  });

  group('AnnouncementsCubit Tests', () {
    test('initial state and fallback load', () async {
      final cubit = AnnouncementsCubit();
      expect(cubit.state.announcements, isEmpty);
      await cubit.loadAnnouncements();
      expect(cubit.state.announcements.isNotEmpty, true);
    });
  });
}
