import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/common_app_bar.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  static const _leaderboard = [
    (name: 'Aarav Sharma', location: 'Mumbai West', units: 142),
    (name: 'Priya Patel', location: 'Mumbai West', units: 128),
    (name: 'Ananya Iyer', location: 'Chennai Central', units: 115),
    (name: 'Rahul Sharma', location: 'Sambhajinagar Chowk', units: 32),
    (name: 'Kabir Singh', location: 'Kolkata Park St.', units: 23),
    (name: 'Neha Gupta', location: 'Mumbai Metro', units: 12),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(
        title: AppStrings.leaderboard,
        actions: [
          SvgPicture.asset(
            AppAssets.calendar,
            width: 35.sdpIcon,
            height: 35.sdpIcon,
          ),
          SizedBox(width: 12.sdpSpace),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: Padding(
          padding: EdgeInsets.all(16.sdpSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PText.subTitle(
                AppStrings.performanceOf,
                fontColor: AppColors.textGrey,
              ),
              SizedBox(height: 16.sdpSpace),
              Expanded(
                child: ListView.separated(
                  itemCount: _leaderboard.length,
                  separatorBuilder: (_, __) => SizedBox(height: 12.sdpSpace),
                  itemBuilder: (context, i) =>
                      _rankCard(i + 1, _leaderboard[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rankCard(
    int rank,
    ({String name, String location, int units}) entry,
  ) {
    final isFirst = rank == 1;
    final fg = isFirst ? Colors.white : AppColors.textDark;
    final subFg = isFirst
        ? Colors.white.withValues(alpha: 0.85)
        : AppColors.textGrey;
    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: isFirst ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
        border: isFirst ? null : Border.all(color: AppColors.borderLight),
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
          Container(
            width: 36.sdpSize,
            height: 36.sdpSize,
            decoration: BoxDecoration(
              color: isFirst ? Colors.white : AppColors.tanLight,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: PText.subTitle(
                '$rank',
                fontWeight: FontWeight.w700,
                fontColor: isFirst ? AppColors.primary : AppColors.textGrey,
              ),
            ),
          ),
          SizedBox(width: 12.sdpSpace),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PText.subTitle(
                  entry.name,
                  fontWeight: FontWeight.w700,
                  fontColor: fg,
                ),
                PText.small(entry.location, fontColor: subFg),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              PText.title(
                '${entry.units}',
                fontWeight: FontWeight.w800,
                fontColor: fg,
              ),
              PText.extraSmall(AppStrings.unitsSold, fontColor: subFg),
            ],
          ),
        ],
      ),
    );
  }
}
