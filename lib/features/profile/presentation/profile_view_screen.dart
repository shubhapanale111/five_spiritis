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

/// Read-only profile view with a tappable profile picture (photo change only).
/// Personal details and documents are view-only per product decision.
class ProfileViewScreen extends StatelessWidget {
  const ProfileViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.scaffold,
          appBar: CommonAppBar(title: AppStrings.myProfile),
          body: SafeArea(
            top: false,
            bottom: Platform.isIOS ? false : true,
            child: ListView(
              padding: EdgeInsets.all(16.sdpSpace),
              children: [
                ProfileTopCard(
                  profile: state.profile,
                  photoBytes: state.photoBytes,
                ),
                SizedBox(height: 16.sdpSpace),
                _detailsCard(state.profile),
                SizedBox(height: 16.sdpSpace),
                _documentsCard(state.profile),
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

  String _dummyUrl(String name, int index) {
    // random dummy network image per document
    final seed = name.hashCode.abs() % 1000 + index;
    if (index % 3 == 1) {
      // pdf dummy - use pdf url placeholder (will show pdf UI)
      return 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf';
    }
    return 'https://picsum.photos/seed/$seed/800/1200';
  }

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
                InkWell(
                  onTap: () {
                    final doc = profile.documents[i];
                    final isPdf = i % 3 == 1;
                    Navigator.pushNamed(
                      context,
                      AppRoutes.documentViewer,
                      arguments: {
                        'title': doc.name,
                        'url': _dummyUrl(doc.name, i),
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
