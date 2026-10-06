import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/image_picker_sheet.dart';
import '../../../data/models/user_profile_model.dart';
import '../bloc/profile_bloc.dart';

/// My Profile is the reference - Active ribbon must overflow beyond image bounds.
class ProfileTopCard extends StatelessWidget {
  final UserProfileModel profile;
  final Uint8List? photoBytes;
  final bool showActive;
  final bool showUpload;
  final bool isEditMode;
  final VoidCallback? onUploadTap;

  const ProfileTopCard({
    super.key,
    required this.profile,
    this.photoBytes,
    this.showActive = true,
    this.showUpload = true,
    this.isEditMode = false,
    this.onUploadTap,
  });

  Future<void> _handleUpload(BuildContext context) async {
    // Only allow upload in edit mode
    if (!isEditMode) return;
    if (onUploadTap != null) {
      onUploadTap!.call();
      return;
    }
    final file = await ImagePickerSheet.pick(context);
    if (file == null || !context.mounted) return;
    final bytes = await file.readAsBytes();
    if (context.mounted) {
      context.read<ProfileBloc>().add(UpdatePhoto(bytes, file.path));
    }
  }

  String _formatDate(String rawDate) {
    final trimmed = rawDate.trim();
    if (trimmed.isEmpty) return '';
    final iso = DateTime.tryParse(trimmed);
    if (iso != null) {
      return DateFormat('dd MMM yyyy').format(iso);
    }
    for (final pattern in ['yyyy/MM/dd', 'dd/MM/yyyy', 'dd-MM-yyyy', 'yyyy.MM.dd']) {
      try {
        final parsed = DateFormat(pattern).parseStrict(trimmed);
        return DateFormat('dd MMM yyyy').format(parsed);
      } catch (_) {}
    }
    return trimmed;
  }

  ({String name, String? time}) _parseShift(String rawShift) {
    final trimmed = rawShift.trim();
    final match = RegExp(r'^(.*?)\s*\((.*?)\)$').firstMatch(trimmed);
    if (match != null) {
      final name = match.group(1)?.trim() ?? trimmed;
      final time = match.group(2)?.trim();
      return (name: name, time: time);
    }
    return (name: trimmed, time: null);
  }

  @override
  Widget build(BuildContext context) {
    final hasPicked = photoBytes != null;
    final branchText = profile.assignedBranchName.isNotEmpty
        ? profile.assignedBranchName
        : profile.location;

    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100.sdpSize,
            height: isEditMode && showUpload ? 150.sdpSize : 130.sdpSize,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16.sdpRadius),
                  child: SizedBox(
                    width: 100.sdpSize,
                    height: 130.sdpSize,
                    child: Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        Positioned.fill(
                          child: hasPicked
                              ? Image.memory(photoBytes!, fit: BoxFit.cover)
                              : (profile.photoUrl != null &&
                                    profile.photoUrl!.isNotEmpty)
                              ? CachedNetworkImage(
                                  imageUrl: profile.photoUrl!,
                                  fit: BoxFit.cover,
                                  placeholder: (_, _) => Container(
                                    color: AppColors.tanLight,
                                    child: Center(
                                      child: PText.title(
                                        profile.initials,
                                        fontWeight: FontWeight.w700,
                                        fontColor: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  errorWidget: (_, _, _) => Container(
                                    color: AppColors.tanLight,
                                    child: Center(
                                      child: PText.title(
                                        profile.initials,
                                        fontWeight: FontWeight.w700,
                                        fontColor: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                )
                              : Container(
                                  color: AppColors.tanLight,
                                  child: Center(
                                    child: PText.title(
                                      profile.initials,
                                      fontWeight: FontWeight.w700,
                                      fontColor: AppColors.primary,
                                    ),
                                  ),
                                ),
                        ),

                        if (showActive && profile.isActive)
                          Positioned(
                            left: -27.sdpSize,
                            top: 8.sdpSize,
                            child: Transform.rotate(
                              angle: -0.785398,
                              child: Container(
                                width: 90.sdpSize,
                                padding: EdgeInsets.symmetric(
                                  vertical: 4.sdpSpace,
                                ),
                                color: AppColors.success,
                                child: Center(
                                  child: PText.extraSmall(
                                    AppStrings.active,
                                    fontWeight: FontWeight.w700,
                                    fontColor: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Upload button only visible in edit mode
                if (showUpload && isEditMode)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Center(
                      child: GestureDetector(
                        onTap: () => _handleUpload(context),
                        child: SvgPicture.asset(
                          AppAssets.profilePictureUpload,
                          width: 38.sdpIcon,
                          height: 38.sdpIcon,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 14.sdpSpace),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PText.heading3(
                  profile.name,
                  fontWeight: FontWeight.w700,
                  maxLines: 2,
                ),
                if (profile.employeeId.isNotEmpty) ...[
                  SizedBox(height: 4.sdpSpace),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 7.sdpSpace,
                      vertical: 2.sdpSpace,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.tanLight,
                      borderRadius: BorderRadius.circular(4.sdpRadius),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        width: 0.8,
                      ),
                    ),
                    child: PText.extraSmall(
                      profile.employeeId,
                      fontWeight: FontWeight.w600,
                      fontColor: AppColors.primary,
                      maxLines: 1,
                    ),
                  ),
                ],
                SizedBox(height: 10.sdpSpace),
                if (profile.joiningDate.isNotEmpty)
                  _infoRow(
                    icon: Icons.calendar_today_rounded,
                    content: RichText(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Joined: ',
                            style: AppFont.of(
                              AppFontLevel.small,
                              color: AppColors.caption,
                            ),
                          ),
                          TextSpan(
                            text: _formatDate(profile.joiningDate),
                            style: AppFont.of(
                              AppFontLevel.small,
                              color: AppColors.textDark,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (profile.assignedShiftName.isNotEmpty)
                  _shiftRow(profile.assignedShiftName),
                if (branchText.isNotEmpty)
                  _infoRow(
                    icon: Icons.location_on_outlined,
                    content: PText.small(
                      branchText,
                      fontWeight: FontWeight.w500,
                      fontColor: AppColors.textDark,
                      maxLines: 2,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shiftRow(String rawShift) {
    final parsed = _parseShift(rawShift);
    return _infoRow(
      icon: Icons.access_time_rounded,
      content: parsed.time != null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                PText.small(
                  parsed.name,
                  fontWeight: FontWeight.w500,
                  fontColor: AppColors.textDark,
                  maxLines: 1,
                ),
                SizedBox(height: 1.sdpSpace),
                PText.extraSmall(
                  parsed.time!,
                  fontWeight: FontWeight.w400,
                  fontColor: AppColors.caption,
                  maxLines: 1,
                ),
              ],
            )
          : PText.small(
              parsed.name,
              fontWeight: FontWeight.w500,
              fontColor: AppColors.textDark,
              maxLines: 2,
            ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required Widget content,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.sdpSpace),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20.sdpSize,
            height: 20.sdpSize,
            margin: EdgeInsets.only(top: 1.sdpSpace),
            decoration: BoxDecoration(
              color: AppColors.tanLight,
              borderRadius: BorderRadius.circular(5.sdpRadius),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
                width: 0.6,
              ),
            ),
            child: Center(
              child: Icon(
                icon,
                size: 11.5.sdpIcon,
                color: AppColors.primary,
              ),
            ),
          ),
          SizedBox(width: 8.sdpSpace),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 1.sdpSpace),
              child: content,
            ),
          ),
        ],
      ),
    );
  }
}
