import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class DraftStatusWidget extends StatelessWidget {
  final DateTime? lastSaved;
  final bool isSaving;
  final bool isOnline;
  final int collaboratorCount;
  final Function() onSaveDraft;

  const DraftStatusWidget({
    super.key,
    this.lastSaved,
    required this.isSaving,
    required this.isOnline,
    required this.collaboratorCount,
    required this.onSaveDraft,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSaveStatus(context, colorScheme),
                SizedBox(height: 1.h),
                _buildCollaborationStatus(context, colorScheme),
              ],
            ),
          ),
          _buildSaveButton(context, colorScheme),
        ],
      ),
    );
  }

  Widget _buildSaveStatus(BuildContext context, ColorScheme colorScheme) {
    final theme = Theme.of(context);

    return Row(
      children: [
        if (isSaving) ...[
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
            ),
          ),
          SizedBox(width: 2.w),
          Text(
            'Saving...',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ] else if (lastSaved != null) ...[
          CustomIconWidget(
            iconName: isOnline ? 'cloud_done' : 'cloud_off',
            color: isOnline ? colorScheme.tertiary : colorScheme.error,
            size: 16,
          ),
          SizedBox(width: 2.w),
          Text(
            'Saved ${_formatLastSaved(lastSaved!)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ] else ...[
          CustomIconWidget(
            iconName: 'save',
            color: colorScheme.onSurface.withValues(alpha: 0.5),
            size: 16,
          ),
          SizedBox(width: 2.w),
          Text(
            'Not saved',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCollaborationStatus(
      BuildContext context, ColorScheme colorScheme) {
    final theme = Theme.of(context);

    if (collaboratorCount == 0) {
      return Row(
        children: [
          CustomIconWidget(
            iconName: 'person',
            color: colorScheme.onSurface.withValues(alpha: 0.5),
            size: 14,
          ),
          SizedBox(width: 1.w),
          Text(
            'Working alone',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.6),
              fontSize: 10.sp,
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Stack(
          children: [
            CustomIconWidget(
              iconName: 'people',
              color: colorScheme.tertiary,
              size: 14,
            ),
            if (collaboratorCount > 1)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: colorScheme.error,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(width: 1.w),
        Text(
          '$collaboratorCount ${collaboratorCount == 1 ? 'person' : 'people'} editing',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.tertiary,
            fontSize: 10.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(BuildContext context, ColorScheme colorScheme) {
    return GestureDetector(
      onTap: isSaving ? null : onSaveDraft,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: isSaving
              ? colorScheme.outline.withValues(alpha: 0.1)
              : colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSaving
                ? colorScheme.outline.withValues(alpha: 0.3)
                : colorScheme.primary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: 'save',
              color: isSaving
                  ? colorScheme.onSurface.withValues(alpha: 0.5)
                  : colorScheme.primary,
              size: 16,
            ),
            SizedBox(width: 1.w),
            Text(
              'Save',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isSaving
                        ? colorScheme.onSurface.withValues(alpha: 0.5)
                        : colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatLastSaved(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
