import 'dart:io' show Platform;

import 'package:five_spirits/core/widgets/no_data_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../data/repositories/sales_repository.dart';
import 'package:intl/intl.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<Map<String, dynamic>> _leaderboard = [];
  bool _isLoading = true;

  DateTime _selectedMonthYear = DateTime.now();
  String? _dateFrom;
  String? _dateTo;

  final List<String> _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  List<int> _getYearRange() {
    final currentYear = DateTime.now().year;
    return List.generate(21, (i) => currentYear - 10 + i);
  }

  String _selectedMonthText() {
    return _monthNames[_selectedMonthYear.month - 1];
  }

  String _selectedYearText() {
    return _selectedMonthYear.year.toString();
  }

  void _computeDateRange() {
    final start = DateTime(_selectedMonthYear.year, _selectedMonthYear.month, 1);
    final end = DateTime(_selectedMonthYear.year, _selectedMonthYear.month + 1, 0);
    final fmt = (d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    setState(() {
      _dateFrom = fmt(start);
      _dateTo = fmt(end);
    });
  }

  Future<void> _pickMonthYear() async {
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final years = _getYearRange();
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Select Month & Year', style: Theme.of(context).textTheme.titleLarge),
                    SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _selectedMonthYear.month,
                            decoration: const InputDecoration(labelText: 'Month', border: OutlineInputBorder()),
                            items: _monthNames.asMap().entries.map((e) {
                              return DropdownMenuItem(value: e.key + 1, child: Text(e.value));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedMonthYear = DateTime(_selectedMonthYear.year, val, 1);
                                });
                              }
                            },
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _selectedMonthYear.year,
                            decoration: const InputDecoration(labelText: 'Year', border: OutlineInputBorder()),
                            items: years.map((y) => DropdownMenuItem(value: y, child: Text('$y'))).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedMonthYear = DateTime(val, _selectedMonthYear.month, 1);
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, _selectedMonthYear);
                      },
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (picked != null && mounted) {
      _computeDateRange();
      _fetchLeaderboard(dateFrom: _dateFrom, dateTo: _dateTo);
    }
  }

  @override
  void initState() {
    super.initState();
    _computeDateRange();
    _fetchLeaderboard(dateFrom: _dateFrom, dateTo: _dateTo);
  }

  Future<void> _fetchLeaderboard({String? dateFrom, String? dateTo}) async {
    setState(() {
      _isLoading = true;
    });
    final data = await resolveSalesRepository().getLeaderboard(
      dateFrom: dateFrom,
      dateTo: dateTo,
    );
    setState(() {
      _leaderboard = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(
        title: AppStrings.leaderboard,
        subtitle: 'Performance of ${_selectedMonthText()} ${_selectedYearText()}',
        actions: [
          GestureDetector(
            onTap: _pickMonthYear,
            child: SvgPicture.asset(
              AppAssets.calendar,
              width: 40.sdpIcon,
              height: 40.sdpIcon,
            ),
          ),
          SizedBox(width: 12.sdpSpace),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: _isLoading
            ? const Center(child: AppLoadingIndicator())
            : _leaderboard.isEmpty
            ? Center(
                child: NoDataWidget(
                  title: AppStrings.leaderboard,
                  subtitle: AppStrings.top100Subtitle,
                ),
              )
            : Padding(
                padding: EdgeInsets.all(16.sdpSpace),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PText.subTitle(
                      'Performance of ${_selectedMonthText()} ${_selectedYearText()}',
                      fontColor: AppColors.textGrey,
                    ),
                    SizedBox(height: 16.sdpSpace),
                    Expanded(
                      child: ListView.separated(
                        itemCount: _leaderboard.length,
                        separatorBuilder: (_, __) =>
                            SizedBox(height: 12.sdpSpace),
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

  Widget _rankCard(int rank, Map<String, dynamic> entry) {
    final isFirst = rank == 1;
    final fg = isFirst ? Colors.white : AppColors.textDark;
    final subFg = isFirst
        ? Colors.white.withValues(alpha: 0.85)
        : AppColors.textGrey;
    final employeeName = entry['employeeName']?.toString() ?? 'Employee';
    final totalUnitsSold = (entry['totalUnitsSold'] as num?)?.toInt() ?? 0;
    final totalAmount = (entry['totalAmount'] as num?)?.toInt() ?? 0;
    final position = (entry['position'] as num?)?.toInt() ?? rank;
    final formattedAmount = NumberFormat('#,##,###,###').format(totalAmount);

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
                '$position',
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
                  employeeName,
                  fontWeight: FontWeight.w700,
                  fontColor: fg,
                ),
                PText.small('₹$formattedAmount', fontColor: subFg),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              PText.title(
                '$totalUnitsSold',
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
