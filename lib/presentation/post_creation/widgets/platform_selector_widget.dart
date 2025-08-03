import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class PlatformSelectorWidget extends StatelessWidget {
  final Map<String, bool> selectedPlatforms;
  final Function(String, bool) onPlatformToggle;
  final Map<String, int> characterCounts;
  final int currentTextLength;

  const PlatformSelectorWidget({
    super.key,
    required this.selectedPlatforms,
    required this.onPlatformToggle,
    required this.characterCounts,
    required this.currentTextLength,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Platforms',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              Expanded(
                child: _buildPlatformToggle(
                  context,
                  'LinkedIn',
                  'linkedin',
                  colorScheme.primary,
                  3000,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildPlatformToggle(
                  context,
                  'Facebook',
                  'facebook',
                  const Color(0xFF1877F2),
                  63206,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildPlatformToggle(
                  context,
                  'X (Twitter)',
                  'twitter',
                  const Color(0xFF000000),
                  280,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformToggle(
    BuildContext context,
    String displayName,
    String platformKey,
    Color platformColor,
    int characterLimit,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = selectedPlatforms[platformKey] ?? false;
    final isOverLimit = currentTextLength > characterLimit;

    return GestureDetector(
      onTap: () => onPlatformToggle(platformKey, !isSelected),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: isSelected
              ? platformColor.withValues(alpha: 0.1)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? platformColor
                : colorScheme.outline.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    displayName,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? platformColor : colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: isSelected
                      ? CustomIconWidget(
                          iconName: 'check_circle',
                          color: platformColor,
                          size: 16,
                        )
                      : CustomIconWidget(
                          iconName: 'radio_button_unchecked',
                          color: colorScheme.outline,
                          size: 16,
                        ),
                ),
              ],
            ),
            if (isSelected) ...[
              SizedBox(height: 1.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$currentTextLength/$characterLimit',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isOverLimit
                          ? colorScheme.error
                          : colorScheme.onSurface.withValues(alpha: 0.6),
                      fontSize: 10.sp,
                    ),
                  ),
                  if (isOverLimit)
                    CustomIconWidget(
                      iconName: 'warning',
                      color: colorScheme.error,
                      size: 12,
                    ),
                ],
              ),
              SizedBox(height: 0.5.h),
              LinearProgressIndicator(
                value: (currentTextLength / characterLimit).clamp(0.0, 1.0),
                backgroundColor: colorScheme.outline.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  isOverLimit ? colorScheme.error : platformColor,
                ),
                minHeight: 2,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
