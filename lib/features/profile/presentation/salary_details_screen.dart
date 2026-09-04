import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../finance/widgets/finance_widgets.dart';

class SalaryDetailsScreen extends StatelessWidget {
  const SalaryDetailsScreen({super.key});

  static const _earnings = [
    (label: 'Basic Salary', value: '₹18,000'),
    (label: 'Incentive', value: '₹1,850'),
    (label: 'Allowances', value: '₹2,500'),
    (label: 'Total Earnings', value: '₹22,350'),
  ];
  static const _slips = [
    ('Aug 2026', '₹22,350'),
    ('Jul 2026', '₹21,900'),
    ('Jun 2026', '₹20,450'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(title: AppStrings.salaryDetails),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: ListView(
          padding: EdgeInsets.all(16.sdpSpace),
          children: [
            PText.title(AppStrings.salaryDetails, fontWeight: FontWeight.w700),
            SizedBox(height: 4.sdpSpace),
            PText.small(
              'Monthly earnings summary',
              fontColor: AppColors.textGrey,
            ),
            SizedBox(height: 16.sdpSpace),
            _earningsCard(),
            // Finance hub (entry to 08-finance flow).
            SizedBox(height: 16.sdpSpace),
            PText.title('Finance Services', fontWeight: FontWeight.w700),
            SizedBox(height: 12.sdpSpace),
            Row(
              children: [
                Expanded(
                  child: FinanceActionTile(
                    icon: AppAssets.wallet,
                    title: 'Request Advance',
                    subtitle: 'Salary advance',
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.advanceForm,
                    ),
                  ),
                ),
                SizedBox(width: 12.sdpSpace),
                Expanded(
                  child: FinanceActionTile(
                    icon: AppAssets.fileText,
                    title: 'Request Loan',
                    subtitle: 'Employee loan',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.loanStep1),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.sdpSpace),
            FinanceActionTile(
              icon: AppAssets.task,
              title: 'My Requests',
              subtitle: 'Track advance & loan requests',
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.myRequests),
            ),
            SizedBox(height: 16.sdpSpace),
            PText.title('Salary Slips', fontWeight: FontWeight.w700),
            SizedBox(height: 12.sdpSpace),
            for (final s in _slips) _slipCard(s.$1, s.$2),
          ],
        ),
      ),
    );
  }

  Widget _earningsCard() {
    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.sdpRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < _earnings.length; i++) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                PText.subTitle(
                  _earnings[i].label,
                  fontWeight: i == _earnings.length - 1
                      ? FontWeight.w700
                      : FontWeight.w400,
                  fontColor: i == _earnings.length - 1
                      ? AppColors.textDark
                      : AppColors.textGrey,
                ),
                PText.subTitle(
                  _earnings[i].value,
                  fontWeight: FontWeight.w700,
                  fontColor: i == _earnings.length - 1
                      ? AppColors.primary
                      : AppColors.textDark,
                ),
              ],
            ),
            if (i != _earnings.length - 1)
              Divider(height: 20.sdpSpace, color: AppColors.borderLight),
          ],
        ],
      ),
    );
  }

  Widget _slipCard(String month, String amount) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.sdpSpace),
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.sdpRadius),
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
            width: 44.sdpSize,
            height: 44.sdpSize,
            decoration: const BoxDecoration(
              color: AppColors.tanLight,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SvgPicture.asset(
                AppAssets.wallet,
                width: 20.sdpIcon,
                height: 20.sdpIcon,
              ),
            ),
          ),
          SizedBox(width: 12.sdpSpace),
          Expanded(child: PText.subTitle(month, fontWeight: FontWeight.w600)),
          PText.subTitle(
            amount,
            fontWeight: FontWeight.w700,
            fontColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
