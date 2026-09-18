import '../../core/base/json_source.dart';
import '../../core/constants/app_assets.dart';

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String? createdAt;
  final bool isRead;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    this.createdAt,
    this.isRead = false,
  });

  factory NotificationModel.fromJson(JsonSource json) => NotificationModel(
    id: json.string('_id', json.string('id')),
    title: json.string('title', json.string('subject', 'Notification')),
    body: json.string(
      'body',
      json.string('message', json.string('description')),
    ),
    createdAt: json.stringOrNull('createdAt'),
    isRead: json.boolean('isRead', json.boolean('read', false)),
  );

  String get iconAsset => AppAssets.notifAnnouncement;

  String get timeAgo {
    if (createdAt == null || createdAt!.isEmpty) return '';
    try {
      final date = DateTime.parse(createdAt!);
      final difference = DateTime.now().difference(date);
      if (difference.inMinutes < 60)
        return '${difference.inMinutes.clamp(1, 60)} min ago';
      if (difference.inHours < 24) return '${difference.inHours}h ago';
      if (difference.inDays == 1) return 'Yesterday';
      return '${difference.inDays}d ago';
    } catch (_) {
      return createdAt!;
    }
  }
}
