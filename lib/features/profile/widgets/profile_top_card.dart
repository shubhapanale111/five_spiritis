import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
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

  @override
  Widget build(BuildContext context) {
    final hasPicked = photoBytes != null;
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
        children: [
          SizedBox(
            width: 100.sdpSize,
            height: 150.sdpSize,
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
                                  placeholder: (_, __) => Container(
                                    color: AppColors.tanLight,
                                    child: Center(
                                      child: PText.title(
                                        profile.initials,
                                        fontWeight: FontWeight.w700,
                                        fontColor: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  errorWidget: (_, __, ___) => Container(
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
          SizedBox(width: 16.sdpSpace),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PText.heading3(
                  profile.name,
                  fontWeight: FontWeight.w700,
                  maxLines: 2,
                ),
                SizedBox(height: 2.sdpSpace),
                PText.small(
                  profile.employeeId,
                  fontWeight: FontWeight.w500,
                  fontColor: AppColors.primary,
                  maxLines: 2,
                ),
                SizedBox(height: 8.sdpSpace),
                PText.small(
                  '${AppStrings.dateJoiningLabel} ${profile.joiningDate}',
                  fontColor: AppColors.textGrey,
                  maxLines: 2,
                ),
                SizedBox(height: 4.sdpSpace),
                _iconRow(
                  AppAssets.profileEvent,
                  profile.assignedShiftName,
                  iconColor: AppColors.success,
                ),
                if (profile.assignedBranchName.isNotEmpty) ...[
                  SizedBox(height: 4.sdpSpace),
                  _iconRow(
                    AppAssets.location,
                    profile.assignedBranchName,
                    iconColor: AppColors.primary,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconRow(String icon, String text, {Color? iconColor}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.sdpSpace),
      child: Row(
        children: [
          SvgPicture.asset(
            icon,
            width: 14.sdpIcon,
            height: 14.sdpIcon,
            colorFilter: iconColor != null
                ? ColorFilter.mode(iconColor, BlendMode.srcIn)
                : null,
          ),
          SizedBox(width: 6.sdpSpace),
          Expanded(
            child: PText.small(
              text,
              fontColor: AppColors.textGrey,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}
