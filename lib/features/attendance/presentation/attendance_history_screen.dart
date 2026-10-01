import 'dart:io' show Platform;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/managers/date_time_manager.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';

class AttendanceHistoryScreen extends StatelessWidget {
  final String date;
  final String checkIn;
  final String checkOut;
  final String hours;
  final String checkInImage;
  final String checkOutImage;

  const AttendanceHistoryScreen({
    super.key,
    required this.date,
    required this.checkIn,
    required this.checkOut,
    required this.hours,
    this.checkInImage = '',
    this.checkOutImage = '',
  });

  String get _weekday {
    try {
      final parsed = DateFormat('dd MMM yyyy').parse(date);
      return DateFormat('EEEE').format(parsed);
    } catch (_) {
      return 'Tuesday';
    }
  }

  Widget _attendanceImage(String imageUrl) {
    const imageHeight = 140.0;
    final placeholder = Container(
      width: double.infinity,
      height: imageHeight.sdpSize,
      color: AppColors.borderLight,
      child: const Center(child: Icon(Icons.person, color: AppColors.textGrey)),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.sdpRadius),
      child: imageUrl.trim().isEmpty
          ? placeholder
          : CachedNetworkImage(
              imageUrl: imageUrl.trim(),
              width: double.infinity,
              height: imageHeight.sdpSize,
              fit: BoxFit.cover,
              placeholder: (_, __) => placeholder,
              errorWidget: (_, __, ___) => placeholder,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(title: date),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: ListView(
          padding: EdgeInsets.all(16.sdpSpace),
          children: [
            Container(
              padding: EdgeInsets.all(20.sdpSpace),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.sdpRadius),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PText.title(
                        _weekday,
                        fontWeight: FontWeight.w700,
                        fontColor: AppColors.textDark,
                      ),
                      const Spacer(),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.sdpSpace,
                          vertical: 4.sdpSpace,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(8.sdpRadius),
                        ),
                        child: PText.small(
                          AppStrings.present,
                          fontWeight: FontWeight.w700,
                          fontColor: const Color(0xFF2E7D32),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.sdpSpace),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PText.small(
                              AppStrings.checkInUpper,
                              fontWeight: FontWeight.w500,
                              fontColor: AppColors.textGrey,
                            ),
                            SizedBox(height: 6.sdpSpace),
                            PText.heading3(
                              DateTimeManager.instance.formatToIstTime(checkIn),
                              fontWeight: FontWeight.w700,
                              fontColor: AppColors.textDark,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PText.small(
                              AppStrings.checkOutUpper,
                              fontWeight: FontWeight.w500,
                              fontColor: AppColors.textGrey,
                            ),
                            SizedBox(height: 6.sdpSpace),
                            PText.heading3(
                              DateTimeManager.instance.formatToIstTime(
                                checkOut,
                              ),
                              fontWeight: FontWeight.w700,
                              fontColor: AppColors.textDark,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.sdpSpace),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _attendanceImage(checkInImage),
                            SizedBox(height: 8.sdpSpace),
                            PText.small(
                              AppStrings.checkInPhoto,
                              fontColor: AppColors.textGrey,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 12.sdpSpace),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _attendanceImage(checkOutImage),
                            SizedBox(height: 8.sdpSpace),
                            PText.small(
                              AppStrings.checkOutPhoto,
                              fontColor: AppColors.textGrey,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.sdpSpace),
                  Divider(color: AppColors.borderLight, height: 1),
                  SizedBox(height: 16.sdpSpace),
                  Row(
                    children: [
                      PText.title(
                        AppStrings.workingHours,
                        fontWeight: FontWeight.w700,
                        fontColor: AppColors.textDark,
                      ),
                      SizedBox(width: 6.sdpSpace),
                      PText.title(
                        hours,
                        fontWeight: FontWeight.w700,
                        fontColor: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
