import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/floating_dropdown.dart';
import '../../../core/widgets/no_data_widget.dart';
import '../../../core/widgets/sticky_header_delegate.dart';
import '../data/mock_tasks.dart';
import '../models/task_models.dart';
import '../widgets/task_widgets.dart';

class TasksTab extends StatefulWidget {
  const TasksTab({super.key});

  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {
  late final ScrollController _scrollController;
  List<TaskAssignment> _displayed = [];
  bool _loadingMore = false;
  String _selectedPeriod = 'Today';
  final _periodFieldKey = GlobalKey();

  List<String> get _periodOptions {
    const months = [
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
    final now = DateTime.now();
    String m(int idx) => months[(idx % 12 + 12) % 12];
    return [
      'Today',
      'This Week',
      m(now.month - 1),
      m(now.month - 2),
      m(now.month - 3),
    ];
  }

  void _showPeriodDropdown() {
    final box =
        _periodFieldKey.currentContext?.findRenderObject() as RenderBox?;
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
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _updateDisplayed() {
    final filtered = MockTasks.instance.tasksByPeriod(_selectedPeriod);
    _displayed = List.of(filtered);
    // Only append mock entries for Today and This Week
    if (_selectedPeriod == 'Today' || _selectedPeriod == 'This Week') {
      _appendMock(8);
    }
  }

  void _appendMock(int count) {
    final base = _displayed.length;
    final src = MockTasks.instance.tasks;
    for (int i = 0; i < count; i++) {
      final t = src[(base + i) % src.length];
      _displayed.add(
        TaskAssignment(
          id: '${t.id}_m${base + i}',
          title: t.title,
          type: t.type,
          dateLabel: t.dateLabel,
          deadlineLabel: t.deadlineLabel,
          description: t.description,
          assignee: t.assignee,
          highPriority: t.highPriority,
          resubmissionReason: t.resubmissionReason,
          submissions: t.submissions,
          status: t.status,
        ),
      );
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loadingMore) return;
    if (_scrollController.position.extentAfter < 400) {
      setState(() {
        _loadingMore = true;
        _appendMock(8);
        _loadingMore = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MockTasks.instance,
      builder: (context, _) {
        return CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: StickyHeaderDelegate(
                height: MediaQuery.of(context).size.height * 0.12,
                child: Container(
                  color: AppColors.scaffold,
                  padding: EdgeInsets.fromLTRB(
                    16.sdpSpace,
                    40.sdpSize,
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
                    _statsRow(_displayed),
                    SizedBox(height: 20.sdpSpace),
                    PText.title(
                      _selectedPeriod == 'Today'
                          ? AppStrings.todaysTasks
                          : '$_selectedPeriod Tasks',
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(height: 12.sdpSpace),
                  ],
                ),
              ),
            ),
            if (_displayed.isEmpty)
              const SliverToBoxAdapter(
                child: NoDataWidget(
                  title: 'No tasks data',
                  subtitle: 'No tasks recorded for this period',
                  icon: Icons.task_alt_outlined,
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
                        arguments: {
                          'taskId': _displayed[i].id.contains('_m')
                              ? _displayed[i].id.split('_m').first
                              : _displayed[i].id,
                        },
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
      },
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        const PText.heading3(AppStrings.tasks, fontWeight: FontWeight.w700),
        const Spacer(),
        GestureDetector(
          key: _periodFieldKey,
          onTap: _showPeriodDropdown,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 12.sdpSpace,
              vertical: 10.sdpSpace,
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
        SizedBox(width: 8.sdpSpace),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, AppRoutes.notifications),
          child: SvgPicture.asset(
            AppAssets.bell,
            width: 40.sdpSize,
            height: 40.sdpSize,
          ),
        ),
      ],
    );
  }

  Widget _statsRow(List<TaskAssignment> tasks) {
    final pending = tasks.where((t) => t.status == TaskStatus.pending).length;
    final inReview = tasks
        .where(
          (t) =>
              t.status == TaskStatus.inReview ||
              t.status == TaskStatus.resubmittedInReview,
        )
        .length;
    final completed = tasks
        .where((t) => t.status == TaskStatus.completed)
        .length;
    return Row(
      children: [
        _statCell('${tasks.length}', AppStrings.totalTasks),
        SizedBox(width: 8.sdpSpace),
        _statCell('$pending', AppStrings.pending),
        SizedBox(width: 8.sdpSpace),
        _statCell('$inReview', AppStrings.inReview),
        SizedBox(width: 8.sdpSpace),
        _statCell('$completed', AppStrings.completed),
      ],
    );
  }

  Widget _statCell(String value, String label) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.sdpSpace),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.sdpRadius),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          children: [
            PText.heading3(
              value,
              fontWeight: FontWeight.w800,
              fontColor: AppColors.primary,
            ),
            SizedBox(height: 4.sdpSpace),
            PText.small(label, fontColor: AppColors.textGrey),
          ],
        ),
      ),
    );
  }
}
