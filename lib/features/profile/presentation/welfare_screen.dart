import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/managers/date_time_manager.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/no_data_widget.dart';
import '../../../data/models/welfare_model.dart';
import '../bloc/welfare_cubit.dart';

class WelfareScreen extends StatelessWidget {
  const WelfareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WelfareCubit()..load(),
      child: const _WelfareView(),
    );
  }
}

class _WelfareView extends StatelessWidget {
  const _WelfareView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: const CommonAppBar(title: AppStrings.employeeWelfare),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: BlocBuilder<WelfareCubit, WelfareState>(
          builder: (context, state) {
            if (state.loading && state.items.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }
            if (state.error != null && state.items.isEmpty) {
              return _message(
                context,
                title: AppStrings.failedToLoadWelfares,
                subtitle: state.error!,
                icon: Icons.error_outline,
                action: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => context.read<WelfareCubit>().refresh(),
                  child: const Text(AppStrings.retry),
                ),
              );
            }
            if (state.items.isEmpty) {
              return _message(
                context,
                title: AppStrings.noWelfaresFound,
                subtitle: AppStrings.noWelfaresSubtitle,
                icon: Icons.volunteer_activism_outlined,
              );
            }
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => context.read<WelfareCubit>().refresh(),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(16.sdpSpace),
                itemCount: state.items.length,
                separatorBuilder: (_, _) => SizedBox(height: 12.sdpSpace),
                itemBuilder: (_, i) => _welfareCard(state.items[i]),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _message(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    Widget? action,
  }) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<WelfareCubit>().refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 120.sdpSpace),
          NoDataWidget(
            title: title,
            subtitle: subtitle,
            icon: icon,
            action: action,
          ),
        ],
      ),
    );
  }

  Widget _welfareCard(WelfareModel item) {
    final startDate = DateTimeManager.instance.formatForDisplay(item.startDate);
    final members = item.employeeNames.where((name) => name.trim().isNotEmpty);
    final rows = <({String label, String value})>[
      (label: AppStrings.policyStartDate, value: startDate),
      (
        label: AppStrings.annualFare,
        value: '${item.formattedAmount}${AppStrings.perYear}',
      ),
      if (item.employeeName.trim().isNotEmpty)
        (label: AppStrings.employee, value: item.employeeName.trim()),
      if (members.isNotEmpty)
        (label: AppStrings.coveredEmployees, value: members.join(', ')),
    ];
    final active = item.active;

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: PText.title(
                  item.description.trim().isEmpty
                      ? AppStrings.employeeWelfare
                      : item.description.trim(),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 8.sdpSpace),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.sdpSpace,
                  vertical: 4.sdpSpace,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.sdpRadius),
                  border: Border.all(
                    color: active ? AppColors.success : AppColors.textGrey,
                  ),
                ),
                child: PText.small(
                  active ? AppStrings.active : AppStrings.inactive,
                  fontWeight: FontWeight.w600,
                  fontColor: active ? AppColors.success : AppColors.textGrey,
                ),
              ),
            ],
          ),
          for (final row in rows) ...[
            Divider(height: 20.sdpSpace, color: AppColors.borderLight),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PText.subTitle(row.label, fontColor: AppColors.textGrey),
                SizedBox(width: 12.sdpSpace),
                Expanded(
                  child: PText.subTitle(
                    row.value,
                    fontWeight: FontWeight.w600,
                    align: TextAlign.end,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
