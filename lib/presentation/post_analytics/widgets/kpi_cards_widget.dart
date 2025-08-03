import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class KpiCardsWidget extends StatelessWidget {
  final Map<String, dynamic> kpiData;

  const KpiCardsWidget({
    super.key,
    required this.kpiData,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildKpiCard(
                  'Total Reach',
                  kpiData['totalReach']?.toString() ?? '0',
                  kpiData['reachChange']?.toString() ?? '0%',
                  ((kpiData['reachChange'] as double?) ?? 0.0) >= 0,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildKpiCard(
                  'Engagement Rate',
                  '${kpiData['engagementRate']?.toString() ?? '0'}%',
                  kpiData['engagementChange']?.toString() ?? '0%',
                  ((kpiData['engagementChange'] as double?) ?? 0.0) >= 0,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: _buildKpiCard(
                  'Click-through Rate',
                  '${kpiData['ctrRate']?.toString() ?? '0'}%',
                  kpiData['ctrChange']?.toString() ?? '0%',
                  ((kpiData['ctrChange'] as double?) ?? 0.0) >= 0,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildKpiCard(
                  'Best Platform',
                  kpiData['bestPlatform']?.toString() ?? 'N/A',
                  kpiData['platformChange']?.toString() ?? '0%',
                  ((kpiData['platformChange'] as double?) ?? 0.0) >= 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(
      String title, String value, String change, bool isPositive) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.7),
              fontWeight: FontWeight.w400,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 0.5.h),
          Row(
            children: [
              CustomIconWidget(
                iconName: isPositive ? 'trending_up' : 'trending_down',
                color: isPositive
                    ? AppTheme.lightTheme.colorScheme.tertiary
                    : AppTheme.lightTheme.colorScheme.error,
                size: 16,
              ),
              SizedBox(width: 1.w),
              Flexible(
                child: Text(
                  change,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: isPositive
                        ? AppTheme.lightTheme.colorScheme.tertiary
                        : AppTheme.lightTheme.colorScheme.error,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}