import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/managers/date_time_manager.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/floating_dropdown.dart';
import '../../../core/widgets/no_data_widget.dart';
import '../../../core/widgets/notification_bell.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../../core/widgets/sticky_header_delegate.dart';
import '../../../data/repositories/task_repository.dart';
import '../models/task_models.dart';
import '../widgets/task_widgets.dart';
import '../../dashboard/presentation/dashboard_screen.dart';

class TasksTab extends StatefulWidget {
  const TasksTab({super.key});

  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {
  final _scrollController = ScrollController();
  List<TaskAssignment> _displayed = [];
  // Server-computed stats from `data.summary`. Never derived locally from
  // _displayed: pagination, filters and future server-side bucketing would
  // make client-side totals wrong.
  TaskSummary _summary = TaskSummary.empty;
  bool _loading = true;
  bool _loadingMore = false;
  // Monotonically increasing so a stale response from a superseded fetch
  // (e.g. period switched mid-batch) is dropped, mirroring the Sales tab.
  int _requestSeq = 0;
  String _selectedPeriod = 'Today';
  final _periodFieldKey = GlobalKey();
  static final _apiDateFormat = DateFormat('yyyy-MM-dd');

  // Batch size used when the "All" period is selected: records are pulled in
  // page-limit-based chunks of 100 until a short batch signals completion.
  static const int _allBatchSize = 100;

  /// "All" fetches every record without date filtering, in progressive batches.
  bool get _isAllPeriod => _selectedPeriod == 'All';

  List<String> get _periodOptions {
    final now = DateTimeManager.instance.nowIst;
    String m(int idx) => _months[(idx % 12 + 12) % 12];
    return [
      'Today',
      'This Week',
      m(now.month - 1),
      m(now.month - 2),
      m(now.month - 3),
      'All',
    ];
  }

  /// Maps the selected period to the `date_from` / `date_to` range expected by
  /// `GET /tasks/my` — same behaviour as the Sales tab.
  ({String from, String to}) _periodRange(String period) {
    final now = DateTimeManager.instance.nowIst;
    String fmt(DateTime d) => _apiDateFormat.format(d);

    if (period == 'Today') {
      final today = fmt(now);
      return (from: today, to: today);
    }

    if (period == 'This Week') {
      final startOfWeek = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: now.weekday - 1));
      return (from: fmt(startOfWeek), to: fmt(now));
    }

    // A month option (e.g. "Sep") covers that whole calendar month.
    final monthIndex = _months.indexOf(period);
    if (monthIndex != -1) {
      // Walk back from the current month to resolve the year of the label.
      var year = now.year;
      var offset = now.month - 1 - monthIndex;
      while (offset < 0) {
        offset += 12;
        year -= 1;
      }
      final firstDay = DateTime(year, monthIndex + 1, 1);
      final lastDay = DateTime(year, monthIndex + 2, 0);
      return (from: fmt(firstDay), to: fmt(lastDay));
    }

    final today = fmt(now);
    return (from: today, to: today);
  }

  void _showPeriodDropdown() {
    final box = _periodFieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    FloatingDropdown.show<String>(
      context: context,
      fieldRenderBox: box,
      items: _periodOptions
          .map((o) => FloatingDropdownItem(value: o, label: o))
          .toList(),
      selectedValue: _selectedPeriod,
      onSelected: (val) {
        setState(() {
          _selectedPeriod = val;
          _updateDisplayed();
        });
      },
      forcePosition: DropdownForcePosition.bottom,
    );
  }

  @override
  void initState() {
    super.initState();
    _updateDisplayed();
    // Refresh data when the Tasks tab becomes active again (IndexedStack keeps tabs alive).
    DashboardScreen.tabNotifier.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (mounted &&
        !_loading &&
        DashboardScreen.tabNotifier.value == 2) {
      _updateDisplayed();
    }
  }

  Future<void> _updateDisplayed() async {
    final seq = ++_requestSeq;
    setState(() {
      _loading = true;
      _loadingMore = false;
    });
    try {
      if (_isAllPeriod) {
        await _loadAllBatches(seq);
        return;
      }
      final range = _periodRange(_selectedPeriod);
      final result = await resolveTaskRepository().getMyTaskAssignments(
        dateFrom: range.from,
        dateTo: range.to,
      );
      if (mounted && seq == _requestSeq) {
        setState(() {
          _displayed = result.items;
          _summary = result.summary;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted && seq == _requestSeq) {
        setState(() => _loading = false);
      }
    }
  }

  /// Progressive "All" loader: sends no `date_from` / `date_to`, requests
  /// batches of [_allBatchSize] tasks, renders each batch as it arrives, and
  /// automatically continues to the next page until a short batch signals that
  /// every record has been processed. Summary counts stay server-provided —
  /// the latest batch's summary reflects the whole unfiltered dataset.
  Future<void> _loadAllBatches(int seq) async {
    final all = <TaskAssignment>[];
    var summary = TaskSummary.empty;
    var page = 1;
    var hasMore = true;
    while (hasMore) {
      final result = await resolveTaskRepository().getMyTaskAssignments(
        page: page,
        limit: _allBatchSize,
      );
      if (!mounted || seq != _requestSeq) return;
      all.addAll(result.items);
      summary = result.summary;
      hasMore = result.items.length == _allBatchSize;
      page++;
      setState(() {
        _displayed = List<TaskAssignment>.from(all);
        _summary = summary;
        _loading = false;
        _loadingMore = hasMore;
      });
    }
    if (!mounted || seq != _requestSeq) return;
    setState(() => _loadingMore = false);
  }

  @override
  void dispose() {
    DashboardScreen.tabNotifier.removeListener(_onTabChanged);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const _TasksSkeleton();
    }
    return CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: StickyHeaderDelegate(
                height: MediaQuery.of(context).size.height * 0.13,
                child: Container(
                  color: AppColors.scaffold,
                  padding: EdgeInsets.fromLTRB(
                    16.sdpSpace,
                    55.sdpSize,
                    16.sdpSpace,
                    12.sdpSpace,
                  ),
                  child: _header(context),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.sdpSpace),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _statsRow(),
                    SizedBox(height: 20.sdpSpace),
                    _filterRow(),
                    SizedBox(height: 16.sdpSpace),
                  ],
                ),
              ),
            ),
            if (_displayed.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: NoDataWidget(
                    title: 'No tasks data',
                    subtitle: 'No tasks recorded for this period',
                    icon: Icons.task_alt_outlined,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16.sdpSpace),
                sliver: SliverList.builder(
                  itemCount: _displayed.length,
                  itemBuilder: (_, i) => Padding(
                    padding: EdgeInsets.only(bottom: 12.sdpSpace),
                    child: TaskCard(
                      task: _displayed[i],
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.taskDetails,
                        arguments: {'taskId': _displayed[i].id},
                      ),
                    ),
                  ),
                ),
              ),
            if (_loadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            SliverToBoxAdapter(child: SizedBox(height: 16.sdpSpace)),
          ],
        );
  }

  Widget _header(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PText.heading3(
                AppStrings.assignedTasks,
                fontWeight: FontWeight.w700,
              ),
              SizedBox(height: 2.sdpSpace),
              PText.small(
                AppStrings.dailySchedule,
                fontColor: AppColors.textSoft,
              ),
            ],
          ),
        ),
        Center(
          child: GestureDetector(
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.notifications),
            child: const NotificationBell(),
          ),
        ),
      ],
    );
  }

  Widget _filterRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        PText.title(AppStrings.taskList, fontWeight: FontWeight.w700),
        GestureDetector(
          key: _periodFieldKey,
          onTap: _showPeriodDropdown,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 12.sdpSpace,
              vertical: 8.sdpSpace,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.sdpRadius),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PText.medium(_selectedPeriod),
                SizedBox(width: 4.sdpSpace),
                SvgPicture.asset(
                  AppAssets.chevronDown,
                  width: 14.sdpIcon,
                  height: 14.sdpIcon,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statsRow() {
    final s = _summary;
    return Column(
      children: [
        Row(
          children: [
            _statCell('${s.totalCount}', AppStrings.totalTask),
            SizedBox(width: 8.sdpSpace),
            _statCell('${s.completedCount}', AppStrings.completed),
            SizedBox(width: 8.sdpSpace),
            _statCell('${s.pendingCount}', AppStrings.pending),
          ],
        ),
        SizedBox(height: 8.sdpSpace),
        Row(
          children: [
            _statCell('${s.rejectedCount}', AppStrings.rejected),
            SizedBox(width: 8.sdpSpace),
            _statCell('${s.dueTodayCount}', AppStrings.dueToday),
            SizedBox(width: 8.sdpSpace),
            _statCell('${s.overdueCount}', AppStrings.overdue),
          ],
        ),
      ],
    );
  }

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  Widget _statCell(String value, String label) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.sdpSpace),
        decoration: BoxDecoration(
          color: AppColors.statCell,
          borderRadius: BorderRadius.circular(12.sdpRadius),
        ),
        child: Column(
          children: [
            PText.small(label, fontColor: AppColors.textGrey),
            SizedBox(height: 4.sdpSpace),
            PText.heading3(
              value,
              fontWeight: FontWeight.w800,
              fontColor: AppColors.textDark,
            ),
          ],
        ),
      ),
    );
  }
}

/// Page-load skeleton — shown while the tasks API is being called.
class _TasksSkeleton extends StatelessWidget {
  const _TasksSkeleton();

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16.sdpSpace,
          55.sdpSize,
          16.sdpSpace,
          16.sdpSpace,
        ),
        children: [
          Row(
            children: [
              const SkeletonBox(width: 160, height: 22, radius: 6),
              const Spacer(),
              SkeletonCircle(size: 40),
            ],
          ),
          SizedBox(height: 6.sdpSpace),
          const SkeletonBox(width: 110, height: 12, radius: 6),
          SizedBox(height: 20.sdpSpace),
          const SkeletonStatsGrid(),
          SizedBox(height: 20.sdpSpace),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SkeletonBox(width: 90, height: 18, radius: 6),
              const SkeletonBox(width: 90, height: 36, radius: 18),
            ],
          ),
          SizedBox(height: 16.sdpSpace),
          for (var i = 0; i < 4; i++)
            Padding(
              padding: EdgeInsets.only(bottom: 12.sdpSpace),
              child: const SkeletonListCard(),
            ),
        ],
      ),
    );
  }
}
