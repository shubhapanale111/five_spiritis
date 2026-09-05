import '../../data/models/user_profile_model.dart';

/// Presenter-layer derived values — POJOs stay data-only.
extension UserProfileExt on UserProfileModel {
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}