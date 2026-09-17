import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/no_data_widget.dart';
import '../../../data/models/event_model.dart';
import '../bloc/events_cubit.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EventsCubit()..loadEvents(),
      child: const _EventsView(),
    );
  }
}

class _EventsView extends StatelessWidget {
  const _EventsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: const CommonAppBar(title: AppStrings.event),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: BlocBuilder<EventsCubit, EventsState>(
          builder: (context, state) {
            if (state.loading && state.events.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (state.error != null && state.events.isEmpty) {
              return NoDataWidget(
                title: 'Failed to load events',
                subtitle: state.error!,
                icon: Icons.error_outline,
                action: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => context.read<EventsCubit>().refresh(),
                  child: const Text('Retry'),
                ),
              );
            }

            if (state.events.isEmpty) {
              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => context.read<EventsCubit>().refresh(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: 120.sdpSpace),
                    const NoDataWidget(
                      title: 'No Events Found',
                      subtitle: 'There are no active events at this moment.',
                      icon: Icons.event_busy,
                    ),
                  ],
                ),
              );
            }

            final todayEvents = state.todayEvents;
            final upcomingEvents = state.upcomingEvents;
            final otherEvents = state.otherEvents;

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => context.read<EventsCubit>().refresh(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(16.sdpSpace),
                children: [
                  if (todayEvents.isNotEmpty) ...[
                    _sectionHeader('TODAY'),
                    for (final e in todayEvents) _eventCard(context, e),
                    SizedBox(height: 16.sdpSpace),
                  ],
                  if (upcomingEvents.isNotEmpty) ...[
                    _sectionHeader('UPCOMING'),
                    for (final e in upcomingEvents) _eventCard(context, e),
                    SizedBox(height: 16.sdpSpace),
                  ],
                  if (todayEvents.isEmpty && upcomingEvents.isEmpty && otherEvents.isNotEmpty) ...[
                    _sectionHeader('ALL EVENTS'),
                    for (final e in otherEvents) _eventCard(context, e),
                  ] else if (otherEvents.isNotEmpty) ...[
                    _sectionHeader('OTHER EVENTS'),
                    for (final e in otherEvents) _eventCard(context, e),
                  ],
                ],
              ),
            );
          },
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

  Widget _eventCard(BuildContext context, EventModel event) {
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
            child: SvgPicture.asset(
              event.iconAsset,
              width: 28.sdpIcon,
              height: 28.sdpIcon,
            ),
          ),
          SizedBox(width: 12.sdpSpace),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PText.subTitle(event.title, fontWeight: FontWeight.w600),
                if (event.description.isNotEmpty &&
                    event.description != event.title) ...[
                  SizedBox(height: 4.sdpSpace),
                  PText.small(
                    event.description,
                    fontColor: AppColors.textGrey,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (event.eventDate.isNotEmpty || event.eventTime.isNotEmpty) ...[
                  SizedBox(height: 6.sdpSpace),
                  Row(
                    children: [
                      if (event.eventDate.isNotEmpty) ...[
                        SvgPicture.asset(
                          AppAssets.calendar,
                          width: 13.sdpIcon,
                          height: 13.sdpIcon,
                          colorFilter: const ColorFilter.mode(
                            AppColors.textGrey,
                            BlendMode.srcIn,
                          ),
                        ),
                        SizedBox(width: 4.sdpSpace),
                        PText.small(
                          event.eventDate,
                          fontColor: AppColors.textGrey,
                        ),
                        SizedBox(width: 12.sdpSpace),
                      ],
                      if (event.eventTime.isNotEmpty) ...[
                        SvgPicture.asset(
                          AppAssets.clock,
                          width: 13.sdpIcon,
                          height: 13.sdpIcon,
                          colorFilter: const ColorFilter.mode(
                            AppColors.textGrey,
                            BlendMode.srcIn,
                          ),
                        ),
                        SizedBox(width: 4.sdpSpace),
                        PText.small(
                          event.eventTime,
                          fontColor: AppColors.textGrey,
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
