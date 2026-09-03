import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  static const _today = [
    (icon: 'star', text: 'Work Anniversary - Ramesh Singh completed 2 years with the company.'),
  ];
  static const _upcoming = [
    (icon: 'cake', text: 'Birthday - Avinash T - Happy Birthday!'),
    (icon: 'star', text: 'Work Anniversary - Priya Sharma completed 5 years with the company.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(title: AppStrings.event),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: ListView(
          padding: EdgeInsets.all(16.sdpSpace),
          children: [
            _sectionHeader('TODAY'),
            for (final e in _today) _eventCard(e.icon, e.text),
            SizedBox(height: 16.sdpSpace),
            _sectionHeader('UPCOMING'),
            for (final e in _upcoming) _eventCard(e.icon, e.text),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.sdpSpace),
      child: Row(
        children: [
          Container(width: 3, height: 16.sdpSize, color: AppColors.primary),
          SizedBox(width: 8.sdpSpace),
          PText.small(label, fontWeight: FontWeight.w600, fontColor: AppColors.textGrey),
        ],
      ),
    );
  }

  Widget _eventCard(String icon, String text) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.sdpSpace),
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.sdpSpace),
            child: SvgPicture.asset(AppAssets.icon(icon), width: 22.sdpIcon, height: 22.sdpIcon),
          ),
          SizedBox(width: 12.sdpSpace),
          Expanded(child: PText.subTitle(text)),
        ],
      ),
    );
  }
}
