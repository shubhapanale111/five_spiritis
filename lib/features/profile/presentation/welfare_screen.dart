import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';

class WelfareScreen extends StatelessWidget {
  const WelfareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(title: AppStrings.employeeWelfare),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: ListView(
          padding: EdgeInsets.all(16.sdpSpace),
          children: [
            _insuranceCard(),
            SizedBox(height: 12.sdpSpace),
            _insuranceCard(),
          ],
        ),
      ),
    );
  }

  Widget _insuranceCard() {
    final rows = <({String label, String value})>[
      (label: AppStrings.policyStartDate, value: '18 Aug 2026'),
      (label: AppStrings.policyPremium, value: '12,000${AppStrings.perYear}'),
      (label: AppStrings.policyNumber, value: 'HI-2026-00156'),
      (label: AppStrings.provider, value: 'Health Insurance Provider'),
      (label: AppStrings.coverage, value: '₹5,00,000'),
    ];
    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PText.title(
                AppStrings.healthInsurance,
                fontWeight: FontWeight.w700,
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.sdpSpace,
                  vertical: 4.sdpSpace,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.sdpRadius),
                  border: Border.all(color: AppColors.success),
                ),
                child: PText.small(
                  AppStrings.active,
                  fontWeight: FontWeight.w600,
                  fontColor: AppColors.success,
                ),
              ),
            ],
          ),
          for (var i = 0; i < rows.length; i++) ...[
            Divider(height: 20.sdpSpace, color: AppColors.borderLight),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                PText.subTitle(rows[i].label, fontColor: AppColors.textGrey),
                PText.subTitle(rows[i].value, fontWeight: FontWeight.w600),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
