import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class ConnectionStatusWidget extends StatelessWidget {
  final int connectedCount;
  final int totalPlatforms;
  final bool hasErrors;

  const ConnectionStatusWidget({
    super.key,
    required this.connectedCount,
    required this.totalPlatforms,
    this.hasErrors = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: hasErrors
            ? colorScheme.errorContainer.withValues(alpha: 0.1)
            : colorScheme.primaryContainer.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasErrors
              ? colorScheme.error.withValues(alpha: 0.3)
              : colorScheme.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Status Icon
          Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(
              color: hasErrors
                  ? colorScheme.error.withValues(alpha: 0.1)
                  : colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: hasErrors ? 'warning' : 'check_circle',
                color: hasErrors ? colorScheme.error : colorScheme.primary,
                size: 24,
              ),
            ),
          ),

          SizedBox(width: 4.w),

          // Status Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasErrors ? 'Connection Issues' : 'All Systems Operational',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: hasErrors ? colorScheme.error : colorScheme.primary,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  '$connectedCount of $totalPlatforms platforms connected',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),

          // Connection Progress
          SizedBox(
            width: 16.w,
            height: 16.w,
            child: Stack(
              children: [
                CircularProgressIndicator(
                  value: connectedCount / totalPlatforms,
                  backgroundColor: colorScheme.outline.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    hasErrors ? colorScheme.error : colorScheme.primary,
                  ),
                  strokeWidth: 3,
                ),
                Center(
                  child: Text(
                    '$connectedCount/$totalPlatforms',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color:
                          hasErrors ? colorScheme.error : colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
