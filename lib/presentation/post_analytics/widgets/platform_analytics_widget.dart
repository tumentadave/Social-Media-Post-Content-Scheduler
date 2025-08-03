import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PlatformAnalyticsWidget extends StatefulWidget {
  final List<Map<String, dynamic>> platformData;
  final Function(Map<String, dynamic>) onChartTap;

  const PlatformAnalyticsWidget({
    super.key,
    required this.platformData,
    required this.onChartTap,
  });

  @override
  State<PlatformAnalyticsWidget> createState() =>
      _PlatformAnalyticsWidgetState();
}

class _PlatformAnalyticsWidgetState extends State<PlatformAnalyticsWidget> {
  final Map<String, bool> _expandedPlatforms = {};

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Platform Performance',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600)),
          SizedBox(height: 2.h),
          ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.platformData.length,
              separatorBuilder: (context, index) => SizedBox(height: 2.h),
              itemBuilder: (context, index) {
                final platform = widget.platformData[index];
                final platformName = platform['platform'] as String;
                final isExpanded = _expandedPlatforms[platformName] ?? false;

                return _buildPlatformCard(platform, isExpanded);
              }),
        ]));
  }

  Widget _buildPlatformCard(Map<String, dynamic> platform, bool isExpanded) {
    final platformName = platform['platform'] as String;
    final platformColor = _getPlatformColor(platformName);
    final platformIcon = _getPlatformIcon(platformName);

    return Container(
        decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.2),
                width: 1),
            boxShadow: [
              BoxShadow(
                  color: AppTheme.lightTheme.colorScheme.shadow
                      .withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2)),
            ]),
        child: Column(children: [
          // Platform Header
          GestureDetector(
              onTap: () {
                setState(() {
                  _expandedPlatforms[platformName] = !isExpanded;
                });
              },
              child: Container(
                  padding: EdgeInsets.all(4.w),
                  child: Row(children: [
                    Container(
                        width: 10.w,
                        height: 10.w,
                        decoration: BoxDecoration(
                            color: platformColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8)),
                        child: Center(
                            child: CustomIconWidget(
                                iconName: platformIcon,
                                color: platformColor,
                                size: 24))),
                    SizedBox(width: 3.w),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(platformName,
                              style: AppTheme.lightTheme.textTheme.titleMedium
                                  ?.copyWith(
                                      color: AppTheme
                                          .lightTheme.colorScheme.onSurface,
                                      fontWeight: FontWeight.w600)),
                          SizedBox(height: 0.5.h),
                          Text(
                              '${platform['posts']} posts • ${platform['reach']} reach',
                              style: AppTheme.lightTheme.textTheme.bodySmall
                                  ?.copyWith(
                                      color: AppTheme
                                          .lightTheme.colorScheme.onSurface
                                          .withValues(alpha: 0.7))),
                        ])),
                    CustomIconWidget(
                        iconName: isExpanded
                            ? 'keyboard_arrow_up'
                            : 'keyboard_arrow_down',
                        color: AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.6),
                        size: 24),
                  ]))),

          // Expanded Content
          if (isExpanded) ...[
            Divider(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.2),
                height: 1),
            Container(
                padding: EdgeInsets.all(4.w),
                child: Column(children: [
                  // Engagement Chart
                  SizedBox(
                      height: 25.h, child: _buildEngagementChart(platform)),
                  SizedBox(height: 2.h),

                  // Platform Metrics
                  Row(children: [
                    Expanded(
                        child: _buildMetricItem(
                            'Engagement',
                            '${platform['engagement']}%',
                            'trending_up',
                            AppTheme.lightTheme.colorScheme.tertiary)),
                    Expanded(
                        child: _buildMetricItem(
                            'Clicks',
                            platform['clicks']?.toString() ?? '0',
                            'mouse',
                            AppTheme.lightTheme.colorScheme.primary)),
                    Expanded(
                        child: _buildMetricItem(
                            'Shares',
                            platform['shares']?.toString() ?? '0',
                            'share',
                            AppTheme.lightTheme.colorScheme.secondary)),
                  ]),
                ])),
          ],
        ]));
  }

  Widget _buildEngagementChart(Map<String, dynamic> platform) {
    final chartData = (platform['chartData'] as List<dynamic>?) ?? [];

    return GestureDetector(
        onTap: () => widget.onChartTap(platform),
        child: BarChart(BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: 100,
            barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                    tooltipRoundedRadius: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                          '${rod.toY.round()}%',
                          AppTheme.lightTheme.textTheme.bodySmall!.copyWith(
                              color: AppTheme
                                  .lightTheme.colorScheme.onInverseSurface));
                    })),
            titlesData: FlTitlesData(
                show: true,
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final labels = [
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                            'Sun'
                          ];
                          if (value.toInt() >= 0 &&
                              value.toInt() < labels.length) {
                            return Text(labels[value.toInt()],
                                style: AppTheme.lightTheme.textTheme.bodySmall
                                    ?.copyWith(
                                        color: AppTheme
                                            .lightTheme.colorScheme.onSurface
                                            .withValues(alpha: 0.7)));
                          }
                          return const Text('');
                        },
                        reservedSize: 30)),
                leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text('${value.toInt()}%',
                              style: AppTheme.lightTheme.textTheme.bodySmall
                                  ?.copyWith(
                                      color: AppTheme
                                          .lightTheme.colorScheme.onSurface
                                          .withValues(alpha: 0.7)));
                        }))),
            borderData: FlBorderData(show: false),
            barGroups: List.generate(chartData.length, (index) {
              final data = chartData[index] as Map<String, dynamic>;
              return BarChartGroupData(x: index, barRods: [
                BarChartRodData(
                    toY: (data['value'] as num?)?.toDouble() ?? 0.0,
                    color: _getPlatformColor(platform['platform'] as String),
                    width: 16,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(4))),
              ]);
            }),
            gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 20,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.2),
                      strokeWidth: 1);
                }))));
  }

  Widget _buildMetricItem(
      String label, String value, String iconName, Color color) {
    return Column(children: [
      CustomIconWidget(iconName: iconName, color: color, size: 24),
      SizedBox(height: 1.h),
      Text(value,
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
              fontWeight: FontWeight.w600)),
      SizedBox(height: 0.5.h),
      Text(label,
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.7))),
    ]);
  }

  Color _getPlatformColor(String platform) {
    switch (platform.toLowerCase()) {
      case 'linkedin':
        return const Color(0xFF0077B5);
      case 'facebook':
        return const Color(0xFF1877F2);
      case 'x':
      case 'twitter':
        return const Color(0xFF000000);
      default:
        return AppTheme.lightTheme.colorScheme.primary;
    }
  }

  String _getPlatformIcon(String platform) {
    switch (platform.toLowerCase()) {
      case 'linkedin':
        return 'business';
      case 'facebook':
        return 'facebook';
      case 'x':
      case 'twitter':
        return 'alternate_email';
      default:
        return 'public';
    }
  }
}
