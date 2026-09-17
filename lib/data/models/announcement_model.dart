import '../../core/base/json_source.dart';
import '../../core/constants/app_assets.dart';

class AnnouncementModel {
  final String id;
  final String title;
  final String description;
  final String targetAudience;
  final String? branchId;
  final String? branchName;
  final String priority;
  final String? startDate;
  final String? endDate;
  final String? attachmentUrl;
  final bool active;
  final String? createdAt;
  final String? updatedAt;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.description,
    this.targetAudience = 'All Employees',
    this.branchId,
    this.branchName,
    this.priority = 'Normal',
    this.startDate,
    this.endDate,
    this.attachmentUrl,
    this.active = true,
    this.createdAt,
    this.updatedAt,
  });

  factory AnnouncementModel.fromJson(JsonSource json) => AnnouncementModel(
        id: json.string('_id', json.string('id')),
        title: json.string('title'),
        description: json.string('description'),
        targetAudience: json.string('targetAudience', 'All Employees'),
        branchId: json.stringOrNull('branchId'),
        branchName: json.stringOrNull('branchName'),
        priority: json.string('priority', 'Normal'),
        startDate: json.stringOrNull('startDate'),
        endDate: json.stringOrNull('endDate'),
        attachmentUrl: json.stringOrNull('attachmentUrl'),
        active: json.boolean('active', true),
        createdAt: json.stringOrNull('createdAt'),
        updatedAt: json.stringOrNull('updatedAt'),
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'title': title,
        'description': description,
        'targetAudience': targetAudience,
        if (branchId != null) 'branchId': branchId,
        if (branchName != null) 'branchName': branchName,
        'priority': priority,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
        if (attachmentUrl != null) 'attachmentUrl': attachmentUrl,
        'active': active,
        if (createdAt != null) 'createdAt': createdAt,
        if (updatedAt != null) 'updatedAt': updatedAt,
      };

  bool get isHighPriority => priority.toLowerCase() == 'high';

  String get iconAsset => AppAssets.notifAnnouncement;

  String get timeAgo {
    if (createdAt == null || createdAt!.isEmpty) return '';
    try {
      final dt = DateTime.parse(createdAt!);
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) {
        return '${diff.inMinutes.clamp(1, 60)} min ago';
      } else if (diff.inHours < 24) {
        return '${diff.inHours}h ago';
      } else if (diff.inDays == 1) {
        return 'Yesterday';
      } else if (diff.inDays < 30) {
        return '${diff.inDays}d ago';
      } else {
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        return '${months[dt.month - 1]} ${dt.day}';
      }
    } catch (_) {
      return createdAt!;
    }
  }
}
