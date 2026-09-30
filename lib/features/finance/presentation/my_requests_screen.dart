import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../bloc/finance_bloc.dart';
import '../models/finance_models.dart';
import '../widgets/finance_widgets.dart';
import 'advance_status_screen.dart';
import 'loan_status_screen.dart';

class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key});

  void _open(BuildContext context, FinanceRequest r) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => r.type == FinanceType.advance
            ? AdvanceStatusScreen(requestId: r.id)
            : LoanStatusScreen(requestId: r.id),
      ),
    ).then((_) {
      if (!context.mounted) return;
      context.read<FinanceBloc>().add(FinanceRefresh());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: const CommonAppBar(title: 'My Requests'),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: BlocBuilder<FinanceBloc, FinanceState>(
          builder: (context, state) {
            if (state.loading && state.requests.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 64),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            if (state.error != null && state.requests.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Column(
                    children: [
                      PText.subTitle(
                        state.error!,
                        fontColor: AppColors.textGrey,
                        align: TextAlign.center,
                      ),
                      SizedBox(height: 12.sdpSpace),
                      GestureDetector(
                        onTap: () =>
                            context.read<FinanceBloc>().add(FinanceRefresh()),
                        child: PText.medium(
                          'Retry',
                          fontColor: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            final items = state.visible;
            return ListView(
              padding: EdgeInsets.all(16.sdpSpace),
              children: [
                _filterField(context, state.filter),
                SizedBox(height: 16.sdpSpace),
                if (items.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 48.sdpSpace),
                    child: Column(
                      children: [
                        Container(
                          width: 80.sdpSize,
                          height: 80.sdpSize,
                          decoration: const BoxDecoration(
                            color: AppColors.tanLight,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              AppAssets.info,
                              width: 32.sdpIcon,
                              height: 32.sdpIcon,
                            ),
                          ),
                        ),
                        SizedBox(height: 16.sdpSpace),
                        PText.subTitle(
                          'No requests found',
                          fontColor: AppColors.textGrey,
                        ),
                      ],
                    ),
                  )
                else
                  for (final r in items) ...[
                    _row(context, r),
                    SizedBox(height: 12.sdpSpace),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _filterField(BuildContext context, FinanceStatus? filter) {
    return GestureDetector(
      onTap: () async {
        final picked = await StatusFilterSheet.show(context, filter);
        if (context.mounted) {
          context.read<FinanceBloc>().add(FinanceFilterChanged(picked));
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 16.sdpSpace,
          vertical: 14.sdpSpace,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.sdpRadius),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            Expanded(
              child: PText.subTitle(
                filter == null ? 'All Requests' : filter.label,
                fontWeight: FontWeight.w600,
                fontColor: filter == null
                    ? AppColors.textDark
                    : AppColors.primary,
              ),
            ),
            SvgPicture.asset(
              AppAssets.chevronDown,
              width: 20.sdpIcon,
              height: 20.sdpIcon,
              colorFilter: const ColorFilter.mode(
                AppColors.textGrey,
                BlendMode.srcIn,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, FinanceRequest r) {
    final c = financeStatusColor(r.status);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.sdpRadius),
      child: InkWell(
        onTap: () => _open(context, r),
        borderRadius: BorderRadius.circular(16.sdpRadius),
        child: Container(
          padding: EdgeInsets.all(14.sdpSpace),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.sdpRadius),
            border: Border.all(color: AppColors.borderLight),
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
                    r.type == FinanceType.advance
                        ? AppAssets.wallet
                        : AppAssets.fileText,
                    width: 20.sdpIcon,
                    height: 20.sdpIcon,
                    colorFilter: const ColorFilter.mode(
                      AppColors.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.sdpSpace),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PText.subTitle(
                      '${r.id} · ${r.reason}',
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(height: 2.sdpSpace),
                    PText.small(
                      '${r.date} · ${r.amount}',
                      fontColor: AppColors.textGrey,
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.sdpSpace,
                  vertical: 4.sdpSpace,
                ),
                decoration: BoxDecoration(
                  color: c.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: PText.small(
                  r.status.label,
                  fontWeight: FontWeight.w700,
                  fontColor: c,
                ),
              ),
              SizedBox(width: 4.sdpSpace),
              SvgPicture.asset(
                AppAssets.rightChevron,
                width: 20.sdpIcon,
                height: 20.sdpIcon,
                colorFilter: const ColorFilter.mode(
                  AppColors.textGrey,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Route helper: My Requests always needs a [FinanceBloc].
Widget myRequestsRoute() => BlocProvider(
  create: (_) => FinanceBloc()..add(LoadFinance()),
  child: const MyRequestsScreen(),
);

/// Route helper used after submit flows to refresh state on return.
void pushMyRequests(BuildContext context) {
  Navigator.pushNamed(context, AppRoutes.myRequests);
}
