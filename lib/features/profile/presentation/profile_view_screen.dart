import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../data/models/user_profile_model.dart';
import '../bloc/profile_bloc.dart';
import '../widgets/profile_top_card.dart';

class ProfileViewScreen extends StatelessWidget {
  const ProfileViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state.loading && state.profile == null) {
          return Scaffold(
            backgroundColor: AppColors.scaffold,
            appBar: CommonAppBar(title: AppStrings.myProfile),
            body: const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        if (state.profile == null) {
          return Scaffold(
            backgroundColor: AppColors.scaffold,
            appBar: CommonAppBar(title: AppStrings.myProfile),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PText.title(
                    state.error ?? 'Unable to load profile',
                    align: TextAlign.center,
                    fontColor: AppColors.textGrey,
                  ),
                  SizedBox(height: 12.sdpSpace),
                  FilledButton(
                    onPressed: () =>
                        context.read<ProfileBloc>().add(LoadProfile()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        final profile = state.profile!;
        return Scaffold(
          backgroundColor: AppColors.scaffold,
          appBar: CommonAppBar(
            title: AppStrings.myProfile,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit, color: AppColors.primary),
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.editProfile),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            bottom: Platform.isIOS ? false : true,
            child: ListView(
              padding: EdgeInsets.all(16.sdpSpace),
              children: [
                ProfileTopCard(
                  profile: profile,
                  photoBytes: state.photoBytes,
                  isEditMode: false,
                  showUpload: false,
                ),
                SizedBox(height: 16.sdpSpace),
                _detailsCard(profile),
                SizedBox(height: 16.sdpSpace),
                _documentsCard(profile),
                SizedBox(height: 16.sdpSpace),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _detailsCard extends StatelessWidget {
  final UserProfileModel profile;

  const _detailsCard(this.profile);

  @override
  Widget build(BuildContext context) {
    final rows = <({String label, String value})>[
      (label: AppStrings.fullName, value: profile.name),
      (label: AppStrings.dateOfBirth, value: profile.dob),
      (label: AppStrings.gender, value: profile.gender),
      (label: AppStrings.bloodGroup, value: profile.bloodGroup),
      (label: AppStrings.aadhaarNumber, value: profile.aadhaar),
      (label: AppStrings.mobileNo, value: profile.mobileNumber),
      (label: AppStrings.alternateMobileNo, value: profile.alternateMobile),
      (label: AppStrings.emergencyContact, value: profile.emergencyContact),
    ];
    return _card(
      title: AppStrings.personalDetails,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                PText.subTitle(rows[i].label, fontColor: AppColors.textGrey),
                const SizedBox(width: 16),
                PText.subTitle(
                  rows[i].value,
                  fontWeight: FontWeight.w600,
                  align: TextAlign.right,
                ),
              ],
            ),
            if (i != rows.length - 1)
              Divider(height: 20.sdpSpace, color: AppColors.borderLight),
          ],
        ],
      ),
    );
  }
}

class _documentsCard extends StatelessWidget {
  final UserProfileModel profile;

  const _documentsCard(this.profile);

  @override
  Widget build(BuildContext context) {
    return _card(
      title: AppStrings.uploadedDocuments,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < profile.documents.length; i++) ...[
            Row(
              children: [
                SvgPicture.asset(
                  AppAssets.uploadedDocument,
                  width: 36.sdpIcon,
                  height: 36.sdpIcon,
                ),
                SizedBox(width: 12.sdpSpace),
                Expanded(
                  child: PText.subTitle(
                    profile.documents[i].name,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (profile.documents[i].url != null &&
                    profile.documents[i].url!.isNotEmpty)
                  InkWell(
                    onTap: () {
                      final doc = profile.documents[i];
                      final url = doc.url!;
                      final isPdf = url.toLowerCase().endsWith('.pdf');
                      Navigator.pushNamed(
                        context,
                        AppRoutes.documentViewer,
                        arguments: {
                          'title': doc.name,
                          'url': url,
                          'isPdf': isPdf,
                        },
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.sdpSpace,
                        vertical: 2.sdpSpace,
                      ),
                      child: PText.subTitle(
                        AppStrings.view,
                        fontWeight: FontWeight.w700,
                        fontColor: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
            if (i != profile.documents.length - 1)
              Divider(height: 20.sdpSpace, color: AppColors.borderLight),
          ],
        ],
      ),
    );
  }
}

Widget _card({required String title, required Widget child}) {
  return Container(
    padding: EdgeInsets.all(16.sdpSpace),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.sdpRadius),
      boxShadow: const [
        BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PText.title(title, fontWeight: FontWeight.w700),
        SizedBox(height: 8.sdpSpace),
        child,
      ],
    ),
  );
}
